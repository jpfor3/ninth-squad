// node bake/sound/sfx.mjs: renders the gun and moment sounds into sfx/. Loudness is matched by the loudest 50 ms, the volume in play() does the rest.
import { voice, pluck, fm, rhodes, bell, choir, sweep, hiss, ring, sum, thud, taiko, clank, crash, rise, hz, wav, reseed, peak, SR } from './synth.mjs';
import path from 'node:path';
const OUT = path.join(import.meta.dirname, '../../sfx/');
const notes = (ms, step, inst, g = .5) => sum(...ms.map((m, i) => [inst(hz(m)), g, i * step]));
const blow = (f, d) => voice(f, d, { w: 'tri', det: [0, 3], a: .03, d: .06, s: .85, r: .08, cut: 3200, env: 1200, vib: .008, vr: 5.6, noise: .07, slide: -.6 });
const S = {
  // guns
  pistols: () => sum([sweep(.12, 520, 120, 60, { n: .35, cut: .8, dec: 32, dr: 1.5 }), .8], [hiss(.07, 60, .35), .6], [ring(.05, [2600, 3900], 90), .12]),
  smg: () => sum([sweep(.07, 380, 150, 90, { n: .5, cut: .7, dec: 48, dr: 1.2 }), .8], [hiss(.04, 95, .5), .5], [ring(.03, [1500], 130), .15, .018]),
  nailer: () => sum([hiss(.09, 45, .3, { lp: .8 }), .55], [ring(.14, [1900, 3150, 4700], 38), .35, .008], [sweep(.06, 260, 110, 60, { dec: 50 }), .6]),
  sprayer: () => sum([hiss(.15, 9, .35, { lp: .45, a: .03 }), .6], ...[.02, .06, .1].map((t, i) => [sweep(.05, 380 + 170 * i, 900 + 200 * i, 30, { dec: 40 }), .22, t])),
  railgun: () => sum([sweep(.5, 2600, 70, 16, { dec: 8, dr: 1.5 }), .5], [sweep(.35, 160, 42, 18, { dec: 9, dr: 1.5 }), .8], [hiss(.35, 12, .4), .4], [ring(.5, [880, 1330, 2210], 9, 0), .16, .02]),
  harpoon: () => sum([pluck(98, .4, { damp: .6, bright: .8, drive: .5 }), .8], [hiss(.28, 10, .4, { a: .04 }), .4], [ring(.15, [1250, 2350], 30), .3, .015]),
  siren: () => sum([voice(415, .32, { w: 'square', det: [0, 12, 702], a: .02, d: .1, s: .8, r: .14, cut: 1500, env: 1500, drive: .6, slide: -5 }), .5], [sweep(.4, 140, 60, 10, { dec: 7 }), .6]),
  // the trick of each cat's own gun
  last_word: () => sum([sweep(.7, 170, 34, 14, { dec: 5.5, dr: 2.5 }), .9], [hiss(.6, 7, .12, { lp: .5 }), .7], [hiss(.12, 30, .4), .6], [clank(.6), .3, .22]),
  eleven_days: () => sum([hiss(.09, 40, .3), .6], ...[0, .07, .14].map((t, i) => [sum([sweep(.32, 700 + 180 * i, 1700 + 250 * i, 9, { dec: 8 }), .3], [hiss(.3, 9, .3, { a: .03 }), .35]), .8, t])),
  slow_sunday: () => sum([notes([79, 74, 70], .13, f => fm(f, .8, { ratio: 3, index: .7, dec: .35, id: .1 }), .5), 1], [hiss(.7, 4, .1, { lp: .08, a: .25 }), .9]),
  night_shift: () => sum([sweep(.07, 560, 190, 80, { n: .4, cut: .8, dec: 42, dr: 2.2 }), .8], [hiss(.06, 60, .6), .6], [sweep(.09, 1500, 700, 30, { dec: 35 }), .2]),
  house_call: () => notes([76, 83], .09, f => fm(f, .6, { ratio: 2, index: .8, dec: .22, id: .1 }), .6),
  number_nine: () => sum([bell(hz(81), .9), .5], [bell(hz(93), .5), .25], [sweep(.25, 420, 60, 20, { dec: 12, dr: 2 }), .8], [hiss(.2, 20, .3), .5]),
  cold_case: () => sum([ring(.05, [2300, 3700], 80, .4), .6], [ring(.06, [1500, 2900], 70, .4), .7, .07], [fm(hz(86), .5, { ratio: 2, index: .6, dec: .18, id: .06 }), .3, .08]),
  // feel: every hit, a critical hit, danger, the end of a boss
  hit: () => sum([sweep(.06, 300, 120, 70, { n: .45, cut: .4, dec: 55 }), .9], [hiss(.025, 130, .4), .3]),
  crit: () => sum([sweep(.1, 520, 130, 55, { n: .3, cut: .6, dec: 34, dr: 2 }), .9], [ring(.16, [1870, 2790], 30), .35]),
  warn: () => sum(...[0, .1].map(t => [voice(740, .055, { w: 'square', det: [0, 702], a: .003, d: .03, s: .8, r: .05, cut: 2600 }), .5, t])),
  boss_down: () => sum([sweep(1.3, 120, 28, 5, { dec: 2.6, dr: 2.2 }), 1], [hiss(1.4, 2.8, .1, { lp: .35 }), .6], [crash(), .3, .05], ...[0, .16, .3, .52].map((t, i) => [clank(.45 + .12 * i), .32, .12 + t])),
  // streets: fuel barrel, levers, crossing bell, freight train, current, gate, floor spikes
  fuse: () => { const d = 1.1; return sum([hiss(d, .3, .55, { a: .05 }), .5], [voice(620, d - .1, { w: 'saw', a: .3, s: .9, r: .1, cut: 900, env: 2600, ed: .9, slide: 0 }), .05], ...Array.from({ length: 13 }, (_, i) => [hiss(.03, 120, .5), .5, .04 + i * .08 + (i % 3) * .013])) },
  lever: () => sum([clank(.5), .5], [sweep(.12, 300, 90, 50, { n: .3, cut: .4, dec: 26 }), .7], [ring(.12, [820, 1310], 34), .35, .11], [thud(), .5, .12]),
  crossing: () => sum(...Array.from({ length: 6 }, (_, i) => [bell(hz(i % 2 ? 84 : 88), .5), .5, i * .36]), ...Array.from({ length: 6 }, (_, i) => [ring(.05, [2900, 4100], 80), .2, i * .36])),
  freight: () => { const d = 2.6, w = [0, 5, 9].map(m => voice(hz(50 + m), 1.2, { w: 'square', det: [-7, 0, 6], a: .05, s: .9, r: .4, cut: 900, env: 500, drive: .3 })); return sum(...w.map(x => [x, .2]), [hiss(d, .5, .03, { lp: .1, a: .5 }), 1.9], [sweep(d, 60, 44, 2, { n: .5, cut: .1, dec: .9, a: .2 }), .5], ...Array.from({ length: 14 }, (_, i) => [clank(.3), .16, .35 + (i >> 1) * .3 + (i % 2) * .08])) },
  current: () => sum([voice(98, 1.0, { w: 'square', det: [0, 9, 1200], a: .01, s: .8, r: .25, cut: 2600, env: 1800, noise: .25, drive: .5 }), .45], ...[0, .13, .3, .52, .8].map(t => [hiss(.07, 55, .5), .6, t]), [sweep(.16, 1400, 160, 40, { dec: 18, dr: 1.4 }), .6]),
  gate: () => sum(...Array.from({ length: 7 }, (_, i) => [ring(.07, [620 + i * 45, 1410 + i * 60], 60, .4), .4, i * .055]), [clank(.34), .7, .4], [thud(), .9, .4]),
  spikes: () => sum([ring(.3, [2350, 3420, 5100], 20, .25), .4, .02], [hiss(.09, 40, .4), .6], [sweep(.09, 240, 90, 50, { dec: 34 }), .6]),
  // the bosses that came later
  flute: () => sum(...[[74, 0, .16], [77, .17, .1], [79, .28, .1], [81, .39, .34], [79, .75, .1], [81, .86, .4]].map(([m, t, l]) => [blow(hz(m), l), .5, t])),
  flute_off: () => sum([voice(1180, .1, { w: 'sine', a: .01, s: .9, r: .1, slide: 9, noise: .3, cut: 5000 }), .5], [voice(620, .4, { w: 'tri', a: .01, d: .1, s: .5, r: .25, slide: 14, noise: .4, cut: 2600 }), .5, .1], [ring(.3, [980, 1610, 2570], 16, .2), .5, .34], [ring(.2, [1040, 1720], 26, .2), .3, .5]),
  drum: () => sum([sweep(.32, 190, 62, 26, { n: .25, cut: .3, dec: 11, dr: 2 }), 1], [hiss(.05, 70, .5), .4], [sweep(.2, 210, 80, 26, { n: .2, cut: .3, dec: 16 }), .6, .13]),
  drum_roll: () => sum(...Array.from({ length: 11 }, (_, i) => [sweep(.07, 260, 150, 50, { n: .5, cut: .5, dec: 45 }), .25 + .06 * i, i * .075])),
  // moments
  train: () => { const d = 2.3, w = voice(311, 1.1, { w: 'square', det: [0, 386, 702], a: .06, s: .9, r: .5, cut: 1500, env: 400 }); return sum([w, .3], [w, .16, .28], [hiss(d, .5, .04, { lp: .16, a: 1.2 }), 1.5], ...Array.from({ length: 11 }, (_, i) => [clank(.42), .12 + .025 * i, .5 + i * .15 + (i % 2) * .04])) },
  strike: () => sum([hiss(.05, 90, .4), .9], [sweep(.22, 900, 95, 45, { dec: 14, dr: 1.4 }), .8], [ring(.3, [1650, 2480], 18), .16]),
  boss_in: () => sum([taiko(.7), .9], [taiko(.7), .8, .28], [thud(), 1, .56], [crash(), .35, .56], [clank(.4), .35, .56], ...[38, 45, 50, 53].map(m => [voice(hz(m), 1.1, { det: [-9, 0, 8], a: .03, d: .4, s: .7, r: .7, cut: 700, env: 2600, ed: .3, drive: .4 }), .22, .56])),
  won: () => sum(...[[62, 0, .2], [69, .2, .2], [70, .4, .2], [69, .6, .2], [74, .8, 1.3]].map(([m, t, l]) => [voice(hz(m), l, { det: [-8, 0, 7], a: .02, d: .2, s: .8, r: .4, cut: 1100, env: 2200, ed: .2, drive: .2 }), .45, t]), ...[62, 66, 69].map(m => [voice(hz(m), 1.2, { det: [-9, 8], a: .05, s: .85, r: .7, cut: 1500, env: 800 }), .22, .8]), [bell(hz(86), 1.6), .16, .8], [thud(), .8, .8], [crash(), .25, .8]),
  lost: () => sum(...[[62, 0, .45], [60, .5, .45], [58, 1, .45], [57, 1.5, 1.4]].map(([m, t, l]) => [voice(hz(m), l, { det: [-6, 5], a: .07, d: .2, s: .85, r: .5, cut: 1300, env: 400, vib: .006 }), .45, t]), ...[38, 45, 50].map(m => [choir(hz(m), 1.7), .4, 1.5]), [thud(), .9, 0], [thud(), .7, 1.5]),
};
for (const n of process.argv.slice(2).length ? process.argv.slice(2) : Object.keys(S)) {
  reseed(n.length * 31 + n.charCodeAt(0)); let b = S[n](), w = SR / 20, top = 0;
  for (let i = 0; i < b.length; i += w / 2) { let s = 0; for (let j = 0; j < w && i + j < b.length; j++) s += b[i + j] ** 2; top = Math.max(top, Math.sqrt(s / w)) }
  const g = .3 / top; b = b.map(x => { x *= g; const a = Math.abs(x); return a < .7 ? x : Math.sign(x) * (.7 + .25 * Math.tanh((a - .7) / .25)) });
  wav(OUT + n + '.wav', [b]); console.log(n.padEnd(12), (b.length / SR).toFixed(2) + ' s', 'peak', peak(b).toFixed(2));
}
