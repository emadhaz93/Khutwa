// Owner-only development gateway. NOT a deployed service or public production auth.
import http from 'node:http';
import { timingSafeEqual } from 'node:crypto';
import { pathToFileURL } from 'node:url';
const levels=new Set(['Pre-A1','A1','A2','B1','B2','C1','C2']);
const roles=new Set(['teacher','friend','interview','hotel']);
export function createGateway({operatorToken,apiKey,model,fetcher=fetch,now=Date.now}){
 if(!operatorToken||operatorToken.length<32||!apiKey||!model)throw new Error('Configure server-only credentials and allowed model');
 let day=-1,count=0,last=-Infinity,busy=false;
 function equal(a,b){const x=Buffer.from(a),y=Buffer.from(b);return x.length===y.length&&timingSafeEqual(x,y);}
 return http.createServer(async(req,res)=>{
  res.setHeader('Cache-Control','no-store');res.setHeader('Content-Type','application/json');res.setHeader('X-Content-Type-Options','nosniff');
  function send(status,obj){res.writeHead(status);res.end(JSON.stringify(obj));}
  if(req.method!=='POST'||req.url!=='/dev/realtime-token')return send(404,{error:'not_found'});
  if(!equal(req.headers.authorization||'','Bearer '+operatorToken))return send(401,{error:'unauthorized'});
  if(!(req.headers['content-type']||'').startsWith('application/json'))return send(415,{error:'unsupported_type'});
  let raw='';try{for await(const c of req){raw+=c;if(Buffer.byteLength(raw)>2048){return send(413,{error:'too_large'});}}}catch{return send(400,{error:'bad_body'});}
  let input;try{input=JSON.parse(raw);}catch{return send(400,{error:'bad_json'});}
  if(!input||input.consent!==true||!levels.has(input.level)||!roles.has(input.role))return send(400,{error:'invalid_session'});
  const t=now(),d=Math.floor(t/86400000);if(d!==day){day=d;count=0;}
  if(busy||count>=10||t-last<60000)return send(429,{error:'quota'});
  busy=true;count++;last=t;
  try{
   const upstream=await fetcher('https://api.openai.com/v1/realtime/client_secrets',{
    method:'POST',headers:{Authorization:'Bearer '+apiKey,'Content-Type':'application/json'},
    body:JSON.stringify({expires_after:{anchor:'created_at',seconds:60},session:{type:'realtime',model,instructions:'You are an explicitly AI German-language tutor. Level '+input.level+'. Role '+input.role+'. Use German appropriate to level, briefly explain in Arabic when requested, correct gently after each turn, never claim to be human, do not solicit private data, and do not give professional medical/legal advice. Role-play only.'}}),signal:AbortSignal.timeout(10000)});
   if(!upstream.ok)return send(502,{error:'upstream'});
   const result=await upstream.json();
   if(typeof result.value!=='string'||!Number.isFinite(result.expires_at))return send(502,{error:'invalid_upstream'});
   return send(200,{value:result.value,expires_at:result.expires_at});
  }catch{return send(502,{error:'unavailable'});}finally{busy=false;}
 });
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){
 createGateway({operatorToken:process.env.KHUTWA_DEV_TOKEN,apiKey:process.env.OPENAI_API_KEY,model:process.env.KHUTWA_REALTIME_MODEL}).listen(8787,'127.0.0.1');
}
