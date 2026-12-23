'use strict';
/* the same page serves the owner and, on public links, everyone else */
const WEB = !!document.body.dataset.web, BASE = WEB ? '/shortwave' : '/apps/shortwave';
const $ = (s, e = document) => e.querySelector(s);
function h(tag, a = {}, ...kids) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(a || {})) {
    if (v == null || v === false) continue;
    if (k.startsWith('on')) e.addEventListener(k.slice(2), v);
    else if (k in e && k !== 'list' && k !== 'form') e[k] = v; else if (k === 'class') e.className = v; else e.setAttribute(k, v === true ? '' : v);
  }
  e.append(...kids.flat(9).filter(x => x != null && x !== false)); return e;
}
const PATHS = {
  send: 'M1 1.500L15.500 8 1 14.500 3.200 8.900 9 8 3.200 7.100z',
  people: 'M6 2a3 3 0 110 6 3 3 0 010-6zM.5 14c0-3 2.300-5 5.500-5s5.500 2 5.500 5zM10 2.200a3 3 0 110 5.600 4.500 4.500 0 000-5.600zM12 9.300c2.100.6 3.500 2.300 3.500 4.700H13c0-1.900-.3-3.400-1-4.700z',
  play: 'M4 2l10 6-10 6z', pause: 'M3 2h4v12H3zM9 2h4v12H9z', next: 'M2 2l8 6-8 6zM11 2h3v12h-3z', prev: 'M14 2L6 8l8 6zM2 2h3v12H2z',
  heart: 'M8 14.2L1.9 8.1a3.7 3.7 0 015.2-5.2l.9.9.9-.9a3.7 3.7 0 015.2 5.2z', talk: 'M1.5 2h13v9H8l-3.8 3v-3H1.5z', down: 'M7 1h2v7l2.8-2.8 1.4 1.4L8 11.8 2.8 6.6l1.4-1.4L7 8zM2 13h12v2H2z',
  up: 'M7 11V4.6L4.2 7.4 2.8 6 8 .8 13.2 6l-1.4 1.4L9 4.6V11zM2 13h12v2H2z', x: 'M3.4 2L8 6.6 12.6 2 14 3.4 9.4 8l4.6 4.6-1.4 1.4L8 9.4 3.4 14 2 12.6 6.6 8 2 3.4z',
  pen: 'M11.3 1.3l3.4 3.4-9 9L1.5 14.5l.8-4.2z', plus: 'M7 2h2v5h5v2H9v5H7V9H2V7h5z', list: 'M1 3h9v2H1zM1 7h9v2H1zM1 11h6v2H1zM12 5l4 3-4 3z', less: 'M8 5l5 5-1.4 1.400L8 7.800 4.400 11.400 3 10z', more: 'M8 11L3 6l1.400-1.400L8 8.200l3.600-3.600L13 6z', globe: 'M8 1a7 7 0 100 14A7 7 0 008 1zM3.1 7A5 5 0 016 3.4 10 10 0 005 7zm3.4 0C6.700 5 7.300 3.500 8 2.700 8.700 3.500 9.300 5 9.500 7zM11 7a10 10 0 00-1-3.600A5 5 0 0112.900 7zM3.100 9H5a10 10 0 001 3.600A5 5 0 013.100 9zm3.400 0h3c-.2 2-.8 3.500-1.500 4.300C7.300 12.500 6.700 11 6.500 9zM11 9h1.900a5 5 0 01-2.900 3.600A10 10 0 0011 9z', ear: 'M8 2a7 7 0 00-7 7v4h4V8H3a5 5 0 0110 0h-2v5h4V9a7 7 0 00-7-7z', image: 'M1 2h14v12H1zm2 2v6l3-3 3 3 2-2 2 2V4z',
};
function icon(n) { const s = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); s.setAttribute('viewBox', '0 0 16 16'); s.setAttribute('class', 'i'); s.setAttribute('aria-hidden', 'true'); const p = document.createElementNS(s.namespaceURI, 'path'); p.setAttribute('d', PATHS[n]); s.append(p); return s; }
const css = n => getComputedStyle(document.documentElement).getPropertyValue(n).trim();
const short = p => p.length > 28 ? p.slice(0, 7) + '_' + p.slice(-6) : p.length > 15 ? p.slice(0, 7) + '^' + p.slice(-6) : p;
function sigil(p, size) {
  const s = h('span', { class: 'sig', title: p });
  if (size) s.style.width = s.style.height = size + 'px';
  // comets and moons have no sigil of their own: draw the last planet-sized part
  try { s.innerHTML = urbitSigil({ point: p.length > 14 ? '~' + p.replace(/--/g, '-').split('-').slice(-2).join('-') : p, size: 64, space: 'default', background: '#22231f', foreground: '#ece4c9', detail: 'default' }); } catch { s.style.background = '#22231f'; }
  return s;
}
const mmss = ms => { const s = Math.max(0, Math.floor(ms / 1000)), m = Math.floor(s / 60), z = n => String(n).padStart(2, '0'); return m >= 60 ? `${Math.floor(m / 60)}:${z(m % 60)}:${z(s % 60)}` : `${m}:${z(s % 60)}`; };
const ago = t => { const s = (Date.now() - t) / 1000; return s < 60 ? 'now' : s < 3600 ? Math.floor(s / 60) + 'm' : s < 86400 ? Math.floor(s / 3600) + 'h' : s < 2592000 ? Math.floor(s / 86400) + 'd' : new Date(t).toLocaleDateString(undefined, { year: 'numeric', month: 'short', day: 'numeric' }); };
const bytes = n => n > 1e6 ? (n / 1e6).toFixed(1) + ' MB' : Math.ceil(n / 1e3) + ' kB';
const isShip = p => /^~[a-z]{3}([a-z]{3})?(--?[a-z]{6})*$/.test(p);
const web = u => /^https?:\/\//i.test(u) ? u : ''; // addresses come from other ships
function toast(t) { const e = h('div', { class: 'toast' }, t); $('#toasts').append(e); setTimeout(() => e.remove(), 4500); }

/* ---- the ship ---- */
const api = (p, body) => fetch(`${BASE}/api/${p}`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(body) });
async function act(o) {
  if (WEB && !S.me) { if (o.do !== 'heard') askLogin(); return false; }
  let r; try { r = await api('act', o); } catch { toast('Your ship isn’t answering'); return false; }
  if (WEB) { if (r.ok) refresh(); else toast(r.status === 403 ? `${short(S.host)} isn’t taking that from you` : 'http ' + r.status); return r.ok; }
  if (r.status === 403) location.reload();
  if (!r.ok) toast(r.status === 400 ? 'Your ship wouldn’t take that' : 'http ' + r.status);
  try { act.id = (await r.json()).id; } catch { } // of whatever it made
  return r.ok;
}
async function scry(app, path) { const r = await fetch(`/~/scry/${app}${path}.json`); if (!r.ok) throw new Error('http ' + r.status); return r.json(); }
let S3 = null;
async function loadS3() {
  const [c, k] = await Promise.all([scry('storage', '/configuration'), scry('storage', '/credentials')]);
  return S3 = { ...c['storage-update'].configuration, ...k['storage-update'].credentials };
}

