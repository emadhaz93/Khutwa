from pathlib import Path
import hashlib,json,sys,shutil
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen';data=root/'Shared/data'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p,changes):
 s=p.read_text()
 for old,new in changes:
  assert s.count(old)==1,(p.name,old,s.count(old))
  s=s.replace(old,new,1)
 p.write_text(s,encoding='utf-8')
patch(java/'MainActivity.java',[
 ('        if(request==193){','''        if(request==194){
            if(result==RESULT_OK&&data!=null){
                String route=data.getStringExtra("immersiveRoute");
                try{
                    if(route==null)return;
                    if(route.equals("school")){silence();startActivityForResult(new Intent(this,SchoolActivity.class),193);return;}
                    boolean allowed=java.util.Arrays.asList("free","v7-camera","academy-resources","intelligent-career","exams","intelligent-writing","lex","phrases","library").contains(route);
                    if(route.matches("unit-(A1|A2|B1|B2|C1|C2)-[0-9]{2}"))allowed=lookup(route)!=null;
                    if(route.matches("academy-item-(lesson|story|article)-[0-9]+")){academy.init();allowed=academy.find(route.substring(13))!=null;}
                    if(allowed)open(route);
                }catch(Exception e){error(e);}
            }
            return;
        }
        if(request==193){'''),
 ('                    if(route==null)return;\n                    boolean allowed=java.util.Arrays.asList("intelligent-plan"', '''                    if(route==null)return;
                    if(route.equals("immersion")){silence();startActivityForResult(new Intent(this,ImmersiveActivity.class),194);return;}
                    boolean allowed=java.util.Arrays.asList("intelligent-plan"'''),
 ('        if(cmd.equals("school:open")){','''        if(cmd.equals("immersion:open")||cmd.equals("immersion:cards")){
            saveDraft();silence();
            Intent immersive=new Intent(this,ImmersiveActivity.class);
            immersive.putExtra("cards",cmd.equals("immersion:cards"));
            startActivityForResult(immersive,194);return;
        }
        if(cmd.equals("school:open")){''')
])
patch(java/'NativeShell.java',[
 ('module(quick,"خطوة الذكية","bot","go:intelligent",false);','module(quick,"عِش الألمانية","bot","immersion:open",false);'),
 ('        a.title("كل الأدوات");','        a.title("كل الأدوات");\n        a.design.wide("عِش الألمانية","حوارات متفرعة وجمل ويوميات وبحث","chat","immersion:open",false);')
])
patch(java/'SchoolActivity.kt',[
 ('                                    Link("خطة التعلم الشخصية"){route("intelligent-plan")}','                                    Link("عِش الألمانية · محادثات وجمل"){route("immersion")}\n                                    Link("خطة التعلم الشخصية"){route("intelligent-plan")}')
])
patch(java/'V7Studio.java',[
 ('    boolean cameraBusy=false;','    boolean cameraBusy=false;\n    String translatedSource="";'),
 ('        if(!translation.isEmpty())a.line(a.card(a.mint),translation,19,a.ink,false,false);','''        if(!translation.isEmpty()){
            a.line(a.card(a.mint),translation,19,a.ink,false,false);
            if(!cameraBusy&&!translatedSource.isEmpty())btn(a.body,"احفظ النص والترجمة كبطاقة","v7:savecard");
        }
        btn(a.body,"بطاقاتي الشخصية","immersion:cards");'''),
 ('cameraBusy=true;cameraStatus="جارٍ استخراج النص…";translation="";repaint();','cameraBusy=true;cameraStatus="جارٍ استخراج النص…";translation="";translatedSource="";repaint();'),
 ('final String text=cameraText;cameraBusy=true;cameraStatus="جارٍ تجهيز الترجمة على الجهاز…";translation="";repaint();','final String text=cameraText;cameraBusy=true;cameraStatus="جارٍ تجهيز الترجمة على الجهاز…";translation="";translatedSource="";repaint();'),
 ('.addOnSuccessListener(t->{translation=t;cameraStatus="ترجمة آلية · راجع الدقة.";})','.addOnSuccessListener(t->{translation=t;translatedSource=text;cameraStatus="ترجمة آلية · راجع الدقة.";})'),
 ('        else if(cmd.equals("v7:translate"))translate();','''        else if(cmd.equals("v7:translate"))translate();
        else if(cmd.equals("v7:savecard")){
            if(cameraBusy||translatedSource.isEmpty()||translation.isEmpty()||a.input==null||!translatedSource.equals(a.input.getText().toString().trim())){a.toast("ترجم النص الحالي أولًا قبل حفظه.");return true;}
            final String de=translatedSource,ar=translation;
            new android.app.AlertDialog.Builder(a).setTitle("حفظ بطاقة محلية؟").setMessage("سيحفظ النص المترجم، وليس الصورة. تحقق من الترجمة وتجنب حفظ معلومات حساسة.")
                .setNegativeButton("إلغاء",null).setPositiveButton("حفظ",(dialog,which)->a.toast(ImmersionCards.save(a.store,de,ar)?"تم حفظ البطاقة.":"تعذر حفظ البطاقة.")).show();
        }''')
])
patch(java/'Academy.java',[('actions/workflows/build-v120.yml','actions/workflows/build-v130.yml')])
patch(root/'Android/app/src/main/AndroidManifest.xml',[
 ('        <activity android:name=".SchoolActivity" android:exported="false"/>','        <activity android:name=".SchoolActivity" android:exported="false"/>\n        <activity android:name=".ImmersiveActivity" android:exported="false" android:windowSoftInputMode="adjustResize"/>')])
