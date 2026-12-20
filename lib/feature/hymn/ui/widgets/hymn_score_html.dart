import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' show Color;

import 'package:mobile/_import.dart';

/// Página HTML do separador "Partitura", com o aspeto de um leitor de música.
///
/// - **Palco** (em cima, com scroll): a partitura MusicXML desenhada com o
///   OpenSheetMusicDisplay; se não houver MusicXML (ou falhar), a imagem da
///   partitura; se não houver nenhuma, uma capa com o número do hino.
/// - **Leitor** (fixo em baixo): capa pequena, título, fontes de áudio
///   (Melodia MIDI, Gravação MP3 e a própria Partitura tocada a piano, com o
///   cursor a seguir as notas), barra de progresso, recuar/avançar 10 s e play.
///
/// Os ficheiros de partitura e MIDI vão embutidos em base64 (descarregados pela
/// app), por isso não dependem de CORS. As bibliotecas vêm de CDN.
abstract final class HymnScoreHtml {
  static String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  static String build({
    required String title,
    String? subtitle,
    Uint8List? musicXml,
    Uint8List? midi,
    String? mp3Url,
    String? imageUrl,
  }) {
    final data = jsonEncode({
      'title': title,
      'subtitle': subtitle ?? '',
      'xml': musicXml == null ? null : base64Encode(musicXml),
      'midi': midi == null ? null : 'data:audio/midi;base64,${base64Encode(midi)}',
      'mp3': mp3Url,
      'img': imageUrl,
    });
    final colors =
        ':root{--primary:${_hex(AppColors.primary)};--soft:${_hex(AppColors.primarySoft)};'
        '--pborder:${_hex(AppColors.primaryBorder)};--border:${_hex(AppColors.border)};'
        '--ink:${_hex(AppColors.ink)};--muted:${_hex(AppColors.inkMuted)};--faint:${_hex(AppColors.inkFaint)};}';
    return _template.replaceFirst('/*COLORS*/', colors).replaceFirst('/*DATA*/', 'const DATA = $data;');
  }

