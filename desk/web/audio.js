/* reading an audio file before it's uploaded: waveform, length, tags, cover */
'use strict';
const BARS = 400;

/* loudness per bar, as two hex digits each. decoding at 8 kHz keeps an hour-long
   mix from filling memory */
async function analyse(file) {
  const C = window.OfflineAudioContext || window.webkitOfflineAudioContext;
  let buf;
  try { buf = await new C(1, 1, 8000).decodeAudioData(await file.arrayBuffer()); } catch { throw new Error('This browser can’t play that file'); }
  const n = buf.length, step = n / BARS, out = new Float32Array(BARS);
  for (let c = 0; c < buf.numberOfChannels; c++) {
    const d = buf.getChannelData(c);
    for (let i = 0; i < BARS; i++) {
      const a = Math.floor(i * step), z = Math.max(a + 1, Math.floor((i + 1) * step));
      let sum = 0, top = 0;
      for (let j = a; j < z && j < n; j++) { const v = Math.abs(d[j]); sum += v * v; if (v > top) top = v; }
      out[i] = Math.max(out[i], Math.sqrt(sum / (z - a)) * .7 + top * .3); // rms alone hides the beats, peak alone is a brick
    }
  }
  const max = Math.max(...out) || 1;
  return { ms: Math.round(buf.duration * 1000), peaks: [...out].map(v => Math.round(v / max * 255).toString(16).padStart(2, '0')).join('') };
}
const unpeak = s => { const o = []; for (let i = 0; i + 1 < s.length; i += 2) o.push((parseInt(s.slice(i, i + 2), 16) || 0) / 255); return o; };

/* title, artist, album, track number and cover out of an mp3's id3v2 tag (wavs sometimes carry
   one too, in an "id3 " chunk) */
async function readTags(file) {
  const none = {};
  try {
    let at = 0;
    const head = new Uint8Array(await file.slice(0, 12).arrayBuffer()), word = (b, i, n) => String.fromCharCode(...b.subarray(i, i + n));
    if (word(head, 0, 4) === 'RIFF') {
      for (at = 12; ; ) {
        const b = new Uint8Array(await file.slice(at, at + 8).arrayBuffer());
        if (b.length < 8) return none;
        const len = new DataView(b.buffer).getUint32(4, true);
        if (/^id3 $/i.test(word(b, 0, 4))) { at += 8; break; }
        at += 8 + len + (len & 1);
      }
    }
    const h = new Uint8Array(await file.slice(at, at + 10).arrayBuffer());
    if (word(h, 0, 3) !== 'ID3') return none;
    const safe = (b, i) => (b[i] & 127) << 21 | (b[i + 1] & 127) << 14 | (b[i + 2] & 127) << 7 | b[i + 3] & 127;
    const v = h[3], size = safe(h, 6);
    let b = new Uint8Array(await file.slice(at + 10, at + 10 + size).arrayBuffer());
    const unsync = x => { const o = new Uint8Array(x.length); let n = 0; for (let i = 0; i < x.length; i++) { o[n++] = x[i]; if (x[i] === 255 && x[i + 1] === 0) i++; } return o.subarray(0, n); };
    if (h[5] & 128 && v < 4) b = unsync(b);
    const v2 = v === 2, idn = v2 ? 3 : 4, hdr = v2 ? 6 : 10, out = {};
    const text = (enc, x) => new TextDecoder(['windows-1252', 'utf-16', 'utf-16be', 'utf-8'][enc] || 'utf-8').decode(x).split('\0')[0].trim();
    const end = (x, i, enc) => { // past the terminator of a string starting at i
      if (enc === 1 || enc === 2) { while (i + 1 < x.length && (x[i] || x[i + 1])) i += 2; return i + 2; }
      while (i < x.length && x[i]) i++; return i + 1;
    };
    let i = 0;
    if (h[5] & 64 && !v2) { const n = v === 4 ? safe(b, 0) : new DataView(b.buffer, b.byteOffset).getUint32(0) + 4; i = n; }
    while (i + hdr < b.length && b[i]) {
      const id = word(b, i, idn);
      const n = v2 ? b[i + 3] << 16 | b[i + 4] << 8 | b[i + 5] : v === 4 ? safe(b, i + 4) : (b[i + 4] << 24 | b[i + 5] << 16 | b[i + 6] << 8 | b[i + 7]) >>> 0;
      let d = b.subarray(i + hdr, i + hdr + n);
      if (v === 4) { const fl = b[i + 9]; if (fl & 2) d = unsync(d); if (fl & 1) d = d.subarray(4); }
      i += hdr + n;
      if (!n) continue;
      const k = { TIT2: 'title', TT2: 'title', TPE1: 'artist', TP1: 'artist', TALB: 'album', TAL: 'album', TRCK: 'no', TRK: 'no' }[id];
      if (k) out[k] = text(d[0], d.subarray(1));
      else if ((id === 'APIC' || id === 'PIC') && !out.art) {
        let j = v2 ? 4 : end(d, 1, 0);
        const mime = v2 ? 'image/' + word(d, 1, 3).toLowerCase().replace('jpg', 'jpeg') : text(0, d.subarray(1, j));
        j = end(d, j + 1, d[0]);
        out.art = new Blob([d.slice(j)], { type: mime.includes('/') ? mime : 'image/' + mime });
      }
    }
    return out;
  } catch { return none; }
}

/* any picture, as a square jpeg small enough for a phone */
async function squareArt(blob, side = 1000) {
  const url = URL.createObjectURL(blob);
  try {
    const im = new Image(); im.src = url; await im.decode();
    const m = Math.min(im.naturalWidth, im.naturalHeight), s = Math.min(side, m), c = document.createElement('canvas');
    c.width = c.height = s;
    const x = c.getContext('2d'); x.fillStyle = '#fff'; x.fillRect(0, 0, s, s);
    x.drawImage(im, (im.naturalWidth - m) / 2, (im.naturalHeight - m) / 2, m, m, 0, 0, s, s);
    return await new Promise((ok, no) => c.toBlob(b => b ? ok(b) : no(new Error('no blob')), 'image/jpeg', .88));
  } catch { throw new Error('That picture won’t open'); } finally { URL.revokeObjectURL(url); }
}