patch(root/'Android/app/build.gradle',[('versionCode 22','versionCode 23'),('versionName "12.0"','versionName "13.0"')])
for n in ['ImmersiveActivity.kt','ImmersionCards.java']:shutil.copyfile(here/n,java/n)
content=json.loads((here/'immersion.json').read_text())
assert len(content['dialogues'])==4 and len(content['sentences'])==18 and len(content['families'])==12 and len(content['culture'])==6 and len(content['prompts'])==6
ends=0
for d in content['dialogues']:
 nodes=d['nodes'];seen=set()
 def visit(n,stack):
  assert n in nodes and n not in stack,(d['id'],n)
  if n in seen:return
  seen.add(n);v=nodes[n];assert v['de'] and v['ar']
  if 'ending' in v:assert not v['choices']
  else:
   assert len(v['choices'])>=2
   assert len({c['de'] for c in v['choices']})==len(v['choices'])
   for c in v['choices']:
    assert c['de'] and c['feedback'];visit(c['next'],stack|{n})
 visit(d['start'],set());assert seen==set(nodes)
 count=sum('ending' in n for n in nodes.values());assert count>=2;ends+=count
assert ends==11
assert len({s['id'] for s in content['sentences']})==18
assert all(s['de'] and s['ar'] and s['why'] and len(s['de'].split())>=3 for s in content['sentences'])
for f in content['families']:assert len(f['related'])==4 and all(len(r)==2 and all(r) for r in f['related'])
folder=data/'immersion';folder.mkdir()
(folder/'content.json').write_text(json.dumps(content,ensure_ascii=False,indent=2),encoding='utf-8')
# Extend existing allowlisted backup only with fixed, known achievement keys. Never auto-export diaries or cards.
patch(java/'LearningBackup.java',[
 ('        return keys;','''        try(InputStream in=a.getAssets().open("data/immersion/content.json")){
            JSONObject immersion=new JSONObject(new String(read(in),StandardCharsets.UTF_8));
            JSONArray sentences=immersion.getJSONArray("sentences");
            for(int i=0;i<sentences.length();i++)keys.put("i13sentence/"+sentences.getJSONObject(i).getString("id"),Collections.singleton("1"));
            JSONArray dialogues=immersion.getJSONArray("dialogues");
            for(int i=0;i<dialogues.length();i++){
                JSONObject d=dialogues.getJSONObject(i),nodes=d.getJSONObject("nodes");
                Iterator<String> it=nodes.keys();
                while(it.hasNext()){String n=it.next();if(nodes.getJSONObject(n).has("ending"))keys.put("i13end/"+d.getString("id")+"/"+n,Collections.singleton("1"));}
            }
        }
        return keys;''')])
old=json.loads((data/'academy/texts.json').read_text());new=json.loads((here/'lessons.json').read_text())
assert len(old)==76 and len(new)==6 and len({x['id'] for x in old+new})==82
for t in new:
 assert t['kind']=='lesson' and len(t['pairs'])==3 and len(t['words'])==4 and len(t['questions'])==3 and len(t['explain'])>100
 for q in t['questions']:assert len(set(q['options']))==3 and q['answer'] in range(3) and q['why']
p=data/'academy/texts.json';p.write_text(json.dumps(old+new,ensure_ascii=False,indent=2),encoding='utf-8');assert json.loads(p.read_text())[:76]==old
p=data/'school/curriculum.json';prior=json.loads(p.read_text())
assert len(prior)==184
curr=prior+[dict(route='academy-item-'+t['id'],title=t['title'],subtitle=t['subtitle'],level=t['level'],kind=t['kind'],answers=[q['answer'] for q in t['questions']]) for t in new]
assert len({t['route'] for t in curr})==190 and sum(t['kind']=='lesson' for t in curr)==156
p.write_text(json.dumps(curr,ensure_ascii=False,indent=2),encoding='utf-8')
p=root/'README.md';p.write_text('# خطوة 13.0 — عِش الألمانية\nأربع محاكاة متفرعة بـ11 نهاية، 18 تمرين ترتيب جمل، 12 عائلة مفردات، يوميات محلية، ست مهام تفكير وست بطاقات ثقافية، بحث محلي شامل، بطاقات شخصية وحفظ اختياري لترجمة الكاميرا، ستة دروس جديدة. التقدم الجديد القابل للنسخ الاحتياطي لا يشمل اليوميات الخاصة. محاكاة نصية لا مكالمات حقيقية أو نموذج توليدي. لا خوادم جديدة ولا زيادة في عدد التسجيلات البشرية. النسخة تجريبية.\n\n'+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['MainActivity.java','NativeShell.java','SchoolActivity.kt','V7Studio.java','Academy.java','LearningBackup.java']}|{'Android/app/build.gradle','Android/app/src/main/AndroidManifest.xml','Shared/data/academy/texts.json','Shared/data/school/curriculum.json','README.md'}
for path,h in before.items():
 p=root/path;assert p.is_file(),path
 if path not in allowed:assert hashlib.sha256(p.read_bytes()).hexdigest()==h,path
print('PASS: original 12.0 files retained; 162 lessons including foundations; 4 acyclic branching scenarios with 11 reachable endings; 18 sentence exercises and 18 additional lesson questions.')
