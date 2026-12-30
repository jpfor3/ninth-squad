// Saving to a file and opening it again, in WebKit (the engine of Safari): node bake/test_file.mjs http://127.0.0.1:8123/ <folder with playwright>
// After ./build.sh. Taps the real buttons of the page "Backup"; pictures land in bake/new/.
import {createRequire} from 'module';import path from 'path';import fs from 'fs';
const U=process.argv[2],W=path.resolve(process.argv[3])+'/';process.env.PLAYWRIGHT_BROWSERS_PATH=W+'browsers';const {webkit,devices}=createRequire(W)('playwright');
const OUT=path.join(import.meta.dirname,'new','file_'),sl=ms=>new Promise(r=>setTimeout(r,ms));let bad=0,ok=0;const want=(s,b,m='')=>{b?ok++:bad++;console.log(b?'  fine  ':'  FAILED',s,m)};
const wk=await webkit.launch(),errs=[];
async function open(init){const c=await wk.newContext({...devices['iPhone 15 landscape'],viewport:{width:844,height:390},acceptDownloads:true}),p=await c.newPage();p.on('pageerror',e=>errs.push(String(e)));if(init)await p.addInitScript(init);await p.goto(U);await p.waitForFunction("!document.getElementById('load')",null,{timeout:40000});await sl(1500);await p.touchscreen.tap(788,69);await sl(1500);return p}
const at=async(p,n)=>{const b=await p.locator(`button[aria-label="${n}"]`).boundingBox();await p.touchscreen.tap(b.x+b.width/2,b.y+b.height/2)};
try{const [a,b]=await Promise.all([open(()=>{navigator.canShare=undefined}),open(()=>{window.sent=[];navigator.canShare=()=>true;navigator.share=async d=>{const f=d.files[0];sent.push(f.name,f.type,await f.text())}})]);
 await a.screenshot({path:OUT+'page.png'});const [d]=await Promise.all([a.waitForEvent('download',{timeout:8000}),at(a,'Save my progress as a file')]);const F=OUT+'save.txt';await d.saveAs(F);const t=fs.readFileSync(F,'utf8');want('a file is saved',/^ninth-squad-\d{4}-\d\d-\d\d\.txt$/.test(d.suggestedFilename())&&/^NS1\[\w+\]$/.test(t),d.suggestedFilename()+' '+t.length+' bytes');
 await at(b,'Save my progress as a file');await sl(800);const s=await b.evaluate('sent');want('a phone gets its share sheet with the file',/\.txt$/.test(s[0])&&s[1]==='text/plain'&&/^NS1\[/.test(s[2]),s.slice(0,2).join(' '));await b.screenshot({path:OUT+'saved.png'});
 const give=async(p,f)=>{const [c]=await Promise.all([p.waitForEvent('filechooser',{timeout:8000}),at(p,'Open a saved file')]);await c.setFiles(f);await sl(900)};
 fs.writeFileSync(OUT+'wrong.txt','shopping: milk, tuna');await give(b,OUT+'wrong.txt');await b.screenshot({path:OUT+'wrong.png'});want('a wrong file changes nothing',await b.locator('button[aria-label="Open a saved file"]').count()===1);
 await give(b,F);await b.screenshot({path:OUT+'compare.png'});want('the right file shows what is in it',await b.locator('button[aria-label="Open a saved file"]').count()===0);await b.touchscreen.tap(640,330);await sl(900);await b.screenshot({path:OUT+'done.png'});want('taken over',await b.locator('button[aria-label="Open a saved file"]').count()===1);want('no errors',!errs.length,errs.join(' | '))
}finally{await wk.close()}
console.log(`${ok} fine, ${bad} FAILED`);process.exit(bad?1:0);
