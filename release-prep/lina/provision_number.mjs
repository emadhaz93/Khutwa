// Run only on a trusted operator machine, never in the app or public CI.
// Node 22+, official Supabase Auth Admin and PostgREST APIs.
import { randomBytes, randomInt } from 'node:crypto';
const base=process.env.SUPABASE_URL||'';
const key=process.env.SUPABASE_SERVICE_ROLE_KEY||'';
const level=process.argv[2]||'A1';
if(!/^https:\/\/[a-z0-9]+\.supabase\.co$/.test(base)||!key||key.startsWith('sb_publishable_')||process.env.LINA_PILOT_ADULT_CONSENT!=='confirmed'||!['A1','A2','B1','B2','C1','C2'].includes(level)){
  console.error('Set trusted server SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY and LINA_PILOT_ADULT_CONSENT=confirmed. Optional level A1-C2.');
  process.exit(1);
}
const number=String(randomInt(100000000000,1000000000000));
const password=randomBytes(24).toString('base64url');
let userId;
async function request(path,method,body){
  const result=await fetch(base+path,{method,redirect:'error',signal:AbortSignal.timeout(20000),headers:{apikey:key,authorization:'Bearer '+key,'content-type':'application/json',prefer:'return=minimal'},body:body===undefined?undefined:JSON.stringify(body)});
  if(!result.ok)throw new Error('Provisioning request failed: '+result.status);
  const raw=await result.text();
  return raw?JSON.parse(raw):null;
}
try{
  const created=await request('/auth/v1/admin/users','POST',{email:number+'@lina.invalid',password,email_confirm:true});
  userId=created?.id??created?.user?.id;
  if(typeof userId!=='string'||!/^([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})$/.test(userId))throw new Error('Invalid admin response');
  await request('/rest/v1/learner_profiles','POST',{user_id:userId,username:'lina_'+number,lina_id:Number(number),discoverable:false,partner_opt_in:false,practice_level:level,practice_language:'de'});
  await request('/rest/v1/chat_pilot_members','POST',{user_id:userId,enabled:true});
  console.log('Lina ID:',number);
  console.log('Initial password (deliver securely to tester):',password);
}catch(error){
  if(userId){
    try{await request('/auth/v1/admin/users/'+userId,'DELETE');}
    catch{console.error('Rollback could not be confirmed. Operator must inspect the newly created account before another attempt.');}
  }else{
    console.error('No user ID confirmed; inspect the internal alias '+number+'@lina.invalid if the request may have timed out.');
  }
  console.error('Account provisioning failed; no credentials issued.');
  process.exitCode=1;
}
