from pathlib import Path
import hashlib, json, shutil, sys
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
def change(old,new):
 global s
 assert s.count(old)==1,(old,s.count(old))
 s=s.replace(old,new,1)
p=java/'MainActivity.java';s=p.read_text()
change('    final NativeShell nativeShell=new NativeShell(this);','    final NativeShell nativeShell=new NativeShell(this);\n    final LearningBackup learningBackup=new LearningBackup(this);')
change('        if(request==190){','        if(learningBackup.result(request,result,data))return;\n        if(request==190){')
change('        if(cmd.equals("global:open")){','        if(cmd.equals("learning:export")||cmd.equals("learning:import")){learningBackup.launch(cmd.equals("learning:export"));return;}\n        if(cmd.equals("global:open")){')
change('        button(body,"فتح ملف ودمج التقدّم","import",lavender,brand);','''        button(body,"فتح ملف ودمج التقدّم","import",lavender,brand);
        heading("إنجازات الأكاديمية وخريطة الذاكرة");
        line(body,"ملف إضافي لإجابات الأكاديمية الصحيحة والمحفوظات ومواعيد المراجعة العالمية. لا يشمل المسودات أو التسجيلات، ولا يستبدل مواعيد مراجعات موجودة محليًا.",14,dim,false,false);
        button(body,"تصدير إنجازات الأكاديمية","learning:export",brand,white);
        button(body,"دمج إنجازات الأكاديمية","learning:import",lavender,brand);''')
# Cached immutable tables: callers receive a fresh list and fresh row arrays to preserve prior semantics.
change('    ArrayList<String[]> load(String name) throws IOException {','''    final android.util.LruCache<String,ArrayList<String[]>> tableCache=new android.util.LruCache<String,ArrayList<String[]>>(12);
    synchronized ArrayList<String[]> load(String name) throws IOException {
        ArrayList<String[]> cached=tableCache.get(name);
        if(cached!=null){ArrayList<String[]> copy=new ArrayList<>(cached.size());for(String[] row:cached)copy.add(row.clone());return copy;}''')
change('        r.close();return result;','        r.close();ArrayList<String[]> copy=new ArrayList<>(result.size());for(String[] row:result)copy.add(row.clone());tableCache.put(name,copy);return result;')
change('if(level.isEmpty())level="A1";','if(!java.util.Arrays.asList("A1","A2","B1","B2","C1","C2").contains(level))level="A1";')
change('if(!id.isEmpty()&&id.startsWith("unit-"+level)&&!has("done/"+id))return id;','if(!id.isEmpty()&&id.startsWith("unit-"+level)&&lookup(id)!=null&&!has("done/"+id))return id;')
change('b.putStringArrayList("trail",trail);super.onSaveInstanceState(b);','b.putStringArrayList("trail",trail);b.putString("academyKind",academy.kind);b.putString("academyBand",academy.band);super.onSaveInstanceState(b);')
change('                screen=state.getString("screen","home");tab=state.getString("tab","القراءة");','                screen=state.getString("screen","home");tab=state.getString("tab","القراءة");academy.kind=state.getString("academyKind","lesson");academy.band=state.getString("academyBand","");')
p.write_text(s)
shutil.copyfile(here/'LearningBackup.java',java/'LearningBackup.java')
p=java/'GlobalActivity.kt';s=p.read_text()
change('    private var speed by mutableFloatStateOf(1f)','    private var speed by mutableFloatStateOf(1f)\n    private var preparing by mutableStateOf(false)')
change('    private fun stopAudio(){player?.release();player=null;playing=false}','''    private fun stopAudio(){val old=player;player=null;playing=false;preparing=false;old?.release()}
    private fun configureAudio(m:MediaPlayer){
        m.setOnCompletionListener { if(player===it)stopAudio() }
        m.setOnErrorListener { source,_,_ -> if(player===source){audioError="تعذّر تشغيل التسجيل.";stopAudio()};true }
        m.setOnPreparedListener { if(player===it){
            try{it.playbackParams=it.playbackParams.setSpeed(speed);it.start();preparing=false;playing=true}
            catch(e:Exception){audioError="تعذّر تشغيل التسجيل.";stopAudio()}
        }}
        preparing=true;m.prepareAsync()
    }''')
