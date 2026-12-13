import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' show Color;

import 'package:mobile/_import.dart';

/// Página HTML do separador "Partitura": leitor de áudio (MP3 e/ou MIDI) e a
/// partitura MusicXML desenhada com o OpenSheetMusicDisplay.
///
/// Os ficheiros de partitura e MIDI vão embutidos em base64 (foram descarregados
/// pela app), por isso não dependem de CORS do servidor. As bibliotecas vêm de
/// CDN, o que só funciona com internet, tal como os próprios ficheiros.
abstract final class HymnScoreHtml {
  static const _osmd = 'https://cdn.jsdelivr.net/npm/opensheetmusicdisplay@3.0.0/build/opensheetmusicdisplay.min.js';
  static const _midiPlayer =
      'https://cdn.jsdelivr.net/combine/npm/tone@14.7.58,npm/@magenta/music@1.23.1/es6/core.js,npm/focus-visible@5,npm/html-midi-player@1.5.0';

  static String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  static String build({Uint8List? musicXml, Uint8List? midi, String? mp3Url}) {
    final xml = musicXml == null ? 'null' : jsonEncode(base64Encode(musicXml));
    final mid = midi == null ? 'null' : jsonEncode('data:audio/midi;base64,${base64Encode(midi)}');
    final mp3 = mp3Url == null ? 'null' : jsonEncode(mp3Url);

    return '''
<!DOCTYPE html>
<html lang="pt">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=4">
<link href="https://fonts.googleapis.com/css2?family=Comfortaa:wght@500;700&display=swap" rel="stylesheet">
<style>
  :root {
    --primary: ${_hex(AppColors.primary)};
    --soft: ${_hex(AppColors.primarySoft)};
    --border: ${_hex(AppColors.border)};
    --ink: ${_hex(AppColors.ink)};
    --muted: ${_hex(AppColors.inkMuted)};
  }
  * { box-sizing: border-box; -webkit-tap-highlight-color: transparent; }
  body { margin: 0; padding: 8px 16px 32px; background: #fff; color: var(--ink);
         font-family: 'Comfortaa', -apple-system, sans-serif; }
  .player { display: flex; align-items: center; gap: 12px; padding: 12px 14px; margin-bottom: 10px;
            border: 1px solid var(--border); border-radius: 18px; }
  .play { flex: none; width: 44px; height: 44px; border-radius: 50%; border: 0; background: var(--primary);
          color: #fff; display: grid; place-items: center; cursor: pointer; }
  .play:disabled { opacity: .45; }
  .play svg { width: 20px; height: 20px; fill: currentColor; }
  .info { flex: 1; min-width: 0; }
  .title { font-size: 14px; font-weight: 700; }
  .sub { font-size: 12px; color: var(--muted); margin-top: 2px; }
  .bar { height: 4px; background: var(--soft); border-radius: 2px; margin-top: 8px; overflow: hidden; }
  .bar > div { height: 100%; width: 0; background: var(--primary); }
  .label { font-size: 12px; color: var(--muted); margin: 18px 2px 6px; }
  #score { width: 100%; }
  .msg { text-align: center; color: var(--muted); font-size: 14px; padding: 32px 12px; line-height: 1.5; }
  midi-player { display: none; }
</style>
</head>
<body>
<div id="players"></div>
<div id="scoreLabel" class="label" style="display:none">Partitura</div>
<div id="score"></div>
<div id="scoreMsg" class="msg" style="display:none"></div>

<script>
  const XML = $xml, MIDI = $mid, MP3 = $mp3;
  const PLAY = '<svg viewBox="0 0 24 24"><path d="M8 5v14l11-7z"/></svg>';
  const PAUSE = '<svg viewBox="0 0 24 24"><path d="M6 5h4v14H6zM14 5h4v14h-4z"/></svg>';
  const fmt = s => !isFinite(s) ? '--:--' : Math.floor(s / 60) + ':' + String(Math.floor(s % 60)).padStart(2, '0');

  function addPlayer(id, title) {
    const el = document.createElement('div');
    el.className = 'player';
    el.innerHTML = '<button class="play" id="' + id + 'Btn" aria-label="Tocar">' + PLAY + '</button>' +
      '<div class="info"><div class="title">' + title + '</div>' +
      '<div class="sub" id="' + id + 'Time">A carregar…</div>' +
      '<div class="bar"><div id="' + id + 'Bar"></div></div></div>';
    document.getElementById('players').appendChild(el);
    return {
      btn: document.getElementById(id + 'Btn'),
      time: document.getElementById(id + 'Time'),
      bar: document.getElementById(id + 'Bar'),
      set(cur, dur, playing) {
        this.btn.innerHTML = playing ? PAUSE : PLAY;
        this.btn.setAttribute('aria-label', playing ? 'Pausa' : 'Tocar');
        this.time.textContent = fmt(cur) + ' / ' + fmt(dur);
        this.bar.style.width = (dur > 0 ? Math.min(100, cur / dur * 100) : 0) + '%';
      },
    };
  }

  // Só um áudio a tocar de cada vez.
  const stoppers = [];
  const stopOthers = me => stoppers.forEach(s => s !== me && s());

  if (MP3) {
    const ui = addPlayer('mp3', 'Gravação');
    const audio = new Audio(MP3);
    audio.preload = 'metadata';
    const refresh = () => ui.set(audio.currentTime, audio.duration, !audio.paused);
    ['loadedmetadata', 'timeupdate', 'play', 'pause', 'ended'].forEach(e => audio.addEventListener(e, refresh));
    audio.addEventListener('error', () => { ui.time.textContent = 'Não foi possível abrir o áudio'; ui.btn.disabled = true; });
    const stop = () => audio.pause();
    stoppers.push(stop);
    ui.btn.onclick = () => { if (audio.paused) { stopOthers(stop); audio.play(); } else audio.pause(); };
  }

  if (MIDI) {
    const ui = addPlayer('midi', 'Melodia (MIDI)');
    ui.btn.disabled = true;
    const s = document.createElement('script');
    s.src = '$_midiPlayer';
    s.onerror = () => { ui.time.textContent = 'Não foi possível carregar o leitor MIDI'; };
    s.onload = () => {
      const player = document.createElement('midi-player');
      player.setAttribute('sound-font', '');
      document.body.appendChild(player);
      const refresh = () => ui.set(player.currentTime || 0, player.duration || 0, player.playing);
      player.addEventListener('load', () => { ui.btn.disabled = false; refresh(); });
      player.addEventListener('start', refresh);
      player.addEventListener('stop', refresh);
      player.addEventListener('note', refresh);
      setInterval(() => { if (player.playing) refresh(); }, 250);
      const stop = () => { if (player.playing) player.stop(); };
      stoppers.push(stop);
      ui.btn.onclick = () => { if (player.playing) player.stop(); else { stopOthers(stop); player.start(); } };
      player.src = MIDI;
    };
    document.head.appendChild(s);
  }

  function scoreMessage(text) {
    const m = document.getElementById('scoreMsg');
    m.textContent = text;
    m.style.display = 'block';
  }

  if (XML) {
    document.getElementById('scoreLabel').style.display = 'block';
    const s = document.createElement('script');
    s.src = '$_osmd';
    s.onerror = () => scoreMessage('Não foi possível carregar o visualizador da partitura.');
    s.onload = async () => {
      try {
        const binary = atob(XML);
        // .mxl (zip) vai como texto binário; MusicXML normal é texto UTF-8.
        const data = binary.startsWith('PK')
          ? binary
          : new TextDecoder().decode(Uint8Array.from(binary, c => c.charCodeAt(0)));
        const osmd = new opensheetmusicdisplay.OpenSheetMusicDisplay('score', {
          autoResize: true, backend: 'svg', drawTitle: false, drawSubtitle: false,
          drawComposer: true, drawCredits: false, drawPartNames: false,
        });
        await osmd.load(data);
        osmd.zoom = window.innerWidth < 500 ? 0.75 : 1;
        osmd.render();
      } catch (e) {
        scoreMessage('Não foi possível mostrar esta partitura.');
      }
    };
    document.head.appendChild(s);
  } else {
    scoreMessage('Este hino ainda não tem partitura.');
  }
</script>
</body>
</html>
''';
  }
}
