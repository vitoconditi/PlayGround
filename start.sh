#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] || { echo "PORT must be a number" >&2; exit 1; }

# Keep timings visible in the startup log for every external setup/build step.
timed() { /usr/bin/time -p "$@"; }

if [[ -f package.json ]]; then
  if [[ -f package-lock.json ]]; then
    timed npm ci --no-audit --no-fund
  else
    timed npm install --no-audit --no-fund
  fi
  has_build="$(timed node -e "const p=require('./package.json'); process.stdout.write(p.scripts?.build ? 'yes' : 'no')")"
  if [[ "$has_build" == yes ]]; then timed npm run build; fi
  if [[ -f dist/index.html ]]; then BUILD_DIR="$PROJECT_DIR/dist"
  elif [[ -f build/index.html ]]; then BUILD_DIR="$PROJECT_DIR/build"
  elif [[ -f out/index.html ]]; then BUILD_DIR="$PROJECT_DIR/out"
  else echo "Build did not produce a supported static directory (dist, build, or out)." >&2; exit 1; fi
else
  BUILD_DIR="$PROJECT_DIR/dist"
  timed mkdir -p "$BUILD_DIR"
  timed cat > "$BUILD_DIR/index.html" <<'HTML'
<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#103c32"><title>Truco Argento — una mano más</title>
<style>
:root{color-scheme:dark;--felt:#155548;--gold:#f6ce73;--cream:#fff3d7;--ink:#193b34;--muted:#b6d2c8}*{box-sizing:border-box}body{margin:0;min-height:100vh;background:radial-gradient(ellipse at 50% 43%,#247963 0,#174f43 50%,#0b2a27 100%);color:#fff8e8;font:500 16px/1.4 ui-sans-serif,system-ui,-apple-system,"Segoe UI",sans-serif;display:flex;justify-content:center;overflow-x:hidden}.game{width:min(1100px,100%);padding:22px 24px 28px;display:flex;flex-direction:column;gap:15px}.top{display:flex;align-items:center;justify-content:space-between;gap:14px}.brand{display:flex;align-items:center;gap:12px}.coin{width:44px;height:44px;border:2px solid var(--gold);border-radius:50%;display:grid;place-items:center;color:var(--gold);font-size:24px;box-shadow:0 0 20px #f6ce7330}.eyebrow{color:#b6d2c8;font-size:11px;letter-spacing:.19em;text-transform:uppercase;font-weight:800}.brand h1{margin:1px 0 0;font:800 23px/1 Georgia,serif;letter-spacing:.02em}.top-right{display:flex;align-items:center;gap:10px}.pill{border:1px solid #ffffff35;background:#ffffff0b;border-radius:999px;padding:8px 13px;color:#dce9dd;font-size:12px}.sound{background:none;color:#ffefc9;border:1px solid #ffffff36;border-radius:50%;width:38px;height:38px;font-size:16px;cursor:pointer}.scoreboard{display:flex;justify-content:center;align-items:stretch;gap:9px}.score{width:150px;padding:9px 15px 10px;border:1px solid #ffffff27;background:#071c1c52;border-radius:13px;text-align:center;position:relative}.score.active{border-color:#f6ce7390;box-shadow:inset 0 0 18px #f6ce7310}.score .who{color:var(--muted);font-size:10px;text-transform:uppercase;letter-spacing:.15em;font-weight:800}.score strong{display:block;font:700 30px/1.05 Georgia,serif;color:#fff5d9;margin:2px}.score .puntos{font-size:10px;color:#d6c18b}.vs{align-self:center;color:#f3d68b;font:italic 16px Georgia,serif}.table{border:1px solid #cfbb7b70;border-radius:32px;padding:20px 24px 15px;background:linear-gradient(150deg,#206754,#104338 75%);box-shadow:0 22px 60px #04171499,inset 0 1px #ffffff21;position:relative;min-height:486px;display:flex;flex-direction:column;justify-content:space-between;overflow:hidden}.table:before{content:"";position:absolute;inset:10px;border:1px solid #f2d58021;border-radius:24px;pointer-events:none}.table:after{content:"";position:absolute;width:340px;height:340px;border:1px solid #ffffff0b;border-radius:50%;left:50%;top:50%;transform:translate(-50%,-50%);pointer-events:none}.seat{position:relative;z-index:1;text-align:center}.seat-label{display:inline-flex;align-items:center;gap:7px;color:#d2e2d7;font-size:12px}.dot{width:7px;height:7px;border-radius:50%;background:#79d3a0;box-shadow:0 0 10px #79d3a0}.bot-hand{height:104px;display:flex;justify-content:center;align-items:flex-start;padding-top:7px}.back{width:58px;height:84px;margin:0 -8px;border-radius:9px;border:2px solid #dfc77b;background:repeating-linear-gradient(45deg,#a34636 0 5px,#bd5945 5px 10px);box-shadow:0 4px 9px #071b18;display:grid;place-items:center;color:#f4d988;font-size:24px;text-shadow:0 1px 3px #53231c}.back:after{content:"✦";width:32px;height:48px;border:1px solid #f1d89390;border-radius:50%;display:grid;place-items:center}.center{display:flex;justify-content:center;align-items:center;gap:30px;min-height:135px;position:relative;z-index:2}.played{width:120px;text-align:center;min-height:130px}.played-label{font-size:10px;color:#d5e5d7;text-transform:uppercase;letter-spacing:.14em;margin-bottom:5px}.placeholder{width:82px;height:110px;border:1px dashed #ffffff48;border-radius:10px;margin:auto;display:grid;place-items:center;color:#ffffff50;font-size:11px}.card{width:82px;height:110px;border-radius:10px;border:1px solid #d7c696;background:linear-gradient(150deg,#fff9e9,#eddfbd);color:var(--ink);box-shadow:0 6px 13px #061e1a73;display:flex;flex-direction:column;align-items:center;justify-content:center;position:relative;overflow:hidden}.card .rank{font:800 27px/1 Georgia,serif}.card .suit{font-size:27px;line-height:1.1}.card .label{font-size:8px;text-transform:uppercase;letter-spacing:.1em;font-weight:800;opacity:.7}.card.red{color:#a53e32}.center .card{transform:rotate(-2deg)}.center .played:last-child .card{transform:rotate(2deg)}.log{position:relative;z-index:1;min-height:22px;text-align:center;color:#f4dc9c;font:italic 15px Georgia,serif}.hand-zone{position:relative;z-index:1;text-align:center}.hand-title{color:#c7ded0;font-size:10px;letter-spacing:.15em;text-transform:uppercase;font-weight:800;margin-bottom:6px}.hand{display:flex;justify-content:center;gap:12px;min-height:119px}.hand button{cursor:pointer;transition:transform .16s,box-shadow .16s}.hand button:hover:not(:disabled){transform:translateY(-9px) rotate(-2deg);box-shadow:0 13px 22px #061e1acc}.hand button:disabled{filter:saturate(.65);cursor:default}.actions{display:flex;justify-content:center;flex-wrap:wrap;gap:9px;margin-top:8px}.action{border:1px solid #f3d78e88;background:#f0cd7c;color:#23382e;border-radius:999px;padding:9px 18px;font-weight:850;font-size:12px;letter-spacing:.04em;cursor:pointer;box-shadow:0 3px 12px #05191440;transition:transform .15s,filter .15s}.action:hover:not(:disabled){transform:translateY(-2px);filter:brightness(1.08)}.action.secondary{background:#ffffff0e;color:#fff3d6;border-color:#ffffff3f}.action:disabled{opacity:.38;cursor:not-allowed}.footer{display:flex;justify-content:space-between;gap:12px;color:#c4d8cf;font-size:11px;padding:0 4px}.footer span:last-child{color:#ddc882}.modal{position:fixed;inset:0;background:#041714c9;backdrop-filter:blur(5px);z-index:5;display:none;place-items:center;padding:20px}.modal.show{display:grid}.dialog{max-width:420px;width:100%;padding:28px;border-radius:20px;border:1px solid #f3d78e88;background:linear-gradient(145deg,#1c5a4b,#0d302b);box-shadow:0 20px 70px #0009;text-align:center}.dialog h2{font:700 30px Georgia,serif;color:#ffe2a1;margin:0 0 8px}.dialog p{color:#d7e5d9;margin:0 0 20px}.dialog .action{margin:4px}@media(max-width:640px){.game{padding:14px 13px 22px;gap:11px}.brand h1{font-size:18px}.coin{width:38px;height:38px;font-size:20px}.pill{font-size:10px;padding:7px 10px}.score{width:116px;padding:7px 9px}.score strong{font-size:26px}.table{padding:15px 12px 13px;min-height:465px;border-radius:24px}.table:before{inset:7px;border-radius:18px}.bot-hand{height:83px}.back{width:49px;height:72px}.center{gap:8px;min-height:125px}.played{width:100px}.card{width:72px;height:98px}.placeholder{width:72px;height:98px}.card .rank{font-size:24px}.hand{gap:8px;min-height:107px}.hand .card{width:76px;height:104px}.footer{font-size:9px}.actions{gap:7px}.action{padding:9px 13px;font-size:11px}}
</style>
</head><body><main class="game">
<header class="top"><div class="brand"><div class="coin">♠</div><div><div class="eyebrow">Baraja, mate y coraje</div><h1>TRUCO <span style="color:#f4d183">ARGENTO</span></h1></div></div><div class="top-right"><span class="pill">A 30 puntos</span><button class="sound" id="help" aria-label="Cómo jugar" title="Cómo jugar">?</button></div></header>
<section class="scoreboard" aria-label="Marcador"><div class="score" id="youScore"><div class="who">Vos</div><strong id="you">0</strong><div class="puntos">PUNTOS</div></div><div class="vs">contra</div><div class="score" id="botScore"><div class="who">La máquina</div><strong id="bot">0</strong><div class="puntos">PUNTOS</div></div></section>
<section class="table" aria-label="Mesa de truco"><div class="seat"><div class="seat-label"><i class="dot"></i> La máquina <span id="botTricks"></span></div><div class="bot-hand" id="botHand"></div></div><div class="center"><div class="played"><div class="played-label">La máquina</div><div id="botPlayed" class="placeholder">—</div></div><div style="color:#f5d58a;font:italic 19px Georgia,serif">mano<br><span style="font-size:12px">✦</span></div><div class="played"><div class="played-label">Vos</div><div id="youPlayed" class="placeholder">—</div></div></div><div class="log" id="message" aria-live="polite">¡Buenas! Repartimos.</div><div class="hand-zone"><div class="hand-title">Tus cartas · elegí una para jugar</div><div class="hand" id="hand"></div></div></section>
<div class="actions"><button class="action secondary" id="envido">Envido</button><button class="action" id="truco">¡Truco!</button><button class="action secondary" id="newHand">Nueva mano</button></div>
<footer class="footer"><span>40 naipes · sin flor · primero a 30 gana</span><span id="roundLabel">Mano 1 · sos mano</span></footer></main>
<div class="modal" id="modal"><div class="dialog"><h2 id="modalTitle">¡Mano!</h2><p id="modalText">Una más.</p><button class="action" id="deal">Repartir de nuevo</button><button class="action secondary" id="dismiss">Seguir mirando</button></div></div>
<script>
(()=>{
const suits=[['espada','♠'],['basto','♣'],['oro','♦'],['copa','♥']], ranks=[1,2,3,4,5,6,7,10,11,12];
const deck=[];for(const [suit,symbol] of suits)for(const number of ranks)deck.push({suit,symbol,number});
const power=c=>c.number===1&&c.suit==='espada'?14:c.number===1&&c.suit==='basto'?13:c.number===7&&c.suit==='espada'?12:c.number===7&&c.suit==='oro'?11:c.number===3?10:c.number===2?9:c.number===1?8:c.number===12?7:c.number===11?6:c.number===10?5:c.number===7?4:c.number===6?3:c.number===5?2:1;
const envidoValue=c=>c.number>=10?0:c.number;
let score=[0,0], handNo=0, yours=[], theirs=[], played=[null,null], tricks=[0,0], firstWinner=-1, firstLead=0, turn=0, stake=1, busy=false, roundOver=false;
const $=id=>document.getElementById(id), msg=text=>{$('message').textContent=text};
function cardHtml(c,extra='',id=''){return `<div ${id?`id="${id}"`:''} class="card ${['copa','oro'].includes(c.suit)?'red':''} ${extra}"><span class="rank">${c.number===10?'10':c.number===11?'11':c.number===12?'12':c.number}</span><span class="suit">${c.symbol}</span><span class="label">${c.suit}</span></div>`}
function bestEnvido(cards){let best=0;for(let i=0;i<cards.length;i++)for(let j=i+1;j<cards.length;j++)if(cards[i].suit===cards[j].suit)best=Math.max(best,20+envidoValue(cards[i])+envidoValue(cards[j]));return Math.max(best,...cards.map(envidoValue))}
function paint(){ $('you').textContent=score[0];$('bot').textContent=score[1];$('botHand').innerHTML=theirs.map(()=>'<div class="back"></div>').join('');$('hand').innerHTML=yours.map((c,i)=>`<button class="card ${['copa','oro'].includes(c.suit)?'red':''}" aria-label="${c.number} de ${c.suit}" ${busy||roundOver?'disabled':''} data-card="${i}"><span class="rank">${c.number}</span><span class="suit">${c.symbol}</span><span class="label">${c.suit}</span></button>`).join('');$('hand').querySelectorAll('button').forEach(b=>b.onclick=()=>play(Number(b.dataset.card)));$('botPlayed').outerHTML=played[1]?cardHtml(played[1],'','botPlayed'):'<div id="botPlayed" class="placeholder">—</div>';$('youPlayed').outerHTML=played[0]?cardHtml(played[0],'','youPlayed'):'<div id="youPlayed" class="placeholder">—</div>';$('botTricks').textContent=tricks[1]?` · ${tricks[1]} baza${tricks[1]>1?'s':''}`:'';$('roundLabel').textContent=`Mano ${handNo} · ${firstLead===0?'sos mano':'es mano la máquina'}`;$('envido').disabled=busy||roundOver||yours.length!==3||handNo===0;$('truco').disabled=busy||roundOver||!yours.length||stake>=4;$('truco').textContent=stake===1?'¡Truco!':stake===2?'¡Retruco!':'¡Vale cuatro!';$('newHand').disabled=busy||!roundOver}
function newDeal(){handNo++;const shuffled=[...deck].sort(()=>Math.random()-.5);yours=shuffled.slice(0,3);theirs=shuffled.slice(3,6);played=[null,null];tricks=[0,0];firstWinner=-1;firstLead=handNo%2===1?0:1;turn=0;stake=1;busy=false;roundOver=false;$('modal').classList.remove('show');msg('Tu turno: jugá una carta o cantá envido.');paint()}
function play(index){if(busy||roundOver||!yours[index])return;const card=yours.splice(index,1)[0];played[0]=card;turn=0;busy=true;msg('La máquina está pensando…');paint();setTimeout(()=>{const pool=theirs.map((c,i)=>({c,i}));let chosen;if(Math.random()<.66){const winning=pool.filter(x=>power(x.c)>power(card));chosen=winning.length?winning.sort((a,b)=>power(a.c)-power(b.c))[0]:pool.sort((a,b)=>power(a.c)-power(b.c))[0]}else chosen=pool[Math.floor(Math.random()*pool.length)];theirs.splice(chosen.i,1);played[1]=chosen.c;resolveTrick()},650)}
function resolveTrick(){const a=power(played[0]),b=power(played[1]);let winner=a===b?-1:a>b?0:1;if(winner>=0)tricks[winner]++;if(firstWinner<0&&winner>=0)firstWinner=winner;busy=false;paint();const line=winner<0?'¡Parda!':winner===0?'Esa baza es tuya.':'La máquina se lleva la baza.';msg(line);if(tricks[0]>=2||tricks[1]>=2||(!yours.length&&!theirs.length)){setTimeout(finishRound,800);return}setTimeout(()=>{played=[null,null];paint();msg('Tu turno: elegí la próxima carta.');},900)}
function finishRound(){let winner;if(tricks[0]===tricks[1])winner=firstWinner<0?firstLead:firstWinner;else winner=tricks[0]>tricks[1]?0:1;if(winner<0)winner=firstLead;score[winner]+=stake;roundOver=true;busy=false;paint();msg(`${winner===0?'¡Ganaste la mano!':'La máquina ganó la mano.'} ${stake} punto${stake>1?'s':''}.`);const match=score[winner]>=30;$('modalTitle').textContent=match?(winner===0?'¡Sos campeón!':'La máquina se llevó el partido.'):winner===0?'¡Buena mano!':'¡Mano para la máquina!';$('modalText').textContent=match?`${score[winner]} puntos. ${winner===0?'El truco es tuyo.':'¿Revancha?'}`:`${tricks[0]} a ${tricks[1]} en bazas. Marcador ${score[0]}–${score[1]}.`;if(match){$('deal').textContent='Nuevo partido';$('deal').onclick=()=>{score=[0,0];$('deal').textContent='Repartir de nuevo';$('deal').onclick=newDeal;newDeal()}}else{$('deal').onclick=newDeal}$('modal').classList.add('show')}
function callEnvido(){if(busy||roundOver||yours.length!==3||handNo===0)return;busy=true;paint();const accepted=Math.random()<.78;if(!accepted){score[0]++;msg('No querido. Te llevás 1 punto.');busy=false;paint();return}const mine=bestEnvido(yours), bot=bestEnvido(theirs);const youWin=mine>=bot;score[youWin?0:1]+=2;msg(`¡Envido querido! ${mine} a ${bot}: ${youWin?'ganás vos':'gana la máquina'} 2 puntos.`);busy=false;paint()}
function raiseTruco(){if(busy||roundOver||stake>=4)return;stake++;msg(`${stake===2?'¡Truco!':stake===3?'¡Retruco!':'¡Vale cuatro!'} La máquina quiere. ¡A jugar!`);paint()}
$('envido').onclick=callEnvido;$('truco').onclick=raiseTruco;$('newHand').onclick=()=>{if(roundOver)newDeal()};$('deal').onclick=newDeal;$('dismiss').onclick=()=>$('modal').classList.remove('show');$('help').onclick=()=>{$('modalTitle').textContent='¿Cómo se juega?';$('modalText').textContent='Jugá una carta por baza; gana la de mayor fuerza. El primero en ganar dos bazas se lleva la mano. Envido compara puntos de cartas del mismo palo. Cantá truco para subir la apuesta. Primero a 30 puntos gana.';$('deal').textContent='¡Entendido!';$('deal').onclick=()=>{$('modal').classList.remove('show');$('deal').textContent='Repartir de nuevo';$('deal').onclick=newDeal};$('modal').classList.add('show')};newDeal();
})();
</script></body></html>
HTML
fi

[[ -f "$BUILD_DIR/index.html" ]] || { echo "Static output is missing index.html: $BUILD_DIR" >&2; exit 1; }
[[ "$BUILD_DIR" == "$PROJECT_DIR/"* ]] || { echo "Static output must remain inside PROJECT_DIR." >&2; exit 1; }
if [[ -n "${OPENCODE_WEB_DIR:-}" ]]; then
  timed mkdir -p "$OPENCODE_WEB_DIR"
  timed node -e 'const fs=require("node:fs"); fs.writeFileSync(process.argv[1], JSON.stringify({project:process.argv[2],directory:process.argv[3]}))' \
    "$OPENCODE_WEB_DIR/deployment-output.json" "$PROJECT_DIR" "$BUILD_DIR"
fi

# Foreground static server; the controller owns its lifecycle through tmux.
timed node - "$BUILD_DIR" "$PORT" <<'NODE'
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(process.argv[2]);
const port = Number(process.argv[3]);
const types = {'.html':'text/html; charset=utf-8','.css':'text/css; charset=utf-8','.js':'text/javascript; charset=utf-8','.svg':'image/svg+xml','.png':'image/png','.jpg':'image/jpeg'};
http.createServer((req,res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname); } catch { res.writeHead(400).end('Bad request'); return; }
  let file = path.resolve(root, '.' + pathname);
  if (!file.startsWith(root + path.sep) && file !== root) { res.writeHead(403).end('Forbidden'); return; }
  try {
    if (fs.statSync(file).isDirectory()) file = path.join(file, 'index.html');
    const body = fs.readFileSync(file);
    res.writeHead(200, {'Content-Type': types[path.extname(file)] || 'application/octet-stream','Cache-Control':'no-store'});
    res.end(body);
  } catch { res.writeHead(404, {'Content-Type':'text/plain; charset=utf-8'}).end('Not found'); }
}).listen(port, '0.0.0.0', () => console.log(`Serving ${root} on 0.0.0.0:${port}`));
NODE
