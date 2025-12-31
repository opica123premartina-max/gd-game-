<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>GD Clone PRO</title>
<style>
body { margin:0; background:black; overflow:hidden; }
canvas { display:block; margin:auto; background:#111; }
#editor {
  position: fixed;
  top: 10px;
  right: 10px;
  color: white;
  font-family: Arial;
}
button { margin: 2px; }
</style>
</head>
<body>

<canvas id="game" width="900" height="400"></canvas>

<audio id="music" loop>
  <source src="https://files.catbox.moe/5j5z7x.mp3" type="audio/mpeg">
</audio>

<div id="editor">
  <b>LEVEL EDITOR</b><br>
  <button onclick="addSpike()">Spike</button>
  <button onclick="addPortal('cube')">Cube</button>
  <button onclick="addPortal('wave')">Wave</button>
  <button onclick="addPortal('ufo')">UFO</button>
</div>

<script>
const c = document.getElementById("game");
const ctx = c.getContext("2d");
const music = document.getElementById("music");

let ground = 350;
let speed = 4;
let gravity = 0.8;
let jump = -12;
let yVel = 0;

let mode = "cube";
let alive = true;
let progress = 0;
let levelLength = 3000;

let player = { x:150, y:300, s:30 };

let objects = [];

document.body.onclick = () => music.play();

document.addEventListener("keydown", e => {
  if (!alive) location.reload();

  if (e.code === "Space") {
    if (mode === "cube" && player.y >= ground-player.s) yVel = jump;
    if (mode === "wave") yVel = -6;
    if (mode === "ufo") yVel = -8;
  }
});
document.addEventListener("keyup", e => {
  if (mode === "wave" && e.code === "Space") yVel = 6;
});

function addSpike() {
  objects.push({type:"spike", x:c.width, y:ground-30});
}
function addPortal(t) {
  objects.push({type:"portal", mode:t, x:c.width, y:ground-60});
}

function update() {
  if (!alive) return;
  ctx.clearRect(0,0,c.width,c.height);

  progress += speed;
  let percent = Math.min(100, Math.floor(progress/levelLength*100));

  // physics
  if (mode === "cube") yVel += gravity;
  player.y += yVel;

  if (player.y > ground-player.s) {
    player.y = ground-player.s;
    yVel = 0;
  }
  if (player.y < 0) {
    player.y = 0;
    yVel = 0;
  }

  // objects
  objects.forEach(o => {
    o.x -= speed;

    if (o.type === "spike") {
      ctx.fillStyle="red";
      ctx.beginPath();
      ctx.moveTo(o.x,o.y+30);
      ctx.lineTo(o.x+15,o.y);
      ctx.lineTo(o.x+30,o.y+30);
      ctx.fill();
    }

    if (o.type === "portal") {
      ctx.fillStyle = o.mode==="wave"?"purple":o.mode==="ufo"?"orange":"cyan";
      ctx.fillRect(o.x,o.y,20,60);

      if (hit(o,20,60)) {
        mode = o.mode;
      }
    }

    if (o.type==="spike" && hit(o,30,30)) alive=false;
  });

  objects = objects.filter(o=>o.x>-50);

  // player
  ctx.save();
  ctx.translate(player.x+15,player.y+15);
  ctx.rotate(performance.now()/200);
  ctx.fillStyle="cyan";
  ctx.fillRect(-15,-15,30,30);
  ctx.restore();

  // ground
  ctx.fillStyle="#333";
  ctx.fillRect(0,ground,c.width,50);

  // HUD
  ctx.fillStyle="white";
  ctx.font="20px Arial";
  ctx.fillText("MODE: "+mode.toUpperCase(),20,30);
  ctx.fillText(percent+"%",820,30);

  if (percent>=100) {
    ctx.fillText("LEVEL COMPLETE!",350,200);
    alive=false;
  }

  requestAnimationFrame(update);
}

function hit(o,w,h){
  return player.x<o.x+w &&
         player.x+player.s>o.x &&
         player.y<o.y+h &&
         player.y+player.s>o.y;
}

update();
</script>
</body>
</html>