/* ship: whose page this is, if it's ours. me: who's looking */
const S = { ship: '', me: '', host: '', station: false, web: { front: false, pals: false }, mine: new Map(), lists: new Map(), subs: new Map(), blocked: [], pals: [], found: {}, files: {} };
const byId = ts => new Map(ts.map(t => [t.id, t]));
const tracksOf = who => who === S.ship ? S.mine : (S.subs.get(who) || {}).tracks || new Map();
const listsOf = who => who === S.ship ? S.lists : (S.subs.get(who) || {}).lists || new Map();
const find = (who, id) => tracksOf(who).get(id);
const newest = l => l.sort((a, b) => b.t.at - a.t.at);
const list = who => newest([...tracksOf(who).values()].map(t => ({ who, t })));
const feed = () => newest([S.ship, ...[...S.subs].filter(([, s]) => s.follow).map(([p]) => p)].flatMap(list));
async function loadState() {
  if (WEB) {
    const [, b, c] = route(), r = await fetch(BASE + ['/api/state', b, c].filter(Boolean).map((x, i) => i ? encodeURIComponent(x) : x).join('/')); if (!r.ok) throw new Error('http ' + r.status);
    const j = await r.json(); Object.assign(S, { me: j.me || '', host: j.host, station: j.station });
    S.subs = new Map([[j.host, { follow: false, status: 'live', tracks: byId(j.tracks), lists: byId(j.lists) }]]); return;
  }
  const r = await fetch(BASE + '/api/state'); if (r.status === 403) return location.reload();
  const j = await r.json();
  Object.assign(S, { ship: j.ship, me: j.ship, web: j.web, mine: byId(j.mine), lists: byId(j.lists), blocked: j.blocked, ...j.people, files: j.files });
  S.subs = new Map(Object.entries(j.subs).map(([p, s]) => [p, { ...s, tracks: byId(s.tracks), lists: byId(s.lists) }]));
}
/* the same changes +apply makes on the ship */
function take(f) {
  if (f.refused) return toast(`${f.refused} turned that down`);
  if (f.web) { S.web = f.web; return render(); }
  if (f.blocked) { S.blocked = f.blocked; return render(); }
  if (f.people) { const r = route()[0]; Object.assign(S, f.people); if (r === 'people' || !feed().length) render(); return; }
  if (f.off) { S.subs.delete(f.off); return render(); }
  if (f.sub) { S.subs.set(f.ship, { ...f.sub, tracks: byId(f.sub.tracks), lists: byId(f.sub.lists) }); return render(); }
  const u = f.up, ts = tracksOf(f.ship), t = ts.get(u.id);
  if (u.kind === 'list') { listsOf(f.ship).set(u.list.id, u.list); return render(); }
  if (u.kind === 'unlist') { listsOf(f.ship).delete(u.id); return render(); }
  if (u.kind === 'track') { ts.set(u.track.id, u.track); return render(); }
  if (u.kind === 'gone') { ts.delete(u.id); if (P.who === f.ship && P.id === u.id) stop(); return render(); }
  if (!t) return;
  if (u.kind === 'comment') t.comments.unshift(u.comment);
  if (u.kind === 'uncomment') t.comments = t.comments.filter(c => c.id !== u.cid && c.re !== u.cid);
  if (u.kind === 'like') t.likes = [...t.likes.filter(p => p !== u.who), ...(u.on ? [u.who] : [])];
  if (u.kind === 'plays') t.plays = u.n;
  for (const c of CARDS) if (c.who === f.ship && c.id === u.id) c.fill();
}
/* visitors have no channel: look again after each change, and now and then */
async function refresh() { const k = () => JSON.stringify([tracksOf(S.host).size, ...listsOf(S.host).values()]), n = k(); try { await loadState(); } catch { return; } if (k() !== n) return render(); for (const c of CARDS) c.fill(); }
/* logging in with a ship: eyre's eauth, in a small window so the music plays on */
function askLogin() {
  const i = h('input', { class: 'inp mono', name: 'name', placeholder: '~sampel-palnet', autocomplete: 'off', autocapitalize: 'off', 'aria-label': 'Your ship' });
  const d = h('dialog', { class: 'login', onclose: () => d.remove() }, h('form', { method: 'post', action: '/~/login', target: 'sw-login', onsubmit: e => {
    i.value = '~' + i.value.trim().toLowerCase().replace(/^~/, ''); if (!isShip(i.value)) { e.preventDefault(); return toast('That isn’t a ship'); }
    window.open('', 'sw-login', 'popup,width=520,height=720'); setTimeout(() => d.close());
  } }, h('p', {}, 'Log in with your Urbit ship to like and comment.'), i, h('input', { type: 'hidden', name: 'eauth', value: '' }), h('input', { type: 'hidden', name: 'redirect', value: '/shortwave/signed-in' }),
    h('div', { class: 'acts' }, h('button', { class: 'btn', type: 'button', onclick: () => d.close() }, 'Cancel'), h('button', { class: 'btn red' }, 'Log in'))));
  document.body.append(d); d.showModal(); i.focus();
}
/* live updates, over an eyre channel */
let pokeApp = null; // to other apps on our ship: (app, mark, json) => did it take it
function listen() {
  const url = `/~/channel/shortwave-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
  let n = 0, es, shut = false; const acks = new Map();
  const put = a => fetch(url, { method: 'PUT', headers: { 'content-type': 'application/json' }, body: JSON.stringify(a) });
  const again = () => { if (shut) return; shut = true; if (es) es.close(); setTimeout(async () => { try { listen(); await loadState(); render(); } catch { } }, 3000); };
  pokeApp = (app, mark, json) => new Promise(done => {
    const id = ++n, end = ok => { if (acks.delete(id)) done(ok); }; acks.set(id, end); setTimeout(end, 15000, false);
    put([{ id, action: 'poke', ship: S.ship.slice(1), app, mark, json }]).then(r => r.ok || end(false), () => end(false));
  });
  put([{ id: ++n, action: 'subscribe', ship: S.ship.slice(1), app: 'shortwave', path: '/ui' }]).then(r => {
    if (!r.ok) return again();
    es = new EventSource(url);
    es.onmessage = e => { put([{ id: ++n, action: 'ack', 'event-id': +e.lastEventId }]).catch(() => { }); const m = JSON.parse(e.data); if (m.response === 'diff') take(m.json); if (m.response === 'poke' && acks.has(m.id)) acks.get(m.id)(!m.err); if (m.response === 'quit') again(); };
    es.onerror = () => { if (es.readyState === EventSource.CLOSED) again(); };
  }).catch(again);
  addEventListener('pagehide', () => { if (!shut) navigator.sendBeacon && fetch(url, { method: 'PUT', keepalive: true, headers: { 'content-type': 'application/json' }, body: JSON.stringify([{ id: ++n, action: 'delete' }]) }); });
}

/* ---- playing ---- */
const A = new Audio(); A.preload = 'metadata';
const P = { who: '', id: 0, queue: [], heard: false };
/* the track is kept here too: its ship may be dropped while it plays */
const now = () => P.id ? find(P.who, P.id) || P.t : null;
const isOn = (who, id) => P.who === who && P.id === id;
const len = t => t.ms || (A.duration || 0) * 1000;
function play(who, id, at, queue) {
  const t = find(who, id) || (isOn(who, id) ? P.t : ((queue || P.queue).find(q => q.who === who && q.id === id) || {}).t); if (!t) return;
  if (!isOn(who, id)) {
    if (!web(t.audio)) return toast('That track has no address');
    Object.assign(P, { who, id, t, heard: false });
    A.src = t.audio; drawDeck();
  }
  if (queue) P.queue = queue;
  if (at != null) A.currentTime = at / 1000;
  A.play().catch(e => { if (e.name === 'NotAllowedError') tick(); });
  if (navigator.mediaSession) navigator.mediaSession.metadata = new MediaMetadata({ title: t.title, artist: t.artist || who, artwork: web(t.art) ? [{ src: t.art }] : [] });
}
const playAll = q => q.length && play(q[0].who, q[0].id, 0, q);
const toggle = (who, id, queue) => isOn(who, id) && !A.paused ? A.pause() : play(who, id, null, queue);
function stop() { A.pause(); A.removeAttribute('src'); P.id = 0; drawDeck(); }
function step(d) { const i = P.queue.findIndex(q => isOn(q.who, q.id)), q = P.queue[i + d]; if (q) play(q.who, q.id, 0); return !!q; }
const canStep = d => !!P.queue[P.queue.findIndex(q => isOn(q.who, q.id)) + d];
for (const e of ['play', 'pause', 'seeked', 'loadedmetadata', 'emptied']) A.addEventListener(e, () => tick());
A.addEventListener('ended', () => step(1) || tick());
A.addEventListener('error', () => { if (A.getAttribute('src')) toast('That file won’t play. It may be gone from its bucket.'); tick(); });
A.addEventListener('timeupdate', () => { // counts once someone has given it ten seconds
  const t = now(); if (!t || P.heard || P.who === S.ship) return;
  if (A.currentTime * 1000 > Math.min(10000, len(t) / 2)) { P.heard = true; act({ do: 'heard', ship: P.who, id: P.id }); }
});
if (navigator.mediaSession) for (const [k, f] of Object.entries({ play: () => A.play(), pause: () => A.pause(), nexttrack: () => step(1), previoustrack: () => step(-1), seekto: d => { A.currentTime = d.seekTime; } })) try { navigator.mediaSession.setActionHandler(k, f); } catch { }
A.volume = Math.min(1, Math.max(0, +(localStorage.getItem('sw-vol') ?? 1)));
let raf = 0;
function tick() {
  cancelAnimationFrame(raf);
  for (const w of WAVES) w.tick();
  const t = now(); for (const e of document.querySelectorAll('[data-song]')) e.classList.toggle('on', !!t && e.dataset.song === `${P.who} ${P.id}`);
  for (const b of document.querySelectorAll('[data-play]')) { const [who, id] = b.dataset.play.split(' '), on = isOn(who, +id) && !A.paused; if (b._on !== on) { b._on = on; b.replaceChildren(icon(on ? 'pause' : 'play')); b.setAttribute('aria-label', on ? 'Pause' : 'Play'); } }
  if (!A.paused && !document.hidden) raf = requestAnimationFrame(tick);
}
document.addEventListener('visibilitychange', () => tick());
const playBtn = (who, id, queue) => h('button', { class: 'play', 'data-play': `${who} ${id}`, onclick: () => toggle(who, id, queue && queue()) });

/* ---- waveform ---- */
const WAVES = new Set();
const repliesTo = (t, c) => t.comments.filter(r => r.re === c.id).reverse(); // oldest first
const sizes = new ResizeObserver(es => es.forEach(e => e.target._wave && e.target._wave.draw(true)));
/* get: () => track; opts: {who, id, pins, queue, flat} */
function wave(get, o = {}) {
  const cv = h('canvas'), l = h('span', { class: 't l' }), r = h('span', { class: 't r' }), el = h('div', { class: 'wave' }, cv, l, r), say = h('div', { class: 'say', hidden: true });
  const live = !!o.id; let hover = null, last = '', shown = '', pinned = null, d = null, put, said, here, was = '';
  if (o.pins) el.append(say);
  const w = {
    el,
    draw(force) {
      const t = get(); if (!t || !el.isConnected) return;
      const on = live && isOn(o.who, o.id), at = on ? A.currentTime * 1000 / (len(t) || 1) : 0;
      const W = cv.clientWidth, H = cv.clientHeight; if (!W) return;
      const dpr = devicePixelRatio || 1, gap = 1, bw = W > 500 ? 2 : 1.5, n = Math.max(1, Math.floor(W / (bw + gap)));
      const key = [W, H, Math.round(at * W * dpr), hover, t.peaks.length].join(); if (!force && key === last) return; last = key;
      if (cv.width !== Math.round(W * dpr) || cv.height !== Math.round(H * dpr)) { cv.width = Math.round(W * dpr); cv.height = Math.round(H * dpr); }
      const x = cv.getContext('2d'), p = unpeak(t.peaks), st = getComputedStyle(el), red = st.getPropertyValue('--red'), bar = st.getPropertyValue('--bar');
      x.setTransform(dpr, 0, 0, dpr, 0, 0); x.clearRect(0, 0, W, H);
      const base = o.flat ? H : Math.round(H * .7);
      for (let i = 0; i < n; i++) {
        const a = Math.floor(i / n * p.length), z = Math.max(a + 1, Math.floor((i + 1) / n * p.length));
        let v = 0; for (let j = a; j < z; j++) v = Math.max(v, p[j] || 0);
        const f = (i + .5) / n, hh = Math.max(1, v * (base - 2)), X = i * (bw + gap);
        const lit = f <= at, tip = hover != null && (f <= hover) !== lit && f <= Math.max(hover, at);
        x.fillStyle = lit || tip ? red : bar; x.globalAlpha = tip ? .5 : 1; x.fillRect(X, base - hh, bw, hh);
        if (!o.flat) { x.globalAlpha *= .35; x.fillRect(X, base + 1, bw, hh * .38); }
      }
      l.textContent = on ? mmss(at * len(t)) : ''; r.textContent = mmss(t.ms); el.style.setProperty('--at', at);
    },
    tick() {
      w.draw(); if (!o.pins) return; w.put();
      const t = get(), ms = A.currentTime * 1000; let c = pinned;
      if (!c && t && isOn(o.who, o.id) && !A.paused) c = t.comments.filter(c => c.re == null && c.pos <= ms && ms - c.pos < 3500).sort((a, b) => b.pos - a.pos)[0];
      const rs = c ? repliesTo(t, c) : [], mark = c ? c.id + ' ' + rs.length : ''; if (mark === shown) return; shown = mark;
      say.hidden = !c; for (const e of el.querySelectorAll('.pin')) e.classList.toggle('on', !!c && e._c === c);
      if (c) { say.replaceChildren(h('b', {}, short(c.who)), c.text, ...rs.slice(0, 3).map(r => h('div', { class: 're' }, h('b', {}, short(r.who)), r.text)), rs.length > 3 ? h('div', { class: 're' }, `+${rs.length - 3}`) : ''); const f = c.pos / (len(t) || 1); Object.assign(say.style, f < .5 ? { left: f * 100 + '%', right: '' } : { right: (1 - f) * 100 + '%', left: '' }); }
    },
    /* the comment being written, where it will land */
    compose(draft, btn) {
      d = draft; here = btn; let held = false; const to = ms => { d.pos = Math.round(Math.min(len(get()), Math.max(0, ms))); d.set = true; w.put(); };
      put = h('div', { class: 'put', hidden: true, role: 'slider', tabIndex: 0, 'aria-label': 'Where your comment goes',
        onpointerdown: e => { if (e.button) return; e.preventDefault(); held = true; put.setPointerCapture(e.pointerId); },
        onpointermove: e => { if (held) to(share(e) * len(get())); }, onpointerup: () => { held = false; }, onpointercancel: () => { held = false; }, onclick: e => e.stopPropagation(),
        onkeydown: e => { const s = { ArrowLeft: -1, ArrowRight: 1 }[e.key]; if (s) { e.preventDefault(); e.stopPropagation(); to((d.pos ?? spot(o.who, o.id)) + s * 1000); } } }, sigil(S.me));
      $('.sig', put).removeAttribute('title'); said = h('div', { class: 'said', hidden: true }); el.append(put, said);
    },
    put() {
      const t = get(); if (!d || !t) return;
      const on = d.on || !!d.text, now = spot(o.who, o.id), ms = Math.min(d.pos ?? now, len(t)), f = ms / (len(t) || 1), far = on && d.pos != null && isOn(o.who, o.id) && Math.abs(now - d.pos) >= 1000;
      const key = [on, Math.round(f * 2000), mmss(ms), d.text, far && mmss(now)].join(); if (key === was) return; was = key;
      el.classList.toggle('writing', on); put.hidden = said.hidden = !on; here.hidden = !far; if (far) here.textContent = 'Move to ' + mmss(now);
      if (!on) return;
      put.style.left = f * 100 + '%'; put.setAttribute('aria-valuenow', Math.round(ms / 1000)); put.setAttribute('aria-valuemax', Math.round(len(t) / 1000)); put.setAttribute('aria-valuetext', mmss(ms));
      said.replaceChildren(h('b', {}, mmss(ms)), d.text ? ' ' + d.text : ''); Object.assign(said.style, f < .5 ? { left: f * 100 + '%', right: '' } : { right: (1 - f) * 100 + '%', left: '' });
    },
    pins() {
      for (const e of el.querySelectorAll('.pin')) e.remove();
      const t = get(); if (!t) return; pinned = shown = null;
      for (const c of t.comments.filter(c => c.re == null).slice(0, 150)) {
        const e = h('span', { class: 'pin', onpointerenter: () => { pinned = c; w.tick(); }, onpointerleave: () => { pinned = null; w.tick(); } }, sigil(c.who));
        e._c = c; $('.sig', e).removeAttribute('title'); e.style.left = `clamp(8px, ${c.pos / (t.ms || 1) * 100}%, 100% - 8px)`; el.append(e);
      }
    },
  };
  const share = e => { const b = el.getBoundingClientRect(); return Math.min(1, Math.max(0, (e.clientX - b.left) / b.width)); };
  if (live) {
    const f = share;
    el.addEventListener('pointermove', e => { if (e.pointerType === 'mouse') { hover = f(e); w.draw(); } });
    el.addEventListener('pointerleave', () => { hover = null; w.draw(); });
    el.addEventListener('mousedown', e => { if (d && d.on) e.preventDefault(); }); // stay in the comment box
    el.addEventListener('click', e => { const ms = f(e) * len(get()); if (d) { d.pos = Math.round(ms); d.set = true; } play(o.who, o.id, ms, o.queue && o.queue()); w.tick(); });
  }
  el._wave = w; sizes.observe(el); WAVES.add(w); return w;
}
matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => WAVES.forEach(w => w.draw(true)));

/* ---- pieces ---- */
const CARDS = new Set();
/* links go by slug. until we've heard one, by id */
const key = (x, id) => encodeURIComponent((x && x.slug) || id);
const href = (who, id, t) => !WEB ? `${BASE}/${who}${id ? '/' + key(t || find(who, id), id) : ''}` : who !== S.host ? null : id ? `${BASE}/${key(t || find(who, id), id)}` : S.station ? BASE : null;
const cover = (who, t) => { const box = h('span', { class: 'art' }), src = web(t.art); if (src) box.append(h('img', { alt: '', loading: 'lazy', referrerPolicy: 'no-referrer', src, onerror: () => box.replaceChildren(sigil(who)) })); else box.append(sigil(who)); return box; };
/* where a new comment goes: where you're listening, or the start */
const spot = (who, id) => isOn(who, id) ? Math.floor(A.currentTime * 1000) : 0;
/* comments being written, kept here so a redraw doesn't lose them.
   pos: where it goes. it never moves by itself. set: they chose it, by clicking
   the waveform, maybe before they came to the box */
const SAYS = new Map();
function sayBox(who, id, w) {
  if (WEB && !S.me) return h('button', { class: 'inp ask', onclick: askLogin }, 'Log in to comment');
  const k = `${who} ${id}`, d = SAYS.get(k) || { text: '', pos: null }; SAYS.set(k, d); d.on = false;
  const i = h('input', { class: 'inp', placeholder: 'Comment', maxLength: 500, autocomplete: 'off', 'aria-label': 'Comment', value: d.text,
    onfocus: () => { d.on = true; d.pos ??= spot(who, id); w.put(); }, onblur: () => { if (i.isConnected) { d.on = false; if (!d.text && !d.set) d.pos = null; w.put(); } },
    oninput: () => { d.text = i.value; d.on = true; d.pos ??= spot(who, id); w.put(); },
    onkeydown: e => { if (e.key === 'Escape') { i.value = d.text = ''; d.pos = null; d.set = false; i.blur(); } } });
  const here = h('button', { class: 'here', type: 'button', hidden: true, onmousedown: e => e.preventDefault(), onclick: () => { d.pos = spot(who, id); d.set = true; w.put(); } });
  w.compose(d, here);
  return h('form', { onsubmit: async e => {
    e.preventDefault(); const text = i.value.trim(); if (!text) return;
    if (new TextEncoder().encode(text).length > 1000) return toast('Too long');
    i.disabled = true; const ok = await act({ do: 'comment', ship: who, id, pos: d.pos ?? spot(who, id), text }); i.disabled = false;
    if (ok) { i.value = d.text = ''; d.pos = null; d.set = d.on = false; w.put(); }
  } }, i, here);
}
function likeBtn(who, id) {
  const b = h('button', { onclick: () => { const t = find(who, id); if (t) act({ do: 'like', ship: who, id, on: !t.likes.includes(S.me) }); } });
  b._fill = t => { const on = t.likes.includes(S.me); b.className = on ? 'liked' : ''; b.setAttribute('aria-pressed', on); b.setAttribute('aria-label', 'Like'); b.title = t.likes.slice(0, 20).join(' '); b.replaceChildren(icon('heart'), String((t.nlikes ?? t.likes.length) || '')); };
  return b;
}
function byline(who, t) { return h('div', { class: 'by ell' }, t.artist ? t.artist + ' · ' : '', h('a', { class: 'mono', href: href(who) }, short(who)), ' · ' + ago(t.at), tag(who, t)); }
function card(who, id, queue) {
  const get = () => find(who, id), t = get(), w = wave(get, { who, id, pins: true, queue }), like = likeBtn(who, id), n = h('a', { href: href(who, id), 'aria-label': 'Comments' }), ears = h('span', { class: 'ears' });
  const el = h('article', { class: 'trk' }, h('a', { href: href(who, id), tabIndex: -1 }, cover(who, t)),
    h('div', { class: 'body' }, h('div', { class: 'head' }, playBtn(who, id, queue), h('div', { class: 'grow' }, h('h2', { class: 'ell' }, h('a', { href: href(who, id) }, t.title)), byline(who, t))),
      w.el, h('div', { class: 'foot' }, like, n, addBtn(who, id), ears, sayBox(who, id, w))));
  const c = { who, id, el, fill() { const t = get(); if (!t) return; like._fill(t); n.replaceChildren(icon('talk'), String(t.comments.length || '')); ears.replaceChildren(...(t.plays ? [icon('ear'), String(t.plays)] : [])); ears.title = `${t.plays} ships listened`; w.pins(); w.draw(); w.tick(); } };
  CARDS.add(c); return c;
}

/* who may have a thing. the ship enforces it: others are never sent what they can't see */
const LEVELS = [['private', 'Private'], ['pals', 'Pals'], ['urbit', 'Urbit'], ['public', 'Public']];
const rank = l => LEVELS.findIndex(x => x[0] === l);
const levelName = l => (LEVELS[rank(l)] || [])[1] || '';
/* songs another ship keeps to its pals stop with us */
const reach = i => i.who !== S.ship && i.track.level === 'pals' ? 0 : rank(i.track.level);
/* said once, the first time someone picks private or pals */
function tellOnce() {
  if (localStorage.getItem('sw-told') || $('#told')) return;
  const d = h('dialog', { class: 'login', id: 'told', onclose: () => { localStorage.setItem('sw-told', '1'); d.remove(); } }, h('form', { method: 'dialog' }, h('p', {}, 'Private and Pals hide a track on Shortwave. Its file stays in your bucket, where anyone who has the file’s own address can still open it.'), h('div', { class: 'acts' }, h('button', { class: 'btn red' }, 'Got it'))));
  document.body.append(d); d.showModal();
}
const levelMenu = (at, set, label = 'Who can see it', first) => h('select', { class: 'inp lvl', 'aria-label': label, title: label, onchange: e => { const l = e.target.value; set(l, e.target); if (rank(l) < 2) tellOnce(); } }, first ? h('option', { value: '', selected: true }, first) : null,
  LEVELS.map(([k, t]) => h('option', { value: k, selected: k === at, disabled: k === 'pals' && !S.web.pals && at !== k }, k === 'pals' && !S.web.pals ? 'Pals (needs %pals)' : t)));
function copy(t) { const no = () => prompt('Link', t); navigator.clipboard ? navigator.clipboard.writeText(t).then(() => toast('Link copied'), no) : no(); }
const copyBtn = path => h('button', { class: 'btn', onclick: () => copy(location.origin + path) }, icon('globe'), 'Copy link');
const tag = (who, t) => WEB || t.level === 'urbit' || (who !== S.ship && t.level === 'public') ? null : h('span', { class: 'tag' }, levelName(t.level));
/* ---- pages ---- */
const none = (...k) => h('div', { class: 'none' }, ...k);
const tune = p => h('button', { class: 'btn', onclick: () => { nav(href(p)); } }, sigil(p, 18), h('span', { class: 'mono' }, short(p)));
const inQueue = x => ({ who: x.who, id: x.t.id, t: x.t }), feedQueue = () => feed().map(inQueue);
function pageFeed(v) {
  const l = feed(), q = feedQueue;
  shelf(v, [S.ship, ...[...S.subs].filter(([, s]) => s.follow).map(([p]) => p)]);
  if (!l.length) {
    const on = onAir().filter(p => !S.subs.get(p)?.follow).slice(0, 24);
    v.append(none(h('p', {}, 'Dead air.'), on.length ? h('div', { class: 'pals' }, on.map(tune)) : null, h('div', { class: 'pals' }, h('a', { class: 'btn', href: BASE + '/people' }, icon('people'), 'Find people'), h('a', { class: 'btn', href: BASE + '/share' }, icon('up'), 'Share a track'))));
  }
  for (const x of l.slice(0, 200)) v.append(card(x.who, x.t.id, q).el);
}
/* pals who have %shortwave, those with most to hear first */
const onAir = () => Object.keys(S.found).filter(p => p !== S.ship).sort((a, b) => S.found[b] - S.found[a] || (a < b ? -1 : 1));
function pagePeople(v) {
  const on = onAir(), off = S.pals.filter(p => p !== S.ship && !(p in S.found)).sort(), sent = invited();
  const i = h('input', { class: 'inp mono', placeholder: '~ship', autocomplete: 'off', autocapitalize: 'off', 'aria-label': 'Ship to invite' });
  const row = (p, sub, ...b) => h('div', { class: 'cmt per' }, sigil(p), h('div', { class: 'grow' }, h('a', { class: 'mono', href: href(p), title: p }, short(p)), h('div', { class: 'dim' }, sub)), ...b);
  v.append(h('div', { class: 'who' }, h('h1', { class: 'grow' }, 'People'), h('form', { class: 'inv', onsubmit: e => { e.preventDefault(); const p = '~' + i.value.trim().toLowerCase().replace(/^~/, ''); if (!isShip(p) || p === S.ship) return toast('That isn’t a ship to invite'); askInvite(p); } }, i, h('button', { class: 'btn' }, icon('talk'), 'Invite'))));
  if (!S.web.pals) v.append(none('With %pals installed, friends who have Shortwave show up here.')); else if (!S.pals.length) v.append(none('Add ships in %pals and those with Shortwave show up here.'));
  if (on.length) v.append(h('h2', { class: 'sec' }, 'On Shortwave'), ...on.map(p => { const f = S.subs.get(p)?.follow, n = S.found[p]; return row(p, n ? `${n} track${n === 1 ? '' : 's'}` : 'Nothing on air yet', h('button', { class: 'btn' + (f ? '' : ' red'), onclick: () => act({ do: f ? 'unfollow' : 'follow', ship: p }) }, f ? 'Unfollow' : 'Follow')); }));
  if (off.length) v.append(h('h2', { class: 'sec' }, 'Not seen here yet'), ...off.map(p => row(p, sent[p] ? 'Invited ' + (ago(sent[p]) === 'now' ? 'just now' : ago(sent[p]) + ' ago') : '', h('button', { class: 'btn', onclick: () => askInvite(p) }, icon('talk'), sent[p] ? 'Invite again' : 'Invite'))));
}
/* an invitation is an ordinary Tlon message from us. they see it before it goes */
const HOME = '~nosfyl/shortwave';
const invited = () => { try { return JSON.parse(localStorage.getItem('sw-invited')) || {}; } catch { return {}; } };
function dm(to, text) {
  const ms = Date.now(), da = 170141184475152167957503069145530368000n + BigInt(ms) * 18446744073709551616n / 1000n, ud = String(da).replace(/\B(?=(\d{3})+$)/g, '.');
  const words = text.split('\n').flatMap((l, i) => [...(i ? [{ break: null }] : []), ...(l ? [l] : [])]);
  return pokeApp('chat', 'chat-dm-action-2', { ship: to, diff: { id: `${S.ship}/${ud}`, delta: { add: { time: null, essay: { content: [{ inline: words }, { block: { cite: { desk: { flag: HOME, where: '/' } } } }], author: S.ship, sent: ms, kind: '/chat', meta: null, blob: null } } } } });
}
function askInvite(p) {
  const t = h('textarea', { class: 'inp', rows: 5, maxLength: 1000, 'aria-label': 'Message', value: `I’m sharing music on Shortwave, an Urbit app. Come tune in!\n\nTo install it, search for ${HOME.split('/')[0]} in Landscape and pick Shortwave.` }), go = h('button', { class: 'btn red' }, 'Send');
  const d = h('dialog', { class: 'login', onclose: () => d.remove() }, h('form', { onsubmit: async e => {
    e.preventDefault(); const text = t.value.trim(); if (!text) return; go.disabled = true; const ok = await dm(p, text); go.disabled = false;
    if (!ok) return toast('Tlon didn’t take that. Is it installed and running?');
    localStorage.setItem('sw-invited', JSON.stringify({ ...invited(), [p]: Date.now() })); d.close(); toast(`Sent to ${short(p)}`); if (route()[0] === 'people') render();
  } }, h('p', {}, 'Tlon message to ', h('b', { class: 'mono' }, short(p))), t, h('div', { class: 'acts' }, h('button', { class: 'btn', type: 'button', onclick: () => d.close() }, 'Cancel'), go)));
  document.body.append(d); d.showModal(); t.focus();
}
function pageShip(v, who) {
  const s = S.subs.get(who), mine = who === S.ship, l = list(who), q = () => list(who).map(inQueue), blocked = S.blocked.includes(who);
  v.append(h('div', { class: 'who' }, sigil(who, 44), h('div', { class: 'grow' }, h('h1', { class: 'ell', title: who }, short(who)), h('div', { class: 'dim' }, `${freq(who)} MHz · ${l.length} track${l.length === 1 ? '' : 's'}`)),
    WEB ? null : mine ? [l.length ? levelMenu('', async (level, e) => { e.value = ''; if (confirm(`Set all ${l.length} tracks to ${levelName(level)}?`)) act({ do: 'level-all', level }); }, 'Set every track', 'Set all…') : null,
      h('button', { class: 'btn', 'aria-pressed': String(S.web.front), title: 'A web page listing everything that’s Public', onclick: () => act({ do: 'station', on: !S.web.front }) }, icon('globe'), S.web.front ? 'Web page on' : 'Web page off'), S.web.front ? copyBtn('/shortwave') : null, h('a', { class: 'btn', href: BASE + '/share' }, icon('up'), 'Share')] : [h('button', { class: 'btn' + (s && s.follow ? '' : ' red'), onclick: () => s && s.follow ? (nav(BASE), act({ do: 'unfollow', ship: who })) : act({ do: 'follow', ship: who }) }, s && s.follow ? 'Unfollow' : 'Follow'),
      h('button', { class: 'btn', onclick: () => act({ do: blocked ? 'unblock' : 'block', ship: who }) }, blocked ? 'Unblock' : 'Block')]));
  if (!mine && !s && !tries) v.append(none(h('button', { class: 'btn', onclick: () => act({ do: 'peek', ship: who }) }, 'Tune in')));
  else if (!mine && (!s || s.status === 'wait')) v.append(none(`Waiting for ${short(who)}. They may be offline, or not have %shortwave.`, h('div', {}, h('button', { class: 'btn', onclick: () => askInvite(who) }, icon('talk'), 'Invite'))));
  else if (!mine && s.status === 'nope') v.append(none(`${short(who)} isn’t letting us in.`, h('div', {}, h('button', { class: 'btn', onclick: () => act({ do: 'peek', ship: who }) }, 'Try again'))));
  else if (!l.length) v.append(none('Nothing on air yet.'));
  shelf(v, [who]);
  for (const x of l) v.append(card(who, x.t.id, q).el);
}
let REPLY = null; // the answer being written: its form is kept through redraws
function pageTrack(v, who, id) {
  const get = () => find(who, id), t = get();
  if (!t) { const s = S.subs.get(who); return v.append(none(who !== S.ship && (!s || s.status === 'wait') ? `Waiting for ${short(who)}.` : 'That track is gone.')); }
  const q = () => list(who).map(inQueue), w = wave(get, { who, id, pins: true, queue: q }), like = likeBtn(who, id), ears = h('span', { class: 'mono' }), cm = h('div', { class: 'cmts' }), mine = who === S.ship;
  v.append(...[h('article', { class: 'big' }, cover(who, t), h('div', {},
    h('div', { class: 'head' }, playBtn(who, id, q), h('div', { class: 'grow' }, h('h2', {}, t.title), byline(who, t))), w.el,
    h('div', { class: 'foot' }, like, addBtn(who, id), shareBtn(() => { const t = get(); return t && { title: t.title, by: t.artist || short(who), art: web(t.art), path: href(who, id), level: t.level, who }; }), ears, h('span', { class: 'grow' }), h('span', { class: 'mono' }, bytes(t.size)), h('a', { href: web(t.audio) || null, download: '', target: '_blank', rel: 'noopener noreferrer', 'aria-label': 'Download', title: 'Download' }, icon('down')),
      mine ? [h('a', { href: `${BASE}/edit/${id}`, 'aria-label': 'Edit', title: 'Edit' }, icon('pen')), h('button', { 'aria-label': 'Delete', title: 'Delete', onclick: () => remove(id) }, icon('x'))] : null))),
    mine ? h('div', { class: 'who links' }, levelMenu(t.level, level => act({ do: 'level', id, level })), t.level === 'public' ? copyBtn('/shortwave/' + key(t, id)) : null) : null,
    t.about ? h('p', { class: 'about' }, t.about) : null, h('div', { class: 'foot' }, sayBox(who, id, w)), cm].filter(Boolean));
  const k = `${who} ${id}`, answer = cid => {
    if (WEB && !S.me) return askLogin();
    const shut = () => { REPLY = null; c.fill(); };
    const i = h('input', { class: 'inp', placeholder: 'Reply', maxLength: 500, autocomplete: 'off', 'aria-label': 'Reply', onkeydown: e => { if (e.key === 'Escape') shut(); } });
    REPLY = { k, cid, i, el: h('form', { class: 'cmt re', onsubmit: async e => {
      e.preventDefault(); const text = i.value.trim(); if (!text) return; if (new TextEncoder().encode(text).length > 1000) return toast('Too long');
      i.disabled = true; const ok = await act({ do: 'comment', ship: who, id, pos: 0, text, re: cid }); i.disabled = false; if (ok && REPLY && REPLY.i === i) shut();
    } }, sigil(S.me), i, h('button', { class: 'btn' }, 'Reply')) };
    c.fill(); i.focus();
  };
  const c = { who, id, fill() {
    const t = get(); if (!t) return; like._fill(t); ears.textContent = t.plays ? `${t.plays} ship${t.plays === 1 ? '' : 's'} listened` : '';
    const drop = (c, n) => { if (!n || confirm(`Delete this and ${n === 1 ? 'the reply' : `the ${n} replies`} to it?`)) act({ do: 'uncomment', ship: who, id, cid: c.id }); };
    const row = (c, root, n) => h('div', { class: 'cmt' + (c === root ? '' : ' re') }, sigil(c.who), h('div', { class: 'grow' }, h('a', { class: 'mono', href: href(c.who), title: c.who }, short(c.who)), ' ', c === root ? h('button', { class: 'at', onclick: () => play(who, id, c.pos, q()) }, mmss(c.pos)) : null, h('span', { class: 'dim' }, (c === root ? ' · ' : '') + ago(c.at)),
      h('button', { class: 'ans', onclick: () => answer(root.id) }, 'Reply'), h('p', {}, c.text)),
      mine || c.who === S.me ? h('button', { class: 'x', 'aria-label': 'Delete comment', onclick: () => drop(c, n) }, icon('x')) : null);
    const roots = t.comments.filter(c => c.re == null), f = REPLY && REPLY.k === k ? REPLY : null, had = f && document.activeElement === f.i; if (f && !roots.some(c => c.id === f.cid)) REPLY = null;
    cm.replaceChildren(...roots.flatMap(c => { const rs = repliesTo(t, c); return [row(c, c, rs.length), ...rs.map(r => row(r, c, 0)), f && f.cid === c.id ? f.el : null]; }).filter(Boolean)); if (had && f.i.isConnected) f.i.focus();
    w.pins(); w.draw(); w.tick();
  } };
  CARDS.add(c);
}
/* ---- playlists ---- */
const lhref = (who, id) => `${BASE}/${WEB ? '' : who + '/'}list/${key(listsOf(who).get(id), id)}`;
const listArt = p => web(p.art) || (p.items.map(i => web(i.track.art)).find(Boolean) || '');
const sum = p => { const n = p.items.length; return `${n} song${n === 1 ? '' : 's'} · ${mmss(p.items.reduce((s, i) => s + i.track.ms, 0))}`; };
/* a row of playlists, newest first */
function shelf(v, whos) {
  const l = whos.flatMap(who => [...listsOf(who).values()].map(p => ({ who, p }))).filter(x => x.p.items.length || x.who === S.ship).sort((a, b) => b.p.at - a.p.at).slice(0, 30);
  if (l.length) v.append(h('div', { class: 'shelf' }, l.map(({ who, p }) => h('a', { class: 'plist', href: lhref(who, p.id) }, cover(who, { art: listArt(p) }), h('b', { class: 'ell' }, p.title), h('span', { class: 'ell dim' }, short(who) + ' · ' + p.items.length, tag(who, p))))));
}
const sameSong = (i, who, id) => i.who === who && i.track.id === id;
function addBtn(who, id) { return WEB ? null : h('button', { 'aria-label': 'Add to playlist', title: 'Add to playlist', onclick: () => askList(who, id) }, icon('plus')); }
function askList(who, id) {
  const i = h('input', { class: 'inp', placeholder: 'New playlist', maxLength: 100, 'aria-label': 'New playlist' });
  const add = async list => { if (await act({ do: 'list-add', list, ship: who, id })) toast('Added'); d.close(); };
  const d = h('dialog', { class: 'login', onclose: () => d.remove() }, h('form', { onsubmit: async e => { e.preventDefault(); const title = i.value.trim(); if (title && await act({ do: 'list-make', title })) add(act.id); } },
    [...S.lists.values()].sort((a, b) => b.at - a.at).map(p => { const has = p.items.some(x => sameSong(x, who, id)); return h('button', { class: 'btn pick', type: 'button', disabled: has, onclick: () => add(p.id) }, icon('list'), h('span', { class: 'grow ell' }, p.title), h('span', { class: 'mono' }, has ? 'added' : p.items.length)); }),
    h('div', { class: 'acts' }, i, h('button', { class: 'btn red' }, 'Create'))));
  d.addEventListener('click', e => { if (e.target === d) d.close(); });
  document.body.append(d); d.showModal(); if (!S.lists.size) i.focus();
}
function pageList(v, who, id) {
  const get = () => listsOf(who).get(id), p = get(), mine = who === S.ship, s = S.subs.get(who);
  if (!p) return v.append(none(!mine && (!s || s.status === 'wait') ? `Waiting for ${short(who)}.` : 'That playlist is gone.'));
  const q = () => ((get() || p).items).map(i => ({ who: i.who, id: i.track.id, t: i.track }));
  const set = items => act({ do: 'list-set', id, items: items.map(i => ({ ship: i.who, id: i.track.id })) });
  const setLevel = level => { const n = get().items.filter(i => i.who === S.ship && rank(i.track.level) < rank(level)).length; return act({ do: 'list-level', id, level, on: !!n && confirm(`${n} of your songs in it ${n === 1 ? 'is' : 'are'} more private than that. Set ${n === 1 ? 'it' : 'them'} to ${levelName(level)} too?`) }); };
  const shy = i => mine && reach(i) < rank(p.level);
  const move = (n, d) => { const l = [...get().items], [x] = l.splice(n, 1); l.splice(n + d, 0, x); set(l); };
  v.append(...[h('article', { class: 'big lst' }, cover(who, { art: listArt(p) }), h('div', {},
    h('div', { class: 'head' }, h('button', { class: 'play', 'aria-label': 'Play all', disabled: !p.items.length, onclick: () => playAll(q()) }, icon('play')), h('div', { class: 'grow' }, h('h2', {}, p.title), h('div', { class: 'by ell' }, h('a', { class: 'mono', href: href(who) }, short(who)), ' · ' + sum(p))), shareBtn(() => { const p = get(); return p && { title: p.title, by: `${short(who)} · ${sum(p)}`, art: listArt(p), path: lhref(who, id), level: p.level, who }; })),
    p.about ? h('p', { class: 'about' }, p.about) : null,
    mine ? h('div', { class: 'who links' }, levelMenu(p.level, setLevel), p.level === 'public' ? copyBtn('/shortwave/list/' + key(p, id)) : null, h('a', { class: 'btn', href: `${BASE}/edit-list/${id}` }, icon('pen'), 'Edit'), h('button', { class: 'btn', onclick: () => dropList(id) }, icon('x'), 'Delete')) : null,
    p.items.some(shy) ? h('p', { class: 'dim' }, 'Dimmed songs are more private than the playlist, so not everyone sees them.') : null)),
    !p.items.length ? none('Empty. Add songs with the + on any track.') : null,
    h('ol', { class: 'songs' }, p.items.map((i, n) => h('li', { class: 'song' + (shy(i) ? ' shy' : ''), 'data-song': `${i.who} ${i.track.id}` }, h('span', { class: 'mono dim n' }, String(n + 1)), playBtn(i.who, i.track.id, q), cover(i.who, i.track),
      h('div', { class: 'grow' }, h('a', { class: 'ell', href: WEB && i.who !== S.host ? null : href(i.who, i.track.id, i.track) }, i.track.title), h('span', { class: 'ell dim' }, i.track.artist ? i.track.artist + ' · ' : '', h('span', { class: 'mono' }, short(i.who)), tag(i.who, i.track))),
      h('span', { class: 'mono dim' }, mmss(i.track.ms)),
      mine ? h('span', { class: 'mv' }, h('button', { 'aria-label': 'Move up', disabled: !n, onclick: () => move(n, -1) }, icon('less')), h('button', { 'aria-label': 'Move down', disabled: n === p.items.length - 1, onclick: () => move(n, 1) }, icon('more')), h('button', { 'aria-label': 'Remove', onclick: () => set(get().items.filter(x => x !== get().items[n])) }, icon('x'))) : addBtn(i.who, i.track.id)))),
    p.hidden ? h('p', { class: 'dim' }, `${p.hidden} more not on the web.`) : null].filter(Boolean));
}
async function dropList(id) {
  const p = S.lists.get(id); if (!p || !confirm(`Delete “${p.title}”? The songs stay.`)) return;
  const f = S.files[id] || []; if (f.length) try { await s3Delete(await loadS3(), f); } catch { }
  if (await act({ do: 'list-delete', id })) { delete S.files[id]; nav(href(S.ship)); }
}
async function remove(id) {
  const t = S.mine.get(id); if (!t || !confirm(`Delete “${t.title}”, its comments, and its files in your bucket?`)) return;
  try { await s3Delete(await loadS3(), S.files[id] || []); } catch (e) { if (!confirm(`The bucket kept the files (${e.message}). Take the track down anyway?`)) return; }
  if (await act({ do: 'delete', id })) { delete S.files[id]; nav(href(S.ship)); }
}

/* ---- sharing ---- */
const DRAFTS = [];
const field = (d, k, ph, big) => h(big ? 'textarea' : 'input', { class: 'inp', placeholder: ph, 'aria-label': ph, value: d[k] || '', maxLength: big ? 1600 : 100, oninput: e => { d[k] = e.target.value; } });
function artPick(d) {
  const pick = h('input', { type: 'file', accept: 'image/*', hidden: true, onchange: async () => { const f = pick.files[0]; if (f) try { d.artBlob = await squareArt(f); show(); } catch (e) { toast(e.message); } } });
  const img = h('img', { alt: '', referrerPolicy: 'no-referrer' }), b = h('button', { class: 'art', type: 'button', 'aria-label': 'Album art', onclick: () => pick.click() }, h('span', { class: 'add' }, icon('image')));
  const show = () => { if (d.artBlob && d.urlOf !== d.artBlob) { if (d.url) URL.revokeObjectURL(d.url); d.url = URL.createObjectURL(d.urlOf = d.artBlob); } const s = d.url || web(d.art || ''); b.classList.toggle('has', !!s); if (s) { img.src = s; b.prepend(img); } };
  show(); return h('div', {}, b, pick);
}
async function addFiles(files) {
  for (const file of files) {
    const ext = (file.name.match(/\.(\w+)$/) || [])[1]?.toLowerCase();
    if (!['mp3', 'wav', 'm4a', 'ogg', 'flac'].includes(ext)) { toast(`${file.name} isn’t audio`); continue; }
    const d = { file, ext, no: 0, album: '', title: file.name.replace(/\.\w+$/, '').replace(/_/g, ' '), artist: localStorage.getItem('sw-artist') || '', about: '', peaks: '', ms: 0, state: 'read', p: 0 };
    DRAFTS.push(d); render();
    const tags = await readTags(file);
    if (tags.title) d.title = tags.title; if (tags.artist) d.artist = tags.artist; d.album = tags.album || ''; d.no = parseInt(tags.no) || 0;
    if (tags.art) d.artBlob = await squareArt(tags.art).catch(() => null);
    try { Object.assign(d, await analyse(file), { state: 'ready' }); } catch (e) { Object.assign(d, { state: 'bad', err: e.message }); }
    if (route()[0] === 'share') render();
  }
}
/* can anyone fetch it? other ships will play straight from this address */
const canPlay = url => new Promise(ok => { const a = new Audio(); a.preload = 'metadata'; const end = v => { clearTimeout(z); a.removeAttribute('src'); ok(v); }, z = setTimeout(() => end(false), 15000); a.onloadedmetadata = () => end(true); a.onerror = () => end(false); a.src = url; });
const slug = s => s.normalize('NFKD').replace(/\p{M}/gu, '').replace(/[^\w]+/g, '-').replace(/^-+|-+$/g, '').toLowerCase().slice(0, 60) || 'track';
const newKey = (title, ext) => `shortwave/${S.ship}/${Date.now().toString(36)}-${slug(title)}.${ext}`;
/* which playlist new tracks go in: '' none, a number, or 'new' with a name */
const INTO = { list: '', name: '' };
const shareLevel = () => { const l = localStorage.getItem('sw-level'); return rank(l) < 0 || (l === 'pals' && !S.web.pals) ? 'urbit' : l; };
const albumName = () => { const a = new Set(DRAFTS.map(d => d.album)); return a.size === 1 ? [...a][0] : ''; };
async function fileAway(id) {
  if (INTO.list === 'new') { const title = INTO.name.trim() || albumName() || 'Untitled'; if (!await act({ do: 'list-make', title, level: shareLevel() })) return; INTO.list = String(act.id); INTO.name = ''; }
  if (INTO.list) await act({ do: 'list-add', list: +INTO.list, ship: S.ship, id });
}
async function shareAll() {
  if (DRAFTS.some(d => !d.title.trim())) return toast('Every track needs a title');
  // by track number when they have them, else as they were dropped
  for (const d of DRAFTS.filter(d => d.state === 'ready').sort((a, b) => a.no - b.no)) { await share(d, true); if (d.err) return; }
  const l = INTO.list; Object.assign(INTO, { list: '', name: '' }); nav(l ? lhref(S.ship, l) : href(S.ship));
}
async function share(d, more) {
  if (!d.title.trim()) return toast('It needs a title');
  Object.assign(d, { state: 'up', p: 0, err: '', cors: false }); render();
  const put = [];
  try {
    const c = await loadS3(), at = newKey(d.title, d.ext), type = S3_TYPES[d.ext];
    const bar = p => { d.p = p; if (d.bar) d.bar.style.width = p * 100 + '%'; };
    put.push({ bucket: c.currentBucket, key: at }); await s3Put(c, at, d.file, type, bar);
    let art = '';
    if (d.artBlob) { const k = newKey(d.title, 'jpg'); put.push({ bucket: c.currentBucket, key: k }); await s3Put(c, k, d.artBlob, S3_TYPES.jpg); art = s3Public(c, k); }
    if (!await canPlay(s3Public(c, at))) throw new Error('The bucket took the file but won’t serve it publicly');
    if (!await act({ do: 'share', level: shareLevel(), title: d.title.trim(), artist: d.artist.trim(), about: d.about.trim(), audio: s3Public(c, at), art, type, size: d.file.size, ms: d.ms, peaks: d.peaks, files: put })) throw new Error('Your ship didn’t take it');
    localStorage.setItem('sw-artist', d.artist.trim()); const into = INTO.list; await fileAway(act.id);
    DRAFTS.splice(DRAFTS.indexOf(d), 1); if (DRAFTS.length) render();
    loadState().then(() => { if (more) return; if (route()[0] === 'share' && !DRAFTS.length) { const l = INTO.list; Object.assign(INTO, { list: '', name: '' }); nav(into ? lhref(S.ship, l) : href(S.ship)); } else render(); });
  } catch (e) {
    if (put.length && !e.cors) s3Delete(S3, put).catch(() => { }); // leave nothing behind
    Object.assign(d, { state: 'ready', err: e.message, cors: e.cors }); render();
  }
}
function pageShare(v) {
  if (!S3) { loadS3().then(render, () => v.replaceChildren(none('This ship has no %storage agent. It comes with Landscape.'))); return; }
  if (!s3Ready(S3)) return v.append(none(S3.service === 'presigned-url' ? 'Shortwave needs your own S3 bucket. Tlon-hosted storage isn’t supported.' : 'No S3 bucket on this ship. Add one in Landscape’s storage settings.', h('div', {}, h('button', { class: 'btn', onclick: () => { S3 = null; render(); } }, 'Check again'))));
  const pick = h('input', { type: 'file', multiple: true, hidden: true, accept: '.mp3,.wav,.m4a,.ogg,.flac', onchange: () => addFiles([...pick.files]) });
  v.append(h('button', { class: 'drop', onclick: () => pick.click() }, 'Drop mp3 or wav files, or choose them', h('div', { class: 'mono dim' }, S3.currentBucket)), pick);
  if (DRAFTS.length) {
    const name = h('input', { class: 'inp', placeholder: albumName() || 'Playlist name', value: INTO.name, maxLength: 100, 'aria-label': 'Playlist name', hidden: INTO.list !== 'new', oninput: () => { INTO.name = name.value; } });
    const sel = h('select', { class: 'inp', 'aria-label': 'Playlist', onchange: () => { INTO.list = sel.value; name.hidden = INTO.list !== 'new'; } }, [['', 'No playlist'], ['new', albumName() ? `New: ${albumName()}` : 'New playlist'], ...[...S.lists.values()].map(p => [String(p.id), p.title])].map(([k, t]) => h('option', { value: k, selected: k === INTO.list }, t)));
    v.append(h('div', { class: 'into' }, levelMenu(shareLevel(), l => localStorage.setItem('sw-level', l)), sel, name, h('span', { class: 'grow' }), DRAFTS.length > 1 ? h('button', { class: 'btn red', disabled: DRAFTS.some(d => d.state === 'up' || d.state === 'read'), onclick: shareAll }, `Share all ${DRAFTS.length}`) : null));
  }
  for (const d of DRAFTS) {
    const w = wave(() => d, { flat: true }), busy = d.state === 'up'; d.bar = h('i', { style: `width:${d.p * 100}%` });
    v.append(h('div', { class: 'draft' }, artPick(d), h('fieldset', { class: 'f', style: 'border:0;padding:0;margin:0;min-width:0', disabled: busy },
      h('div', { class: 'two' }, field(d, 'title', 'Title'), field(d, 'artist', 'Artist')), field(d, 'about', 'About', true), w.el,
      h('div', { class: 'acts' }, h('span', { class: 'mono dim' }, bytes(d.file.size)), busy ? h('span', { class: 'meter' }, d.bar) : h('span', { class: 'grow bad' }, d.state === 'read' ? h('span', { class: 'dim' }, 'Reading…') : d.err || ''),
        d.cors ? h('button', { class: 'btn', onclick: () => navigator.clipboard.writeText(corsRule()).then(() => toast('Copied. Paste it into the bucket’s CORS settings.'), () => prompt('CORS rule', corsRule())) }, 'Copy CORS rule') : null,
        busy ? null : h('button', { class: 'btn', onclick: () => { DRAFTS.splice(DRAFTS.indexOf(d), 1); render(); } }, 'Discard'), h('button', { class: 'btn red', disabled: d.state !== 'ready', onclick: () => share(d) }, busy ? 'Sharing…' : 'Share')))));
  }
}
let EDIT = null;
function pageEdit(v, id) {
  const t = S.mine.get(id); if (!t) return v.append(none('That track is gone.'));
  if (!EDIT || EDIT.id !== id) EDIT = { id, title: t.title, artist: t.artist, about: t.about, art: t.art };
  const d = EDIT, save = h('button', { class: 'btn red', onclick: async () => {
    if (!d.title.trim()) return toast('It needs a title');
    save.disabled = true;
    try {
      let art = d.art, files = S.files[id] || [], old = [];
      if (d.artBlob) { const c = await loadS3(), k = newKey(d.title, 'jpg'); await s3Put(c, k, d.artBlob, S3_TYPES.jpg); art = s3Public(c, k); old = files.slice(1); files = [...files.slice(0, 1), { bucket: c.currentBucket, key: k }]; }
      if (await act({ do: 'edit', id, title: d.title.trim(), artist: d.artist.trim(), about: d.about.trim(), art, files })) { S.files[id] = files; EDIT = null; if (old.length) s3Delete(S3, old).catch(() => { }); nav(href(S.ship, id)); }
    } catch (e) { toast(e.message); }
    save.disabled = false;
  } }, 'Save');
  v.append(h('div', { class: 'draft' }, artPick(d), h('div', { class: 'f' }, h('div', { class: 'two' }, field(d, 'title', 'Title'), field(d, 'artist', 'Artist')), field(d, 'about', 'About', true), h('div', { class: 'acts' }, h('span', { class: 'grow' }), h('a', { class: 'btn', href: href(S.ship, id), onclick: () => { EDIT = null; } }, 'Cancel'), save))));
}
let EDITL = null;
function pageEditList(v, id) {
  const p = S.lists.get(id); if (!p) return v.append(none('That playlist is gone.'));
  if (!EDITL || EDITL.id !== id) EDITL = { id, title: p.title, about: p.about, art: p.art };
  const d = EDITL, save = h('button', { class: 'btn red', onclick: async () => {
    if (!d.title.trim()) return toast('It needs a title');
    save.disabled = true;
    try {
      let art = d.art, files = S.files[id] || [], old = [];
      if (d.artBlob) { const c = await loadS3(), k = newKey(d.title, 'jpg'); await s3Put(c, k, d.artBlob, S3_TYPES.jpg); art = s3Public(c, k); old = files; files = [{ bucket: c.currentBucket, key: k }]; }
      if (await act({ do: 'list-edit', id, title: d.title.trim(), about: d.about.trim(), art, files })) { S.files[id] = files; EDITL = null; if (old.length) s3Delete(S3, old).catch(() => { }); nav(lhref(S.ship, id)); }
    } catch (e) { toast(e.message); }
    save.disabled = false;
  } }, 'Save');
  v.append(h('div', { class: 'draft' }, artPick(d), h('div', { class: 'f' }, field(d, 'title', 'Title'), field(d, 'about', 'About', true), h('div', { class: 'acts' }, h('span', { class: 'grow' }), h('a', { class: 'btn', href: lhref(S.ship, id), onclick: () => { EDITL = null; } }, 'Cancel'), save))));
}
for (const e of ['dragover', 'dragleave', 'drop']) addEventListener(e, x => {
  if (WEB || ![...x.dataTransfer?.types || []].includes('Files')) return;
  x.preventDefault(); document.body.classList.toggle('over', e === 'dragover');
  if (e === 'drop') { const f = [...x.dataTransfer.files]; if (route()[0] !== 'share') nav(BASE + '/share'); addFiles(f); }
});

/* ---- the set ---- */
/* every ship has its own place on the band, 2.3 to 26.1 MHz */
const freq = p => { let n = 2166136261; for (const c of p) n = Math.imul(n ^ c.charCodeAt(0), 16777619) >>> 0; return (2.3 + n % 4760 * .005).toFixed(3); };
let lastSet = '';
function drawWebSet() {
  if (lastSet === (lastSet = S.host + S.me)) return;
  $('#set').replaceChildren(h('div', { class: 'face' }, h('a', { class: 'brand', href: href(S.host) }, 'Shortwave'), h('div', { class: 'dial' }, h('div', { class: 'scale' }, h('a', { class: 'stn on', href: href(S.host), title: S.host }, h('b', {}, freq(S.host)), h('span', { class: 'ell' }, short(S.host))), h('i', { class: 'needle', style: 'left:3px' }))),
    h('div', { class: 'knobs' }, S.me ? h('span', { class: 'mono', title: S.me }, short(S.me)) : h('button', { class: 'btn', onclick: askLogin }, 'Log in'))));
}
function drawSet() {
  if (WEB) return drawWebSet();
  const [a] = route(), at = a.startsWith('~') ? a : a === '' ? '' : null;
  const stns = [S.ship, ...[...S.subs].filter(([p, s]) => s.follow || p === at).map(([p]) => p)].sort((x, y) => freq(x) - freq(y)), key = JSON.stringify([at, stns.map(p => [p, S.subs.get(p)?.status])]);
  if (key !== lastSet) {
    lastSet = key; let set = $('.scale');
    if (!set) {
      const i = h('input', { class: 'inp mono tuner', placeholder: '~ship', autocomplete: 'off', autocapitalize: 'off', 'aria-label': 'Tune to a ship' });
      $('#set').append(h('div', { class: 'face' }, h('a', { class: 'brand', href: BASE }, 'Shortwave'), h('nav', { class: 'dial', 'aria-label': 'Stations' }, set = h('div', { class: 'scale' })),
        h('div', { class: 'knobs' }, h('form', { onsubmit: e => { e.preventDefault(); const p = '~' + i.value.trim().toLowerCase().replace(/^~/, ''); if (!isShip(p)) return toast('That isn’t a ship'); i.value = ''; i.blur(); nav(href(p)); } }, i), h('a', { class: 'btn sq', href: BASE + '/people', 'aria-label': 'People', title: 'People' }, icon('people')), h('a', { class: 'btn sq red', href: BASE + '/share', 'aria-label': 'Share a track', title: 'Share a track' }, icon('up')))));
    }
    const nd = $('.needle') || h('i', { class: 'needle' });
    const stn = (p, top, sub) => h('a', { class: `stn ${S.subs.get(p)?.status || ''}${at === p ? ' on' : ''}`, href: p ? href(p) : BASE, title: p || 'Everyone', 'aria-current': at === p ? 'page' : null }, h('b', {}, top), h('span', { class: 'ell' }, sub));
    set.replaceChildren(stn('', 'ALL', 'following'), ...stns.map(p => stn(p, freq(p), short(p))), nd);
  }
  placeNeedle();
}
function placeNeedle() { const on = $('.stn.on'), nd = $('.needle'); if (!nd) return; nd.hidden = !on; if (on) { nd.style.transform = `translateX(${on.offsetLeft + 3}px)`; const d = $('.dial'); if (on.offsetLeft < d.scrollLeft || on.offsetLeft + on.offsetWidth > d.scrollLeft + d.clientWidth) d.scrollLeft = on.offsetLeft - 20; } }
addEventListener('resize', placeNeedle);
let deckWave = null;
function drawDeck() {
  media();
  const d = $('#deck'), t = now(); d.hidden = !t; if (deckWave) { WAVES.delete(deckWave); sizes.unobserve(deckWave.el); deckWave = null; }
  if (!t) return d.replaceChildren();
  const { who, id } = P; deckWave = wave(now, { who, id, flat: true });
  d.replaceChildren(h('div', { class: 'deck' }, h('button', { class: 'k', 'aria-label': 'Previous', disabled: !canStep(-1), onclick: () => step(-1) }, icon('prev')), playBtn(who, id), h('button', { class: 'k', 'aria-label': 'Next', onclick: () => step(1) }, icon('next')),
    h('a', { href: href(who, id, t), tabIndex: -1 }, cover(who, t)), h('div', { class: 'meta' }, h('a', { class: 'ell', href: href(who, id, t) }, t.title), h('span', { class: 'ell dim' }, t.artist || short(who))), deckWave.el,
    h('input', { type: 'range', min: 0, max: 1, step: .02, value: A.volume, 'aria-label': 'Volume', oninput: e => { A.volume = +e.target.value; localStorage.setItem('sw-vol', A.volume); } })));
  tick();
}
addEventListener('keydown', e => {
  if (e.target.closest('input,textarea,button,a') || e.metaKey || e.ctrlKey || e.altKey || !P.id) return;
  if (e.key === ' ') { e.preventDefault(); A.paused ? A.play() : A.pause(); }
  if (e.key === 'ArrowRight') A.currentTime += 5; if (e.key === 'ArrowLeft') A.currentTime -= 5;
});

/* ---- inside Vantage ----
   a desktop for urbit that runs apps in windows. it shows what's playing, moves us
   between pages and sends songs to people (its docs/APPS.md) */
let IN = [];
const vtell = m => { if (!WEB && parent !== window) parent.postMessage(m, location.origin); };
function media() {
  if (!IN.includes('media')) return; const t = now(), { who, id } = P;
  vtell({ vantage: 'media', media: t && { title: t.title, by: t.artist || short(who), art: web(t.art), path: href(who, id, t), playing: !A.paused, at: A.currentTime, len: len(t) / 1000, prev: canStep(-1), next: canStep(1) } });
}
for (const e of ['play', 'pause', 'seeked', 'loadedmetadata']) A.addEventListener(e, media);
addEventListener('message', e => {
  if (WEB || e.source !== parent || parent === window || e.origin !== location.origin || !e.data) return;
  const m = e.data;
  if (m.vantage === 'app') { IN = m.can || []; media(); if (S.ship) render(); }
  if (m.vantage === 'go' && String(m.path).startsWith(BASE + '/')) nav(m.path);
  if (m.vantage === 'media' && P.id) ({ play: () => play(P.who, P.id), pause: () => A.pause(), next: () => step(1), prev: () => step(-1), seek: () => { A.currentTime = m.at; } }[m.do] || (() => { }))();
});
/* .get: what it is now. private things stay put */
function shareBtn(get) {
  const x = get(); if (!IN.includes('share') || !x || x.level === 'private') return null;
  return h('button', { 'aria-label': 'Send to someone', title: 'Send to someone', onclick: () => { const { level, who, ...m } = get() || x; vtell({ vantage: 'share', ...m, note: level === 'pals' ? `Only ${who === S.ship ? 'your' : short(who) + '’s'} pals can open this` : '' }); } }, icon('send'));
}

/* ---- where we are ---- */
const route = () => {
  const r = location.pathname.slice(BASE.length).split('/').filter(Boolean).map(x => { try { return decodeURIComponent(x); } catch { return x; } });
  return WEB ? [S.host, ...r] : !r.length || (r[0].startsWith('~') && !isShip(r[0])) ? [''] : r;
};
/* which thing an address means. if it's renamed while we look at it, stay, and mend the address */
let seen = {};
function idOf(all, k, link) {
  let x = [...all.values()].find(x => x.slug === k) || (/^\d+$/.test(k) && all.get(+k)) || (seen.path === location.pathname && all.get(seen.id)); if (!x) return 0;
  const to = link(x.id); if (to && to !== location.pathname) history.replaceState(null, '', to);
  seen = { path: location.pathname, id: x.id }; return x.id;
}
const go = () => WEB ? loadState().catch(() => { }).then(render) : render();
function nav(to) { if (to !== location.pathname) history.pushState(null, '', to); go(); }
/* addresses used to be #/~ship/12 */
function unhash() { if (!WEB && location.hash.startsWith('#/')) history.replaceState(null, '', BASE + location.hash.slice(1).replace(/\/$/, '')); }
/* looks at a ship are dropped when we look at another, maybe from another window.
   ask again once if that happens here; more and two windows would fight over it */
let lastAt = null, tries = 0;
function render() {
  const [a, b, c] = route(), v = $('#view'), tid = b && b !== 'list' && a.startsWith('~') ? idOf(tracksOf(a), b, id => href(a, id)) : 0, lid = b === 'list' && c ? idOf(listsOf(a), c, id => lhref(a, id)) : 0, spot = tid || lid ? `${a} ${tid || lid}` : location.pathname, moved = spot !== lastAt;
  // an update arriving mid-sentence shouldn't eat the sentence
  const f = document.activeElement, typed = !moved && f && f.matches('.foot input.inp') ? { n: [...document.querySelectorAll('.foot input.inp')].indexOf(f), v: f.value } : null;
  if (!moved && a === 'share' && f && f.matches('.draft .inp')) { clearTimeout(render.z); render.z = setTimeout(render, 700); return drawSet(); }
  lastAt = spot; const y = scrollY;
  CARDS.clear(); for (const w of WAVES) if (w !== deckWave) { WAVES.delete(w); sizes.unobserve(w.el); }
  v.replaceChildren(); drawSet();
  if (moved) tries = 2;
  if (a.startsWith('~') && a !== S.ship && !S.subs.has(a) && tries) { tries--; act({ do: 'peek', ship: a }); }
  if (a === 'share') pageShare(v); else if (a === 'people') pagePeople(v); else if (a === 'edit') pageEdit(v, +b); else if (a === 'edit-list') pageEditList(v, +b); else if (b === 'list') pageList(v, a, lid); else if (a.startsWith('~')) b ? pageTrack(v, a, tid) : pageShip(v, a); else pageFeed(v);
  for (const c of CARDS) c.fill();
  for (const w of WAVES) w.draw();
  scrollTo(0, moved ? 0 : y); tick();
  if (typed) { const i = document.querySelectorAll('.foot input.inp')[typed.n]; if (i) { i.value = typed.v; i.focus(); } }
}
addEventListener('hashchange', () => { unhash(); render(); });
addEventListener('popstate', go);
// move between pages without stopping the music
addEventListener('click', e => { const a = e.target.closest && e.target.closest(`a[href^="${BASE}"]`); if (!a || e.defaultPrevented || e.button || e.metaKey || e.ctrlKey || e.shiftKey) return; e.preventDefault(); nav(a.pathname); });
if (WEB) {
  new BroadcastChannel('shortwave').onmessage = () => loadState().then(render);
  setInterval(() => { if (!document.hidden) refresh(); }, 30000);
}
unhash(); vtell({ vantage: 'app', can: ['go'] });
loadState().then(() => { render(); if (!WEB) listen(); }).catch(() => $('#view').append(none('Your ship isn’t answering.')));
