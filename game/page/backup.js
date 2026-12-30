// The parts of the backup page (content/backup.gd) that only work as real HTML: buttons whose tap may reach the clipboard, and text fields.
// Godot sees a tap one frame late, and Safari then refuses. So clear buttons lie exactly over the drawn ones. If one is missed, the drawn button opens show().
window.nsBack=(()=>{
const news=[],lids={};let code='',box=null,field=null,line=null;
const say=(k,t)=>news.push([k,t||'']);
const font='600 17px/1.25 NS2,sans-serif';
function tag(n,css,text,to){const e=document.createElement(n);e.style.cssText=css;if(text)e.textContent=text;if(to)to.append(e);return e}
function old(t){ // the way of older browsers and of pages without https
 const a=tag('textarea','position:fixed;left:0;top:0;width:1px;height:1px;opacity:0;font-size:16px','',document.body);a.value=t;a.readOnly=true;a.focus({preventScroll:true});a.select();a.setSelectionRange(0,t.length);
 let ok=false;try{ok=document.execCommand('copy')}catch(e){}a.remove();return ok}
// inside a tap only
function copy(){const done=()=>{if(box)note('Copied. Paste it into a note or a message to yourself.');say('copied')},no=()=>{if(old(code))done();else if(box){field.focus();field.select();note('Hold the text and choose Copy.')}else show()};
 if(!code)return;if(navigator.clipboard&&navigator.clipboard.writeText)try{navigator.clipboard.writeText(code).then(done,no)}catch(e){no()}else no()}
function share(){if(!code||!navigator.share)return;navigator.share({title:'Ninth Squad progress',text:code}).then(()=>say('shared'),e=>{if(!e||e.name!=='AbortError')show()})}
// the same code as a real file. A phone offers its share sheet, there it is 'Save to Files'; a computer simply downloads it
const touch=()=>matchMedia('(pointer:coarse)').matches;
function file(){if(!code)return;const n='ninth-squad-'+new Date().toLocaleDateString('sv')+'.txt';
 const down=()=>{const u=URL.createObjectURL(new Blob([code],{type:'text/plain'})),a=tag('a','display:none','',document.body);a.href=u;a.download=n;a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(u),60000);say('filed',n)};
 try{const f=new File([code],n,{type:'text/plain'});if(touch()&&navigator.canShare&&navigator.canShare({files:[f]})){navigator.share({files:[f]}).then(()=>say('filed',n),e=>{if(!e||e.name!=='AbortError')down()});return}}catch(e){}down()}
// picks a file and hands its text to the game, which checks it like a pasted code
let chooser=null;
function load(){if(chooser)chooser.remove();const i=chooser=tag('input','position:fixed;left:-99px;top:0;width:1px;height:1px;opacity:0','',document.body);i.type='file';i.accept='.txt,text/plain';
 i.onchange=()=>{const f=i.files&&i.files[0];i.remove();if(!f)return;if(f.size>2e6){say('text','too big');return}f.text().then(t=>say('text',t||' '),()=>say('text','unreadable'))};i.click()}
function note(t,warn){if(line){line.textContent=t;line.style.color=warn?'#ff9c86':'#7ff5e6'}}
function button(t,f,red){const b=tag('button','flex:1 1 auto;min-width:92px;min-height:46px;padding:0 16px;border:1.5px solid '+(red?'#f08a68':'#7d8d91')+';border-radius:5px;background:'+(red?'#a83c26':'#35464b')+';color:#efe6d2;font:'+font+';touch-action:manipulation',t);b.type='button';b.onclick=f;return b}
function panel(head,buttons,ro){
 close();box=tag('div','position:fixed;inset:0;z-index:8;background:#0b1113e6;touch-action:none;padding:calc(8px + env(safe-area-inset-top)) calc(12px + env(safe-area-inset-right)) 8px calc(12px + env(safe-area-inset-left));box-sizing:border-box;font:'+font+';color:#efe6d2','',document.body);
 box.setAttribute('role','dialog');box.setAttribute('aria-label',head);
 const p=tag('div','max-width:640px;margin:0 auto;padding:12px 14px;box-sizing:border-box;border:1.5px solid #93a3a6;border-radius:8px;background:#1c282c','',box); // at the top, the keyboard of a phone needs the rest
 tag('div','font:400 21px/1.1 NS1,sans-serif;margin-bottom:6px',head,p);
 field=tag('textarea','display:block;width:100%;height:74px;box-sizing:border-box;padding:8px;border:1.5px solid #3f4e53;border-radius:5px;background:#0a1012;color:#efe6d2;font:16px/1.25 ui-monospace,monospace;resize:none;touch-action:pan-y;user-select:text;-webkit-user-select:text;word-break:break-all','',p);
 field.setAttribute('aria-label','Progress code');field.spellcheck=false;field.autocapitalize='off';field.setAttribute('autocorrect','off');field.autocomplete='off';field.readOnly=!!ro;
 line=tag('div','min-height:21px;margin:6px 0;color:#7ff5e6','',p);line.setAttribute('role','status');
 const row=tag('div','display:flex;flex-wrap:wrap;gap:8px','',p);row.append(...buttons);
 box.addEventListener('keydown',e=>{e.stopPropagation();if(e.key==='Escape')shut()})}
function shut(){close();say('closed')}
function close(){if(!box)return;box.remove();box=field=line=null;scrollTo(0,0);const c=document.getElementById('canvas');if(c)c.focus({preventScroll:true})}
function show(){const b=[button('Copy',copy,true)];if(navigator.share)b.push(button('Share',share));b.push(button('Close',shut));
 panel('Your progress as text',b,true);field.value=code;field.onfocus=()=>field.select();note('Keep all of it, from NS1 to the last bracket.')}
const check=()=>{if(field)say('text',field.value)};
function paste(){const no=()=>{if(field){field.focus();note('Hold the field and choose Paste.')}};
 try{navigator.clipboard.readText().then(t=>{if(field){field.value=t;check()}},no)}catch(e){no()}}
function ask(){const b=[];if(navigator.clipboard&&navigator.clipboard.readText)b.push(button('Paste',paste,true));b.push(button('Check the code',check,!b.length),button('Cancel',shut));
 panel('Put progress back',b);field.placeholder='The code goes here. It starts with NS1.';field.addEventListener('paste',()=>setTimeout(check,50));if(!matchMedia('(pointer:coarse)').matches)field.focus()}
// lids: [[name, x, y, w, h], ...] as shares of the page; what is not in the list goes
function lay(list,text){code=text;const keep={};for(const [n,x,y,w,h] of list){keep[n]=1;let b=lids[n];
  if(!b){b=lids[n]=tag('button','position:fixed;z-index:5;margin:0;padding:0;border:0;border-radius:5px;background:transparent;cursor:pointer;touch-action:manipulation;-webkit-tap-highlight-color:#ffffff30','',document.body);b.type='button';b.setAttribute('aria-label',{share:'Share my progress',copy:'Copy my progress',file:'Save my progress as a file',load:'Open a saved file'}[n]);b.onclick=()=>{if(innerWidth>innerHeight)({share,copy,file,load})[n]()}}
  Object.assign(b.style,{left:x*100+'%',top:y*100+'%',width:w*100+'%',height:h*100+'%'})}
 for(const n in lids)if(!keep[n]){lids[n].remove();delete lids[n]}}
return{file,load,parts:{tag,button,panel,close,note,old,field:()=>field},lay,show,ask,close,say:note,canShare:()=>!!navigator.share,next:()=>news.length?JSON.stringify(news.shift()):''}
})();
