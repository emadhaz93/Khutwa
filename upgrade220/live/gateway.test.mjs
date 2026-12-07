import test from 'node:test';import assert from 'node:assert/strict';import {createGateway} from './gateway.mjs';
test('gateway rejects unauthenticated, missing consent and quota; secrets only server side',async()=>{
 const token='a'.repeat(40);let calls=0;
 const server=createGateway({operatorToken:token,apiKey:'test-only-key',model:'test-model',fetcher:async(url,opts)=>{calls++;assert.equal(url,'https://api.openai.com/v1/realtime/client_secrets');assert.equal(opts.headers.Authorization,'Bearer test-only-key');return {ok:true,json:async()=>({value:'ephemeral-test',expires_at:12345})};}});
 await new Promise(r=>server.listen(0,'127.0.0.1',r));
 try{const url='http://127.0.0.1:'+server.address().port+'/dev/realtime-token';
 const call=(body,auth=token)=>fetch(url,{method:'POST',headers:{Authorization:'Bearer '+auth,'Content-Type':'application/json'},body:JSON.stringify(body)});
 assert.equal((await call({level:'A1',role:'teacher',consent:true},'bad')).status,401);
 assert.equal((await call({level:'A1',role:'teacher'})).status,400);
 const r=await call({level:'A1',role:'teacher',consent:true});assert.equal(r.status,200);assert.deepEqual(await r.json(),{value:'ephemeral-test',expires_at:12345});
 assert.equal((await call({level:'A1',role:'teacher',consent:true})).status,429);assert.equal(calls,1);
 }finally{await new Promise(r=>server.close(r));}
});