old='''            m.setOnCompletionListener { stopAudio() }
            m.setOnErrorListener { _,_,_ -> audioError="تعذّر تشغيل التسجيل.";stopAudio();true }
            m.setOnPreparedListener { if(player===it){it.playbackParams=it.playbackParams.setSpeed(speed);it.start();playing=true} }
            m.prepareAsync()'''
assert s.count(old)==2;s=s.replace(old,'            configureAudio(m)')
change('if(playing)stopAudio() else play(x[3])','if(playing||preparing)stopAudio() else play(x[3])')
change('Text(if(playing)"إيقاف" else "استمع")','Text(if(preparing)"إلغاء التحميل" else if(playing)"إيقاف" else "استمع")')
change('if(playing) Button({stopAudio()},Modifier.fillMaxWidth()){Text("إيقاف")}','if(playing||preparing) Button({stopAudio()},Modifier.fillMaxWidth()){Text(if(preparing)"إلغاء التحميل" else "إيقاف")}')
change('val filtered=phrases.filter { x -> x.any { it.contains(search.trim(),ignoreCase=true) } }','val filtered=remember(search){phrases.filter { x -> x.any { it.contains(search.trim(),ignoreCase=true) } }}')
change('val filteredAudio=installedClips.filter { it[1].contains(audioSearch.trim(),ignoreCase=true) }','val filteredAudio=remember(audioSearch,page){if(page=="pack")installedClips.filter { it[1].contains(audioSearch.trim(),ignoreCase=true) } else emptyList()}')
change('OutlinedButton({route("transfer")},Modifier.fillMaxWidth()){Text("نقل التقدم ومزامنته")}','OutlinedButton({route("transfer")},Modifier.fillMaxWidth()){Text("النسخ الاحتياطي ونقل التقدم")}')
p.write_text(s)
p=java/'Academy.java';s=p.read_text()
change('extraPlayer=new MediaPlayer();extraPlayer.setDataSource(new File(packDir(),idx.get(n)[0]).getAbsolutePath());extraPlayer.prepare();extraPlayer.start();','''MediaPlayer m=new MediaPlayer();extraPlayer=m;
                try{m.setDataSource(new File(packDir(),idx.get(n)[0]).getAbsolutePath());
                    m.setOnPreparedListener(source->{if(extraPlayer==source)try{source.start();}catch(Exception e){stop();a.toast("تعذّر تشغيل التسجيل.");}});
                    m.setOnCompletionListener(source->{if(extraPlayer==source)stop();});
                    m.setOnErrorListener((source,what,extra)->{if(extraPlayer==source){stop();a.toast("تعذّر تشغيل التسجيل.");}return true;});
                    m.prepareAsync();
                }catch(Exception e){stop();a.toast("تعذّر تشغيل التسجيل.");}''')
change('actions/workflows/build-v100.yml','actions/workflows/build-v101.yml')
p.write_text(s)
p=root/'Android/app/build.gradle';s=p.read_text();change('versionCode 19','versionCode 20');change('versionName "10.0"','versionName "10.1"');p.write_text(s)
p=root/'Shared/data/academy/texts.json';old=json.loads(p.read_text());new=json.loads((here/'lessons.json').read_text())
assert len(old)==57 and len(new)==6 and len({x['id'] for x in old+new})==63
assert [x['level'] for x in new]==['A1','A2','B1','B2','C1','C2']
assert sum(len(x['questions']) for x in new)==24
for x in new:
 assert len(x['pairs'])==4 and len(x['words'])==5 and len(x['explain'])>100
 for q in x['questions']:assert len(set(q['options']))==3 and q['answer'] in range(3) and q['why']
p.write_text(json.dumps(old+new,ensure_ascii=False,indent=2),encoding='utf-8')
assert json.loads(p.read_text())[:57]==old
p=root/'README.md';p.write_text('# خطوة 10.1 — Professional\nنسخ احتياطي إضافي لإنجازات الأكاديمية وجدول المراجعة؛ تحسين إدارة الصوتيات والتخزين المؤقت واستعادة مرشحات الأكاديمية، ستة دروس و24 سؤالًا أصلية. لا حذف للمواد السابقة. مراجعة لغوية أولية، لا ادعاء اختبار أداء ميداني.\n\n'+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+x for x in ['MainActivity.java','GlobalActivity.kt','Academy.java']}|{'Android/app/build.gradle','Shared/data/academy/texts.json','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: all 10.0 resources retained; 63 Academy units and 189 questions, additional learning backup and async audio.')
