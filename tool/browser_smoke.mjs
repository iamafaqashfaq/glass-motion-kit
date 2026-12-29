// A dependency-free browser smoke check. Node 22+ and Chrome are test tooling,
// not dependencies of the Flutter library.
import http from 'node:http';
import fs from 'node:fs/promises';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { createHash } from 'node:crypto';
import { tmpdir } from 'node:os';
const sleep = ms => new Promise(r => setTimeout(r, ms));
const root = path.resolve('example/build/web');
const output = path.resolve(process.env.BROWSER_SCREENSHOTS || 'browser-evidence');
await fs.mkdir(output, { recursive: true });
const mime = {'.html':'text/html','.css':'text/css','.js':'text/javascript','.mjs':'text/javascript','.wasm':'application/wasm','.json':'application/json','.png':'image/png','.otf':'font/otf','.ttf':'font/ttf','.svg':'image/svg+xml','.bin':'application/octet-stream'};
const server = http.createServer(async (req,res) => {
  try {
    const url = new URL(req.url,'http://localhost');
    let target = path.resolve(root, '.' + decodeURIComponent(url.pathname));
    if (target !== root && !target.startsWith(root + path.sep)) { res.writeHead(403).end(); return; }
    if ((await fs.stat(target)).isDirectory()) target=path.join(target,'index.html');
    const data=await fs.readFile(target);res.writeHead(200,{'Content-Type':mime[path.extname(target)]||'application/octet-stream','Cache-Control':'no-store'}).end(data);
  } catch { res.writeHead(404).end('Not found'); }
});
await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
const port=server.address().port;
const profile=await fs.mkdtemp(path.join(tmpdir(),'glass-smoke-'));
const chrome=spawn(process.env.CHROME_BIN||'google-chrome',['--headless=new','--no-sandbox','--disable-dev-shm-usage','--enable-unsafe-swiftshader','--use-angle=swiftshader','--remote-debugging-port=0',`--user-data-dir=${profile}`,'about:blank'],{stdio:['ignore','ignore','pipe']});
let stderr='';chrome.stderr.on('data',chunk=>stderr+=chunk.toString());
let ws;
try {
 let portText;for(let i=0;i<100;i++){try{portText=await fs.readFile(path.join(profile,'DevToolsActivePort'),'utf8');break;}catch{await sleep(100);}}
 if(!portText)throw Error('Chrome DevTools did not start: '+stderr.slice(-1000));
 const debugPort=Number(portText.split('\n')[0]);const targetList=await (await fetch(`http://127.0.0.1:${debugPort}/json/list`)).json();const target=targetList.find(t=>t.type==='page');if(!target)throw Error('No browser page');
 ws=new WebSocket(target.webSocketDebuggerUrl);await new Promise((r,j)=>{ws.addEventListener('open',r,{once:true});ws.addEventListener('error',j,{once:true});});
 const pending=new Map();let messageId=0;const exceptions=[];ws.addEventListener('message',e=>{const m=JSON.parse(e.data);if(m.id&&pending.has(m.id)){const {resolve,reject}=pending.get(m.id);pending.delete(m.id);m.error?reject(Error(JSON.stringify(m.error))):resolve(m.result);}if(m.method==='Runtime.exceptionThrown')exceptions.push(m.params.exceptionDetails.text);});
 const call=(method,params={})=>new Promise((resolve,reject)=>{const id=++messageId;pending.set(id,{resolve,reject});ws.send(JSON.stringify({id,method,params}));setTimeout(()=>{if(pending.delete(id))reject(Error('CDP timeout '+method));},15000).unref();});
 await call('Page.enable');await call('Runtime.enable');
 const evalJS=async expression=>(await call('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true})).result.value;
 await call('Emulation.setDeviceMetricsOverride',{width:1440,height:1000,deviceScaleFactor:1,mobile:false});
 await call('Page.navigate',{url:`http://127.0.0.1:${port}/`});
 for(let i=0;i<120;i++){if(await evalJS(`!!document.querySelector('flutter-view') || !!document.querySelector('flt-glass-pane')`))break;await sleep(250);if(i===119)throw Error('Flutter view not present');}
 await sleep(2200);
 const snap=async name=>{const data=(await call('Page.captureScreenshot',{format:'png',fromSurface:true})).data;const image=Buffer.from(data,'base64');if(image.length<15000)throw Error(name+' screenshot is unexpectedly small or blank');await fs.writeFile(path.join(output,name+'.png'),image);return createHash('sha256').update(image).digest('hex');};
 const click=async(x,y)=>{await call('Input.dispatchMouseEvent',{type:'mousePressed',x,y,button:'left',clickCount:1});await call('Input.dispatchMouseEvent',{type:'mouseReleased',x,y,button:'left',clickCount:1});};
 const hero=await snap('desktop-motion');await click(575,108);await sleep(1200);const inputs=await snap('desktop-inputs');if(hero===inputs)throw Error('Input section did not change the rendered view');
 await click(850,108);await sleep(1200);const feedback=await snap('desktop-feedback');if(inputs===feedback)throw Error('Feedback section did not change the rendered view');
 await call('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});await call('Page.navigate',{url:`http://127.0.0.1:${port}/`});await sleep(2800);await snap('mobile-motion');
 if(exceptions.length)throw Error('Browser exceptions: '+exceptions.join('; '));
 console.log('PASS: production Flutter web view rendered at desktop and mobile sizes; both navigation interactions changed the actual rendered view; no browser exceptions.');
} finally { if(ws)ws.close();chrome.kill('SIGTERM');server.close();await fs.rm(profile,{recursive:true,force:true}).catch(()=>{}); }
