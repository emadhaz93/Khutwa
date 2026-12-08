/* Khutwa Next: original A1 starter curriculum and local progress engine. */
(function(global){
"use strict";
const lessons=[
 {id:"greetings",title:"التحية والتعارف",subtitle:"Hallo! Guten Morgen!",goal:"ابدأ محادثة وعرّف بنفسك",words:[["Hallo","مرحبًا"],["Guten Morgen","صباح الخير"],["Ich heiße Lina","اسمي لينا"]],steps:[
 {kind:"listen",q:"استمع واختر المعنى الصحيح",de:"Guten Morgen!",opts:["مساء الخير","صباح الخير","إلى اللقاء"],answer:"صباح الخير",why:"Guten Morgen تحية الصباح."},
 {kind:"choose",q:"كيف تقول مرحبًا؟",opts:["Danke","Hallo","Tschüss"],answer:"Hallo",why:"Hallo تحية شائعة وغير رسمية."},
 {kind:"order",q:"رتّب الكلمات: اسمي لينا.",opts:["Lina","Ich","heiße"],answer:"Ich heiße Lina",why:"Ich تعني أنا، وheiße تعني اسمي."},
 {kind:"write",q:"اكتب بالألمانية: شكرًا",answer:"Danke",why:"Danke تعني شكرًا."},
 {kind:"choose",q:"Wie heißt du? — اختر الرد المناسب",de:"Wie heißt du?",opts:["Ich heiße Lina.","Guten Abend.","Danke."],answer:"Ich heiße Lina.",why:"السؤال يعني: ما اسمك؟"}]},
 {id:"cafe",title:"في المقهى",subtitle:"Einen Kaffee, bitte!",goal:"اطلب مشروبًا بأدب",words:[["der Kaffee","القهوة"],["das Wasser","الماء"],["bitte","من فضلك"]],steps:[
 {kind:"listen",q:"استمع واختر المعنى",de:"Ein Wasser, bitte.",opts:["ماء من فضلك","قهوة من فضلك","الحساب من فضلك"],answer:"ماء من فضلك",why:"Wasser تعني الماء."},
 {kind:"choose",q:"ما معنى der Kaffee؟",opts:["الحليب","القهوة","الشاي"],answer:"القهوة",why:"der Kaffee = القهوة."},
 {kind:"order",q:"رتّب: قهوة من فضلك.",opts:["bitte","Kaffee","Einen"],answer:"Einen Kaffee bitte",why:"في الطلب نستخدم einen Kaffee، ثم bitte."},
 {kind:"write",q:"اكتب كلمة «الماء» دون أداة التعريف",answer:"Wasser",why:"أسماء الأشياء بالألمانية تبدأ بحرف كبير."},
 {kind:"choose",q:"Was möchten Sie? — اختر طلبًا مناسبًا",de:"Was möchten Sie?",opts:["Ich heiße Lina.","Einen Kaffee, bitte.","Guten Morgen."],answer:"Einen Kaffee, bitte.",why:"السؤال يعني: ماذا ترغب؟"}]},
 {id:"station",title:"في محطة القطار",subtitle:"Wo ist der Bahnhof?",goal:"اسأل عن مكان واطلب تذكرة",words:[["der Bahnhof","محطة القطار"],["die Fahrkarte","تذكرة"],["Wo ist …?","أين …؟"]],steps:[
 {kind:"listen",q:"استمع واختر المعنى",de:"Wo ist der Bahnhof?",opts:["أين محطة القطار؟","متى يصل القطار؟","كم ثمن التذكرة؟"],answer:"أين محطة القطار؟",why:"Wo ist تعني أين يوجد."},
 {kind:"choose",q:"ما معنى die Fahrkarte؟",opts:["الشارع","التذكرة","المحطة"],answer:"التذكرة",why:"Fahrkarte تعني تذكرة مواصلات."},
 {kind:"order",q:"رتّب السؤال: أين محطة القطار؟",opts:["Bahnhof","ist","Wo","der"],answer:"Wo ist der Bahnhof",why:"أداة السؤال أولًا، ثم الفعل، ثم الاسم."},
 {kind:"write",q:"اكتب بالألمانية: محطة القطار (دون أداة التعريف)",answer:"Bahnhof",why:"Bahnhof اسم مذكر: der Bahnhof."},
 {kind:"choose",q:"كيف تطلب تذكرة إلى برلين؟",opts:["Ein Wasser, bitte.","Eine Fahrkarte nach Berlin, bitte.","Ich heiße Lina."],answer:"Eine Fahrkarte nach Berlin, bitte.",why:"nach Berlin تعني إلى برلين."}]}
];
const day=(date=new Date())=>{const d=new Date(date);return [d.getFullYear(),String(d.getMonth()+1).padStart(2,"0"),String(d.getDate()).padStart(2,"0")].join("-")};
const offset=(date,n)=>{const d=new Date(date+"T12:00:00");d.setDate(d.getDate()+n);return day(d)};
const normalize=s=>String(s).normalize("NFC").trim().toLocaleLowerCase("de-DE").replace(/[.,!?،؟]/g,"").replace(/\s+/g," ");
const correct=(step,answer)=>normalize(step.answer)===normalize(answer);
const fresh=()=>({version:1,done:{},days:{},reviews:{},goal:1});
function load(raw){try{const s=JSON.parse(raw);if(s.version===1&&s.done&&s.days&&s.reviews)return s}catch(e){}return fresh()}
function record(s,lesson,index,isCorrect,date=day()){
 const id=lesson.id+":"+index, old=s.reviews[id];if(!isCorrect)s.reviews[id]={lesson:lesson.id,index,stage:0,due:date};
 else if(old){const stage=Math.min(4,old.stage+1);s.reviews[id]={lesson:lesson.id,index,stage,due:offset(date,[0,1,3,7,14][stage])}}
}
function finish(s,lesson,score,date=day()){
 if(score>=4){s.done[lesson.id]=Math.max(score,s.done[lesson.id]||0);s.days[date]=s.days[date]||[];if(!s.days[date].includes(lesson.id))s.days[date].push(lesson.id);return true}return false;
}
const due=(s,date=day())=>Object.entries(s.reviews).filter(([id,r])=>r.due<=date&&lessons.some(l=>l.id===r.lesson&&l.steps[r.index])).map(([id,r])=>({id,...r})).sort((a,b)=>a.due.localeCompare(b.due));
function streak(s,date=day()){let n=0,d=s.days[date]?.length?date:offset(date,-1);while(s.days[d]?.length&&n<3650){n++;d=offset(d,-1)}return n}
const next=s=>lessons.find(l=>!s.done[l.id])||lessons[0];
const api={lessons,day,offset,correct,fresh,load,record,finish,due,streak,next};
if(typeof module!=="undefined"&&module.exports)module.exports=api;else global.Khutwa=api;
})(typeof globalThis!=="undefined"?globalThis:this);
