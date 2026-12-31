import { swingWeapon } from './two_handed.js';
// The second weapon of each class: greatswords, crossbows and throwing knives. Colors come from "held" in catalog.js.
import { ITEMS } from './catalog.js';
const shift = (p, x, y, z) => [p[0] + x, p[1] + y, p[2] + z];
export const spares = new Set(['training_greatsword', 'warren_splitter', 'sun_kings_verdict', 'hunting_crossbow', 'grubtooth_arbalest', 'scorpion_ballista', 'throwing_knives', 'fingerbone_fan', 'mirage_needles', 'oathkeeper', 'vanguard_spear', 'ravager', 'siegebreaker', 'falconers_bow', 'stormreach', 'moonlit_tanto', 'hushblade', 'cinderstaff', 'stormwand', 'dawn_scepter', 'titan_wraps', 'twin_revolver', 'other_pistol', 'powder_barrel', 'twinfang']);
export function spare(id, g, { rod, ball }) {
  const p = g.p, [kind, a, b] = ITEMS[id].held;
  if (p.swing) return swingWeapon(g,a,b,{rod,ball});
  if (p.hide) return [];
  const h = g.R.hand, w = p.w * Math.PI / 180, side = -(p.side || 0) * Math.PI / 180, C = Math.cos, S = Math.sin;
  const at = (t, u = 0) => shift(h, S(side) * t + C(side) * u, -C(w) * (C(side) * t - S(side) * u), S(w) * (C(side) * t - S(side) * u));
  const q = [];
  const blade = (from, to, wide, tip = .02) => q.push(...rod(at(-.16), at(.1), .045, .045, '#3a2a30'), ...rod(at(.12, -.13), at(.12, .13), .05, .05, b), ...rod(at(.16), at(to), wide, wide * .8, a), ...rod(at(to - .02), at(to + .14), wide * .8, tip, a), ...rod(at(.2, .02), at(to - .05, .02), .025, .02, '#ffffff'));
  if (id === 'vanguard_spear' && p.thrust !== undefined) {
    // Rigid shaft, .53 between fists, with a short wrap at each grip.
    q.push(...rod(at(-.91),at(.73),.042,.042,'#ad6835'), ball(at(-.91),.059,'#efbd61'));
    for (const grip of [0,.53]) q.push(...rod(at(grip-.14),at(grip+.14),.049,.049,b));
    q.push(...rod(at(.7,-.105),at(.7,.105),.032,.032,'#efbd61'),
      ...rod(at(.71),at(.81),.05,.113,a), ...rod(at(.81),at(1.015),.113,.01,a),
      ...rod(at(.76),at(1.015),.032,.01,'#ffffff'));
  }
  else if (id === 'vanguard_spear') {
    // Slide the grip up the shaft as the arm extends, leaving room for the point
    // inside the sheet's radial crop even at full extension.
    const axis = at(1), dx = axis[0]-h[0], dz = axis[2]-h[2];
    const along = h[0]*dx + h[2]*dz, len2 = dx*dx + dz*dz;
    const limit = Math.sqrt(along*along + len2*(1.34**2 - h[0]**2 - h[2]**2));
    const front = len2 < .0001 ? 1.5 : Math.min(1.5, (limit-along)/len2);
    const neck = front - .32;
    const butt = len2 < .0001 ? -.62 : Math.max((-limit-along)/len2, front - 2.12);
    q.push(...rod(at(butt), at(neck), .038, .038, '#965c36'), ball(at(butt), .065, '#ffcb57'),
      ...rod(at(neck-.18), at(neck), .052, .052, b),
      ...rod(at(neck, -.105), at(neck, .105), .035, .035, '#efbd61'),
      ...rod(at(neck), at(neck+.1), .065, .095, a),
      ...rod(at(neck+.1), at(front), .095, .012, a),
      ...rod(at(neck+.04), at(front), .032, .01, '#ffffff'));
  }
  else if (id === 'oathkeeper') blade(0, .92, .085);
  else if (id === 'moonlit_tanto') {
    // Keep the spine at u = -.065 through the tip. Only the cutting edge bevels inward.
    const brass = '#ebbb61';
    q.push(...rod(at(-.18), at(.13), .048, .048, b), ball(at(-.18), .05, brass),
      ...rod(at(.12, -.1), at(.12, .1), .035, .035, brass),
      ...rod(at(.16), at(.63), .065, .065, a),
      ...rod(at(.63), at(.79, -.055), .065, .01, a),
      ...rod(at(.18, .05), at(.63, .05), .019, .019, '#ffffff'),
      ...rod(at(.63, .05), at(.79, -.055), .019, .008, '#ffffff'));
  }
  else if (id === 'hushblade') blade(0, .74, .075);
  else if (id === 'twinfang') blade(0, .46, .06);
  else if (id === 'cinderstaff' || id === 'dawn_scepter') q.push(...rod(at(id === 'dawn_scepter' ? -.3 : -.7), at(id === 'dawn_scepter' ? .62 : .8), .05, .055, a), ball(at(id === 'dawn_scepter' ? .74 : .92), .16, b), ...[-1, 1].flatMap((s) => rod(at(id === 'dawn_scepter' ? .6 : .74, s * .06), at(id === 'dawn_scepter' ? .88 : 1.06, s * .2), .045, .02, id === 'dawn_scepter' ? '#fff0a8' : '#ffb03a')));
  else if (id === 'stormwand') q.push(...rod(at(-.1), at(.42), .04, .035, a), ball(at(.5), .1, b), ball(at(.5), .05, '#ffffff'));
  else if (id === 'titan_wraps') for (const s of [g.R, g.L]) q.push(ball(s.hand, .185, a), ball(shift(s.hand, 0, .02, .1), .12, b));
  else if (id === 'powder_barrel') q.push(...rod(shift(g.hip || [0, .72, 0], 0, .1, -.36), shift(g.hip || [0, .72, 0], 0, .62, -.38), .25, .25, a), ...rod([0, .92, -.36], [0, .98, -.36], .272, .272, b), ...rod([0, 1.22, -.38], [0, 1.28, -.38], .272, .272, b), ...(p.release ? [] : [ball(shift(h, 0, .04, .1), .15, '#2a2c36'), ball(shift(h, 0, .2, .12), .05, '#ffb03a')]));
  else if (kind === 'pistol') { const o = id === 'other_pistol', c = o ? g.L.hand : h, f = o ? shift(c, 0, .05, .34) : at(.46), m = o ? shift(c, 0, .04, .02) : at(.02); q.push(...rod(shift(m, 0, -.12, -.03), m, .055, .05, b), ...rod(m, f, .07, .058, a), ball(m.map((v, i) => v + (f[i] - v) * .3), .1, '#8a94a0'), ball(f, .05, '#231933')); }
  else if (id === 'falconers_bow' || id === 'stormreach') { const c = g.L.hand, bend = p.draw || 0, tall = id === 'stormreach' ? .84 : .64, pts = []; for (let i = -5; i <= 5; i++) { const t = i / 5; pts.push(shift(c, 0, t * tall, .1 - t * t * .3 + (Math.abs(t) > .7 ? (Math.abs(t) - .7) * .3 : 0))); } for (let i = 0; i < 10; i++) q.push(...rod(pts[i], pts[i + 1], .055, .055, i % 5 === 2 ? b : a)); const mid = bend ? g.R.hand : shift(c, 0, 0, -.16); q.push(...rod(pts[0], mid, .02, .02, '#fff'), ...rod(mid, pts[10], .02, .02, '#fff'), ball(pts[0], .06, b), ball(pts[10], .06, b)); if (bend) q.push(...rod(mid, shift(c, 0, 0, .34), .03, .03, '#ffe0a0')); }
  else if (kind === 'sword') q.push(...rod(at(-.3), at(.18), .05, .052, '#5a3b24'), ball(at(-.31), .085, b), ...rod(at(.2, -.27), at(.2, .27), .062, .062, b), ball(at(.2), .1, '#ffcb57'),
    ...rod(at(.28, -.05), at(1.14, -.045), .105, .085, a), ...rod(at(.28, .06), at(1.14, .05), .1, .08, a), ...rod(at(1.1), at(1.32), .1, .02, a), ...rod(at(.3), at(1.12), .05, .03, '#fff9da'));
  else if (kind === 'bow') { // a crossbow, held level in the left hand
    const c = g.L.hand, nose = shift(c, 0, .03, .3), nut = p.draw ? shift(c, 0, .06, -.3) : shift(c, 0, .05, .06);
    q.push(...rod(shift(c, .02, -.02, -.4), nose, .07, .055, '#5a3b24'), ball(shift(c, .02, -.05, -.42), .09, '#5a3b24'), ball(nose, .07, b));
    for (const s of [-1, 1]) q.push(...rod(nose, shift(nose, s * .3, .04, -.04), .06, .05, a), ...rod(shift(nose, s * .3, .04, -.04), shift(nose, s * .52, .07, -.2), .05, .03, a), ...rod(shift(nose, s * .52, .07, -.2), nut, .018, .018, '#efe6cf'));
    if (p.draw) q.push(...rod(nut, shift(nose, 0, .06, .12), .03, .025, '#ffe0a0'));
  } else for (const k of [-1, 0, 1]) { // three blades fanned between the fingers
    const far = k * .24;
    q.push(...rod(at(.04, k * .03), at(.2, far * .5), .035, .035, b), ...rod(at(.2, far * .5), at(.52, far * 1.25), .06, .012, a));
  }
  return g.up(q);
}
