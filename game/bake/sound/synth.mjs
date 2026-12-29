// A small synthesizer: instruments return mono buffers, a Mix places them on a loop that wraps around, so every track repeats without a seam.
import fs from 'node:fs';
export const SR = 24000, TAU = Math.PI * 2;
let seed = 9; export const rnd = () => (seed = (seed * 1664525 + 1013904223) >>> 0) / 4294967296, reseed = n => { seed = n >>> 0 }, ns = () => rnd() * 2 - 1;
const buf = s => new Float32Array(Math.max(1, Math.ceil(s * SR)));
export const hz = m => 440 * 2 ** ((m - 69) / 12);
const blep = (t, dt) => t < dt ? (t /= dt, t + t - t * t - 1) : t > 1 - dt ? (t = (t - 1) / dt, t * t + t + t + 1) : 0;
/** one voice of oscillators through a filter: w saw|square|sine|tri|organ, det detune in cents, a d s r, cut and env of the low pass, res, drive, vib depth, noise */
export function voice(f, dur, o = {}) {
  const { w = 'saw', det = [0], a = .005, d = .1, s = .7, r = .08, cut = 3000, env = 0, ed = .15, res = .2, drive = 0, vib = 0, vr = 5.2, noise = 0, slide = 0, hp = 0 } = o;
  const b = buf(dur + r), ph = det.map(() => rnd()), k = 1 / det.length; let lo = 0, bd = 0, h1 = 0;
  for (let i = 0; i < b.length; i++) {
    const t = i / SR; let x = 0; const v = vib ? 1 + vib * Math.min(1, t * 3) * Math.sin(TAU * vr * t) : 1, sl = slide ? 2 ** (slide * Math.exp(-t * 30) / 12) : 1;
    for (let j = 0; j < det.length; j++) {
      const dt = f * v * sl * 2 ** (det[j] / 1200) / SR; let p = ph[j] += dt; if (p >= 1) p = ph[j] -= 1;
      x += w === 'saw' ? 2 * p - 1 - blep(p, dt) : w === 'square' ? (p < .5 ? 1 : -1) + blep(p, dt) - blep((p + .5) % 1, dt) : w === 'tri' ? 4 * Math.abs(p - .5) - 1
        : w === 'organ' ? .5 * Math.sin(TAU * p) + .3 * Math.sin(2 * TAU * p) + .16 * Math.sin(3 * TAU * p) + .12 * Math.sin(4 * TAU * p) + .07 * Math.sin(6 * TAU * p) : Math.sin(TAU * p);
    }
    x = x * k + noise * ns();
    const e = t < a ? t / a : t < a + d ? 1 - (1 - s) * (t - a) / d : s, g = t > dur ? e * Math.max(0, 1 - (t - dur) / r) ** 2 : e;
    const c = Math.min(.9, 2 * Math.sin(Math.PI * Math.min(cut + env * Math.exp(-t / ed), SR * .22) / SR)); lo += c * bd; const hi = x - lo - (1.6 - 1.4 * res) * bd; bd += c * hi; x = lo;
    if (drive) x = Math.tanh(x * (1 + drive * 4)) / Math.tanh(1 + drive * 2);
    if (hp) { h1 += (x - h1) * hp; x -= h1 }
    b[i] = x * g;
  }
  return b;
}
/** plucked string; damp 0 rings, 1 is muted */
export function pluck(f, dur, { damp = .3, bright = .6, drive = 0 } = {}) {
  const b = buf(dur + .05), n = SR / f, N = Math.floor(n), fr = n - N, l = new Float32Array(N + 2); let q = 0;
  for (let i = 0; i < N + 2; i++) { q += (ns() - q) * bright; l[i] = q }
  const loss = .998 - damp * .06, L = N + 1; let last = 0, p = 0;
  for (let i = 0; i < b.length; i++) { const x = l[p] * (1 - fr) + l[(p + L - 1) % L] * fr, y = (x * (.55 + .2 * bright) + last * (.45 - .2 * bright)) * loss; last = x; l[p] = y; p = (p + 1) % L; b[i] = drive ? Math.tanh(y * (1 + drive * 6)) * .7 : y; const e = b.length - i; if (e < 400) b[i] *= e / 400 }
  return b;
}
export function fm(f, dur, { ratio = 1, index = 2, dec = .5, id = .2, r2 = 0, i2 = 0 } = {}) {
  const b = buf(dur); for (let i = 0; i < b.length; i++) { const t = i / SR, e = Math.exp(-t / dec) * Math.min(1, t * 400) * Math.min(1, (dur - t) * 30); b[i] = e * Math.sin(TAU * f * t + index * Math.exp(-t / id) * Math.sin(TAU * f * ratio * t) + i2 * Math.exp(-t / .04) * Math.sin(TAU * f * r2 * t)) } return b;
}
export const rhodes = (f, d) => fm(f, d, { ratio: 1, index: 1.3, dec: .9, id: .5, r2: 7, i2: .5 });
export const bell = (f, d = 2.2) => fm(f, d, { ratio: 3.51, index: 2.2, dec: .8, id: .5 });
/** two formants over detuned saws: aah */
export function choir(f, dur, o = {}) {
  const x = voice(f, dur, { det: [-14, -5, 4, 13], a: .25, d: .2, s: .9, r: .5, cut: 4500, vib: .004, vr: 4.6, ...o }), y = new Float32Array(x.length);
  for (const [c, g, q] of [[620, 1, .1], [1080, .6, .09], [2500, .18, .08]]) { const w = 2 * Math.sin(Math.PI * c / SR); let lo = 0, bd = 0; for (let i = 0; i < x.length; i++) { lo += w * bd; bd += w * (x[i] - lo - q * 2 * bd); y[i] += bd * g * .55 } }
  return y;
}
// ---- drums and noises
export const sweep = (d, f0, f1, k, { n = 0, cut = .5, dec = 8, dr = 0, a = 0 } = {}) => { const b = buf(d); let p = 0, q = 0; for (let i = 0; i < b.length; i++) { const t = i / SR; p += (f1 + (f0 - f1) * Math.exp(-t * k)) / SR; q += (ns() - q) * cut; let x = Math.sin(TAU * p) * (1 - n) + q * n; if (dr) x = Math.tanh(x * (1 + dr)); b[i] = x * Math.exp(-t * dec) * (a ? Math.min(1, t / a) : 1) * Math.min(1, (d - t) * 60) } return b };
export const hiss = (d, dec, hp = .5, { lp = 1, a = 0 } = {}) => { const b = buf(d); let h = 0, l = 0; for (let i = 0; i < b.length; i++) { const t = i / SR, x = ns(); h += (x - h) * hp; l += (x - h - l) * lp; b[i] = l * Math.exp(-t * dec) * (a ? Math.min(1, t / a) : 1) * Math.min(1, (d - t) * 80) } return b };
export const ring = (d, fs, dec, n = .1) => { const b = buf(d); for (let i = 0; i < b.length; i++) { const t = i / SR; let x = 0; fs.forEach((f, j) => x += Math.sin(TAU * f * t + j) * Math.exp(-t * dec * (1 + j * .35)) / (1 + j * .4)); b[i] = (x / fs.length * 1.6 + ns() * n * Math.exp(-t * 90)) * Math.min(1, (d - t) * 60) } return b };
export const sum = (...p) => { const n = Math.max(...p.map(([b, , at = 0]) => b.length + Math.round(at * SR))), o = new Float32Array(n); for (const [b, g = 1, at = 0] of p) { const s = Math.round(at * SR); for (let i = 0; i < b.length; i++) o[s + i] += b[i] * g } return o };
export const kick = () => sum([sweep(.32, 150, 46, 32, { dec: 9, dr: 1.2 })], [hiss(.02, 200, .3), .25]);
export const thud = () => sum([sweep(.5, 95, 40, 18, { dec: 6, dr: .8 })], [hiss(.08, 50, .1, { lp: .25 }), .5]);
export const snare = () => sum([sweep(.18, 240, 175, 30, { dec: 22 }), .6], [hiss(.22, 19, .25, { lp: .8 }), .75]);
export const clap = () => sum(...[0, .011, .023].map(t => [hiss(.16, 28, .3, { lp: .7 }), .5, t]));
export const rim = () => sum([ring(.06, [1700, 2450], 70), .7]);
export const hat = (d = .05) => hiss(d, d > .1 ? 12 : 70, .75);
export const shaker = () => hiss(.09, 38, .7, { a: .025 });
export const taiko = (k = 1) => sum([sweep(.8, 130 * k, 62 * k, 22, { dec: 5, dr: 1 })], [hiss(.06, 60, .08, { lp: .3 }), .7]);
export const clank = (k = 1) => ring(.5, [410 * k, 683 * k, 1127 * k, 1791 * k, 2903 * k], 11, .4);
export const tock = (k = 1) => ring(.05, [1250 * k, 2100 * k], 90, .15);
export const rise = d => { const b = buf(d); let l = 0; for (let i = 0; i < b.length; i++) { const u = i / b.length; l += (ns() - l) * (.02 + .5 * u * u); b[i] = l * u * u * Math.min(1, (1 - u) * 30) } return b };
export const crash = () => hiss(1.6, 2.6, .6);
// ---- a loop
const P = [1116, 1188, 1277, 1356, 1422, 1491, 1557, 1617].map(x => Math.round(x * SR / 44100)), AP = [556, 441, 341, 225].map(x => Math.round(x * SR / 44100));
function verb(x, { room = .84, damp = .35, spread = 0 }) {      // twice around, the second time is the loop
  const n = x.length, out = new Float32Array(n), cs = P.map(p => ({ b: new Float32Array(p + spread), i: 0, l: 0 })), as = AP.map(p => ({ b: new Float32Array(p + spread), i: 0 }));
  for (let pass = 0; pass < 2; pass++) for (let i = 0; i < n; i++) {
    let s = 0; const v = x[i] * .03; for (const c of cs) { const y = c.b[c.i]; c.l = y * (1 - damp) + c.l * damp; c.b[c.i] = v + c.l * room; c.i = (c.i + 1) % c.b.length; s += y }
    for (const a of as) { const y = a.b[a.i]; a.b[a.i] = s + y * .5; a.i = (a.i + 1) % a.b.length; s = y - s } out[i] = s;
  }
  return out;
}
export class Mix {
  constructor(bpm, beats) { this.spb = 60 / bpm; this.beats = beats; this.n = Math.round(beats * this.spb * SR); this.l = {}; }
  lane(k) { return this.l[k] ??= { L: new Float32Array(this.n), R: new Float32Array(this.n), S: new Float32Array(this.n) } }
  /** beat, buffer, gain, pan -1..1, share that goes to the hall */
  put(lane, beat, b, g = 1, pan = 0, send = .15) { const o = this.lane(lane), s = Math.round(beat * this.spb * SR), l = g * Math.cos((pan + 1) * Math.PI / 4) * 1.2, r = g * Math.sin((pan + 1) * Math.PI / 4) * 1.2; for (let i = 0; i < b.length; i++) { const j = (s + i) % this.n; o.L[j] += b[i] * l; o.R[j] += b[i] * r; o.S[j] += b[i] * g * send } }
  render(room = .84, wet = 1) { const out = {}; for (const k in this.l) { const o = this.l[k], a = verb(o.S, { room }), b = verb(o.S, { room, spread: 13 }); out[k] = [o.L.map((x, i) => x + a[i] * wet), o.R.map((x, i) => x + b[i] * wet)] } return out }
}
export const rms = b => Math.sqrt(b.reduce((s, x) => s + x * x, 0) / b.length), peak = b => b.reduce((m, x) => Math.max(m, Math.abs(x)), 0);
export function wav(path, chans, rate = SR) {
  const n = chans[0].length, c = chans.length, b = Buffer.alloc(44 + n * c * 2); b.write('RIFF', 0); b.writeUInt32LE(36 + n * c * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(c, 22); b.writeUInt32LE(rate, 24); b.writeUInt32LE(rate * c * 2, 28); b.writeUInt16LE(c * 2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(n * c * 2, 40);
  for (let i = 0; i < n; i++) for (let k = 0; k < c; k++) b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, chans[k][i])) * 32000), 44 + (i * c + k) * 2); fs.writeFileSync(path, b);
}
