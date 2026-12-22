/* the S3 bucket %storage holds the keys to, the same one Tlon uploads to. urls are
   signed here (from %vantage's storage.js); uploads go straight up from the page,
   deletes go through the ship */
'use strict';
const S3K = (() => { const k = [], r = []; for (let n = 2; k.length < 64; n++) { let p = true; for (let i = 2; i * i <= n; i++) if (n % i === 0) { p = false; break; } if (p) { const f = x => (x - Math.floor(x)) * 2 ** 32 | 0; if (r.length < 8) r.push(f(Math.sqrt(n))); k.push(f(Math.cbrt(n))); } } return { k, r }; })();
const utf8 = s => new TextEncoder().encode(s);
function sha256(m) {
  if (typeof m === 'string') m = utf8(m);
  const n = m.length, b = new Uint8Array(((n + 8 >> 6) + 1) * 64), v = new DataView(b.buffer), H = [...S3K.r], w = new Int32Array(64), ro = (x, c) => x >>> c | x << 32 - c;
  b.set(m); b[n] = 128; v.setUint32(b.length - 4, n * 8); v.setUint32(b.length - 8, n / 2 ** 29);
  for (let o = 0; o < b.length; o += 64) {
    let [a, B, c, d, e, f, g, h2] = H;
    for (let i = 0; i < 64; i++) {
      w[i] = i < 16 ? v.getInt32(o + i * 4) : (ro(w[i - 2], 17) ^ ro(w[i - 2], 19) ^ w[i - 2] >>> 10) + w[i - 7] + (ro(w[i - 15], 7) ^ ro(w[i - 15], 18) ^ w[i - 15] >>> 3) + w[i - 16] | 0;
      const t1 = h2 + (ro(e, 6) ^ ro(e, 11) ^ ro(e, 25)) + (e & f ^ ~e & g) + S3K.k[i] + w[i] | 0, t2 = (ro(a, 2) ^ ro(a, 13) ^ ro(a, 22)) + (a & B ^ a & c ^ B & c) | 0;
      h2 = g; g = f; f = e; e = d + t1 | 0; d = c; c = B; B = a; a = t1 + t2 | 0;
    }
    [a, B, c, d, e, f, g, h2].forEach((x, i) => { H[i] = H[i] + x | 0; });
  }
  const out = new Uint8Array(32), ov = new DataView(out.buffer); H.forEach((x, i) => ov.setInt32(i * 4, x)); return out;
}
const hex = b => [...b].map(x => x.toString(16).padStart(2, '0')).join('');
function hmac(key, msg) {
  if (typeof key === 'string') key = utf8(key); if (typeof msg === 'string') msg = utf8(msg);
  if (key.length > 64) key = sha256(key);
  const k = new Uint8Array(64); k.set(key);
  const cat = (a, b) => { const c = new Uint8Array(a.length + b.length); c.set(a); c.set(b, a.length); return c; };
  return sha256(cat(k.map(x => x ^ 0x5c), sha256(cat(k.map(x => x ^ 0x36), msg))));
}
const enc3 = s => encodeURIComponent(s).replace(/[!'()*]/g, c => '%' + c.charCodeAt(0).toString(16).toUpperCase());
const s3Base = endpoint => new URL(/^https?:\/\//.test(endpoint) ? endpoint : 'https://' + endpoint);
/* a presigned url (AWS signature v4, path style) */
function presign(cfg, method, { bucket = cfg.currentBucket, key = '', query = {}, expires = 3600, at = new Date() } = {}) {
  const u = s3Base(cfg.endpoint), region = cfg.region || 'us-east-1';
  const amz = at.toISOString().replace(/[-:]|\.\d+/g, ''), day = amz.slice(0, 8), scope = `${day}/${region}/s3/aws4_request`;
  const path = u.pathname.replace(/\/+$/, '') + (bucket ? '/' + enc3(bucket) : '') + '/' + key.split('/').map(enc3).join('/');
  const all = { ...query, 'X-Amz-Algorithm': 'AWS4-HMAC-SHA256', 'X-Amz-Credential': `${cfg.accessKeyId}/${scope}`, 'X-Amz-Date': amz, 'X-Amz-Expires': expires, 'X-Amz-SignedHeaders': 'host' };
  const qs = Object.keys(all).map(k => [enc3(k), enc3(all[k])]).sort((a, b) => a[0] < b[0] ? -1 : 1).map(x => x.join('=')).join('&');
  const canon = [method, path, qs, 'host:' + u.host, '', 'host', 'UNSIGNED-PAYLOAD'].join('\n');
  const sign = ['AWS4-HMAC-SHA256', amz, scope, hex(sha256(canon))].join('\n');
  const sig = hex(hmac(['s3', 'aws4_request'].reduce((k, x) => hmac(k, x), hmac(hmac('AWS4' + cfg.secretAccessKey, day), region)), sign));
  return `${u.origin}${path}?${qs}&X-Amz-Signature=${sig}`;
}
async function loadS3() {
  const [c, k] = await Promise.all([scry('storage', '/configuration'), scry('storage', '/credentials')]);
  return { ...c['storage-update'].configuration, ...k['storage-update'].credentials };
}
const s3Ready = c => !!(c.endpoint && c.accessKeyId && c.secretAccessKey && c.currentBucket);
const s3Public = (c, key) => { const p = key.split('/').map(enc3).join('/'); return c.publicUrlBase ? new URL(p, c.publicUrlBase.replace(/\/*$/, '/')).href : s3Base(c.endpoint).href.replace(/\/$/, '') + '/' + enc3(c.currentBucket) + '/' + p; };
const S3_TYPES = { mp3: 'audio/mpeg', wav: 'audio/wav', m4a: 'audio/mp4', ogg: 'audio/ogg', flac: 'audio/flac', jpg: 'image/jpeg' };
function s3Put(c, key, blob, type, onp = () => {}) {
  const DO = s3Base(c.endpoint).hostname.endsWith('.digitaloceanspaces.com');
  const go = acl => new Promise((ok, no) => {
    const x = new XMLHttpRequest();
    x.open('PUT', presign(c, 'PUT', { key, query: acl ? { 'x-amz-acl': 'public-read' } : {} }));
    x.setRequestHeader('Content-Type', type);
    if (acl && DO) x.setRequestHeader('x-amz-acl', 'public-read');
    x.upload.onprogress = e => e.lengthComputable && onp(e.loaded / e.total);
    x.onload = () => ok(x.status);
    x.onerror = () => { const e = new Error('The bucket refuses uploads from this page'); e.cors = true; no(e); };
    x.send(blob);
  });
  // some buckets refuse per-file permissions
  return go(true).then(s => s === 400 ? go(false) : s).then(s => { if (s < 200 || s > 299) throw new Error('The bucket said http ' + s); });
}
/* files: [{bucket, key}] */
async function s3Delete(c, files) {
  for (const f of files) {
    const r = await api('delete', { url: presign(c, 'DELETE', { bucket: f.bucket, key: f.key }) });
    if (!r.ok && r.status !== 404) throw new Error('http ' + r.status);
  }
}
const corsRule = () => JSON.stringify([{ AllowedOrigins: [location.origin], AllowedMethods: ['GET', 'PUT', 'HEAD'], AllowedHeaders: ['*'], ExposeHeaders: ['ETag'], MaxAgeSeconds: 3600 }], null, 2);
