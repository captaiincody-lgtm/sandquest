// Gear from the Sunscar: trim for the drops, and the seven weapons from the Warlord's hoard.
import { ball, ell, rod } from './raster.js';
export const desert = new Set(['sunsteel_helm', 'sunsteel_cuirass', 'sunsteel_greaves', 'sunsteel_sabatons', 'sunsteel_gauntlets', 'duneweave_cape', 'drowned_pearl', 'lookout_lenses',
  'saguaro_crown', 'carrion_plume', 'buzzard_cloak', 'duneswallower_plate', 'scarab_greaves', 'riddler_eyes', 'sphinx_nemes', 'jackal_sandals', 'mirage_veil', 'sunpierce_lens', 'falconer_grips',
  'bronzebound_greaves', 'bastion_helm', 'suncaller_mantle', 'colossus_gauntlets',
  'dynasty_khopesh', 'horizon_bow', 'scorpion_fang', 'sunken_scepter', 'ankh_wand', 'pharaoh_fists', 'sandblaster']);
const gold = '#ffc84a', teal = '#2f9c96', blue = '#2b5fae', ivory = '#fff1c6', coal = '#2c1e35', ruby = '#fa4840', S = Math.sin, C = Math.cos;
const at = ([x, y, z], a, b, c) => [x + a, y + b, z + c];
export function sunTrim(id, g) {
  const q = [], low = [], HY = 1.46;
  for (const s of [-1, 1]) {
    const arm = s < 0 ? g.R : g.L, leg = g.legs[s < 0 ? 0 : 1];
    switch (id) {
      case 'sunsteel_helm': q.push(...rod([s * 0.33, HY + 0.2, -0.02], [s * 0.5, HY + 0.5, -0.12], 0.1, 0.02, gold), ball([s * 0.2, HY + 0.24, 0.36], 0.05, teal)); break;
      case 'sunsteel_cuirass': q.push(ell(at(arm.sh, s * 0.03, 0.05, 0), [0.2, 0.12, 0.2], gold), ...rod([s * 0.28, 1.0, 0.16], [0, 0.84, 0.28], 0.045, 0.035, gold)); break;
      case 'sunsteel_greaves': case 'bronzebound_greaves': case 'scarab_greaves': low.push(ell(at(leg.knee, 0, 0, 0.1), [0.14, 0.14, 0.08], id === 'scarab_greaves' ? '#ffdf6a' : gold), ball(at(leg.knee, 0, 0.02, 0.17), 0.055, id === 'bronzebound_greaves' ? '#3f8f7a' : teal)); break;
      case 'sunsteel_sabatons': low.push(ell(at(leg.foot, 0, 0.05, 0.13), [0.15, 0.09, 0.12], gold)); break;
      case 'jackal_sandals': low.push(...rod(at(leg.foot, 0, 0.12, 0.05), at(leg.foot, s * 0.16, 0.34, -0.08), 0.06, 0.012, ivory), ball(at(leg.foot, 0, 0.1, 0.16), 0.05, gold)); break;
      case 'sunsteel_gauntlets': q.push(ball(at(arm.hand, 0, 0.07, 0), 0.15, gold)); break;
      case 'falconer_grips': for (let j = -1; j <= 1; j++) q.push(...rod(at(arm.hand, 0, 0.05, 0.06 * j), at(arm.hand, s * 0.2, 0.16, 0.06 * j), 0.05, 0.012, j ? '#6b4a34' : '#f6ead2')); break;
      case 'colossus_gauntlets': q.push(ball(arm.hand, 0.19, '#a83a34'), ball(at(arm.hand, 0, 0.12, 0), 0.17, gold)); for (let j = -1; j <= 1; j++) q.push(...rod(at(arm.hand, j * 0.09, 0, 0.12), at(arm.hand, j * 0.1, 0.02, 0.27), 0.05, 0.012, ivory)); break;
      case 'saguaro_crown': q.push(...rod([s * 0.3, HY + 0.3, 0], [s * 0.42, HY + 0.62, 0], 0.09, 0.08, '#6fb457')); for (let i = 0; i < 3; i++) q.push(ball([s * (0.1 + i * 0.12), HY + 0.36, 0.32 - i * 0.1], 0.075, i % 2 ? gold : '#ff6a7e')); break;
      case 'sphinx_nemes': for (let i = 0; i < 6; i++) q.push(ell([s * (0.36 + i * 0.016), HY + 0.12 - i * 0.12, 0.02 + i * 0.015], [0.1, 0.07, 0.2], i % 2 ? gold : blue)); break;
      case 'bastion_helm': q.push(...rod([s * 0.3, HY + 0.32, 0], [s * 0.3, HY + 0.56, 0], 0.1, 0.1, '#d9984a'), ell([s * 0.25, HY - 0.08, 0.22], [0.13, 0.2, 0.12], '#b8752f'), ball([s * 0.3, HY + 0.12, 0.27], 0.045, teal)); break;
      case 'duneswallower_plate': for (let j = 0; j < 4; j++) q.push(ell([s * 0.13, 1.08 - j * 0.115, 0.17], [0.17, 0.07, 0.11], j % 2 ? '#f0c79a' : '#b8704a')); q.push(...rod(at(arm.sh, s * 0.05, 0.08, 0), at(arm.sh, s * 0.26, 0.26, -0.03), 0.09, 0.012, ivory)); break;
      case 'suncaller_mantle': q.push(ell(at(arm.sh, 0, 0.05, 0), [0.2, 0.1, 0.2], gold), ...rod([s * 0.13, 1.08, 0.2], [s * 0.13, 0.62, 0.25], 0.045, 0.045, gold)); break;
      case 'buzzard_cloak': for (let j = 0; j < 5; j++) q.push(...rod([s * (0.06 + j * 0.075), 1.16, 0.17 - j * 0.07], [s * (0.1 + j * 0.095), 0.99 - (j % 2) * 0.05, 0.25 - j * 0.07], 0.085, 0.02, j % 2 ? '#f6ead2' : '#47322f')); break;
      case 'mirage_veil': case 'duneweave_cape': q.push(ball([s * 0.2, 1.14, 0.14], 0.055, gold)); break;
      case 'carrion_plume': q.push(...rod([s * 0.03, 0.98, 0.29], [s * 0.13, 0.74, 0.33], 0.055, 0.01, s < 0 ? '#47322f' : '#f6ead2')); break;
      case 'riddler_eyes': case 'sunpierce_lens': case 'lookout_lenses': q.push(ball([s * 0.133, HY + 0.01, 0.4], 0.075, id === 'riddler_eyes' ? '#2fd0c0' : id === 'sunpierce_lens' ? '#ffb03a' : '#9fd4dd'), ball([s * 0.133 - 0.02, HY + 0.035, 0.46], 0.028, '#ffffff')); break;
    }
  }
  if (['sunsteel_helm', 'sphinx_nemes'].includes(id)) q.push(...rod([0, HY + 0.22, 0.4], [0, HY + 0.5, 0.42], 0.06, 0.04, gold), ball([0, HY + 0.53, 0.42], 0.06, teal));
  if (['sunsteel_cuirass', 'suncaller_mantle'].includes(id)) q.push(ball([0, 0.94, 0.3], 0.095, gold), ball([0, 0.94, 0.36], 0.055, id === 'suncaller_mantle' ? ruby : teal));
  if (id === 'suncaller_mantle') for (let i = 0; i < 9; i++) { const a = -1.3 + i * 0.325; q.push(...rod([S(a) * 0.26, 1.2 + C(a) * 0.2, -0.24], [S(a) * 0.46, 1.24 + C(a) * 0.4, -0.27], 0.045, 0.012, gold)); }
  if (id === 'drowned_pearl') q.push(ball([0, 0.93, 0.31], 0.095, '#eaf6f6'), ball([-0.03, 0.96, 0.38], 0.03, '#ffffff'));
  return [...g.up(q), ...g.low(low)];
}

