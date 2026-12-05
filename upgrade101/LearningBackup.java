package app.khutwa.deutsch.lernen;

import android.app.Activity;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import org.json.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

final class LearningBackup {
    final MainActivity a;
    static final int EXPORT=191, IMPORT=192, LIMIT=524288;
    LearningBackup(MainActivity a){this.a=a;}
    void launch(boolean export){
        Intent i=new Intent(export?Intent.ACTION_CREATE_DOCUMENT:Intent.ACTION_OPEN_DOCUMENT);
        i.addCategory(Intent.CATEGORY_OPENABLE);i.setType("application/json");
        if(export)i.putExtra(Intent.EXTRA_TITLE,"Khutwa-Academy-"+java.time.LocalDate.now()+".json");
        a.startActivityForResult(i,export?EXPORT:IMPORT);
    }
    Map<String,Set<String>> allowed()throws Exception{
        a.academy.init();Map<String,Set<String>> keys=new LinkedHashMap<>();
        for(int i=0;i<a.academy.texts.length();i++){
            JSONObject t=a.academy.texts.getJSONObject(i);String id=t.getString("id");
            keys.put("academySaved/"+id,Collections.singleton("1"));
            keys.put("academyDone/"+id,Collections.singleton("1"));
            JSONArray qs=t.getJSONArray("questions");
            for(int j=0;j<qs.length();j++)keys.put("academy/"+id+"/"+j,Collections.singleton(String.valueOf(qs.getJSONObject(j).getInt("answer"))));
        }
        return keys;
    }
    int cardCount()throws Exception{
        try(InputStream in=a.getAssets().open("data/global/phrases.json")){
            return new JSONArray(new String(read(in),StandardCharsets.UTF_8)).length();
        }
    }
    static byte[] read(InputStream in)throws IOException{
        if(in==null)throw new IOException("No stream");
        ByteArrayOutputStream out=new ByteArrayOutputStream();byte[] b=new byte[4096];int n;
        while((n=in.read(b))!=-1){if(out.size()+n>LIMIT)throw new IOException("Too large");out.write(b,0,n);}
        return out.toByteArray();
    }
    JSONObject exportData()throws Exception{
        Map<String,Set<String>> keys=allowed();JSONObject values=new JSONObject(),cards=new JSONObject();
        for(String key:keys.keySet()){String v=a.get(key);if(keys.get(key).contains(v))values.put(key,v);}
        for(int i=0;i<cardCount();i++){
            String stage=a.get("g9stage/"+i),due=a.get("g9due/"+i);
            if(validReview(stage,due))cards.put(String.valueOf(i),new JSONArray().put(stage).put(due));
        }
        return new JSONObject().put("format","khutwa-learning-1").put("academy",values).put("reviews",cards);
    }
    static boolean validReview(String stage,String due){
        if(stage==null||due==null||!stage.matches("[0-5]")||!due.matches("[0-9]{1,6}"))return false;
        long day=Long.parseLong(due);return day<=java.time.LocalDate.now().toEpochDay()+366;
    }
    void merge(JSONObject data)throws Exception{
        if(!"khutwa-learning-1".equals(data.getString("format")))throw new JSONException("Format");
        JSONObject values=data.getJSONObject("academy"),cards=data.getJSONObject("reviews");
        Map<String,Set<String>> keys=allowed();int count=cardCount();
        // Validate everything before making any changes. Ignore unknown future keys, never import arbitrary preferences.
        SharedPreferences.Editor edit=a.store.edit();
        Iterator<String> it=values.keys();
        while(it.hasNext()){
            String key=it.next();if(!keys.containsKey(key))continue;
            String v=values.getString(key);if(!keys.get(key).contains(v))throw new JSONException("Invalid value");
            edit.putString(key,v);
        }
        it=cards.keys();
        while(it.hasNext()){
            String id=it.next();if(!id.matches("[0-9]{1,4}"))throw new JSONException("Card ID");
            int index=Integer.parseInt(id);if(index>=count)continue;
            JSONArray v=cards.getJSONArray(id);
            if(v.length()!=2||!validReview(v.getString(0),v.getString(1)))throw new JSONException("Review");
            // Retain the local schedule if it already exists. Import only absent cards to avoid postponing a failed review.
            if(!a.has("g9stage/"+index)&&!a.has("g9due/"+index)){
                edit.putString("g9stage/"+index,v.getString(0));edit.putString("g9due/"+index,v.getString(1));
            }
        }
        if(!edit.commit())throw new IOException("Save failed");
    }
    boolean result(int request,int result,Intent data){
        if(request!=EXPORT&&request!=IMPORT)return false;
        if(result!=Activity.RESULT_OK||data==null||data.getData()==null)return true;
        Uri uri=data.getData();
        try{
            if(request==EXPORT){
                byte[] bytes=exportData().toString().getBytes(StandardCharsets.UTF_8);
                if(bytes.length>LIMIT)throw new IOException("Too large");
                try(OutputStream out=a.getContentResolver().openOutputStream(uri,"wt")){if(out==null)throw new IOException("No stream");out.write(bytes);}
                a.toast("تم تصدير إنجازات الأكاديمية والمراجعة العالمية.");
            }else{
                try(InputStream in=a.getContentResolver().openInputStream(uri)){merge(new JSONObject(new String(read(in),StandardCharsets.UTF_8)));}
                a.paint();a.toast("تم دمج الإنجازات؛ جداول المراجعة المحلية لم تُستبدل.");
            }
        }catch(Exception e){a.toast("تعذّر التعامل مع ملف الإنجازات. تحقق من نوع الملف.");}
        return true;
    }
}
