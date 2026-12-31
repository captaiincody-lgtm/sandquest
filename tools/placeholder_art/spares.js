// The second weapon of each class: greatswords, crossbows and throwing knives. Colors come from "held" in catalog.js.
import { ITEMS } from './catalog.js';
const shift = (p, x, y, z) => [p[0] + x, p[1] + y, p[2] + z];
export const spares = new Set(['training_greatsword', 'warren_splitter', 'sun_kings_verdict', 'hunting_crossbow', 'grubtooth_arbalest', 'scorpion_ballista', 'throwing_knives', 'fingerbone_fan', 'mirage_needles']);
export function spare(id, g, { rod, ball }) {
  const p = g.p, [kind, a, b] = ITEMS[id].held;
  if (p.hide) return [];
  const h = g.R.hand, w = p.w * Math.PI / 180, side = -(p.side || 0) * Math.PI / 180, C = Math.cos, S = Math.sin;
  const at = (t, u = 0) => shift(h, S(side) * t + C(side) * u, -C(w) * (C(side) * t - S(side) * u), S(w) * (C(side) * t - S(side) * u));
  const q = [];
  if (kind === 'sword') q.push(...rod(at(-.3), at(.18), .05, .052, '#5a3b24'), ball(at(-.31), .085, b), ...rod(at(.2, -.27), at(.2, .27), .062, .062, b), ball(at(.2), .1, '#ffcb57'),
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