  // Texto cru: o JavaScript usa `${}` e `$` sem interpolação do Dart.
  static const _template = r'''
<!DOCTYPE html>
<html lang="pt">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=4, viewport-fit=cover">
<link href="https://fonts.googleapis.com/css2?family=Comfortaa:wght@500;700&display=swap" rel="stylesheet">
<style>
/*COLORS*/
* { box-sizing: border-box; -webkit-tap-highlight-color: transparent; }
html, body { margin: 0; height: 100%; background: #fff; color: var(--ink);
  font-family: 'Comfortaa', -apple-system, sans-serif; }
body { display: flex; flex-direction: column; }

/* Palco */
#stage { flex: 1; overflow-y: auto; -webkit-overflow-scrolling: touch; padding: 8px 14px 16px; }
#score { width: 100%; }
#score svg { display: block; }
#image { display: none; width: 100%; height: auto; border-radius: 14px; border: 1px solid var(--border); }
#cover { display: none; height: 100%; min-height: 300px; border-radius: 24px; position: relative; overflow: hidden;
  background: radial-gradient(120% 90% at 20% 10%, #fff 0%, var(--soft) 45%, var(--pborder) 100%);
  align-items: center; justify-content: center; flex-direction: column; text-align: center; padding: 24px; }
#cover .num { font-size: 72px; font-weight: 700; color: var(--primary); line-height: 1; }
#cover .t { font-size: 15px; color: var(--muted); margin-top: 12px; }
#cover .notes { position: absolute; inset: 0; pointer-events: none; opacity: .35; }
#cover .notes span { position: absolute; color: var(--primary); font-size: 28px; animation: float 6s ease-in-out infinite; }
@keyframes float { 0%,100% { transform: translateY(0) } 50% { transform: translateY(-14px) } }
#cover .disc { width: 140px; height: 140px; border-radius: 50%; margin-bottom: 18px;
  background: radial-gradient(circle, #fff 0 18%, var(--primary) 19% 22%, #fff 23% 100%);
  border: 1px solid var(--pborder); box-shadow: 0 10px 30px rgba(207,53,88,.18); }
body.playing #cover .disc { animation: spin 8s linear infinite; }
@keyframes spin { to { transform: rotate(360deg) } }

/* Leitor */
#player { flex: none; border-top: 1px solid var(--border); padding: 12px 18px 10px;
  background: #fff; box-shadow: 0 -8px 24px rgba(31,26,28,.05); }
#player.hidden { display: none; }
.now { display: flex; align-items: center; gap: 12px; }
.art { flex: none; width: 46px; height: 46px; border-radius: 12px; background: var(--soft); color: var(--primary);
  display: grid; place-items: center; font-weight: 700; font-size: 15px; overflow: hidden; }
.art svg { width: 22px; height: 22px; fill: currentColor; }
.meta { flex: 1; min-width: 0; }
.meta .t { font-size: 15px; font-weight: 700; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.meta .s { font-size: 12px; color: var(--muted); margin-top: 3px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.eq { display: none; gap: 2px; align-items: flex-end; height: 16px; }
body.playing .eq { display: flex; }
.eq i { width: 3px; background: var(--primary); border-radius: 2px; animation: eq .9s ease-in-out infinite; }
.eq i:nth-child(2) { animation-delay: .2s } .eq i:nth-child(3) { animation-delay: .4s }
@keyframes eq { 0%,100% { height: 4px } 50% { height: 16px } }
.chips { display: none; gap: 6px; margin: 12px 0 2px; overflow-x: auto; }
.chip { flex: none; border: 1px solid var(--border); background: #fff; color: var(--muted); border-radius: 16px;
  padding: 7px 12px; font: inherit; font-size: 12px; }
.chip.on { background: var(--soft); border-color: var(--soft); color: var(--primary); font-weight: 700; }
.seek { margin-top: 12px; }
input[type=range] { -webkit-appearance: none; appearance: none; width: 100%; height: 18px; background: transparent; margin: 0; }
input[type=range]::-webkit-slider-runnable-track { height: 4px; border-radius: 2px;
  background: linear-gradient(to right, var(--primary) var(--p, 0%), var(--soft) var(--p, 0%)); }
input[type=range]::-webkit-slider-thumb { -webkit-appearance: none; width: 14px; height: 14px; border-radius: 50%;
  background: var(--primary); margin-top: -5px; box-shadow: 0 2px 6px rgba(207,53,88,.35); }
.times { display: flex; justify-content: space-between; font-size: 11px; color: var(--faint); margin-top: 2px; }
.ctrls { display: flex; align-items: center; justify-content: center; gap: 28px; margin-top: 4px; }
.ctrls button { border: 0; background: none; color: var(--ink); padding: 6px; display: grid; place-items: center; }
.ctrls button svg { width: 26px; height: 26px; fill: currentColor; }
#play { width: 60px; height: 60px; border-radius: 50%; background: var(--primary); color: #fff;
  box-shadow: 0 8px 20px rgba(207,53,88,.3); }
#play svg { width: 28px; height: 28px; }
.status { text-align: center; font-size: 11px; color: var(--muted); min-height: 14px; margin-top: 4px; }
</style>
</head>
<body>
<div id="stage">
  <div id="score"></div>
  <img id="image" alt="Partitura">
  <div id="cover"></div>
</div>

<div id="player" class="hidden">
  <div class="now">
    <div class="art" id="art"></div>
    <div class="meta"><div class="t" id="pTitle"></div><div class="s" id="pSub"></div></div>
    <div class="eq"><i></i><i></i><i></i></div>
  </div>
  <div class="chips" id="chips"></div>
  <div class="seek"><input type="range" id="seek" min="0" max="1000" value="0" aria-label="Posição"></div>
  <div class="times"><span id="cur">0:00</span><span id="dur">--:--</span></div>
  <div class="ctrls">
    <button id="back" aria-label="Recuar 10 segundos"><svg viewBox="0 0 24 24"><path d="M12 5V1L7 6l5 5V7c3.31 0 6 2.69 6 6s-2.69 6-6 6-6-2.69-6-6H4c0 4.42 3.58 8 8 8s8-3.58 8-8-3.58-8-8-8z"/></svg></button>
    <button id="play" aria-label="Tocar"></button>
    <button id="fwd" aria-label="Avançar 10 segundos"><svg viewBox="0 0 24 24"><path d="M12 5V1l5 5-5 5V7c-3.31 0-6 2.69-6 6s2.69 6 6 6 6-2.69 6-6h2c0 4.42-3.58 8-8 8s-8-3.58-8-8 3.58-8 8-8z"/></svg></button>
  </div>
  <div class="status" id="status"></div>
</div>

<script>
if (window.AppLog) {
  const send = (k, a) => { try { AppLog.postMessage(k + ' ' + [...a].map(x => x && x.stack ? x.stack : String(x)).join(' ')); } catch (e) {} };
  ['log', 'warn', 'error'].forEach(k => { const o = console[k]; console[k] = (...a) => { send(k, a); o.apply(console, a); }; });
  window.addEventListener('error', e => send('error', [e.message + ' @' + e.lineno]));
  window.addEventListener('unhandledrejection', e => send('error', [e.reason]));
}
/*DATA*/
const CDN_OSMD = 'https://cdn.jsdelivr.net/npm/opensheetmusicdisplay@3.0.0/build/opensheetmusicdisplay.min.js';
// Tone + Magenta + html-midi-player num só ficheiro (o Tone fica global).
const CDN_AUDIO = 'https://cdn.jsdelivr.net/combine/npm/tone@14.7.58,npm/@magenta/music@1.23.1/es6/core.js,npm/focus-visible@5,npm/html-midi-player@1.5.0';
const PIANO = 'https://tonejs.github.io/audio/salamander/';
const ICON_PLAY = '<svg viewBox="0 0 24 24"><path d="M8 5v14l11-7z"/></svg>';
const ICON_PAUSE = '<svg viewBox="0 0 24 24"><path d="M6 5h4v14H6zM14 5h4v14h-4z"/></svg>';
const ICON_NOTE = '<svg viewBox="0 0 24 24"><path d="M12 3v10.55A4 4 0 1 0 14 17V7h4V3h-6z"/></svg>';

const $ = id => document.getElementById(id);
const fmt = s => !isFinite(s) || s < 0 ? '--:--' : Math.floor(s / 60) + ':' + String(Math.floor(s % 60)).padStart(2, '0');
const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const loadScript = src => new Promise((ok, fail) => {
  const s = document.createElement('script'); s.src = src; s.onload = ok; s.onerror = fail; document.head.appendChild(s);
});
let audioLib = null;
const needAudioLib = () => audioLib || (audioLib = loadScript(CDN_AUDIO));
const hymnNumber = (DATA.title.match(/\d+/) || [''])[0];

// ---------- Palco: MusicXML > imagem > capa ----------
let osmd = null;

// Avisa a app de que já há algo à vista (a app tira o esqueleto).
let readySent = false;
function pageReady() {
  if (readySent) return;
  readySent = true;
  try { AppReady.postMessage('ok'); } catch (e) {}
}

function showCover() {
  const notes = ['♪', '♫', '♩', '♬'];
  let spans = '';
  for (let i = 0; i < 8; i++) {
    spans += '<span style="left:' + (8 + (i * 37) % 84) + '%;top:' + (6 + (i * 53) % 80) + '%;animation-delay:' + (i * 0.7) + 's">' + notes[i % 4] + '</span>';
  }
  const c = $('cover');
  c.innerHTML = '<div class="notes">' + spans + '</div><div class="disc"></div>' +
    '<div class="num">' + esc(hymnNumber) + '</div><div class="t">' + esc(DATA.subtitle || DATA.title) + '</div>';
  c.style.display = 'flex';
  pageReady();
}

function showImage() {
  if (!DATA.img) return showCover();
  const im = $('image');
  im.onerror = () => { im.style.display = 'none'; showCover(); };
  im.onload = pageReady;
  im.src = DATA.img;
  im.style.display = 'block';
}

async function showScore() {
  try {
    await loadScript(CDN_OSMD);
    const binary = atob(DATA.xml);
    // .mxl (zip) vai como texto binário; MusicXML normal é texto UTF-8.
    const data = binary.startsWith('PK')
      ? binary
      : new TextDecoder().decode(Uint8Array.from(binary, c => c.charCodeAt(0)));
    osmd = new opensheetmusicdisplay.OpenSheetMusicDisplay('score', {
      autoResize: false, backend: 'svg', drawTitle: false, drawSubtitle: false, drawComposer: true,
      drawCredits: false, drawPartNames: false,
      cursorsOptions: [{ type: 0, color: '#CF3558', alpha: 0.35, follow: false }],
    });
    await osmd.load(data);
    // Num telemóvel cabem 3 a 4 compassos por linha. Ao mudar de tamanho,
    // recalcula o zoom e volta a desenhar (o cursor reposiciona-se sozinho).
    const fit = () => { osmd.zoom = Math.max(0.5, Math.min(1, window.innerWidth / 700)); osmd.render(); };
    fit();
    pageReady();
    let lastWidth = window.innerWidth, resizeTimer = null;
    window.addEventListener('resize', () => {
      if (window.innerWidth === lastWidth) return;
      lastWidth = window.innerWidth;
      clearTimeout(resizeTimer);
      resizeTimer = setTimeout(fit, 200);
    });
    try { addScoreSource(); } catch (e) { console.warn('partitura sem som', e); }
  } catch (e) {
    osmd = null;
    $('score').innerHTML = '';
    showImage();
  }
}

// ---------- Leitor ----------
const sources = [];
const ORDER = ['midi', 'mp3', 'score'];
let active = null;
let seeking = false;

function setStatus(t) { $('status').textContent = t || ''; }

function addSource(src) {
  sources.push(src);
  sources.sort((a, b) => ORDER.indexOf(a.id) - ORDER.indexOf(b.id));
  const chip = document.createElement('button');
  chip.className = 'chip'; chip.textContent = src.label;
  chip.onclick = () => select(src);
  src.chip = chip;
  $('chips').innerHTML = '';
  sources.forEach(s => $('chips').appendChild(s.chip));
  $('chips').style.display = sources.length > 1 ? 'flex' : 'none';
  $('player').classList.remove('hidden');
  // Preferência: Melodia MIDI, depois Gravação, depois Partitura.
  if (!active || (!active.playing() && ORDER.indexOf(src.id) < ORDER.indexOf(active.id))) select(src);
  else refresh();
}

function select(src) {
  if (active && active !== src) active.pause();
  active = src;
  sources.forEach(s => s.chip.classList.toggle('on', s === src));
  $('pSub').textContent = src.label + (DATA.subtitle ? ' · ' + DATA.subtitle : '');
  setStatus('');
  refresh();
}

function refresh() {
  const s = active;
  const playing = !!(s && s.playing());
  document.body.classList.toggle('playing', playing);
  $('play').innerHTML = playing ? ICON_PAUSE : ICON_PLAY;
  $('play').setAttribute('aria-label', playing ? 'Pausa' : 'Tocar');
  const cur = s ? s.time() : 0, dur = s ? s.duration() : NaN;
  $('cur').textContent = fmt(cur);
  $('dur').textContent = fmt(dur);
  if (!seeking) {
    const p = dur > 0 ? Math.min(1, cur / dur) : 0;
    $('seek').value = Math.round(p * 1000);
    $('seek').style.setProperty('--p', (p * 100) + '%');
  }
}

$('seek').addEventListener('input', () => {
  seeking = true;
  const p = $('seek').value / 1000;
  $('seek').style.setProperty('--p', (p * 100) + '%');
  if (active) $('cur').textContent = fmt(p * active.duration());
});
$('seek').addEventListener('change', () => {
  seeking = false;
  if (active && active.duration() > 0) active.seek($('seek').value / 1000 * active.duration());
  refresh();
});
$('play').onclick = async () => {
  if (!active) return;
  if (active.playing()) active.pause(); else await active.play();
  refresh();
};
$('back').onclick = () => { if (active) active.seek(Math.max(0, active.time() - 10)); refresh(); };
$('fwd').onclick = () => { if (active) active.seek(Math.min(active.duration() || 0, active.time() + 10)); refresh(); };
setInterval(() => { if (active && active.playing()) refresh(); }, 250);

// Gravação (MP3)
function addMp3Source() {
  const audio = new Audio(DATA.mp3);
  audio.preload = 'metadata';
  ['loadedmetadata', 'durationchange', 'play', 'pause', 'ended'].forEach(e => audio.addEventListener(e, refresh));
  audio.addEventListener('waiting', () => setStatus('A carregar…'));
  audio.addEventListener('playing', () => setStatus(''));
  audio.addEventListener('error', () => setStatus('Não foi possível abrir a gravação'));
  addSource({
    id: 'mp3', label: 'Gravação',
    play: () => audio.play(), pause: () => audio.pause(),
    playing: () => !audio.paused && !audio.ended,
    time: () => audio.currentTime || 0, duration: () => audio.duration,
    seek: t => { audio.currentTime = t; },
  });
}

// Melodia (MIDI)
async function addMidiSource() {
  try { await needAudioLib(); } catch (e) { return; }
  const player = document.createElement('midi-player');
  player.style.display = 'none';
  player.setAttribute('sound-font', '');
  document.body.appendChild(player);
  ['load', 'start', 'stop'].forEach(e => player.addEventListener(e, refresh));
  player.src = DATA.midi;
  addSource({
    id: 'midi', label: 'Melodia (MIDI)',
    play: () => {
      setStatus('A preparar o som…');
      player.addEventListener('note', () => setStatus(''), { once: true });
      player.start();
    },
    pause: () => { if (player.playing) player.stop(); },
    playing: () => player.playing,
    time: () => player.currentTime || 0, duration: () => player.duration || NaN,
    seek: t => { player.currentTime = t; },
  });
}

// A própria partitura tocada a piano, com o cursor a seguir as notas.
function addScoreSource() {
  const events = [];
  const it = osmd.cursor.iterator;
  const bpm = osmd.Sheet.DefaultStartTempoInBpm || 90;
  const secPerWhole = 4 * 60 / bpm;
  while (!it.EndReached) {
    const t = it.currentTimeStamp.RealValue * secPerWhole;
    const notes = [];
    for (const ve of it.CurrentVoiceEntries) {
      for (const n of ve.Notes) {
        if (n.isRest() || !n.Pitch) continue;
        if (n.NoteTie && n.NoteTie.StartNote !== n) continue; // continuação de uma nota ligada
        const len = n.NoteTie ? n.NoteTie.Duration.RealValue : n.Length.RealValue;
        notes.push({ midi: n.halfTone + 12, dur: Math.max(0.1, len * secPerWhole) });
      }
    }
    events.push({ t, key: it.currentTimeStamp.RealValue.toFixed(6), notes });
    it.moveToNext();
  }
  osmd.cursor.reset();
  if (!events.some(e => e.notes.length)) return;
  const last = events[events.length - 1];
  const total = last.t + Math.max(0.5, ...last.notes.map(n => n.dur));

  // Posição do cursor lida do próprio OSMD: se a partitura for redesenhada (por
  // exemplo quando a vista muda de tamanho) o cursor volta ao início sozinho.
  const indexByKey = new Map(events.map((e, i) => [e.key, i]));
  const cursorIndex = () => {
    const ci = osmd.cursor.iterator;
    if (ci.EndReached) return events.length - 1;
    return indexByKey.get(ci.currentTimeStamp.RealValue.toFixed(6)) ?? 0;
  };
  let lastUserScroll = 0;
  ['touchstart', 'touchmove', 'wheel'].forEach(e =>
    $('stage').addEventListener(e, () => { lastUserScroll = Date.now(); }, { passive: true }));

  let piano = null, loading = null, timer = null;
  const T = () => window.Tone;
  // Carrega o Tone e as amostras de piano logo à partida, para o primeiro toque
  // no play já ter tudo pronto: no iOS o som só é desbloqueado se o Tone.start()
  // for chamado dentro do próprio toque, sem esperas antes.
  const ready = () => loading || (loading = (async () => {
    await needAudioLib();
    piano = await new Promise(ok => {
      const s = new (T().Sampler)({
        urls: { A1: 'A1.mp3', C2: 'C2.mp3', 'D#2': 'Ds2.mp3', 'F#2': 'Fs2.mp3', A2: 'A2.mp3', C3: 'C3.mp3',
          'D#3': 'Ds3.mp3', 'F#3': 'Fs3.mp3', A3: 'A3.mp3', C4: 'C4.mp3', 'D#4': 'Ds4.mp3', 'F#4': 'Fs4.mp3',
          A4: 'A4.mp3', C5: 'C5.mp3', 'D#5': 'Ds5.mp3', 'F#5': 'Fs5.mp3', A5: 'A5.mp3', C6: 'C6.mp3' },
        baseUrl: PIANO, release: 1, onload: () => ok(s),
      }).toDestination();
    });
    new (T().Part)((time, ev) => {
      for (const n of ev.notes) piano.triggerAttackRelease(T().Frequency(n.midi, 'midi').toFrequency(), n.dur, time, 0.7);
    }, events.map(e => [e.t, e])).start(0);
  })());
  ready().catch(e => console.warn('piano', e));
  const moveCursor = now => {
    let target = 0;
    while (target + 1 < events.length && events[target + 1].t <= now + 0.03) target++;
    if (osmd.cursor.hidden) osmd.cursor.show();
    let cur = cursorIndex();
    if (target < cur) { osmd.cursor.reset(); cur = 0; }
    let guard = events.length;
    while (cur < target && guard-- > 0) { osmd.cursor.next(); cur = cursorIndex(); }
    // Mantém o cursor à vista, a não ser que a pessoa tenha mexido na pauta há pouco.
    const el = osmd.cursor.cursorElement, st = $('stage');
    if (el && Date.now() - lastUserScroll > 2500) {
      const r = el.getBoundingClientRect(), box = st.getBoundingClientRect();
      if (r.top < box.top + 20 || r.bottom > box.bottom - 20) {
        st.scrollBy({ top: r.top - box.top - st.clientHeight / 4, behavior: 'smooth' });
      }
    }
  };
  // Um temporizador simples (em vez de requestAnimationFrame) não pára sozinho.
  const startTimer = () => {
    if (timer) return;
    timer = setInterval(() => {
      const tr = T().Transport;
      if (tr.state !== 'started') { clearInterval(timer); timer = null; refresh(); return; }
      if (tr.seconds >= total) {
        tr.stop(); tr.seconds = 0; osmd.cursor.reset();
        clearInterval(timer); timer = null; refresh(); return;
      }
      moveCursor(tr.seconds);
    }, 50);
  };
  addSource({
    id: 'score', label: 'Partitura',
    play: async () => {
      if (T()) T().start(); // desbloqueia o áudio já, dentro do toque
      if (!piano) setStatus('A preparar o piano…');
      await ready();
      await T().start();
      setStatus('');
      osmd.cursor.show();
      moveCursor(T().Transport.seconds);
      T().Transport.start();
      setTimeout(startTimer, 150); // o Tone arranca com um pequeno atraso (lookAhead)
    },
    pause: () => { if (T() && piano) T().Transport.pause(); },
    playing: () => !!(T() && piano && T().Transport.state === 'started'),
    time: () => (T() && piano ? T().Transport.seconds : 0),
    duration: () => total,
    seek: t => {
      if (!T() || !piano) return;
      T().Transport.seconds = Math.max(0, Math.min(total, t));
      osmd.cursor.show();
      moveCursor(T().Transport.seconds);
    },
  });
}

// ---------- Arranque ----------
$('play').innerHTML = ICON_PLAY;
$('art').innerHTML = hymnNumber ? esc(hymnNumber) : ICON_NOTE;
$('pTitle').textContent = DATA.title;
$('pSub').textContent = DATA.subtitle;

if (DATA.midi) addMidiSource();
if (DATA.mp3) addMp3Source();
if (DATA.xml) showScore();
else showImage();
</script>
</body>
</html>
''';
}
