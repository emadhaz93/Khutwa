from pathlib import Path
import hashlib,json,shutil,sys
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen';data=root/'Shared/data'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p,changes):
 s=p.read_text()
 for a,b in changes:
  assert s.count(a)==1,(p.name,a,s.count(a))
  s=s.replace(a,b,1)
 p.write_text(s,encoding='utf-8')
shutil.copyfile(here/'AcademyHome.java',java/'AcademyHome.java')
shutil.copyfile(here/'MemoryMapDiagram.kt',java/'MemoryMapDiagram.kt')
patch(java/'MainActivity.java',[
 ('"teaching:learn","teaching:teach","teaching:library","teaching:plan"','"teaching:learn","teaching:teach","teaching:library","teaching:plan","teaching:maps"'),
 ('nav(0,"الرئيسية","home");nav(1,"الدروس","book");nav(2,"استمع","headphones");\n        nav(3,"المكتبة","library");nav(4,"دفتري","notebook");','nav(0,"الرئيسية","home");nav(1,"الدروس","book");nav(2,"استمع","headphones");\n        nav(3,"المكتبة","library");nav(4,"دفتري","notebook");'),
 ('int fg=selected?white:dim;','int fg=selected?0xffffffff:dim;'),
 ('c.setBackground(selected?bg(brand,15):null);','c.setBackground(selected?bg(0xff283869,15):null);'),
 ('paper=nightMode?0xff171b2b:0xfff9f5ed;','paper=nightMode?0xff171b2b:0xfffff4e8;'),
 ('        root.setSystemUiVisibility(nightMode?0:8208);','        root.setSystemUiVisibility(0);\n        getWindow().setStatusBarColor(0xff182949);\n        getWindow().setNavigationBarColor(0xff182949);')
])
patch(java/'NativeShell.java',[
 ('        a.title("كل الأدوات");','        a.title("كل الأدوات");\n        a.design.wide("الخرائط الذهنية","مخططات تفاعلية وأمثلة واختبارات استرجاع","bot","teaching:maps",false);')
])
patch(java/'TeachingActivity.kt',[
 ('import androidx.compose.foundation.border','import androidx.compose.foundation.border\nimport androidx.compose.foundation.Image\nimport androidx.compose.ui.graphics.asImageBitmap\nimport androidx.compose.ui.layout.ContentScale\nimport android.graphics.BitmapFactory'),
 ('    private val plans by lazy{JSONArray(read("plan.json")).objects()}','    private val plans by lazy{JSONArray(read("plan.json")).objects()}\n    private val maps by lazy{JSONArray(read("maps.json")).objects()}'),
 ('    @Composable private fun Teaching(){','''    @Composable private fun LessonArt(id:String){
        val paths=listOf("art/A1-01.webp","art/A1-02.webp","art/A2-01.webp","art/B1-01.webp","art/B2-01.webp","art/C1-01.webp","art/C2-01.webp")
        val path=paths.getOrElse((id.substringAfter("-").toIntOrNull()?:1)-1){paths[0]}
        val image=remember(path){try{assets.open("data/"+path).use{BitmapFactory.decodeStream(it)?.asImageBitmap()}}catch(e:Exception){null}}
        if(image!=null)Image(image,"صورة تعليمية توضيحية",Modifier.fillMaxWidth().height(118.dp),contentScale=ContentScale.Crop)
    }
    @Composable private fun Teaching(){'''),
 ('listOf("learn","teach","library","plan")}?: "learn"','listOf("learn","teach","library","plan","maps")}?: "learn"'),
 ('        val lesson=lessons.firstOrNull','''        var mapId by rememberSaveable{mutableStateOf("map-1")}
        var branch by rememberSaveable{mutableIntStateOf(-1)}
        var mapReturn by rememberSaveable{mutableStateOf("maps")}
        var mapLevel by rememberSaveable{mutableStateOf("الكل")}
        val activeMap=maps.firstOrNull{it.getString("id")==mapId}?:maps.first()
        val stages=listOf("تهيئة ومفردات","الشرح والقواعد","القراءة والحوار","الاستماع والتحدث","الكتابة","اختبار ومراجعة")
        val lesson=lessons.firstOrNull'''),
 ('val back:()->Unit={if(page=="lesson"||page=="teacherDetail")','val back:()->Unit={if(page=="mapDetail")go(mapReturn)else if(page=="lesson"||page=="teacherDetail")'),
 ('        BackHandler{back()}','''        fun openMap(m:JSONObject,from:String){mapId=m.getString("id");branch=-1;mapReturn=from;go("mapDetail")}
        BackHandler{back()}'''),
 ('Row(Modifier.fillMaxWidth().padding(horizontal=12.dp,vertical=7.dp),verticalAlignment=Alignment.CenterVertically){\n                    TextButton(onClick=back){Text("رجوع")}\n                    Column(Modifier.weight(1f)){Text("خطوة | Academy",style=MaterialTheme.typography.titleLarge);Text(if(page=="teacherDetail"||page=="teach")"دفتر المعلّم" else "تعلّم بوضوح، خطوةً خطوة",style=MaterialTheme.typography.bodySmall)}\n                }','''Surface(color=Color(0xFF182949),contentColor=Color.White){
                    Row(Modifier.fillMaxWidth().padding(horizontal=12.dp,vertical=8.dp),verticalAlignment=Alignment.CenterVertically){
                        TextButton(onClick=back,colors=ButtonDefaults.textButtonColors(contentColor=Color(0xFFFFCC9D))){Text("رجوع")}
                        Column(Modifier.weight(1f)){Text(when(page){"lesson"->lesson.getString("title");"mapDetail"->activeMap.getString("title");"maps"->"خرائط ذهنية";"teacherDetail","teach"->"وضع المعلم";else->"خطوة | Academy"},style=MaterialTheme.typography.titleLarge);Text(if(page=="lesson")lesson.getString("level")+" · "+stages[step] else "تعلّم بوضوح، خطوةً خطوة",style=MaterialTheme.typography.bodySmall)}
                    }
                }
                if(page=="lesson"){
                    LinearProgressIndicator(progress={(step+1)/6f},modifier=Modifier.fillMaxWidth(),color=Color(0xFF14998F))
                    ScrollableTabRow(selectedTabIndex=step,edgePadding=8.dp,containerColor=MaterialTheme.colorScheme.surface){
                        stages.forEachIndexed{i,s->Tab(selected=step==i,onClick={stop();step=i;showTranslation=false;showModel=false},text={Text((i+1).toString()+" · "+s)})}
                    }
                }'''),
 ('                                    German(l.getString("de"));Text(l.getJSONArray("goal").getString(0));','                                    LessonArt(l.getString("id"));German(l.getString("de"));Text(l.getJSONArray("goal").getString(0));'),
 ('item{Panel("تعلّم أكثر"){Link("خطة 30 جلسة")','item{Panel("تعلّم أكثر"){Link("الخرائط الذهنية"){mapLevel="الكل";go("maps")};Link("خطة 30 جلسة")'),
 ('                                val stages=listOf("تهيئة ومفردات","الشرح والقواعد","القراءة والحوار","الاستماع والتحدث","الكتابة","اختبار ومراجعة")\n',''),
 ('item{Panel(l.getString("level")+" · "+l.getString("title")){German(l.getString("de"));Text("الخطوة "+(step+1)+" / "+stages.size+" · "+stages[step]);LinearProgressIndicator(progress={(step+1)/stages.size.toFloat()},modifier=Modifier.fillMaxWidth());Text("التقدم في الاختبار: "+correct(l)+" / "+total(l))}}','item{Panel(stages[step]){if(step==0)LessonArt(l.getString("id"));Text("الخطوة "+(step+1)+" / "+stages.size+" · أسئلة صحيحة "+correct(l)+" / "+total(l));if(step==1||step==5)maps.filter{it.getString("level")==l.getString("level")}.forEach{m->Link("خريطة · "+m.getString("title")){openMap(m,"lesson")}}}}'),
 ('''                                item{Row(Modifier.fillMaxWidth(),horizontalArrangement=Arrangement.spacedBy(8.dp)){
                                    OutlinedButton({stop();step--;showTranslation=false;showModel=false},enabled=step>0,modifier=Modifier.weight(1f)){Text("السابق")}
                                    Button({stop();step++;showTranslation=false;showModel=false},enabled=step<5,modifier=Modifier.weight(1f)){Text("التالي")}
                                }}
''',''),
 ('                            "library"->{','''                            "maps"->{
                                item{Panel("افهم بصريًا واحفظ بالاسترجاع"){Text("14 خريطة ذهنية، أربع نقاط لكل خريطة وأمثلة وأسئلة. اضغط فرعًا لفتح التفاصيل ثم أجب دون الرجوع للشرح.")
                                    listOf("الكل","Pre-A1","A1","A2","B1","B2","C1","C2").chunked(4).forEach{group->Row(horizontalArrangement=Arrangement.spacedBy(4.dp)){group.forEach{l->FilterChip(mapLevel==l,{mapLevel=l},label={Text(l)})}}}
                                }}
                                items(maps.filter{mapLevel=="الكل"||it.getString("level")==mapLevel},key={it.getString("id")}){m->Panel(m.getString("level")+" · "+m.getString("title")){
                                    German(m.getString("de"));val qs=m.getJSONArray("questions").objects();revision
                                    Text("استرجاع: "+qs.withIndex().count{(i,q)->get("m20answer/"+m.getString("id")+"/"+i)==q.getInt("answer").toString()}+" / "+qs.size)
                                    Link("افتح الخريطة"){openMap(m,"maps")}
                                }}
                            }
                            "mapDetail"->{
                                val m=activeMap;val nodes=m.getJSONArray("branches").objects()
                                item{Panel("الخريطة الذهنية"){Text("اضغط على أحد الفروع");MemoryMapDiagram(m,branch){branch=it}
                                    if(branch in nodes.indices){val n=nodes[branch];Text(n.getString("title"),style=MaterialTheme.typography.titleMedium);Text(n.getString("explain"));n.getJSONArray("examples").strings().forEach{German(it,true)}}
                                }}
                                item{Panel("بطاقات التثبيت"){Text("حاول استرجاع المثال من العنوان ثم اكشفه.");nodes.forEachIndexed{i,n->Link(n.getString("title")){branch=i};if(branch==i){Text(n.getString("explain"));n.getJSONArray("examples").strings().forEach{German(it)}}}}}
                                items(m.getJSONArray("questions").objects().withIndex().toList(),key={it.index}){(i,q)->Panel("استرجاع "+(i+1)){
                                    revision
                                    Text(q.getString("text"));val k="m20answer/"+m.getString("id")+"/"+i;val v=get(k)
                                    q.getJSONArray("options").strings().forEachIndexed{j,o->FilterChip(v==j.toString(),{put(k,j.toString());revision++},label={Text(o)},modifier=Modifier.fillMaxWidth())}
                                    if(v.isNotEmpty()){Text(if(v==q.getInt("answer").toString())"صحيح" else "أعد المحاولة");Text(q.getString("why"))}
                                }}
                                item{Link("العودة"){go(mapReturn)}}
                            }
                            "library"->{'''),
 ('                if(page in listOf("learn","teach","library","plan")){','''                if(page=="lesson"){
                    Surface(color=MaterialTheme.colorScheme.surface,shadowElevation=4.dp){
                        Row(Modifier.fillMaxWidth().padding(12.dp),horizontalArrangement=Arrangement.spacedBy(8.dp)){
                            OutlinedButton({stop();step--;showTranslation=false;showModel=false},enabled=step>0,modifier=Modifier.weight(1f)){Text("السابق")}
                            Button({stop();if(step<5){step++;showTranslation=false;showModel=false}else go("learn")},modifier=Modifier.weight(2f),colors=ButtonDefaults.buttonColors(containerColor=Color(0xFF087D81),contentColor=Color.White)){Text(if(step<5)"متابعة الدرس" else "العودة للوحدات")}
                        }
                    }
                }
                if(page in listOf("learn","teach","library","plan","maps")){'''),
 ('listOf("learn" to "تعلّم","teach" to "درّس","library" to "المصادر","plan" to "خطتي")','listOf("learn" to "تعلّم","teach" to "درّس","maps" to "خرائط","library" to "المصادر","plan" to "خطتي")')
])
patch(java/'LearningBackup.java',[
 ('        return keys;','''        try(InputStream in=a.getAssets().open("data/studio19/maps.json")){
            JSONArray maps=new JSONArray(new String(read(in),StandardCharsets.UTF_8));
            for(int i=0;i<maps.length();i++){
                JSONObject m=maps.getJSONObject(i);JSONArray qs=m.getJSONArray("questions");
                for(int j=0;j<qs.length();j++)keys.put("m20answer/"+m.getString("id")+"/"+j,Collections.singleton(String.valueOf(qs.getJSONObject(j).getInt("answer"))));
            }
        }
        return keys;''')
])
patch(java/'Academy.java',[('actions/workflows/build-v190.yml','actions/workflows/build-v200.yml')])
patch(root/'Android/app/src/main/AndroidManifest.xml',[('android:icon="@drawable/kh19_mark"','android:icon="@drawable/kh20_mark"')])
patch(root/'Android/app/build.gradle',[('versionCode 26','versionCode 27'),('versionName "19.0"','versionName "20.0"')])
(root/'Android/app/src/main/res/drawable/kh20_mark.xml').write_text('''<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
<path android:fillColor="#182949" android:pathData="M25,4 H83 Q104,4 104,25 V83 Q104,104 83,104 H25 Q4,104 4,83 V25 Q4,4 25,4 Z"/>
<path android:fillColor="#F9F5ED" android:pathData="M14,68 Q35,58 51,75 V94 Q35,82 14,87 Z M94,68 Q73,58 57,75 V94 Q73,82 94,87 Z"/>
<path android:fillColor="#FFC36E" android:pathData="M32,66 V50 H43 V66 Z M48,66 V40 H59 V66 Z M64,66 V29 H75 V66 Z"/>
<path android:fillColor="#DCE8FF" android:pathData="M28,25 L54,12 L80,25 L54,37 Z M40,33 L54,40 L68,33 V40 L54,47 L40,40 Z"/>
</vector>''',encoding='utf-8')
maps=json.loads((here/'maps.json').read_text());levels=['Pre-A1','A1','A2','B1','B2','C1','C2']
assert len(maps)==14 and len({m['id'] for m in maps})==14
assert [m['level'] for m in maps]==[l for l in levels for _ in range(2)]
for m in maps:
 assert len(m['branches'])==4 and len(m['questions'])==3
 for b in m['branches']:assert b['title'] and len(b['examples'])==2 and len(b['explain'])>10
 for q in m['questions']:assert q['text'] and q['why'] and len(set(q['options']))==3 and q['answer'] in range(3)
