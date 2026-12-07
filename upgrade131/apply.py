from pathlib import Path
import hashlib, sys, json
root=Path(sys.argv[1]).resolve()
base=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p, pairs):
    s=p.read_text()
    for old,new in pairs:
        assert s.count(old)==1,(p.name,old,s.count(old))
        s=s.replace(old,new,1)
    p.write_text(s,encoding='utf-8')
patch(base/'ImmersiveActivity.kt',[
('private fun normalize(s:String):String=Normalizer.normalize(s.lowercase(Locale.ROOT),Normalizer.Form.NFD).replace(Regex("\\\\p{M}+"),"").replace("ß","ss").trim()','private fun normalize(s:String):String=SearchText.normalize(s)'),
('                    val r=line.split(\'\\t\')\n                    if(r.size>=6&&r[0]=="pair")all.add(Result(if(name=="lex")"المعجم" else "العبارات",r[1],r[2]+" · "+r[4],if(name=="lex")"lex" else "phrases",normalize(r[1]+" "+r[2]+" "+r[5])))','                    val r=line.split(\'\\t\')\n                    if(r.size>=6&&r[0]=="pair")all.add(Result(if(name=="lex")"المعجم" else "العبارات",r[1],r[2]+" · "+r[4],name,normalize(r[1]+" "+r[2]+" "+r[5])))'),
('Result("الكتب",r[2],r[1],"library",normalize(r[1]+" "+r[2]))','Result("الكتب",r[2],r[1],"book:"+r[1],normalize(r[1]+" "+r[2]))'),
('    private fun route(id:String){\n        setResult(Activity.RESULT_OK,Intent().putExtra("immersiveRoute",id));finish()\n    }','    private fun route(id:String,term:String=""){\n        setResult(Activity.RESULT_OK,Intent().putExtra("immersiveRoute",id).putExtra("searchTerm",term.take(4000)));finish()\n    }'),
('var page by rememberSaveable{mutableStateOf(if(intent.getBooleanExtra("cards",false))"cards" else "home")}','var page by rememberSaveable{mutableStateOf(if(intent.getBooleanExtra("cards",false))"cards" else if(intent.getBooleanExtra("search",false))"search" else "home")}'),
('val hits=remember(index,searchTerm){if(searchTerm.length<2)emptyList() else index.orEmpty().filter{r->searchTerm.split(Regex("\\\\s+")).all{r.index.contains(it)}}}','val hits=remember(index,searchTerm){if(searchTerm.length<2)emptyList() else index.orEmpty().filter{r->SearchText.matches(r.index,searchTerm)}.sortedBy{r->SearchText.rank(r.title,searchTerm)}}'),
('if(page=="cards")prefs.all.keys','if(page=="cards"||page=="cardReview")prefs.all.keys'),
('        val dates=remember(revision,page)', '''        val today=LocalDate.now().toEpochDay()
        val dueCards=remember(savedCards,revision,today){savedCards.filter{(k,_)->(get("i131due/"+k.substringAfter("/")).toLongOrNull()?:0L)<=today}}
        var reviewFace by rememberSaveable{mutableStateOf(false)}
        val dates=remember(revision,page)'''),
('Link("فتح القسم أو الدرس"){route(r.route)}','Link("فتح النتيجة"){route(r.route,if(r.route=="lex"||r.route=="phrases")r.title else "")}'),
('Text("عدد البطاقات: "+saved.size)','Text("عدد البطاقات: "+saved.size+" · مستحقة اليوم: "+dueCards.size)\n                                    Link("المراجعة المتباعدة"){reviewFace=false;go("cardReview")}'),
('prefs.edit().remove(k).apply();revision++','prefs.edit().remove(k).remove("i131stage/"+k.substringAfter("/")).remove("i131due/"+k.substringAfter("/")).apply();revision++'),
('                            "cards"->{','''                            "cardReview"->{
                                val next=dueCards.firstOrNull()
                                item{Panel("مراجعة بطاقاتك"){
                                    Text("المستحق الآن: "+dueCards.size+" / "+savedCards.size)
                                    if(next==null){Text("لا توجد بطاقات مستحقة الآن.");Link("بطاقاتي"){go("cards")}}
                                    else{
                                        val (k,c)=next
                                        German(c.optString("de"))
                                        if(!reviewFace)Link("كشف المعنى"){reviewFace=true}
                                        else{
                                            Text(c.optString("ar"))
                                            fun grade(remembered:Boolean){
                                                val id=k.substringAfter("/")
                                                val stage=ReviewSchedule.next(get("i131stage/"+id).toIntOrNull()?:0,remembered)
                                                prefs.edit().putString("i131stage/"+id,stage.toString()).putString("i131due/"+id,(if(remembered)ReviewSchedule.due(today,stage) else today+1).toString()).apply()
                                                reviewFace=false;revision++
                                            }
                                            Button({grade(true)},Modifier.fillMaxWidth()){Text("تذكّرت")}
                                            Link("أحتاج مراجعة غدًا"){grade(false)}
                                        }
                                        Text("مواعيد تعليمية محلية؛ تذكّر ناجح: 1، 3، 7، 14، 30 يومًا. عند الخطأ تعود البطاقة غدًا.")
                                    }
                                }}
                            }
                            "cards"->{'''),
('else if(page=="dialogue")go("dialogues")else go("home")','else if(page=="dialogue")go("dialogues")else if(page=="cardReview")go("cards")else go("home")')
])
patch(base/'MainActivity.java',[
('                    if(route.equals("school")){silence();startActivityForResult(new Intent(this,SchoolActivity.class),193);return;}','''                    if(route.equals("school")){silence();startActivityForResult(new Intent(this,SchoolActivity.class),193);return;}
                    if(route.matches("book:[A-Za-z0-9-]+[.]pdf")){
                        for(String[] row:load("books"))if(row.length>=2&&row[0].equals("pdf")&&row[1].equals(route.substring(5))){process(route,null);return;}
                        return;
                    }
                    if(route.equals("lex")||route.equals("phrases")){
                        String term=data.getStringExtra("searchTerm");open(route);
                        if(term!=null&&!term.isEmpty()){query=term.substring(0,Math.min(term.length(),4000));paint();}
                        return;
                    }'''),
('if(!term.isEmpty()&&!a[5].contains(term))continue;','if(!term.isEmpty()&&!SearchText.matches(SearchText.normalize(a[1]+" "+a[2]+" "+a[5]),term))continue;'),
('if(cmd.equals("immersion:open")||cmd.equals("immersion:cards")){','if(cmd.equals("immersion:open")||cmd.equals("immersion:cards")||cmd.equals("immersion:search")){'),
('immersive.putExtra("cards",cmd.equals("immersion:cards"));','immersive.putExtra("cards",cmd.equals("immersion:cards"));\n            immersive.putExtra("search",cmd.equals("immersion:search"));'),
('void error(Exception e){toast("تعذّر فتح هذا العنصر. عد إلى الدروس وحاول مجدّدًا.");}','void error(Exception e){android.util.Log.w("Khutwa", "Screen operation failed: "+e.getClass().getSimpleName());toast("تعذّر فتح هذا العنصر. عد إلى الدروس وحاول مجدّدًا.");}')
])
patch(base/'NativeShell.java',[
('        a.title("كل الأدوات");','        a.title("كل الأدوات");\n        a.design.wide("البحث الشامل","ابحث عن درس أو كلمة أو كتاب","book","immersion:search",false);')
])
patch(base/'Academy.java',[('actions/workflows/build-v130.yml','actions/workflows/build-v131.yml')])
patch(root/'Android/app/build.gradle',[('versionCode 23','versionCode 24'),('versionName "13.0"','versionName "13.1"')])
(base/'SearchText.java').write_text(r'''package app.khutwa.deutsch.lernen;
import java.text.Normalizer;
import java.util.Locale;
public final class SearchText {
    private SearchText(){}
    public static String normalize(String s){
        if(s==null)return "";
        return Normalizer.normalize(s.toLowerCase(Locale.ROOT).replace("ß","ss"),Normalizer.Form.NFD)
            .replaceAll("[\\p{M}ـ]","").replaceAll("[^\\p{L}\\p{N}]+"," ").trim();
    }
    public static boolean matches(String index,String query){
        String q=normalize(query); if(q.isEmpty())return true;
        String text=normalize(index);
        for(String token:q.split("\\s+"))if(!text.contains(token))return false;
        return true;
    }
    public static int rank(String title,String query){
        String t=normalize(title),q=normalize(query);
        if(t.equals(q))return 0;
        if(t.startsWith(q))return 1;
        if(t.contains(q))return 2;
        return 3;
    }
}
''',encoding='utf-8')
test=root/'Android/app/src/test/java/app/khutwa/deutsch/lernen/SearchTextTest.java'
test.write_text(r'''package app.khutwa.deutsch.lernen;
import org.junit.Test;
import static org.junit.Assert.*;
public class SearchTextTest{
    @Test public void arabicDiacritics(){assertEquals("المانيا",SearchText.normalize("أَلْمَانِيَا"));}
    @Test public void german(){assertEquals("strasse schon",SearchText.normalize("Straße, schön!"));}
    @Test public void tokenSearch(){assertTrue(SearchText.matches("der Bahnhof محطة القطار A1","قطار Bahnhof"));assertFalse(SearchText.matches("Bahnhof","Bahnhof Zug"));}
    @Test public void exactFirst(){assertTrue(SearchText.rank("Bahnhof","Bahnhof")<SearchText.rank("Der Bahnhof","Bahnhof"));}
    @Test public void punctuation(){assertEquals("",SearchText.normalize("؟ !"));}
}
''',encoding='utf-8')
p=root/'README.md'
p.write_text('# خطوة 13.1 — Search & Review\\nبحث محسّن مع ترتيب التطابقات وفتح النتائج وتصفية المعجم، ومراجعة متباعدة للبطاقات الشخصية محليًا. لا تغيير في المحتوى السابق ولا خدمات سحابية جديدة.\\n\\n'.replace('\\n','\n')+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['MainActivity.java','NativeShell.java','ImmersiveActivity.kt','Academy.java']}|{'Android/app/build.gradle','README.md'}
for path,h in before.items():
    f=root/path;assert f.is_file(),path
    if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: all original 13.0 resources retained; search routing and personal spaced review integrated.')
