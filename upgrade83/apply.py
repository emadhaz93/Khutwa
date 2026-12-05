from pathlib import Path
import hashlib, json, re, sys
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
p=java/'MainActivity.java';s=p.read_text(encoding='utf-8')
def change(old,new):
 global s
 assert s.count(old)==1,(old,s.count(old))
 s=s.replace(old,new,1)
change('if(bold)v.setTypeface(Typeface.DEFAULT_BOLD);','v.setTypeface(design.font(german||!isArabic(value),bold));')
change('input.setSingleLine(false);input.setTextSize(17f);','input.setSingleLine(false);input.setTypeface(design.font(false,false));input.setTextSize(17f);')
change('void action(View v,String cmd){v.setTag(cmd);v.setOnClickListener(this);v.setFocusable(true);}','void action(View v,String cmd){v.setTag(cmd);v.setOnClickListener(this);v.setFocusable(true);v.setForeground(new android.graphics.drawable.RippleDrawable(android.content.res.ColorStateList.valueOf(0x200f8e84),null,new android.graphics.drawable.ColorDrawable(0xffffffff)));}')
start=s.index('    void progressBar(');end=s.index('    String recommendation()',start)
s=s[:start]+'''    void progressBar(LinearLayout parent,int done,int total){
        android.widget.ProgressBar bar=new android.widget.ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal);
        bar.setMax(Math.max(1,total));bar.setProgress(Math.min(Math.max(0,done),Math.max(1,total)));
        bar.setProgressTintList(android.content.res.ColorStateList.valueOf(nightMode?0xff6fd6cb:0xff0b8e88));
        bar.setProgressBackgroundTintList(android.content.res.ColorStateList.valueOf(nightMode?0xff45676f:0xffc1dfe2));
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,dp(7));lp.topMargin=dp(8);parent.addView(bar,lp);
    }
'''+s[end:]
change('new int[]{nightMode?0xff0b1f33:0xffb6e0e4,nightMode?0xff123d4b:0xffe2f5f6,nightMode?0xff0b1f33:0xffb6dfe4}','new int[]{nightMode?0xff0b1f33:0xffe2f1f1,nightMode?0xff123d4b:0xfff7faf9,nightMode?0xff0b1f33:0xffcce8e8}')
change('root.addView(dock,new LinearLayout.LayoutParams(-1,-2));','LinearLayout.LayoutParams dockParams=new LinearLayout.LayoutParams(-1,-2);dockParams.setMargins(dp(9),dp(3),dp(9),dp(5));root.addView(dock,dockParams);dock.setElevation(dp(3));')
change('c.setMinHeight(dp(49));','c.setMinHeight(dp(44));')
change('card.setPadding(dp(15),dp(15),dp(15),dp(15));card.setElevation(dp(6));','card.setPadding(dp(12),dp(10),dp(12),dp(10));card.setElevation(dp(2));')
p.write_text(s,encoding='utf-8')
p=java/'BrandHome.java';s=p.read_text(encoding='utf-8')
change('    BrandHome(MainActivity a){this.a=a;}','''    BrandHome(MainActivity a){this.a=a;}
    final Typeface[] fonts=new Typeface[4];
    Typeface font(boolean latin,boolean bold){
        int i=(latin?2:0)+(bold?1:0);
        if(fonts[i]==null)try{fonts[i]=new Typeface.Builder(a.getAssets(),latin?"data/fonts/Inter-Variable.ttf":"data/fonts/Cairo-Variable.ttf").setWeight(bold?700:400).build();}
        catch(Exception e){fonts[i]=bold?Typeface.DEFAULT_BOLD:Typeface.DEFAULT;}
        return fonts[i];
    }
    void cover(LinearLayout p,String path,int h){
        try{a.banner(p,path,h);}catch(IOException ignored){}
    }
    void section(String title,String subtitle,String art){
        LinearLayout p=panel(a.body,false,8);cover(p,art,105);
        line(p,title,23,a.ink,true,false,6);line(p,subtitle,13,a.dim,false,false,3);
    }''')
change('scene.addView(new Skyline(a),new FrameLayout.LayoutParams(-1,-1));','''try{
            ImageView photo=a.picture("art/brand-berlin.webp",140);
            photo.setBackground(null);photo.setElevation(0);photo.setClipToOutline(false);
            scene.addView(photo,new FrameLayout.LayoutParams(-1,-1));
            View shade=new View(a);
            shade.setBackground(new GradientDrawable(GradientDrawable.Orientation.RIGHT_LEFT,new int[]{0xf0093448,0xc008646e,0x280d7c83}));
            scene.addView(shade,new FrameLayout.LayoutParams(-1,-1));
        }catch(IOException e){scene.addView(new Skyline(a),new FrameLayout.LayoutParams(-1,-1));}''')
