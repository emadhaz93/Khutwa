// Two isolated browser clients with generated audio, only a loopback broker.
const fs=require('node:fs');
const http=require('node:http');
const {chromium}=require('playwright-core');
const {PeerServer}=require('peer');
const assert=require('node:assert/strict');
async function test(){
 const p=PeerServer({host:'127.0.0.1',port:9123,path:'/'});
 const server=http.createServer((req,res)=>{
  if(!['/index.html','/peer.min.js','/call.js'].includes(req.url)){res.writeHead(404);res.end();return;}
  let v=fs.readFileSync('voice-build'+req.url,'utf8');
  if(req.url==='/call.js')v=v.replace("host:'0.peerjs.com',secure:true,port:443","host:'127.0.0.1',secure:false,port:9123").replace("[{urls:'stun:stun.l.google.com:19302'}]","[]");
  if(req.url==='/index.html')v=v.replace('https://0.peerjs.com wss://0.peerjs.com','http://127.0.0.1:9123 ws://127.0.0.1:9123');
  res.writeHead(200,{'Content-Type':req.url.endsWith('html')?'text/html; charset=utf-8':'text/javascript; charset=utf-8'});res.end(v);
 });await new Promise(resolve=>server.listen(9122,'127.0.0.1',resolve));
 const browser=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--use-fake-ui-for-media-stream','--use-fake-device-for-media-stream','--no-sandbox']});
 const pages=await Promise.all([browser.newPage(),browser.newPage()]);
 const [a,b]=pages;
 try {
  for(const page of pages){
   page.setDefaultTimeout(12000);page.on('pageerror',e=>console.error('page error',e));page.on('console',m=>{if(m.type()==='error')console.error(m.text())});
   await page.goto('http://127.0.0.1:9122/index.html');
  }
  await a.click('#host');await a.waitForSelector('#invite');
  const code=await a.innerText('#code');
  await b.fill('#join',code);await b.click('#dial');await a.waitForSelector('#accept');
  assert.equal(await a.evaluate(()=>mic===null),true);await a.click('#accept');
  for (const page of pages) {
   await page.waitForSelector('#mute');
   await page.waitForFunction(async()=>[...((await call.peerConnection.getStats()).values())].some(v=>v.type==='inbound-rtp' && v.bytesReceived>0));
   assert.equal(await page.evaluate(()=>mic.getVideoTracks().length),0);
   await page.click('#mute');assert.equal(await page.evaluate(()=>mic.getAudioTracks()[0].enabled),false);
   await page.click('#mute');assert.equal(await page.evaluate(()=>mic.getAudioTracks()[0].enabled),true);
  }
  await b.click('#end');await a.waitForSelector('#host');await b.waitForSelector('#host');
  console.log('PASS two clients, explicit answer, bidirectional audio bytes, no video, mute/unmute, remote hangup.');
 }finally{
   for(const page of pages)console.log('final status',await page.innerText('#status'));
   await browser.close();server.close();
 }
}
test().then(()=>process.exit(0),e=>{console.error(e);process.exit(1);});
