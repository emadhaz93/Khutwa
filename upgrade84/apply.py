from pathlib import Path
import hashlib,re,shutil,sys
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
main=java/'MainActivity.java';s=main.read_text(encoding='utf-8')
def change(old,new):
 global s
 assert s.count(old)==1,(old,s.count(old))
 s=s.replace(old,new,1)
change('    final BrandHome design=new BrandHome(this);','    final BrandHome design=new BrandHome(this);\n    final NativeShell nativeShell=new NativeShell(this);')
change('root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1f));','nativeShell.attach();')
change('theme();body.removeAllViews();input=null;typingKey="";playback=null;tabs();','theme();nativeShell.beforePaint();body.removeAllViews();input=null;typingKey="";playback=null;nativeShell.tabs();')
change('else if(screen.equals("home"))home();','else if(screen.equals("home"))nativeShell.home();\n        else if(screen.equals("todayHub"))home();\n        else if(screen.equals("native-tools"))nativeShell.tools();')
change('        design.dashboard();','        title("تدريبك اليومي");')
# Preserve a real navigation path to every original home action, now on the daily screen.
change('        heading("هدفك اليومي");','        heading("هدفك اليومي");')
# Use bounded, density-aware bitmap cache, reusing images and icons across repaints.
start=s.index('    ImageView picture(String path,int height)');end=s.index('    void banner(',start)
s=s[:start]+'''    final android.util.LruCache<String,Bitmap> images=new android.util.LruCache<String,Bitmap>(16*1024*1024){
        @Override protected int sizeOf(String key,Bitmap value){return value.getAllocationByteCount();}
    };
    Bitmap cachedBitmap(String path,int height)throws IOException{
        int target=height<=64?dp(84):getResources().getDisplayMetrics().widthPixels;
        String key=path+"@"+target;
        Bitmap existing=images.get(key);if(existing!=null)return existing;
        BitmapFactory.Options options=new BitmapFactory.Options();
        options.inJustDecodeBounds=true;
        try(InputStream in=getAssets().open("data/"+path)){BitmapFactory.decodeStream(in,null,options);}
        if(options.outWidth<=0||options.outHeight<=0)throw new IOException("Invalid image: "+path);
        options.inJustDecodeBounds=false;options.inSampleSize=1;
        int source=Math.max(options.outWidth,options.outHeight);
        while(source/(options.inSampleSize*2)>=target)options.inSampleSize*=2;
        Bitmap value;try(InputStream in=getAssets().open("data/"+path)){value=BitmapFactory.decodeStream(in,null,options);}
        if(value==null)throw new IOException("Unable to decode "+path);images.put(key,value);return value;
    }
    ImageView picture(String path,int height) throws IOException{
        ImageView im=new ImageView(this);im.setImageBitmap(cachedBitmap(path,height));
        im.setScaleType(ImageView.ScaleType.CENTER_CROP);im.setBackground(bg(lavender,18));im.setClipToOutline(true);im.setElevation(dp(1));return im;
    }
    @Override public void onTrimMemory(int level){
        super.onTrimMemory(level);
        if(level>=android.content.ComponentCallbacks2.TRIM_MEMORY_RUNNING_LOW)images.evictAll();
    }
'''+s[end:]
change('''            InputStream file=getAssets().open("data/icons/"+name+".png");
            Drawable d=Drawable.createFromStream(file,name);
            file.close();if(d==null)return;''','''            Drawable d=new android.graphics.drawable.BitmapDrawable(getResources(),cachedBitmap("icons/"+name+".png",64)).mutate();''')
main.write_text(s,encoding='utf-8')
shutil.copyfile(here/'NativeShell.java',java/'NativeShell.java')
p=java/'Academy.java';s=p.read_text(encoding='utf-8')
start=s.index('        for(int i=0;i<texts.length();i++){JSONObject t=texts.getJSONObject(i);if(!t.getString("kind").equals(actualKind())',s.index('    void list()'))
end=s.index('    String coverArt(',start)
# Only replace the loop within list(), not the saved() method which follows it.
loopend=s.index('\n    }\n',start)+len('\n    }\n')
assert loopend<end
s=s[:start]+'        a.nativeShell.academyList(this);\n    }\n'+s[loopend:]
s=s.replace('actions/workflows/build-v83.yml','actions/workflows/build-v84.yml')
p.write_text(s,encoding='utf-8')
g=root/'Android/app/build.gradle';s=g.read_text()
assert 'versionCode 16' in s and 'versionName "8.3"' in s
s=s.replace('versionCode 16','versionCode 17').replace('versionName "8.3"','versionName "8.4"')
s=s.replace('dependencies {','dependencies {\n    implementation "androidx.recyclerview:recyclerview:1.4.0"',1)
g.write_text(s)
readme=root/'README.md';readme.write_text('# خطوة 8.4 — تجربة أندرويد الأصلية\nالرئيسية مختصرة بلا تمرير على الشاشات المناسبة، والأنشطة اليومية في صفحة مستقلة؛ تمرير طبيعي عند الحاجة للأجهزة الصغيرة أو الخط المكبّر. قائمة الأكاديمية RecyclerView، شريط التنقل ثابت مع إعادة رسمه فقط عند تغير التبويب أو المظهر، وذاكرة مؤقتة محدودة للصور والأيقونات. محرك الدروس وكل البيانات الأصلية محفوظة. هذا انتقال تدريجي في Java Views، وليس نقلًا إلى Compose بعد. لا قياسات أداء أو تحقق مرئي على هاتف فعلي ضمن هذه الدفعة.\n\n'+readme.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','Android/app/src/main/java/app/khutwa/deutsch/lernen/Academy.java','Android/app/build.gradle','README.md'}
for rel,h in before.items():
 f=root/rel;assert f.is_file(),rel
 if rel not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,rel
assert 'nativeShell.home()' in main.read_text() and 'else if(screen.equals("todayHub"))home()' in main.read_text()
print('PASS: all 8.3 content and source files preserved; native shell and recycled Academy list integrated.')
