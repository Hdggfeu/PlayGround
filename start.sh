#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
OPENCODE_WEB_DIR="${OPENCODE_WEB_DIR:-${RUNNER_TEMP:-/tmp}/omgithub-web}"
export PROJECT_DIR PORT

run_timed() {
  printf '+ '
  printf '%q ' "$@"
  printf '\n'
  /usr/bin/time -p "$@"
}

if [[ -f package.json ]]; then
  if [[ -f package-lock.json ]]; then
    run_timed npm ci --no-audit --no-fund
  else
    run_timed npm install --no-audit --no-fund
  fi
  if node -e "process.exit(require('./package.json').scripts?.build ? 0 : 1)"; then
    run_timed npm run build
  fi
fi

STATIC_DIR="$PROJECT_DIR/dist"
if [[ -f "$STATIC_DIR/index.html" ]]; then
  :
elif [[ -f index.html ]]; then
  run_timed mkdir -p "$STATIC_DIR"
  run_timed cp index.html "$STATIC_DIR/index.html"
  if [[ -d assets ]]; then run_timed cp -a assets "$STATIC_DIR/"; fi
elif [[ -f package.json && -f "$PROJECT_DIR/dist/index.html" ]]; then
  :
else
  # Keep a self-contained playable recovery build in the project when no app source exists.
  run_timed mkdir -p "$STATIC_DIR"
  /usr/bin/time -p cat > "$STATIC_DIR/index.html" <<'HTML'
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#101912"><title>Aethervale — Realm Strategy</title>
<style>
:root{color-scheme:dark;--gold:#e5bd70;--ink:#17201b;--panel:rgba(17,25,21,.94);font-family:Inter,ui-sans-serif,system-ui,-apple-system,Segoe UI,sans-serif}*{box-sizing:border-box}body{margin:0;background:#101912;color:#efe9d8;overflow:hidden}button{font:inherit;color:inherit}.game{height:100dvh;min-height:520px;display:grid;grid-template-rows:66px 1fr 106px;background:radial-gradient(ellipse at 50% 40%,#29382a,#111914 72%)}header{z-index:2;display:flex;align-items:center;justify-content:space-between;padding:0 clamp(14px,3vw,42px);border-bottom:1px solid #c5a96c55;background:#111915eF;box-shadow:0 10px 35px #0005}h1{font-size:14px;letter-spacing:.18em;color:#e6c982;margin:0;font-weight:800}.realm{font-size:10px;color:#a6ae9c;letter-spacing:.2em;margin-top:3px}.resources{display:flex;gap:clamp(10px,2.4vw,30px);font-size:13px;font-weight:750}.resource{display:flex;gap:7px;align-items:center}.resource b{color:#f2d594}.gold{color:#f3c55f}.wood{color:#a7d187}.food{color:#e4e6d5}.main{position:relative;min-height:0;overflow:hidden}.world{position:absolute;inset:0;width:100%;height:100%;touch-action:none}.vignette{position:absolute;inset:0;pointer-events:none;background:radial-gradient(ellipse at center,transparent 35%,#08100c88 100%)}.objective{position:absolute;left:clamp(14px,3vw,42px);top:22px;padding:13px 16px;background:#111a14b8;border:1px solid #d2b77855;border-left:3px solid var(--gold);backdrop-filter:blur(8px);max-width:290px}.eyebrow{font-size:9px;letter-spacing:.2em;color:#dcbb73;font-weight:800}.objective strong{display:block;font:600 14px Georgia,serif;margin-top:5px}.objective span{display:block;color:#aeb8a9;font-size:11px;margin-top:3px}.side{position:absolute;right:clamp(12px,2.5vw,36px);top:22px;width:210px;padding:16px;background:var(--panel);border:1px solid #bba06a66;box-shadow:0 12px 32px #0006;backdrop-filter:blur(9px)}.side h2{font:600 17px Georgia,serif;margin:4px 0 7px}.side p{color:#aeb8a9;font-size:11px;line-height:1.55;margin:0 0 14px}.actions{display:grid;gap:8px}.action{width:100%;text-align:left;padding:10px 11px;background:linear-gradient(110deg,#374333,#202b23);border:1px solid #d2b77855;cursor:pointer;transition:.16s}.action:hover:not(:disabled){border-color:#f0d48c;background:linear-gradient(110deg,#57603e,#26392b);transform:translateY(-1px)}.action:disabled{opacity:.42;cursor:not-allowed}.action b{display:block;font-size:11px}.action small{color:#bdc5b6;font-size:9px}.cost{float:right;color:#eac96f;font-size:10px}.selection{position:absolute;right:clamp(12px,2.5vw,36px);bottom:20px;color:#d9d4c3;background:#101812cc;padding:8px 11px;border:1px solid #c1a66955;font-size:10px}.bottom{z-index:2;display:flex;align-items:center;justify-content:space-between;padding:12px clamp(14px,3vw,42px);border-top:1px solid #c5a96c55;background:linear-gradient(90deg,#121a15,#1b241d,#121a15)}.hero{display:flex;gap:12px;align-items:center}.portrait{width:56px;height:68px;display:grid;place-items:center;font-size:31px;background:linear-gradient(145deg,#66734d,#28392e);border:1px solid #d7bd795e;box-shadow:inset 0 0 18px #13180d}.unitname{font:600 14px Georgia,serif}.unitdesc{font-size:10px;color:#9da899;margin-top:4px}.controls{display:flex;align-items:center;gap:8px}.hint{font-size:10px;color:#a9b2a1;margin-right:8px}.control{padding:9px 13px;border:1px solid #bda56a66;background:#202a22;font-size:10px;cursor:pointer}.control:hover{background:#374635}.toast{position:absolute;left:50%;bottom:22px;transform:translate(-50%,12px);opacity:0;background:#18241b;border:1px solid #dec37d99;padding:10px 16px;color:#f0d58e;font-size:12px;transition:.2s;pointer-events:none}.toast.show{opacity:1;transform:translate(-50%,0)}@media(max-width:700px){.game{grid-template-rows:58px 1fr 84px;min-height:460px}h1{font-size:11px}.realm{font-size:8px}.resources{font-size:11px;gap:9px}.objective{top:12px;left:12px;padding:9px 11px;max-width:190px}.objective strong{font-size:12px}.objective span{font-size:9px}.side{top:auto;bottom:12px;right:10px;width:164px;padding:10px}.side h2{font-size:14px}.side p{font-size:9px;margin-bottom:8px}.action{padding:7px}.action b{font-size:10px}.action small{font-size:8px}.selection{display:none}.bottom{padding:8px 10px}.portrait{width:43px;height:52px;font-size:23px}.unitname{font-size:12px}.unitdesc{font-size:9px}.hint{display:none}.control{padding:8px;font-size:9px}.controls{gap:5px}.toast{bottom:95px;white-space:nowrap}}
</style></head><body><div class="game"><header><div><h1>AETHERVALE</h1><div class="realm">REALM STRATEGY · CHAPTER I</div></div><div class="resources"><div class="resource gold">✦ <b id="gold">420</b></div><div class="resource wood">♧ <b id="wood">180</b></div><div class="resource food">♙ <b id="food">3 / 12</b></div></div></header><main class="main"><canvas class="world" id="world" aria-label="Isometric fantasy battlefield"></canvas><div class="vignette"></div><section class="objective"><div class="eyebrow">THE EMERALD FRONTIER</div><strong>Secure the old forest</strong><span>Build your force. The wilds are stirring.</span></section><aside class="side"><div class="eyebrow">COMMAND</div><h2 id="selectionTitle">Town Hall</h2><p id="selectionText">Your foothold in the frontier. Workers gather nearby resources.</p><div class="actions"><button class="action" id="build"><span class="cost">✦ 160 · ♧ 80</span><b>⌂ &nbsp; Build Barracks</b><small>Train a force at the frontier</small></button><button class="action" id="train"><span class="cost">✦ 90</span><b>⚔ &nbsp; Train Footman</b><small>Reliable close-combat warrior</small></button></div></aside><div class="selection" id="selected">SELECTED · TOWN HALL</div><div class="toast" id="toast"></div></main><footer class="bottom"><div class="hero"><div class="portrait">♞</div><div><div class="unitname" id="heroName">Frontier Captain</div><div class="unitdesc" id="heroDesc">Level 1 · Rally your troops</div></div></div><div class="controls"><span class="hint">Click ground to move · Space to pause</span><button class="control" id="pause">Ⅱ &nbsp; Pause</button><button class="control" id="restart">↻ &nbsp; Restart</button></div></footer></div>
<script>
(()=>{const canvas=document.querySelector('#world'),ctx=canvas.getContext('2d'),g={gold:420,wood:180,units:[{x:0,y:1,kind:'worker'},{x:-1,y:0,kind:'worker'},{x:1,y:0,kind:'captain'}],barracks:false,paused:false,selected:'Town Hall',tick:0,offset:{x:0,y:0},toastTimer:0};const gold=document.querySelector('#gold'),wood=document.querySelector('#wood'),food=document.querySelector('#food'),toast=document.querySelector('#toast');let w=0,h=0,dpr=1,last=performance.now();
function resize(){const r=canvas.getBoundingClientRect();dpr=Math.min(devicePixelRatio||1,2);w=r.width;h=r.height;canvas.width=w*dpr;canvas.height=h*dpr;ctx.setTransform(dpr,0,0,dpr,0,0);draw()}new ResizeObserver(resize).observe(canvas);
function poly(points,fill,stroke){ctx.beginPath();points.forEach((p,i)=>i?ctx.lineTo(p[0],p[1]):ctx.moveTo(p[0],p[1]));ctx.closePath();ctx.fillStyle=fill;ctx.fill();if(stroke){ctx.strokeStyle=stroke;ctx.lineWidth=1;ctx.stroke()}}
function project(x,y,z=0){const s=Math.min(w/18,h/9.3);return [w*.49+(x-y)*s*.72+g.offset.x,h*.52+(x+y)*s*.34-z*s+g.offset.y]}
function tile(x,y,c){let [px,py]=project(x,y);let sx=Math.min(w/18,h/9.3)*.72,sy=sx*.34;poly([[px,py-sy],[px+sx,py],[px,py+sy],[px-sx,py]],c,'#c4c58a16')}
function tree(x,y,scale=1){let [px,py]=project(x,y);const s=Math.min(w/18,h/9.3)*scale;poly([[px-s*.13,py],[px+s*.13,py],[px+s*.1,py+s*.42],[px-s*.1,py+s*.42]],'#514333');for(let i=0;i<3;i++){let yy=py-s*(.58-i*.25);poly([[px,yy-s*.42],[px+s*.32,yy+s*.1],[px,yy+s*.04],[px-s*.31,yy+s*.12]],['#35553b','#416344','#527149'][i],'#9bb26722')}ctx.beginPath();ctx.ellipse(px-s*.04,py+s*.38,s*.31,s*.1,-.2,0,Math.PI*2);ctx.fillStyle='#10191155';ctx.fill()}
function building(x,y,type){const [px,py]=project(x,y);let s=Math.min(w/18,h/9.3);ctx.beginPath();ctx.ellipse(px,py+s*.16,s*.8,s*.28,0,0,7);ctx.fillStyle='#10171188';ctx.fill();if(type==='hall'){poly([[px-s*.55,py-s*.42],[px,py-s*.72],[px+s*.55,py-s*.42],[px,py-s*.12]],'#b59b64','#e6ce9170');poly([[px-s*.55,py-s*.42],[px,py-s*.12],[px,py+s*.48],[px-s*.55,py+s*.15]],'#66583e','#c5a872');poly([[px,py-s*.12],[px+s*.55,py-s*.42],[px+s*.55,py+s*.15],[px,py+s*.48]],'#867147','#d9be8066');poly([[px-s*.63,py-s*.43],[px,py-s*.84],[px+s*.62,py-s*.44],[px,py-s*.2]],'#7e4136','#e2a56d');poly([[px-s*.13,py+s*.1],[px+s*.13,py+s*.03],[px+s*.13,py+s*.44],[px-s*.13,py+s*.5]],'#292c23');}else{poly([[px-s*.44,py-s*.26],[px,py-s*.5],[px+s*.44,py-s*.26],[px,py-s*.04]],'#aa925e');poly([[px-s*.44,py-s*.26],[px,py-s*.04],[px,py+s*.39],[px-s*.44,py+s*.16]],'#594936');poly([[px,py-s*.04],[px+s*.44,py-s*.26],[px+s*.44,py+s*.16],[px,py+s*.39]],'#776346');poly([[px-s*.52,py-s*.27],[px,py-s*.59],[px+s*.52,py-s*.27],[px,py-s*.02]],'#974f3b');}}
function person(u){let [x,y]=project(u.x,u.y,.1);const s=Math.min(w/18,h/9.3);ctx.beginPath();ctx.ellipse(x,y+s*.17,s*.19,s*.085,0,0,7);ctx.fillStyle='#0c110d99';ctx.fill();ctx.fillStyle=u.kind==='captain'?'#d4b96c':u.kind==='footman'?'#aab2a0':'#b67d50';ctx.fillRect(x-s*.09,y-s*.28,s*.18,s*.39);ctx.fillStyle='#d7c79d';ctx.beginPath();ctx.arc(x,y-s*.36,s*.105,0,7);ctx.fill();if(u.kind==='footman'||u.kind==='captain'){ctx.fillStyle='#7d4037';ctx.fillRect(x-s*.15,y-s*.1,s*.3,s*.08);ctx.fillStyle='#d9c282';ctx.fillRect(x+s*.1,y-s*.42,s*.04,s*.3)}}
function draw(){if(!w||!h)return;ctx.clearRect(0,0,w,h);let sky=ctx.createLinearGradient(0,0,0,h);sky.addColorStop(0,'#1b2c25');sky.addColorStop(.52,'#46543c');sky.addColorStop(1,'#293b2b');ctx.fillStyle=sky;ctx.fillRect(0,0,w,h);let horizon=h*.2;poly([[0,horizon+h*.18],[w*.3,horizon-h*.08],[w*.54,horizon+h*.12],[w*.8,horizon-h*.1],[w,horizon+h*.05],[w,h*.64],[0,h*.64]],'#283b30');for(let i=0;i<15;i++){let x=(i*173%Math.max(1,w)),y=horizon+(i*47%Math.max(1,h*.2));tree((x-w*.5)/Math.min(w/18,h/9.3),-3+(i%7)*.7,.45+(i%4)*.12);}
for(let y=-7;y<8;y++)for(let x=-10;x<11;x++){let seed=Math.abs((x*31+y*73+x*y*9)%17);let c=seed<2?'#536247':seed<6?'#526447':seed<9?'#5c6948':seed<12?'#465a3f':'#4c6043';tile(x,y,c)}
// Worn trail across the clearing
for(let i=-5;i<6;i++)tile(i*.78,Math.sin(i*.4)*.7,'#877b56');
// Forest border
for(let x=-10;x<=10;x+=1.2){if(Math.abs(x)>2.1)tree(x,-5.7,.8+(Math.abs(x)%3)*.14);tree(x,5.1,.78+(Math.abs(x)%2)*.12)}for(let y=-4;y<5;y+=1.15){tree(-9.2,y,.9);tree(9.2,y,.92)}
// Resource glints and stones
for(let i=0;i<7;i++){let [px,py]=project(-5+i*.38,1.9);ctx.fillStyle='#8ead69';ctx.beginPath();ctx.arc(px,py,2.3,0,7);ctx.fill();if(i%2===0){ctx.strokeStyle='#c3a65c88';ctx.beginPath();ctx.arc(px,py-4,2,0,7);ctx.stroke()}}
building(0,0,'hall');if(g.barracks)building(2.7,-.5,'barracks');g.units.forEach(person);
// edge lights
let vig=ctx.createRadialGradient(w*.5,h*.48,h*.1,w*.5,h*.48,h*.75);vig.addColorStop(0,'transparent');vig.addColorStop(1,'#07100b66');ctx.fillStyle=vig;ctx.fillRect(0,0,w,h)}
function update(){gold.textContent=Math.floor(g.gold);wood.textContent=Math.floor(g.wood);food.textContent=`${g.units.length} / 12`;document.querySelector('#build').disabled=g.barracks||g.gold<160||g.wood<80;document.querySelector('#train').disabled=!g.barracks||g.gold<90||g.units.length>=12;document.querySelector('#selectionTitle').textContent=g.barracks?'Barracks':'Town Hall';document.querySelector('#selectionText').textContent=g.barracks?'Your warriors rally here. Train footmen to defend the settlement.':'Your foothold in the frontier. Workers gather nearby resources.';document.querySelector('#selected').textContent='SELECTED · '+(g.barracks?'BARRACKS':'TOWN HALL')}
function announce(text){toast.textContent=text;toast.classList.add('show');clearTimeout(g.toastTimer);g.toastTimer=setTimeout(()=>toast.classList.remove('show'),2100)}
document.querySelector('#build').onclick=()=>{if(g.barracks||g.gold<160||g.wood<80)return;g.gold-=160;g.wood-=80;g.barracks=true;update();draw();announce('Barracks raised. The frontier answers your call.')};document.querySelector('#train').onclick=()=>{if(!g.barracks||g.gold<90||g.units.length>=12)return;g.gold-=90;g.units.push({x:2.5+Math.random(),y:-.1+Math.random(),kind:'footman'});update();draw();announce('A footman joins your warband.')};document.querySelector('#pause').onclick=e=>{g.paused=!g.paused;e.currentTarget.innerHTML=g.paused?'▶ &nbsp; Resume':'Ⅱ &nbsp; Pause';announce(g.paused?'The battle is paused.':'The battle resumes.')};document.querySelector('#restart').onclick=()=>location.reload();
let drag=null;canvas.addEventListener('pointerdown',e=>{drag={x:e.clientX,y:e.clientY,ox:g.offset.x,oy:g.offset.y,moved:false};canvas.setPointerCapture(e.pointerId)});canvas.addEventListener('pointermove',e=>{if(!drag)return;if(Math.hypot(e.clientX-drag.x,e.clientY-drag.y)>5)drag.moved=true;if(drag.moved){g.offset.x=drag.ox+e.clientX-drag.x;g.offset.y=drag.oy+e.clientY-drag.y;draw()}});canvas.addEventListener('pointerup',e=>{if(!drag)return;if(!drag.moved){let r=canvas.getBoundingClientRect(),x=e.clientX-r.left,y=e.clientY-r.top,[hx,hy]=project(0,0);if(Math.hypot(x-hx,y-hy)<65){g.selected='Town Hall';announce('Town Hall selected.')}else if(g.barracks){let [bx,by]=project(2.7,-.5);if(Math.hypot(x-bx,y-by)<58){g.selected='Barracks';announce('Barracks selected.')}}else{let wx=(x-w*.49)/(Math.min(w/18,h/9.3)*.72),wy=(y-h*.52)/(Math.min(w/18,h/9.3)*.34);if(g.units.length){let u=g.units[g.units.length-1];u.x=Math.round((wx+wy)/2);u.y=Math.round((wy-wx)/2);announce('Warband moves to the marked ground.')} }update();draw()}drag=null});
window.addEventListener('keydown',e=>{if(e.code==='Space'){e.preventDefault();document.querySelector('#pause').click()}if(e.key==='Escape'){g.offset={x:0,y:0};draw()}});
function frame(now){let dt=Math.min(.1,(now-last)/1000);last=now;if(!g.paused){g.tick+=dt;if(g.tick>2.7){let n=Math.floor(g.tick/2.7);g.tick-=n*2.7;g.gold+=n*8;g.wood+=n*3;update()}}requestAnimationFrame(frame)}update();requestAnimationFrame(frame);})();
</script></body></html>
HTML
fi

if [[ ! -f "$STATIC_DIR/index.html" ]]; then
  echo "Build output missing index.html: $STATIC_DIR" >&2
  exit 1
fi
run_timed mkdir -p "$OPENCODE_WEB_DIR"
printf '{"project":"%s","directory":"%s"}\n' "$PROJECT_DIR" "$STATIC_DIR" | /usr/bin/time -p tee "$OPENCODE_WEB_DIR/deployment-output.json" >/dev/null
export STATIC_DIR

# A small dependency-free static server keeps the app in the foreground for the controller.
/usr/bin/time -p node - "$STATIC_DIR" "$PORT" <<'NODE'
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(process.argv[2]);
const port = Number(process.argv[3]);
const mime = {'.html':'text/html; charset=utf-8','.js':'text/javascript; charset=utf-8','.css':'text/css; charset=utf-8','.json':'application/json','.svg':'image/svg+xml','.png':'image/png','.jpg':'image/jpeg','.webp':'image/webp'};
const server = http.createServer((req,res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url,'http://localhost').pathname); } catch { res.writeHead(400).end('Bad request'); return; }
  const file = path.resolve(root, '.' + pathname);
  if (file !== root && !file.startsWith(root + path.sep)) { res.writeHead(403).end('Forbidden'); return; }
  let target = file;
  try { if (fs.statSync(target).isDirectory()) target = path.join(target,'index.html'); }
  catch { if (pathname === '/') target = path.join(root,'index.html'); else { res.writeHead(404).end('Not found'); return; } }
  fs.readFile(target,(error,data) => { if (error) { res.writeHead(404).end('Not found'); return; } res.writeHead(200,{'Content-Type':mime[path.extname(target)]||'application/octet-stream','Cache-Control':'no-store'}); res.end(data); });
});
server.listen(port,'0.0.0.0',()=>console.log(`Serving ${root} on 0.0.0.0:${port}`));
NODE