(data/'studio19/maps.json').write_text(json.dumps(maps,ensure_ascii=False,indent=2),encoding='utf-8')
p=data/'academy/texts.json';old=json.loads(p.read_text());new=json.loads((here/'lessons.json').read_text())
assert len(old)==82 and len(new)==6 and len({x['id'] for x in old+new})==88
for l in new:
 assert len(l['pairs'])==4 and len(l['words'])==5 and len(l['questions'])==4 and len(l['explain'])>100
 for q in l['questions']:assert len(set(q['options']))==3 and q['answer'] in range(3) and q['why']
p.write_text(json.dumps(old+new,ensure_ascii=False,indent=2),encoding='utf-8');assert json.loads(p.read_text())[:82]==old
p=data/'school/curriculum.json';curr=json.loads(p.read_text());assert len(curr)==190
curr+= [dict(route='academy-item-'+t['id'],title=t['title'],subtitle=t['subtitle'],level=t['level'],kind=t['kind'],answers=[q['answer'] for q in t['questions']]) for t in new]
assert len({t['route'] for t in curr})==196
p.write_text(json.dumps(curr,ensure_ascii=False,indent=2),encoding='utf-8')
p=root/'README.md';p.write_text('# Khutwa 20.0 — approved visual redesign and mind maps\nNew native dashboard, navy header, illustrated resume, compact native controls, lesson tabs and pinned bottom navigation; 14 interactive maps, 112 example entries, 42 recall questions, six original academy lessons and 24 questions. All 19.0 resources retained. Actual device appearance and language review still required.\n\n'+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['AcademyHome.java','MainActivity.java','NativeShell.java','TeachingActivity.kt','LearningBackup.java','Academy.java']}|{'Android/app/build.gradle','Android/app/src/main/AndroidManifest.xml','Shared/data/academy/texts.json','Shared/data/school/curriculum.json','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: all original 19.0 resources retained; 14 memory maps / 56 branches / 112 examples / 42 recall questions, six original lessons and 24 questions.')