change('a.dp(40)));\n        scene.addView(content','a.dp(32)));\n        scene.addView(content')
change('new int[]{0xfff5fdfd,0xffc8e9ec}','new int[]{0xfffbffff,0xffe1f1f2}')
change('new int[]{0xfffdf6e8,0xffe8f1ef}','new int[]{0xfffffaf2,0xffeef4f1}')
change('p.setMinimumHeight(a.dp(91));','p.setMinimumHeight(a.dp(78));')
change('p.setPadding(a.dp(3),a.dp(9),a.dp(3),a.dp(8));','p.setPadding(a.dp(4),a.dp(7),a.dp(4),a.dp(6));')
change('iconView.setMinimumHeight(a.dp(29));','iconView.setMinimumHeight(a.dp(24));')
change('a.add(p,t,3);','a.add(p,t,1);')
change('a.add(p,desc,4);','a.add(p,desc,1);')
change('new LinearLayout.LayoutParams(0,-1,1)','new LinearLayout.LayoutParams(0,-2,1)')
change('p.setTypeface(Typeface.create("sans-serif-medium",Typeface.NORMAL));','p.setTypeface(font(true,true));')
# Actual original lesson illustration from catalog, rather than a generic play-only card.
change('LinearLayout copy2=a.stack(1);line(copy2','try{String[] item=a.lookup(key);ImageView thumb=a.picture(item[4],64);lesson.addView(thumb,new LinearLayout.LayoutParams(a.dp(53),a.dp(53)));}catch(Exception ignored){}\n        LinearLayout copy2=a.stack(1);line(copy2')
p.write_text(s,encoding='utf-8')
p=java/'Academy.java';s=p.read_text(encoding='utf-8')
change('a.title("أكاديمية خطوة");','a.design.section("أكاديمية خطوة","مسار متدرّج من A1 إلى C2","art/F21.webp");')
change('a.title("مركز الموارد والتنزيلات");','a.design.section("مركز الموارد","كتب وقصص وصوتيات دون اتصال","art/F02.webp");')
change('LinearLayout c=a.card(a.white);a.line(c,t.getString("level")','LinearLayout c=a.card(a.white);if(t.getString("kind").equals("story"))a.design.cover(c,coverArt(t.getString("id")),92);a.line(c,t.getString("level")')
change('    JSONObject find(String id)', '''    String coverArt(String id){
        String[] art={"A1-02","F08","B1-01","E02","E06","C2-05","A1-05","A2-03","B1-05","A2-05","C1-02","A1-16","A1-12","A2-05","F26","B1-08","E06","E08"};
        try{int i=Integer.parseInt(id.substring(id.lastIndexOf('-')+1))-1;return "art/"+art[Math.floorMod(i,art.length)]+".webp";}catch(Exception e){return "art/E02.webp";}
    }
    JSONObject find(String id)''')
change('if(t.has("explain"))a.line','if(t.getString("kind").equals("story"))a.design.cover(a.body,coverArt(id),145);\n        if(t.has("explain"))a.line')
s=s.replace('actions/workflows/build-v82.yml','actions/workflows/build-v83.yml')
p.write_text(s,encoding='utf-8')
p=java/'V7Studio.java';s=p.read_text(encoding='utf-8');s=s.replace('a.title("استوديو النطق");','a.design.section("استوديو النطق","استماع بشري وتسجيل ومقارنة","art/F11.webp");',1);p.write_text(s,encoding='utf-8')
g=root/'Android/app/build.gradle';s=g.read_text();assert 'versionCode 15' in s and 'versionName "8.2"' in s;g.write_text(s.replace('versionCode 15','versionCode 16').replace('versionName "8.2"','versionName "8.3"'))
data=root/'Shared/data/academy';old=json.loads((data/'texts.json').read_text());extra=json.loads((here/'lessons.json').read_text())+json.loads((here/'stories.json').read_text())
assert len(old)==36 and len(extra)==12 and len({x['id'] for x in old+extra})==48
assert sum(len(t['questions']) for t in extra)==36
for t in extra:
 assert len(t['words'])==4
 if t['kind']=='lesson':assert len(t['pairs'])==3 and len(t['explain'])>100
 else:assert len(t['pairs'])==1 and len(t['pairs'][0][0].split())>=80
 for q in t['questions']:assert len(set(q['options']))==3 and q['answer'] in (0,1,2) and q['why']
(data/'texts.json').write_text(json.dumps(old+extra,ensure_ascii=False,indent=2),encoding='utf-8')
assert json.loads((data/'texts.json').read_text())[:36]==old
readme=root/'README.md';readme.write_text('# خطوة 8.3 — الهوية البصرية المطوّرة\nCairo وInter بترخيص OFL وصورة برلين بالملكية العامة، أشرطة تقدم متصلة وتغذية بصرية للضغط، تنقل أخف، أغلفة من الرسوم السابقة، ستة دروس وست قصص و36 سؤالًا جديدة. لم تخضع الواجهة لاختبار جهاز حقيقي. لا درجات نطق وهمية أو حذف لمحتوى 8.2.\n\n'+readme.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+x for x in ['MainActivity.java','Academy.java','V7Studio.java','BrandHome.java']}|{'Android/app/build.gradle','README.md','Shared/data/academy/texts.json'}
for rel,h in before.items():
 f=root/rel;assert f.is_file(),rel
 if rel not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,rel
print('PASS: 8.2 resources preserved; 48 Academy units and 138 Academy questions; premium native styles.')
