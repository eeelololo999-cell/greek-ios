import UIKit

enum StartPage {
    static func html(theme: ThemeData, gx: Bool, engine: SearchEngineInfo, ny: Bool, preset: String) -> String {
        let scenes: [(id: String, name: String)] = [
            ("ny-snow", "Снегопад"), ("ny-garland", "Гирлянда"), ("ny-fireworks", "Салют"),
            ("ny-aurora", "Северное сияние"), ("ny-tree", "Ёлочка")
        ]
        let engineButtons = SearchEngineInfo.all.map { e -> String in
            let active = e.id == engine.id ? "active" : ""
            return "<button class='pill \(active)' data-act='engine' data-id='\(e.id)'>\(e.name)</button>"
        }.joined()
        let sceneButtons = scenes.map { s -> String in
            let active = (ny && preset == s.id) ? "active" : ""
            return "<button class='scene \(active)' data-act='scene' data-id='\(s.id)'>\(s.name)</button>"
        }.joined()
        let gxBadge = gx ? "GREEk GX // GAMER MODE" : "GREEk • WebKit"
        let tagline = gx ? "Игровой режим включён. Только ты, игра и скорость." : "Твой браузер. Твои правила."
        let engineName = engine.name
        return """
        <!doctype html>
        <html lang="ru">
        <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
        <title>Новая вкладка</title>
        <style>
        :root {
          --bg: \(theme.bgHex); --bg2: \(theme.bg2Hex); --panel: \(theme.panelHex); --panel2: \(theme.panel2Hex);
          --text: \(theme.textHex); --muted: \(theme.mutedHex); --accent: \(theme.accentHex); --accent2: \(theme.accent2Hex);
          --on-accent: \(theme.onAccentHex); --border: \(theme.borderHex);
        }
        * { box-sizing: border-box; -webkit-tap-highlight-color: transparent; }
        html, body { margin: 0; padding: 0; min-height: 100%; }
        body {
          font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
          color: var(--text);
          background: linear-gradient(160deg, var(--bg), var(--bg2));
          min-height: 100vh;
          padding: 22px 16px 28px;
        }
        body.gx .panel { border-radius: 18px; box-shadow: 0 0 26px rgba(0, 255, 133, 0.16); }
        .wrap { max-width: 720px; margin: 0 auto; }
        .badge {
          display: inline-block; font-size: 10px; font-weight: 800; letter-spacing: .12em;
          color: var(--on-accent); background: linear-gradient(90deg, var(--accent), var(--accent2));
          padding: 5px 10px; border-radius: 999px;
        }
        .clock { font-size: 44px; font-weight: 800; letter-spacing: -.02em; margin-top: 12px; line-height: 1; }
        .date { color: var(--muted); font-size: 13px; margin-top: 6px; }
        .logo { font-size: 40px; font-weight: 800; font-style: italic; margin: 22px 0 6px; }
        .logo span { color: var(--accent); }
        .tagline { color: var(--muted); font-size: 14px; margin: 0 0 18px; }
        .search {
          display: flex; gap: 8px; background: var(--panel); border: 1px solid var(--border);
          border-radius: 16px; padding: 8px;
        }
        .search input {
          flex: 1; min-width: 0; background: transparent; border: 0; outline: none;
          color: var(--text); font-size: 16px; padding: 8px 6px;
        }
        .search input::placeholder { color: var(--muted); }
        .search button {
          border: 0; border-radius: 12px; padding: 0 16px; font-size: 15px; font-weight: 700;
          color: var(--on-accent); background: linear-gradient(90deg, var(--accent), var(--accent2));
        }
        .pills { display: flex; flex-wrap: wrap; gap: 8px; margin: 12px 0 14px; }
        .pill {
          border: 1px solid var(--border); background: var(--panel); color: var(--muted);
          border-radius: 999px; padding: 7px 12px; font-size: 12px; font-weight: 700;
        }
        .pill.active { color: var(--accent); border-color: var(--accent); }
        .scenes { display: flex; flex-wrap: wrap; gap: 8px; margin: 0 0 16px; }
        .scene {
          border: 1px solid var(--border); background: var(--panel2); color: var(--muted);
          border-radius: 12px; padding: 8px 11px; font-size: 12px; font-weight: 700;
        }
        .scene.active { color: var(--accent); border-color: var(--accent); }
        .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(140px, 1fr)); gap: 10px; }
        .tile {
          background: var(--panel); border: 1px solid var(--border); border-radius: 16px;
          color: var(--text); text-align: left; padding: 14px; font-size: 14px; font-weight: 700;
        }
        .tile small { display: block; color: var(--muted); font-weight: 500; margin-top: 4px; font-size: 11.5px; }
        .panel { margin-top: 16px; background: var(--panel); border: 1px solid var(--border); border-radius: 16px; padding: 14px; }
        .panel h3 { margin: 0 0 6px; font-size: 14px; }
        .panel p { margin: 0; color: var(--muted); font-size: 12.5px; line-height: 1.45; }
        canvas#scene { width: 100%; height: 170px; display: block; border-radius: 12px; margin-top: 10px; background: #050a1c; }
        .hide { display: none; }
        </style>
        </head>
        <body class="\(gx ? "gx" : "")">
        <div class="wrap">
          <span class="badge">\(gxBadge)</span>
          <div class="clock" id="clock">--:--</div>
          <div class="date" id="date"></div>
          <div class="logo">GREE<span>k</span></div>
          <p class="tagline">\(tagline)</p>
          <form class="search" id="searchForm">
            <input id="searchInput" placeholder="Поиск в \(engineName) или адрес сайта…" autocomplete="off" autocapitalize="off" autocorrect="off" spellcheck="false">
            <button type="submit">Найти</button>
          </form>
          <div class="pills">\(engineButtons)</div>
          <div class="scenes">\(sceneButtons)</div>
          <div class="grid">
            <button class="tile" data-act="settings">Настройки<small>Темы, обои, поиск</small></button>
            <button class="tile" data-act="themes">26 тем<small>Неоновые, тёмные, светлые, новогодние</small></button>
            <button class="tile" data-act="wallpaper">Анимированные обои<small>Пять новогодних сцен</small></button>
            <button class="tile" data-act="gx">GX-режим<small>Включить игровой стиль</small></button>
          </div>
          <div class="panel">
            <h3>GX Corner</h3>
            <p>Steam, VK Play и StopGame — нажмите, чтобы открыть в новой вкладке.</p>
            <div class="pills">
              <button class="pill" data-act="open" data-url="https://store.steampowered.com/">Steam</button>
              <button class="pill" data-act="open" data-url="https://vkplay.ru/">VK Play</button>
              <button class="pill" data-act="open" data-url="https://stopgame.ru/">StopGame</button>
            </div>
          </div>
          <div class="panel">
            <h3>Новогодняя сцена</h3>
            <p>Анимированные обои рисуются локально и не требуют интернета.</p>
            <canvas id="scene" class="\(ny ? "" : "hide")"></canvas>
          </div>
        </div>
        <script>
        (function () {
          var preset = '\(preset)';
          var ny = \(ny ? "true" : "false");
          function post(data) {
            try { window.webkit.messageHandlers.greek.postMessage(data); } catch (e) {}
          }
          function tick() {
            var d = new Date();
            var hh = String(d.getHours()).padStart(2, '0');
            var mm = String(d.getMinutes()).padStart(2, '0');
            document.getElementById('clock').textContent = hh + ':' + mm;
            document.getElementById('date').textContent = d.toLocaleDateString('ru-RU', { weekday: 'long', day: 'numeric', month: 'long' });
          }
          tick(); setInterval(tick, 1000);
          document.getElementById('searchForm').addEventListener('submit', function (e) {
            e.preventDefault();
            var q = document.getElementById('searchInput').value.trim();
            if (q) post({ type: 'search', q: q });
          });
          document.body.addEventListener('click', function (e) {
            var el = e.target.closest('[data-act]');
            if (!el) return;
            var act = el.getAttribute('data-act');
            if (act === 'open') post({ type: 'open', url: el.getAttribute('data-url') });
            else if (act === 'engine') post({ type: 'engine', id: el.getAttribute('data-id') });
            else if (act === 'scene') post({ type: 'scene', id: el.getAttribute('data-id') });
            else post({ type: act });
          });
          var canvas = document.getElementById('scene');
          if (ny && canvas && canvas.getContext) {
            var ctx = canvas.getContext('2d');
            var sprites = [];
            for (var i = 0; i < 70; i++) sprites.push({ x: Math.random(), y: Math.random(), s: 1 + Math.random() * 2.4, v: 0.0005 + Math.random() * 0.0018 });
            function draw(t) {
              canvas.width = canvas.clientWidth; canvas.height = canvas.clientHeight;
              var w = canvas.width, h = canvas.height;
              var g = ctx.createLinearGradient(0, 0, 0, h);
              g.addColorStop(0, '#050a1c'); g.addColorStop(1, '#0c1a3e');
              ctx.fillStyle = g; ctx.fillRect(0, 0, w, h);
              if (preset === 'ny-aurora') {
                for (var k = 0; k < 5; k++) {
                  ctx.beginPath();
                  for (var x = 0; x <= w; x += 8) {
                    var y = h * (0.35 + k * 0.06) + Math.sin(x / 50 + t / 900 + k) * 16;
                    if (x === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
                  }
                  ctx.strokeStyle = k % 2 ? 'rgba(110,231,183,.45)' : 'rgba(167,139,250,.4)';
                  ctx.lineWidth = 10; ctx.stroke();
                }
              }
              ctx.fillStyle = '#fff';
              for (var j = 0; j < sprites.length; j++) {
                var p = sprites[j];
                p.y += p.v; p.x += Math.sin(t / 1400 + j) * 0.0004;
                if (p.y > 1) { p.y = -0.02; p.x = Math.random(); }
                ctx.globalAlpha = 0.5 + Math.random() * 0.5;
                ctx.beginPath(); ctx.arc(p.x * w, p.y * h, p.s, 0, 6.283); ctx.fill();
              }
              ctx.globalAlpha = 1;
              requestAnimationFrame(draw);
            }
            requestAnimationFrame(draw);
          }
        })();
        </script>
        </body>
        </html>
        """
    }
}
