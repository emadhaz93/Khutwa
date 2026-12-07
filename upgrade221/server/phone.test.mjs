import test from 'node:test';import assert from 'node:assert/strict';import {createPhone} from './phone.mjs';
test('authenticated consented turn, audio transcription, correction, speech and daily quota; mocked upstream',async()=>{
 let calls=[],clock=100000;const token='a'.repeat(40);
 const server=createPhone({token,key:'server-key',transcribeModel:'stt-test',textModel:'text-test',speechModel:'tts-test',now:()=>clock,fetcher:async(url,opts)=>{calls.push(url);assert.equal(opts.headers.Authorization,'Bearer server-key');if(url.endsWith('/transcriptions'))return new Response(JSON.stringify({text:'Ich habe nach Berlin gegangen.'}));if(url.endsWith('/chat/completions'))return new Response(JSON.stringify({choices:[{message:{content:JSON.stringify({reply:'Was hast du dort gemacht?',correction:'Ich bin nach Berlin gegangen.',explanation:'نستخدم sein.'})}}]}));return new Response(new Uint8Array([1,2,3]));}});
 await new Promise(r=>server.listen(0,'127.0.0.1',r));
 try{const url='http://127.0.0.1:'+server.address().port+'/turn';const audio=Buffer.alloc(200);audio.write('ftyp',4);const data={level:'A1',role:'teacher',consent:true,audio:audio.toString('base64'),history:[]};
 const call=(body,auth=token)=>fetch(url,{method:'POST',headers:{Authorization:'Bearer '+auth,'Content-Type':'application/json'},body:JSON.stringify(body)});
 assert.equal((await call(data,'bad')).status,401);assert.equal((await call({...data,consent:false})).status,400);assert.equal((await call({...data,audio:'bad'})).status,400);
 const res=await call(data);assert.equal(res.status,200);const r=await res.json();assert.equal(r.correction,'Ich bin nach Berlin gegangen.');assert.equal(r.audio,'AQID');assert.equal(calls.length,3);assert.equal((await call(data)).status,429);
 }finally{await new Promise(r=>server.close(r));}
});