'use strict';
const el = id => document.getElementById(id);
const show = (id, visible) => el(id).hidden = !visible;
const statusText = value => el('status').textContent = value;
const abc='ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const random = () => Array.from(crypto.getRandomValues(new Uint8Array(12)),x=>abc[x%32]).join('');
const prefix = 'khutwa08-';
const topics = [
  ['Wie heißt du und wo wohnst du?', 'ما اسمك وأين تسكن؟'],
  ['Was trinkst du morgens am liebsten?', 'ما مشروبك المفضّل صباحًا؟'],
  ['Wie kommst du normalerweise zur Arbeit oder zum Kurs?', 'كيف تصل إلى العمل أو الدورة عادةً؟'],
  ['Was hast du am Wochenende vor?', 'ما الذي تنوي فعله في عطلة الأسبوع؟'],
  ['Welches Geräusch erinnert dich an deine Kindheit?', 'أيّ صوت يذكّرك بطفولتك؟'],
  ['Was würdest du in deiner Stadt verändern?', 'ما الذي قد تغيّره في مدينتك؟']
];
let peer=null, call=null, mic=null, generation=0, timeout, timer, started=0, current=-1;
el('next').onclick=()=>{current=(current+1)%topics.length;[el('prompt').textContent,el('meaning').textContent]=topics[current];};
function stop(reason) {
  generation++;
  clearTimeout(timeout);clearInterval(timer);started=0;
  const active=call, client=peer;
  call=null;peer=null;
  mic?.getTracks().forEach(t=>t.stop());mic=null;
  el('remote').srcObject=null;
  try{active?.close();}catch(_){}
  try{client?.destroy();}catch(_){}
  for(const id of ['clock','invite','ring','mute','topic','end']) show(id,false);
  el('code').textContent='';el('copy').textContent='انسخ رمز الدعوة';el('mute').textContent='كتم الميكروفون';
  show('setup',true);statusText(reason);
}
function limit(ms) {
  clearTimeout(timeout);
  timeout=setTimeout(()=>stop('انتهت مهلة الانتظار. أنشئ دعوة جديدة.'),ms);
}
async function audio(g) {
  const stream=await navigator.mediaDevices.getUserMedia({audio:{echoCancellation:true,noiseSuppression:true},video:false});
  if(g!==generation){stream.getTracks().forEach(t=>t.stop());return false;}
  mic=stream;
  for(const track of mic.getTracks()) track.onended=()=>{if(g===generation)stop('توقف الميكروفون.');};
  return true;
}
function track(c,g) {
  call=c;
  c.on('close',()=>{if(g===generation)stop('انتهت المكالمة');});
  c.on('error',()=>{if(g===generation)stop('تعذّر الاتصال بالشريك.');});
  c.on('stream',stream=>{
    if(g!==generation||started)return;
    const remote=el('remote'); remote.srcObject=stream;
    remote.play().catch(()=>{if(g===generation)stop('تعذّر تشغيل الصوت. أعد المحاولة.');});
    for(const t of stream.getTracks())t.onended=()=>{if(g===generation)stop('انتهت المكالمة');};
    const pc=c.peerConnection;
    const update=()=>{
      if(g!==generation)return;
      if(['closed','failed'].includes(pc.iceConnectionState)){stop('انقطع الاتصال');return;}
      if(pc.iceConnectionState==='disconnected'){statusText('نعيد الاتصال…');limit(15000);return;}
      if(!['connected','completed'].includes(pc.iceConnectionState))return;
      clearTimeout(timeout);statusText('المكالمة جارية');
      if(started)return;
      show('invite',false);show('ring',false);show('clock',true);show('topic',true);show('mute',true);
      current=-1;el('next').click();started=Date.now();
      const tick=()=>{const secs=Math.floor((Date.now()-started)/1000);
        el('clock').textContent=[Math.floor(secs/60),secs%60].map(v=>String(v).padStart(2,'0')).join(':');};
      tick();timer=setInterval(tick,1000);
    };
    pc.addEventListener('iceconnectionstatechange',update);update();
  });
}
function begin(host) {
  if(peer)return;
  const code=host?random():el('join').value.toUpperCase().replace(/[-\s]/g,'');
  if(!/^[A-HJ-NP-Z2-9]{12}$/.test(code)){statusText('تأكّد من الرمز المكوّن من 12 حرفًا ورقمًا');return;}
  const g=++generation;
  show('setup',false);show('end',true);statusText('نحضّر الاتصال…');limit(20000);
  try {
    const options={host:'0.peerjs.com',secure:true,port:443,path:'/',debug:0,config:{iceServers:[{urls:'stun:stun.l.google.com:19302'}]}};
    peer=new Peer(prefix+(host?code:random()),options);
    peer.on('error',e=>{if(g===generation && !started)stop(e.type==='peer-unavailable'?'لم نجد الشريك. تحقّق من الرمز وأنه ينتظر.':'تعذّر الوصول إلى خدمة الاتصال. حاول من شبكة أخرى.');});
    peer.on('disconnected',()=>{if(g===generation&&!started)stop('فُقد الاتصال. أنشئ دعوة جديدة.');});
    peer.on('call',c=>{
      if(!host||g!==generation||call||!c.peer.startsWith(prefix)){c.close();return;}
      track(c,g);limit(40000);show('ring',true);show('invite',false);
      statusText('طلب اتصال وارد. هل تنتظر شريكك؟');
    });
    peer.on('open',async()=>{
      if(g!==generation)return;
      if(host){
        el('code').textContent=code.match(/.{4}/g).join('-');
        show('invite',true);statusText('بانتظار شريكك');limit(300000);return;
      }
      try{
        if(!await audio(g))return;
        statusText('بانتظار قبول شريكك…');limit(50000);
        const c=peer.call(prefix+code,mic);if(!c)throw Error('call');
        track(c,g);
      }catch(_){if(g===generation)stop('تأكّد من إذن الميكروفون ثم أعد المحاولة.');}
    });
  } catch(_){stop('تعذّر فتح المكالمة على هذا الجهاز.');}
}
el('host').onclick=()=>begin(true);el('dial').onclick=()=>begin(false);
el('accept').onclick=async()=>{
  if(!call||mic)return;
  const g=generation;show('ring',false);statusText('جارٍ توصيل الصوت…');limit(25000);
  try{if(await audio(g))call.answer(mic);}
  catch(_){if(g===generation)stop('تأكّد من إذن الميكروفون ثم أعد المحاولة.');}
};
el('mute').onclick=()=>{
  if(!mic)return;
  const enabled=!mic.getAudioTracks()[0].enabled;
  mic.getAudioTracks().forEach(t=>t.enabled=enabled);
  el('mute').textContent=enabled?'كتم الميكروفون':'تشغيل الميكروفون';
};
el('copy').onclick=async()=>{
  try{await navigator.clipboard.writeText(el('code').textContent);el('copy').textContent='تم نسخ الرمز';}
  catch(_){el('copy').textContent='اضغط مطولًا على الرمز لنسخه';}
};
el('end').onclick=()=>stop('انتهت الجلسة');
el('reject').onclick=()=>stop('رفضت الاتصال');
window.addEventListener('pagehide',()=>stop('انتهت الجلسة'));
