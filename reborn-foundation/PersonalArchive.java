package app.khutwa.deutsch.lernen;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import org.json.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.*;
import java.util.zip.*;

/** Explicit user export only. Restoration is not offered until validated migration is implemented. */
final class PersonalArchive {
    static final int EXPORT=310;
    static final String[] STORES={"khutwa-native","voice-notes","books222","fsi221","reader300"};
    static final int PREF_LIMIT=8*1024*1024, NOTE_LIMIT=4*1024*1024, TOTAL_LIMIT=96*1024*1024;
    final MainActivity a;
    boolean exporting;
    PersonalArchive(MainActivity a){this.a=a;}
    void launch(){
        if(exporting){a.toast("يجري إنشاء الأرشيف.");return;}
        new AlertDialog.Builder(a).setTitle("حفظ أرشيف شخصي")
            .setMessage("يحفظ الأرشيف تقدّمك ومسوداتك ونصوصك وإشارات الكتب وتسجيلات الدفتر الصوتي في ملف ZIP تختار مكانه. الملف غير مشفّر؛ قد يحتوي معلومات خاصة. احفظه في مكان آمن. لا تُضمّن الكتب أو الحزم المنزّلة أو التسجيلات المؤقتة. استعادة الأرشيف الكامل داخل خطوة ليست متاحة بعد.")
            .setNegativeButton("إلغاء",null).setPositiveButton("اختيار مكان الحفظ",(d,w)->{
                a.saveDraft();a.silence();
                Intent i=new Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("application/zip").putExtra(Intent.EXTRA_TITLE,"Khutwa-personal-"+java.time.LocalDate.now()+".zip");
                try{a.startActivityForResult(i,EXPORT);}catch(Exception e){a.toast("لا يوجد تطبيق لحفظ الملفات.");}
            }).show();
    }
    static byte[] preferences(Map<String,?> values)throws JSONException,IOException{
        JSONObject obj=new JSONObject();
        for(Map.Entry<String,?> e:values.entrySet()){
            Object v=e.getValue();JSONObject typed=new JSONObject();
            if(v instanceof String)typed.put("type","string").put("value",v);
            else if(v instanceof Integer)typed.put("type","int").put("value",v);
            else if(v instanceof Long)typed.put("type","long").put("value",v.toString());
            else if(v instanceof Float)typed.put("type","float").put("value",v.toString());
            else if(v instanceof Boolean)typed.put("type","boolean").put("value",v);
            else if(v instanceof Set){
                JSONArray arr=new JSONArray();for(Object item:(Set<?>)v){if(!(item instanceof String))throw new IOException("type");arr.put(item);}
                typed.put("type","strings").put("value",arr);
            }else throw new IOException("type");
            obj.put(e.getKey(),typed);
        }
        byte[] data=obj.toString().getBytes(StandardCharsets.UTF_8);
        if(data.length>PREF_LIMIT)throw new IOException("preferences limit");
        return data;
    }
    static String hex(byte[] bytes){StringBuilder b=new StringBuilder();for(byte x:bytes)b.append(String.format(Locale.ROOT,"%02x",x&255));return b.toString();}
    static long write(ZipOutputStream zip,String path,InputStream in,long max,JSONArray inventory)throws Exception{
        MessageDigest md=MessageDigest.getInstance("SHA-256");long size=0;
        zip.putNextEntry(new ZipEntry(path));try(InputStream src=in){
            byte[] buf=new byte[32768];int n;while((n=src.read(buf))!=-1){size+=n;if(size>max)throw new IOException("entry limit");md.update(buf,0,n);zip.write(buf,0,n);}
        }
        zip.closeEntry();inventory.put(new JSONObject().put("path",path).put("bytes",size).put("sha256",hex(md.digest())));
        return size;
    }
    boolean result(int request,int result,Intent data){
        if(request!=EXPORT)return false;
        if(result!=Activity.RESULT_OK||data==null||data.getData()==null||exporting)return true;
        final Uri dest=data.getData();exporting=true;
        final Map<String,Map<String,?>> snapshot=new LinkedHashMap<>();
        for(String store:STORES)snapshot.put(store,new LinkedHashMap<>(a.getSharedPreferences(store,0).getAll()));
        new Thread(()->{
            File temp=null;
            try{
                temp=File.createTempFile("personal-",".zip",a.getCacheDir());
                JSONArray inventory=new JSONArray();long total=0;
                try(ZipOutputStream zip=new ZipOutputStream(new BufferedOutputStream(new FileOutputStream(temp)))){
                    for(String store:STORES){
                        byte[] p=preferences(snapshot.get(store));
                        total+=write(zip,"preferences/"+store+".json",new ByteArrayInputStream(p),PREF_LIMIT,inventory);
                    }
                    File dir=new File(a.getFilesDir(),"shadow-notebook");
                    File[] notes=dir.listFiles((d,n)->n.matches("[0-9]+\\.m4a"));
                    if(dir.exists()&&notes==null)throw new IOException("notes unreadable");
                    if(notes!=null){
                        if(notes.length>20)throw new IOException("note count");
                        Arrays.sort(notes,Comparator.comparing(File::getName));
                        for(File note:notes){
                            if(!note.isFile()||!note.getCanonicalFile().getParentFile().equals(dir.getCanonicalFile())||note.length()>NOTE_LIMIT||note.length()==0)throw new IOException("note invalid");
                            total+=write(zip,"recordings/"+note.getName(),new FileInputStream(note),NOTE_LIMIT,inventory);
                            if(total>TOTAL_LIMIT)throw new IOException("archive limit");
                        }
                    }
                    JSONObject manifest=new JSONObject().put("format","khutwa-personal-export-1").put("app_version",BuildConfig.VERSION_NAME).put("created_utc",java.time.Instant.now().toString()).put("encrypted",false).put("restore_supported",false).put("entries",inventory);
                    zip.putNextEntry(new ZipEntry("manifest.json"));zip.write(manifest.toString(2).getBytes(StandardCharsets.UTF_8));zip.closeEntry();
                }
                // Validate every staged archive entry before touching the selected destination.
                try(ZipFile z=new ZipFile(temp)){
                    if(z.size()!=inventory.length()+1)throw new IOException("entry count");
                    for(int i=0;i<inventory.length();i++){
                        JSONObject item=inventory.getJSONObject(i);ZipEntry e=z.getEntry(item.getString("path"));
                        if(e==null||e.getSize()!=item.getLong("bytes"))throw new IOException("entry size");
                        MessageDigest md=MessageDigest.getInstance("SHA-256");try(InputStream in=z.getInputStream(e)){byte[] b=new byte[32768];int n;while((n=in.read(b))!=-1)md.update(b,0,n);}
                        if(!hex(md.digest()).equals(item.getString("sha256")))throw new IOException("entry hash");
                    }
                }
                try(InputStream in=new FileInputStream(temp);OutputStream out=a.getContentResolver().openOutputStream(dest,"wt")){
                    if(out==null)throw new IOException("destination");byte[] b=new byte[32768];int n;while((n=in.read(b))!=-1)out.write(b,0,n);
                }
                a.runOnUiThread(()->{if(!a.isDestroyed()){exporting=false;a.toast("تم حفظ الأرشيف. احتفظ به في مكان آمن؛ الاستعادة الكاملة ليست متاحة بعد.");}});
            }catch(Exception e){
                a.runOnUiThread(()->{if(!a.isDestroyed()){exporting=false;a.toast("تعذّر حفظ الأرشيف. لم تُحذف أي بيانات؛ لا تحذف التطبيق.");}});
            }finally{if(temp!=null)temp.delete();}
        },"khutwa-personal-export").start();
        return true;
    }
}