export function sunRelic(type, g, off = false) {
  const p = g.p; if (p.hide) return [];
  const h = off ? g.L.hand : g.R.hand, w = (off ? p.w2 ?? p.w : p.w) * Math.PI / 180, side = (off ? 1 : -1) * (p.side || 0) * Math.PI / 180, q = [];
  const P = (t, u = 0) => at(h, S(side) * t + C(side) * u, -C(w) * (C(side) * t - S(side) * u), S(w) * (C(side) * t - S(side) * u));
  if (type === 'bow') {
    const c = g.L.hand;
    for (const s of [-1, 1]) { const tip = at(c, 0, s * 0.68, -0.12), mid = at(c, 0, s * 0.36, 0.1); q.push(...rod(c, mid, 0.06, 0.085, blue), ...rod(mid, tip, 0.085, 0.03, gold), ball(mid, 0.1, teal), ...rod(tip, at(tip, 0, s * 0.05, 0.13), 0.04, 0.012, gold), ...rod(tip, p.draw ? h : at(c, 0, 0, -0.17), 0.018, 0.018, ivory)); }
    q.push(ball(c, 0.11, gold)); if (p.draw) q.push(...rod(h, at(c, 0, 0, 0.35), 0.03, 0.03, '#fff0a8'));
  } else if (type === 'gloves') {
    for (const f of [g.R.hand, g.L.hand]) { q.push(ball(f, 0.19, gold), ell(at(f, 0, 0.1, 0), [0.17, 0.05, 0.17], blue)); for (let j = -1; j <= 1; j++) q.push(ball(at(f, j * 0.1, 0, 0.14), 0.08, '#ffe9a0')); q.push(ball(at(f, 0, 0.06, 0.18), 0.06, teal)); }
  } else if (type === 'pistol') {
    q.push(...rod(P(-0.09), P(0.2), 0.075, 0.095, '#7a3f34'), ...rod(P(0.18), P(0.5), 0.09, 0.09, blue), ...rod(P(0.46), P(0.66), 0.1, 0.17, gold), ball(P(0.68), 0.12, coal), ball(P(0.3, 0.1), 0.055, teal), ball(P(0.36), 0.115, gold)); if (p.release) q.push(ball(P(0.8), 0.15, '#ffe38e'));
  } else if (type === 'staff' || type === 'wand') {
    const big = type === 'staff', L = big ? 0.86 : 0.52, R = big ? 0.2 : 0.135;
    q.push(...rod(P(big ? -0.58 : -0.07), P(L - R), 0.05, 0.055, big ? blue : ivory)); for (const t of big ? [-0.3, 0.1, 0.45] : [0.12]) q.push(ball(P(t), 0.075, gold));
    for (let i = 0; i < 14; i++) { const a = i / 14 * Math.PI * 2; q.push(ball(P(L + C(a) * R, S(a) * R), 0.05, gold)); if (big && i % 2 === 0) q.push(...rod(P(L + C(a) * R, S(a) * R), P(L + C(a) * R * 1.7, S(a) * R * 1.7), 0.04, 0.01, '#fff0a8')); }
    q.push(ball(P(L), R * 0.62, big ? '#ff8a3c' : '#fff6c0')); if (!big) q.push(...rod(P(L - R - 0.07, -0.13), P(L - R - 0.07, 0.13), 0.045, 0.045, gold));
  } else { // khopesh and fang: straight at the grip, then a hooked blade
    const big = type === 'sword', L = big ? 1.0 : 0.6;
    q.push(...rod(P(-0.13), P(0.18), 0.052, 0.055, big ? blue : coal), ball(P(-0.14), 0.075, gold), ...rod(P(0.17, big ? -0.17 : -0.12), P(0.17, big ? 0.17 : 0.12), 0.05, 0.05, gold));
    for (let i = 0; i <= 14; i++) { const u = i / 14, b = big ? (u < 0.4 ? 0 : S((u - 0.4) / 0.6 * Math.PI) * 0.24) : S(u * 2.6) * 0.12, r = (big ? 0.075 : 0.055) * (u > 0.85 ? 1.6 - u : 1); q.push(ball(P(0.24 + u * (L - 0.24), b), r, big ? '#dfe3da' : '#ffb03a'), ball(P(0.24 + u * (L - 0.24), b + r * 0.8), r * 0.5, big ? gold : ruby)); }
    if (!big) q.push(...rod(P(L, 0.05), P(L + 0.06, -0.1), 0.045, 0.008, ruby));
  }
  return g.up(q);
}
