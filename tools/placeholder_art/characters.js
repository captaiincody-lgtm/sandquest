import { MARTIAL, martialPose, shield } from './fighter_skills.js';
export { MARTIAL, SALVO };
import { BRAWL, FISTS, POWDER, piratePose, pirateWeapon } from './pirates.js';
export { BRAWL, FISTS, POWDER };
import { castPose, castArms, castWeapon, CASTS } from './casting.js';
export { CASTS };
import { veilPose, bladePose, bladeArms, bladeWeapon, VEIL, BLADES } from './blades.js';
export { BLADES, VEIL };
import { SALVO, salvoPose, archeryPose, archeryArms, archeryWeapon, ARCHERY } from './archery.js';
export { ARCHERY };
import { swingPose } from './two_handed.js';
export { REAP, FURY } from './two_handed.js';
import { spare, spares } from './spares.js';
import { desert, sunTrim, sunRelic } from './sunscar.js';
import { armor, trim, relic } from "./warren.js";
import { heroDetails } from './details.js';
import { motion, waterPose } from './motion.js';
import { ell, ball, dot, rod, turn, move, rotX, rotY, rotZ } from './raster.js';
const D = Math.PI / 180;

// Column layout of each sheet. Rows are the 8 facings:
// 0 toward camera, 1 down-right, 2 right, 3 up-right, 4 away, 5 up-left, 6 left, 7 down-left.
export const WATER = ['tread','swim','dive','glide','rise'].map(a => [a, 8]);
export const BASE = [['idle', 8], ['run', 10], ['roll', 8], ['jump', 4], ['hurt', 2]];
export const TOOLS = [['chop', 8], ['mine', 8], ['fish', 8], ['forage', 8], ['dig', 8]];
export const THRUST = [['jab',8], ['jab_high',8], ['lance',8]];
export const ATTACK = [['attack', 8], ['heavy', 8]];
import { MOB, beast, slime } from './wildlife.js';
export const NPC = [['idle',8],['work',12]];

const LOOKS = {
  fighter: { skin: '#f0bd94', hair: '#813c27', crest: '#f58b3d', main: '#a63240', trim: '#e8c15a', legs: '#4a4552', boots: '#6e4524', pauldron: '#b4c0ca', band: '#e8c15a' },
  ranger: { skin: '#e8b088', hair: '#c98f45', main: '#358765', trim: '#8a5a34', legs: '#7c5c3e', boots: '#5a3b24', flat: true },
  thief: { skin: '#f0c4a0', hair: '#cdc2eb', crest: '#fff0db', main: '#543d8a', trim: '#d2483f', legs: '#302a3c', boots: '#241f2e', scarf: '#d2483f' },
  magician: { skin: '#f4ceac', hair: '#f0dc9a', main: '#4346aa', trim: '#e8c15a', legs: '#33488c', boots: '#4b3a60', flat: true },
  pirate: { skin: '#d69a6c', hair: '#2f2530', main: '#f1e6d2', trim: '#c78a2c', legs: '#4a3f63', boots: '#4b2f1f', bandana: '#c93b3b', vest: '#7a4a1e', patch: true, flat: true },
  blacksmith: { skin: '#c98d64', hair: '#8d8a88', main: '#a4552f', trim: '#5a3b24', legs: '#4d4a55', boots: '#33261f', beard: true, apron: '#6b4a34', big: 1.12 },
};
const STEEL = '#dfe7ec', WOOD = '#8a5a34';

function weapon(type, h, w, side) { // h: hand position, w: pitch angle, side: sideways lean
  const v = [Math.sin(side), -Math.cos(w) * Math.cos(side), Math.sin(w) * Math.cos(side)];
  const at = (t) => [h[0] + v[0] * t, h[1] + v[1] * t, h[2] + v[2] * t];
  switch (type) {
    case 'sword': case 'daggers': {
      const len = type === 'sword' ? 1.01 : 0.57;
      const wing = t => [h[0] + v[0]*0.15 + Math.cos(side)*t, h[1]+v[1]*0.15 + Math.cos(w)*Math.sin(side)*t, h[2]+v[2]*0.15 - Math.sin(w)*Math.sin(side)*t];
      return [...rod(at(-0.14),at(0.12),0.045,0.046,WOOD), ball(at(-0.14),0.064,'#ffcb57'),
        ...rod(wing(-0.19),wing(0.19),0.052,0.052,'#efaa40'), ball(at(0.16),0.073,'#52d9f5'),
        ...rod(at(0.22),at(len-0.1),0.087,0.062,'#96bddb'), ...rod(at(len-0.1),at(len),0.065,0.016,STEEL),
        ...rod(at(0.24).map((v,i)=>v+(i===0?0.048:0)),at(len-0.105).map((v,i)=>v+(i===0?0.044:0)),0.045,0.024,'#fff9da')];
    }
    case 'staff': return [...rod(at(-0.55), at(0.72), 0.05, 0.06, WOOD), ball(at(0.72),0.145,'#f8b342'), ball(at(0.88), 0.15, '#53cffe'),ball(at(0.99),0.074,'#d8fcff'),ball(at(-0.56),0.066,'#eeba47')];
    case 'wand': return [...rod(at(0), at(0.42), 0.045, 0.035, '#e8d6a0'), ball(at(0.43),0.1,'#ffc553'),ball(at(0.54),0.109,'#de78ff'),ball(at(0.61),0.058,'#fff2fc')];
    case 'pistol': return [...rod(at(-0.02), at(0.14), 0.07, 0.07, WOOD), ball(at(0.13),0.09,'#f7af4e'), ...rod(at(0.15), at(0.51), 0.067, 0.064, '#748298'),ball(at(0.51),0.084,'#e39c47'),ball(at(0.55),0.058,'#231933')];
    case 'gloves': return [ball(h, 0.17, '#d2483f')];
    case 'hammer': return [...rod(at(-0.1), at(0.5), 0.045, 0.045, WOOD), ell(at(0.55), [0.145, 0.157, 0.233], '#47516b'), ell(at(0.556), [.152, .164, .068], '#df9044'), ball(at(-.095), .059, '#edaf54')];
  }
  return [];
}

function tool(kind, h, w) {
  const v = [0, -Math.cos(w), Math.sin(w)], n = [0, Math.sin(w), Math.cos(w)], at = (t, k = 0) => [h[0], h[1] + v[1] * t + n[1] * k, h[2] + v[2] * t + n[2] * k], M = '#9fb0bc', E = '#e6eef2';
  const face = rotX(-(w - Math.PI / 2));
  switch (kind) {
    case 'chop': return [...rod(at(-0.22), at(0.72), 0.05, 0.05, WOOD), ell(at(0.62, -0.14), [0.07, 0.19, 0.13], M, face), ell(at(0.62, -0.28), [0.05, 0.08, 0.17], E, face)];
    case 'mine': return [...rod(at(-0.22), at(0.76), 0.05, 0.05, WOOD), ...rod(at(0.72, 0), at(0.6, -0.4), 0.085, 0.035, M), ...rod(at(0.72, 0), at(0.6, 0.4), 0.085, 0.035, M), ball(at(0.74), 0.09, '#6f7d89')];
    case 'fish': return [...rod(at(-0.2), at(0.14), 0.055, 0.05, '#5a3b24'), ball(at(0.1, -0.09), 0.075, M), ...rod(at(0.14), at(1.15), 0.04, 0.022, '#c9964e')];
    case 'forage': { const q = rod(at(-0.1), at(0.12), 0.05, 0.05, WOOD); for (let i = 0; i <= 9; i++) { const t = i / 9 * 3.6; q.push(ball(at(0.3 + 0.17 * -Math.cos(t), -0.17 * Math.sin(t) * 0.9), 0.05 - i * 0.002, E)); } return q; }
    case 'dig': return [...rod(at(-0.42), at(0.6), 0.05, 0.05, WOOD), ...rod([h[0] - 0.1, ...at(-0.42).slice(1)], [h[0] + 0.1, ...at(-0.42).slice(1)], 0.05, 0.05, WOOD), ell(at(0.76), [0.15, 0.06, 0.22], M, face), ell(at(0.9), [0.11, 0.05, 0.1], E, face)];
  }
}

// A lateral aerial in the Ranger's travel plane. The front hand reaches first,
// then the trailing boot passes overhead and leads the recovery.
export const WHEEL = [['cartwheel',16]];
function wheelRig(p,R,L) {
  const f=p.wheel;
  const roll=[0,9,26,48,74,101,130,162,183,208,237,269,300,329,349,360][f];
  const turnOut=[0,36,65,83,90,90,90,90,90,90,90,90,83,64,34,0][f];
  const place=q=>turn(turn(q,rotZ(-roll*D),[0,.94,0]),rotY(-turnOut*D));
  const reach=(arm,side,angle)=>{
    const a=angle*D, len=.51+.43*Math.max(0,Math.cos(a));
    arm.hand=[side*(.31+len*Math.sin(a)),1.06+len*Math.cos(a),.1];
    arm.elbow=arm.hand.map((v,i)=>(v+arm.sh[i])*.5);
    arm.elbow[0]+=side*.088;
  };
  const arm=[126,76,38,23,13,7,5,4,5,9,18,36,65,90,115,134];
  reach(L,1,arm[f]);
  reach(R,-1,arm[15-f]);
  const spread=[12,20,34,52,69,72,68,59,48,39,30,20,16,14,11,8];
  const legs=[-1,1].map(side=>{
    const a=spread[side<0?f:15-f]*D;
    const hip=[side*.14,.56,0], len=.47+.27*Math.sin(a);
    const foot=[hip[0]+side*len*Math.sin(a),hip[1]-len*Math.cos(a),.04];
    const knee=[(hip[0]+foot[0])*.5,(hip[1]+foot[1])*.5,.092];
    return {hip,knee,foot};
  });
  return {p,R,L,legs,low:place,up:place};
}

// Works out where every joint is for a pose. `up` places upper-body shapes, `low` places legs.
export function rig(p) {
  const arm = (s, a) => { // s: -1 right, 1 left
    const sh = [s * 0.31, 1.06, 0], sp = (a.s || 0) * D, an = a.a * D, l = 0.44;
    return { sh, hand: [sh[0] + s * Math.sin(sp) * l, sh[1] - Math.cos(an) * Math.cos(sp) * l, sh[2] + Math.sin(an) * Math.cos(sp) * l] };
  };
  const cr = p.crouch || 0;
  const leg = (s) => {
    const i = s < 0 ? 0 : 1, a = p.legs[i] * D;
    const hip = [s * 0.14, 0.56 - cr + (p.y || 0), (p.drive || 0) * 0.5];
    const foot = [s * 0.14, 0.1 + (p.tuck ? 0.29 : p.lift?.[i] || 0), Math.sin(a) * (p.tuck ? 0.24 : 0.46)];
    const bend = Math.max(0, 0.49 - Math.hypot(hip[1] - foot[1], hip[2] - foot[2]));
    const knee = [s * 0.14, (hip[1] + foot[1]) / 2 + (p.stride ? 0.06 : 0), (hip[2] + foot[2]) / 2 + Math.sqrt(bend) * 0.29];
    if (p.kick && s<0) return {hip,...p.kick};
    return { hip, knee, foot };
  };
  const R = arm(-1, p.armR), L = arm(1, p.armL);
  if (p.wheel !== undefined) return wheelRig(p,R,L);
  if (p.grip) {
    R.hand[0] *= 0.38;
    L.hand = [0.035, R.hand[1] - Math.cos(p.w*D)*p.grip, R.hand[2] + Math.sin(p.w*D)*p.grip];
  }
  if (p.draw) {
    L.hand = [0.06, 1.1, 0.47];
    R.hand = [-0.035, 1.1, 0.33 - p.draw * 0.4];
  }
  for (const a of [R,L]) a.elbow = a.sh.map((v,i) => (v + a.hand[i])/2 + [v * 0.17,-0.055,-0.08][i]);
  if (p.pirate) castArms(p.pirate,R,L);
  if (p.guard) castArms(p.guard,R,L);
  if (p.cast) castArms(p.cast,R,L);
  if (p.blades) bladeArms(p.blades,R,L);
  if (p.archery) archeryArms(p.archery,R,L);
  if (p.swing) {
    const {at,half} = p.swing;
    for (const a of [R,L]) {
      a.hand = at(a === R ? -half : half);
      a.elbow = a.sh.map((v,i) => (v+a.hand[i])*.5);
      a.elbow[0] += a === R ? -.13 : .13;
      a.elbow[1] -= .14;
    }
  }
  if (p.thrust !== undefined) {
    // The shaft travels on a fixed world-space line. Undo the torso lean
    // before posing both hands so gloves and bare hands share the same grips.
    const c = Math.cos(p.lean*D), s = Math.sin(p.lean*D);
    const y = p.height + cr - .6;
    // Lead with the left shoulder and brace the rear elbow behind the grip.
    L.sh = [.115,1.06,.275];
    R.sh = [-.275,1.06,-.12];
    for (const arm of [R,L]) {
      const rear = arm === R;
      const z = p.thrust + (rear ? 0 : .53) - p.drive;
      arm.hand = [-.43, .6+c*y+s*z, c*z-s*y];
      arm.elbow = arm.sh.map((v,i) => (v+arm.hand[i])*.5);
      arm.elbow[0] += rear ? -.055 : .10;
      arm.elbow[1] -= p.bend;
      arm.elbow[2] -= rear ? .18 : .04;
    }
  }
  if (p.water !== undefined) {
    const tilt = q => move(turn(q, rotX(p.water * D), [0,.91,0]), [0,p.bob,0]);
    return {p, R, L, legs: [leg(-1),leg(1)], low: tilt,
      up: q => tilt(turn(q, rotY(p.twist * D)))};
  }
  const all = q => p.tuck ? move(turn(q, rotX(p.roll * D), [0,0.61,0.46]), [0,p.rollY,-0.46]) : q;
  return {p, R, L, legs: [leg(-1),leg(1)], low: p.pivot ? q => turn(q,rotY(p.pivot*D)) : all,
    up: q => all(move(turn(turn(q, rotY((p.twist || 0)*D)), rotX((p.lean || 0)*D), [0,0.6,0]), [0,(p.y || 0)-cr,p.drive || 0]))};
}
const HY = 1.46;
function hair(L) { return [ell([0, HY + 0.11, -0.06], [0.36, 0.28, 0.34], L.hair), ell([0, HY - 0.02, -0.14], [0.35, 0.32, 0.25], L.hair)]; }
function body(L, g, cls, female) {
  const up = [];
  up.push(ell([0, 0.86, 0], [female ? 0.253 : 0.29, 0.33, 0.21], L.main), ell([0, 0.62, 0], [0.27, 0.09, 0.2], L.trim));
  for (const a of [g.R, g.L]) up.push(...rod(a.sh, a.elbow, 0.125, 0.1, L.main), ...rod(a.elbow, a.hand, 0.096, 0.08, L.skin), ball(a.elbow,0.108,L.trim), ball(a.hand, 0.105, L.skin));
  if (L.vest) up.push(ell([0.15, 0.88, 0], [0.17, 0.31, 0.225], L.vest), ell([-0.15, 0.88, 0], [0.17, 0.31, 0.225], L.vest));
  if (L.apron) up.push(ell([0, 0.72, 0.06], [0.26, 0.36, 0.2], L.apron));
  if (L.pauldron) up.push(ball(g.R.sh, female ? 0.136 : 0.16, L.pauldron), ball(g.L.sh, female ? 0.136 : 0.16, L.pauldron));
  if (L.scarf) up.push(ell([0, 1.14, 0], [0.24, 0.1, 0.22], L.scarf));
  // Collar, belt, buckle, shoulder strap and split fringe.
  up.push(ell([0,1.13,0],[0.25,0.094,0.225],L.trim),
    ell([0,0.67,0],[0.303,0.068,0.236],'#4a2731'),
    ell([0,0.67,0.24],[0.085,0.065,0.035],'#ffca63'),
    ...rod([0.207,1.08,0.16],[-0.176,0.71,0.185],0.046,0.041,'#673835'),
    ball([0.144,1.017,0.219],0.041,'#ffd174'));
  up.push(ell([0, HY, 0], [female ? 0.328 : 0.34, 0.326, 0.31], L.skin));
  const detail = cls ? heroDetails(cls, female, L, g) : null;
  if (detail) up.push(...detail.top);
  else {
  for (const side of [-1,1]) {
    const x = side * 0.136;
    up.push(ball([side*0.322,HY-0.04,0],0.068,L.skin),
      dot([x-0.035,HY+0.028,0.295],'#2a1d2b',2,g.p.blink ? 1 : 3),
      dot([x-0.036,HY+0.082,0.29],'#583034',2,1),
      dot([side*0.198,HY-0.067,0.244],'#dc8066',1,1));
    if (!g.p.blink) up.push(dot([x-0.035,HY+0.026,0.299],'#fff5d6'));
    if (L.crest) {
      up.push(...rod([side*0.19,1.71,0.15],[side*0.3,1.39,0.143],0.12,0.027,L.hair),
        ...rod([side*0.12,1.75,-0.03],[side*0.39,1.84,-0.18],0.133,0.013,L.hair));
    }
  }
  if (L.crest) {
    up.push(...rod([0,1.73,0],[-0.08,1.96,-0.07],0.16,0.018,L.hair),
      ...rod([0.105,1.78,0.12],[-0.09,1.55,0.326],0.124,0.018,L.hair),
      ...rod([0.09,1.85,0.12],[0,1.73,0.255],0.045,0.02,L.crest));
  }
  if (L.scarf) {
    const f = g.p.flow || 0;
    for (const side of [-1,1]) up.push(...rod([0,1.15,-0.2],[0.22*side,0.89+f*0.35,-0.48-f*0.53],0.078,0.035,L.scarf));
  }
  if (L.patch) up.push(dot([0.1, HY + 0.02, 0.31], '#2a1d2b', 3, 2));
  up.push(...hair(L)); if (!L.flat) up.push(ball([-0.16, HY + 0.23, 0.18], 0.13, L.hair), ball([0.06, HY + 0.26, 0.2], 0.12, L.hair), ball([0.2, HY + 0.18, 0.16], 0.11, L.hair));
  if (L.band) up.push(ell([0, HY + 0.1, 0], [0.365, 0.045, 0.345], L.band));
  if (L.beard) up.push(ell([0, HY - 0.2, 0.2], [0.24, 0.22, 0.16], L.hair));
  }
  const low = detail ? detail.legs : []; for (const q of g.legs) low.push(...rod(q.hip,q.knee,0.137,0.11,L.legs), ...rod(q.knee,q.foot,0.113,0.09,L.boots), ell([q.foot[0], q.foot[1], q.foot[2] + 0.05], [0.12, 0.1, 0.17], L.boots));
  return [...g.low(low), ...g.up(up)];
}
// Everything worn or held. Each returns shapes for one layer.
export const GEAR = {
  // class clothes that armor replaces
  hood: (g, a) => g.up([...rod([0.3,HY+0.21,0.1],[0.49,HY+0.56,-0.13],0.077,0.018,'#f4be56'),ball([0.306,HY+0.21,0.127],0.072,'#ffd35a'),ell([0, HY + 0.08, -0.08], [0.4, 0.37, 0.37], a), ...rod([0, HY + 0.32, -0.22], [0, HY + 0.12, -0.5], 0.15, 0.05, a)]),
  hat: (g, a, b) => g.up([ell([0, HY+0.185, 0],[0.568,0.032,0.528],b),ell([0, HY + 0.2, 0], [0.56, 0.06, 0.52], a), ball([0,HY+0.27,0.36],0.093,'#82fbfe'),ell([0, HY + 0.27, 0], [0.37, 0.08, 0.35], b), ell([0, HY + 0.3, -0.02], [0.37, 0.14, 0.35], a), ...rod([0, HY + 0.34, 0], [0.06, HY + 0.78, -0.16], 0.31, 0.05, a)]),
  bandana: (g, a) => g.up([ell([0, HY+0.099,0],[0.382,0.028,0.367],'#ffbf59'),ell([0, HY + 0.18, -0.01], [0.385, 0.23, 0.375], a), ball([0.1, HY + 0.06, -0.38], 0.09, a), ...rod([0.12, HY + 0.04, -0.4], [0.2, HY - 0.16, -0.46], 0.06, 0.04, a)]),
  skirt: (g, a, b) => { const s = g.legs[0].foot[2], t = g.legs[1].foot[2], w = Math.min(0.2, Math.abs(s - t) * 0.22), c = g.p.crouch || 0; return g.low([ell([0, 0.42 - c * 0.5, 0], [0.3, 0.38 - c * 0.5, 0.25 + w * 0.5], a), ell([0, 0.17, (s + t) * 0.2], [0.34, 0.16, 0.29 + w], a), ell([0, 0.07, (s + t) * 0.2], [0.35, 0.05, 0.3 + w], b)]); },
  // armor
  cap: (g, a, b) => g.up([ell([0, HY + 0.14, -0.02], [0.41, 0.33, 0.4], a), ell([0, HY + 0.06, -0.12], [0.4, 0.3, 0.3], a), ell([0, HY + 0.09, 0], [0.425, 0.05, 0.415], b), ball([0, HY + 0.47, -0.02], 0.07, b)]),
  helm: (g, a, b) => g.up([ell([0, HY + 0.13, -0.02], [0.42, 0.37, 0.41], a), ell([0, HY - 0.05, -0.12], [0.41, 0.36, 0.33], a), ell([0, HY + 0.1, 0], [0.435, 0.05, 0.425], b), ...rod([0, HY + 0.47, 0.18], [0, HY + 0.46, -0.3], 0.07, 0.07, b), ...rod([0, HY + 0.1, 0.4], [0, HY - 0.08, 0.36], 0.045, 0.04, b)]),
  crown: (g, a, b) => { const q = []; for (let i = 0; i < 20; i++) { const t = i / 20 * Math.PI * 2, x = Math.sin(t) * 0.36, z = Math.cos(t) * 0.34; q.push(ball([x, HY + 0.24, z], 0.075, b)); if (i % 4 === 0) q.push(...rod([x, HY + 0.28, z], [x * 1.1, HY + 0.58, z * 1.1], 0.08, 0.04, a)); } return g.up(q); },
  goggles: (g, a, b) => g.up([ell([0, HY + 0.02, -0.02], [0.375, 0.045, 0.345], a), ell([-0.13, HY + 0.01, 0.28], [0.12, 0.11, 0.09], a), ell([0.13, HY + 0.01, 0.28], [0.12, 0.11, 0.09], a), ell([-0.13, HY + 0.01, 0.35], [0.075, 0.07, 0.05], b), ell([0.13, HY + 0.01, 0.35], [0.075, 0.07, 0.05], b)]),
  necklace: (g, a, b) => g.up([...rod([-0.17, 1.12, 0.12], [0, 0.96, 0.24], 0.035, 0.035, a), ...rod([0.17, 1.12, 0.12], [0, 0.96, 0.24], 0.035, 0.035, a), ball([0, 0.93, 0.26], 0.075, b)]),
  cape: (g, a, b) => { const q = [ell([0, 1.12, -0.06], [0.3, 0.09, 0.22], b)], f = g.p.flow || 0; for (let i = 0; i <= 12; i++) { const t = i / 12, wave = Math.sin(6*t - f*6) * f*t;
      const x = wave * 0.09, y = 1.08 - t * (0.9 - f * 0.46) + wave * 0.08, z = -0.23 - t * (0.1 + f * 0.74);
      q.push(ell([x,y,z], [0.27 + t * 0.13, 0.092, 0.077], i === 11 ? b : a));
      for(const side of [-1,1]) q.push(ball([x+side*(0.239+t*0.124),y,z-0.024],0.049,b)); } return g.up(q); },
  chest: (g, a, b, metal) => { const q = [ell([0, 0.87, 0], [0.33, 0.35, 0.25], a), ell([0, 0.63, 0], [0.32, 0.08, 0.245], b)]; for (const s of [g.R, g.L]) { const m = s.elbow; q.push(...rod(s.sh, m, 0.14, 0.13, a), ball(s.sh, metal ? 0.2 : 0.165, metal ? b : a)); } for (const side of [-1,1]) q.push(...rod([side*0.21,1.08,0.19],[0,0.86,0.267],0.041,0.028,b),ball([side*0.24,0.7,0.17],0.045,'#ffce6d'));
    q.push(ball([0,0.87,0.284],0.072,metal?'#50dce7':'#ffbd4b'));
    if (metal) q.push(ell([0, 0.95, 0.12], [0.2, 0.16, 0.15], '#d3dde4')); else q.push(...rod([0, 1.08, 0.2], [0, 0.72, 0.25], 0.035, 0.035, b)); return g.up(q); },
  gloves: (g, a, b) => { const q = []; for (const s of [g.R, g.L]) { const m = s.hand.map((v, i) => v + (s.elbow[i] - v) * 0.66); q.push(ball(s.hand, 0.135, a), ...rod(s.hand, m, 0.12, 0.135, b)); } return g.up(q); },
  legs: (g, a, b) => { const q = [ell([0, 0.58 - (g.p.crouch || 0), 0], [0.29, 0.12, 0.23], a)]; for (const l of g.legs) { const k = l.knee; q.push(...rod(l.hip,k,0.16,0.135,a), ...rod(k,l.foot,0.124,0.09,a), ball([k[0], k[1], k[2] + 0.07], 0.1, b)); } return g.low(q); },
  boots: (g, a, b) => { const q = []; for (const l of g.legs) { const m = l.foot.map((v, i) => v + (l.knee[i] - v) * 0.72); q.push(ell([l.foot[0], l.foot[1] + 0.01, l.foot[2] + 0.05], [0.15, 0.125, 0.205], a), ...rod(l.foot, m, 0.135, 0.145, a), ball(m, 0.155, b)); } return g.low(q); },
  // off hand
  shield: (g, a, b) => { const h = g.L.hand, c = [h[0] + 0.1, h[1] + 0.05, h[2] + 0.06]; return g.up(move(turn([ell([0, 0, 0], [0.31, 0.34, 0.06], a), ell([0, 0, 0.05], [0.1, 0.1, 0.06], b)], rotY(35 * D)), c)); },
  quiver: (g, a, b) => g.up([...rod([0.16, 0.72, -0.27], [-0.14, 1.2, -0.29], 0.1, 0.11, a), ball([-0.18, 1.3, -0.29], 0.075, b), ball([-0.1, 1.31, -0.29], 0.06, b)]),
  book: (g, a, b) => g.up([ell([0.29, 0.62, 0.06], [0.07, 0.16, 0.14], a), ell([0.33, 0.62, 0.06], [0.05, 0.06, 0.05], b)]),
  dagger_off: (g) => g.p.hide ? [] : g.up(weapon('daggers', g.L.hand, (g.p.w2 ?? g.p.w) * D, (g.p.side || 0) * D)),
};
function held(type, g) {
  const p = g.p, w = p.w * D, side = -(p.side || 0) * D, h = g.R.hand;
  if (p.hide) return [];
  if (p.release && type === "pistol") return g.up([...weapon(type,h,w,side), ball([h[0], h[1]-0.31, h[2]+0.44],0.097,"#ffca55")]);
  if (type === 'gloves') return g.up([ball(g.R.hand, 0.17, '#d2483f'), ball(g.L.hand, 0.17, '#d2483f')]);
  if (type !== 'bow') return g.up(weapon(type, h, w, side));
  const c = g.L.hand, bend = p.draw || 0, pts = [], up = [];
  for (let i = -5; i <= 5; i++) { const t = i / 5; pts.push([c[0], c[1] + t * 0.62, c[2] + 0.1 - t * t * 0.26]); }
  for (let i = 0; i < 10; i++) up.push(...rod(pts[i], pts[i + 1], 0.05, 0.05, WOOD));
  const mid = bend ? g.R.hand : [c[0], c[1], c[2] - 0.16]; up.push(...rod(pts[0], mid, 0.02, 0.02, '#eee'), ...rod(mid, pts[10], 0.02, 0.02, '#eee'));
  for (const i of [0,5,10]) up.push(ball(pts[i],0.061,'#ecbb63'));
  if (bend) up.push(...rod(mid, [c[0], c[1], c[2] + 0.3], 0.03, 0.03, '#ffe0a0'));
  return g.up(up);
}
const HOLD = { sword: 112, daggers: 78, bow: 90, staff: 180, wand: 120, gloves: 90, pistol: 80, hammer: 60 };
const A = (ar, w, twist, lean, al, x = {}) => ({ armR: { a: ar[0], s: ar[1] }, armL: { a: al[0], s: al[1] }, w, twist, lean, legs: [-24, 24], ...x });
const SWINGS = {
  sword: { attack: [A([120, 45], 190, -45, -4, [50, 10], { side: 40 }), A([95, 20], 95, 5, 8, [30, 20], { side: 20 }), A([80, -25], 85, 50, 12, [10, 30], { side: -45 }), A([45, 5], 100, 20, 5, [30, 15])],
    heavy: [A([165, 10], 235, -20, -12, [60, 10]), A([175, 5], 205, -10, -6, [50, 10]), A([75, 0], 72, 15, 30, [20, 30]), A([50, 0], 55, 10, 22, [25, 20])] },
  daggers: { attack: [A([60, 40], 90, -40, 5, [80, 10]), A([100, -10], 90, 35, 14, [20, 40]), A([30, 40], 80, -35, 14, [100, -10]), A([40, 20], 80, 0, 6, [40, 20])],
    heavy: [A([20, 60], 60, -10, -10, [20, 60]), A([60, 60], 90, 0, 0, [60, 60], { side: 40 }), A([90, -20], 90, 0, 30, [90, -20], { side: -30 }), A([60, 0], 85, 0, 18, [60, 0])] },
  gloves: { attack: [A([20, 25], 90, -40, 4, [95, 0]), A([95, -8], 90, 40, 16, [50, 10]), A([50, 10], 90, -40, 16, [98, -8]), A([80, 0], 90, 0, 6, [90, 0])],
    heavy: [A([-30, 25], 90, -60, 0, [100, 0]), A([-45, 25], 90, -70, -6, [100, 0]), A([105, -5], 90, 55, 28, [10, 30]), A([90, 0], 90, 30, 14, [40, 20])] },
  bow: { attack: [A([80, -5], 90, 0, 0, [90, 0], { draw: 0.3 }), A([88, 5], 90, 0, -3, [90, 0], { draw: 1 }), A([70, 30], 90, 0, 3, [90, 0]), A([40, 15], 90, 0, 0, [70, 5])],
    heavy: [A([80, 0], 90, 0, -4, [92, 0], { draw: 0.6 }), A([90, 10], 90, 0, -8, [95, 0], { draw: 1.1 }), A([60, 50], 90, 0, 6, [92, 0]), A([40, 20], 90, 0, 0, [80, 0])] },
  staff: { attack: [A([110, 15], 200, -25, -6, [40, 20]), A([90, 0], 130, 15, 8, [80, 10]), A([85, 0], 105, 20, 10, [90, 10]), A([60, 5], 150, 5, 2, [30, 10])],
    heavy: [A([160, 10], 180, 0, -8, [150, 15]), A([170, 5], 180, 0, -10, [165, 10]), A([85, 0], 100, 10, 20, [90, 10]), A([65, 5], 140, 5, 8, [50, 10])] },
  wand: { attack: [A([130, 25], 190, -25, -4, [10, 20]), A([95, 0], 100, 15, 6, [10, 25]), A([85, -5], 80, 25, 8, [10, 25]), A([50, 5], 110, 5, 0, [5, 10])],
    heavy: [A([165, 25], 210, -30, -8, [30, 30]), A([150, 40], 200, -35, -8, [40, 30]), A([90, -10], 90, 30, 16, [20, 30]), A([60, 0], 100, 10, 6, [10, 15])] },
  pistol: { attack: [A([85, 0], 90, 0, 0, [10, 20]), A([92, 0], 92, 0, 4, [10, 20]), A([118, 0], 130, -8, -8, [10, 25]), A([70, 5], 95, 0, 0, [5, 15])],
    heavy: [A([85, 0], 90, 0, 4, [80, -10]), A([90, 0], 90, 0, 8, [85, -10]), A([130, 5], 145, -15, -16, [40, 30]), A([75, 5], 95, 0, 0, [20, 15])] },
};

const KNEEL = { legs: [-50, 62], crouch: 0.2 };
const WORK = {
  chop: [A([125, 40], 195, -45, -4, [105, -5]), A([100, 15], 125, 5, 6, [85, 0]), A([82, -20], 88, 48, 12, [70, 5]), A([80, -14], 92, 40, 10, [70, 5])],
  mine: [A([150, 5], 215, -10, -8, [135, 10]), A([170, 5], 232, -10, -12, [150, 10]), A([62, 0], 74, 12, 28, [60, 0]), A([68, 0], 86, 8, 20, [62, 0])],
  fish: [A([140, 12], 215, -15, -8, [60, 15]), A([95, 0], 95, 10, 10, [85, -5]), A([66, 0], 122, 0, 0, [72, -10], { legs: [-12, 14] }), A([70, 0], 116, 0, 3, [76, -10], { legs: [-12, 14] })],
  forage: [A([60, 25], 85, -10, 34, [50, 10], KNEEL), A([48, 5], 62, 5, 38, [62, 0], KNEEL), A([46, -18], 58, 18, 38, [66, -10], KNEEL), A([62, 0], 90, 6, 28, [80, 0], KNEEL)],
  dig: [A([62, 8], 22, -8, 10, [92, -6]), A([38, 4], 14, 0, 30, [66, 0], { crouch: 0.07 }), A([62, 0], 66, 14, 18, [76, 0]), A([98, 34], 112, 58, -4, [108, 0])],
};
// Idle, run and so on are shared by every weapon, so one set of armor frames fits all classes.
export function pose(w, anim, f) {
  const rest = { a: 24, s: 12 }, base = { armR: rest, armL: { ...rest }, w: HOLD[w] ?? 90, legs: [-6, 6], twist: 0, lean: 0 };
  if (w === 'wheel') return {...base,wheel:f};
  if (w === 'brawl'||w === 'fists'||w === 'powder') return {...base,...piratePose(anim,f)};
  if (w === 'martial') return {...base,...martialPose(anim,f)};
  if (w === 'casting') return { ...base, ...castPose(anim,f) };
  if (w === 'veil') return {...base,...veilPose(anim,f)};
  if (w === 'blades') return { ...base, ...bladePose(anim,f) };
  if (w === 'salvo') return {...base,...salvoPose(anim,f)};
  if (w === 'archery') return { ...base, ...archeryPose(anim,f) };
  if (w === 'swing') return { ...base, ...swingPose(anim,f) };
  if (w === 'thrust') {
    const heavy = anim === 'lance', high = anim === 'jab_high';
    // Guard, coil, drive, contact on frame four, then draw the point back.
    const t = (heavy ? [.33,.12,0,.39,1,.97,.65,.33] :
      high ? [.36,.25,.13,.56,1,.87,.59,.36] : [.33,.2,.06,.48,.96,.88,.6,.33])[f];
    const lean = -5 + t*(heavy ? 22 : 16);
    return { ...base, thrust: -.41 + .91*t, height: high ? .96 : heavy ? .76 : .83,
      drive: -.12 + t*(heavy ? .41 : .34), lean, w: 90+lean, bend: .22-.17*t,
      legs: [-43, 21+t*(heavy ? 42 : 30)], crouch: heavy ? .15-.055*t : .08 };
  }
  if (WATER.some(([a]) => a === anim)) return waterPose(base, anim, f);
  if (w !== 'hammer') return motion(base, w, anim, f, WORK[anim] || SWINGS[w]?.[anim]);
  if (anim === 'idle') return { ...base, y: Math.sin(f*Math.PI/4)*.028, blink:f===6, w:66+Math.sin(f*Math.PI/4)*4 };
  // The hammer hangs at the apex before accelerating into frame 6.
  const [arm,angle,lean] = [[114,149,1],[139,184,-3],[155,205,-6],[166,218,-8],[165,216,-7],[127,172,3],[64,78,21],[62,76,23],[76,97,16],[71,91,14],[75,99,12],[91,122,7]][f];
  return A([arm,9],angle,8-lean*.25,lean,[60+lean*.5,12],{crouch:Math.max(0,lean)*.003});
}

function smith(a,f){
  const g=rig(pose('hammer',a,f)), L=LOOKS.blacksmith, brass='#ffc25b', leather='#512937';
  const extra=[ell([0,1.64,0],[.365,.086,.345],leather),ell([0,.59,.02],[.306,.07,.256],leather),
    ball([0,.59,.282],.067,brass),ell([0,1.4,.307],[.09,.067,.061],'#e28e64')];
  for(const s of [-1,1]){
    extra.push(ell([s*.138,1.66,.29],[.132,.114,.076],brass),ball([s*.138,1.66,.33],.092,'#284056'),
      ball([s*.16,1.69,.405],.031,'#aff4eb'),ball([s*.33,1.36,.05],.051,brass),
      ...rod([s*.045,1.36,.339],[s*.218,1.275,.26],.062,.035,'#ffebc1'),
      ...rod([s*.116,1.25,.29],[s*.082,1.04,.34],.092,.04,'#b9aba7'),
      ball([s*.082,1.08,.348],.049,brass),ball([s*.207,.79,.232],.031,brass));
  }
  for(const arm of [g.L,g.R])extra.push(ball(arm.hand,.124,leather),ball(arm.elbow,.123,'#cf7543'));
  return [...body(L,g),...g.up(extra),...held('hammer',g)];
}
// Zahra of Amberwell. Same hammering poses, her own clothes.
function sandsmith(a, f) {
  const g = rig(pose('hammer', a, f)), gold = '#ffc84a', teal = '#2f9c96', white = '#f3e6cc';
  const L = { skin: '#a5683f', hair: '#2b1b2e', main: white, trim: teal, legs: '#8a4a3a', boots: '#5a3425', apron: '#7a3f34', flat: true };
  const extra = [ell([0, HY + 0.13, -0.05], [0.375, 0.27, 0.36], teal), ell([0, HY + 0.14, 0.02], [0.385, 0.05, 0.37], gold),
    ...rod([0.12, HY + 0.05, -0.32], [0.2, 0.92, -0.4], 0.13, 0.06, teal), ell([0, 1.15, 0.02], [0.25, 0.08, 0.22], teal), ball([0, 1.09, 0.235], 0.05, gold)];
  for (const s of [-1, 1]) extra.push(ball([s * 0.335, HY - 0.13, 0.03], 0.05, gold), ...rod([s * 0.3, HY - 0.02, 0.12], [s * 0.3, HY - 0.3, 0.06], 0.06, 0.035, L.hair),
    ell([s * 0.13, HY - 0.05, 0.31], [0.05, 0.03, 0.02], '#d98a62'));
  for (const arm of [g.L, g.R]) extra.push(ball(arm.hand, 0.118, '#7a3f34'), ball(arm.elbow, 0.12, gold));
  return [...body(L, g), ...g.up(extra), ...held('hammer', g)];
}
const RAT = { col: '#927581', belly: '#cbb7ab', leg: 0.2, legR: 0.07, legCol: '#d99a94', body: [0.32, 0.32, 0.46], neck: 0.02, headUp: 0.06, head: [0.23, 0.22, 0.26], snout: 0.34, eye: '#d2263a', round: true, inner: '#e8aaa2', tail: [0.07, 0.03], tailUp: 0.6, tailCol: '#d99a94' };
const COY = { col: '#e48740', belly: '#ead3ab', leg: 0.46, legR: 0.075, body: [0.23, 0.26, 0.5], neck: 0.12, headUp: 0.3, head: [0.21, 0.2, 0.22], snout: 0.36, eye: '#ffd23d', mane: '#7d5532', tail: [0.09, 0.15], tailUp: 1, tailCol: '#a87543', tip: '#5a3b24' };

export const CREATURES = {
  slime: { cols: MOB, frame: slime }, giant_rat: { cols: MOB, frame: (a, f) => beast(RAT, a, f) }, coyote: { cols: MOB, frame: (a, f) => beast(COY, a, f) },
  blacksmith: { cols: NPC, frame: smith },
  sandsmith: { cols: NPC, frame: sandsmith },
};
export const CLASS_WEAPONS = { fighter: ['sword'], ranger: ['bow'], thief: ['daggers'], magician: ['staff', 'wand'], pirate: ['gloves', 'pistol'] };
export const ALL_WEAPONS = Object.values(CLASS_WEAPONS).flat();
const dyed = (L, d) => (d ? { ...L, trim: d[1], ...(L.vest ? { vest: d[0] } : { main: d[0] }), ...(L.scarf ? { scarf: d[1] } : {}) } : L);
export const DRESS = { ranger: { head: ['hood', 'main'] }, magician: { head: ['hat', 'main', 'trim'], legs: ['skirt', 'main', 'trim'] }, pirate: { head: ['bandana', 'bandana'] } };
// Shapes for one frame. The body is complete; every other layer flags its own shapes and lists the body as cover.
const DUMMY = { skin: '#fff', hair: '#fff', main: '#fff', trim: '#fff', legs: '#fff', boots: '#fff', flat: true };
// Cloth and the pointed hat fold around the shoulders during the tumble.
function tucked(g, k, parts) {
  if (!g.p.tuck || !['cape','hat','skirt'].includes(k)) return parts;
  const scale = k === 'hat' ? 0.78 : 0.61;
  const pivot = [0,0.61 + g.p.rollY,0];
  return parts.map(p => ({ ...p, c: p.c.map((v,i) => pivot[i] + (v-pivot[i])*scale),
    A: p.A.map(v => v * (k === 'hat' ? 0.94 : 0.83)) }));
}
const mark = (cover, q) => [...cover, ...q.map((v) => ({ ...v, own: true }))];
export const bodyFrame = (cls, w, a, f, dye, female = false) => body(dyed(LOOKS[cls], dye), rig(pose(w, a, f)), cls, female);
export const dressFrame = (cls, slot, w, a, f, dye) => { const [k, ...c] = DRESS[cls][slot], L = dyed(LOOKS[cls], dye), g = rig(pose(w, a, f)); return mark(body(DUMMY, g), tucked(g, k, GEAR[k](g, ...c.map((n) => (n === 'bandana' && dye ? dye[1] : L[n]))))); };
export function gearFrame([k,...c],w,a,f,id) {
  const g=rig(pose(w,a,f));
  if (w === 'martial' && k === 'shield') return g.p.guard ? mark(body(DUMMY,g),shield(g)) : [];
  if ((w === 'veil' || w === 'blades') && k === 'dagger_off') return mark(body(DUMMY,g),fitReach(bladeWeapon(g,id,true)));
  const parts=id==="grubtooth_shiv" ? fitReach(relic("daggers",g,true)) : id==="scorpion_fang" ? fitReach(sunRelic("daggers",g,true)) : GEAR[k](g,...c);
  if(armor.has(id)) parts.push(...trim(id,g));
  if(desert.has(id)) parts.push(...sunTrim(id,g));
  return mark(body(DUMMY,g),tucked(g,k,parts));
}
export const weaponFrame = (w, a, f, named = false) => {
  const g = rig(pose(w, a, f));
  if (w === 'brawl'||w === 'fists'||w === 'powder') return mark(body(DUMMY,g),pirateWeapon(g,named));
  if (w === 'martial' && (!g.p.swing || g.p.swing.pole !== (named==='vanguard_spear'))) return [];
  if (w === 'casting') return mark(body(DUMMY,g),castWeapon(g,named));
  if (w === 'veil' || w === 'blades') return mark(body(DUMMY,g),fitReach(bladeWeapon(g,named)));
  if (w === 'archery'||w === 'salvo') return mark(body(DUMMY,g),archeryWeapon(g,named));
  const parts = spares.has(named) ? spare(named, g, { rod, ball }) :
    named ? (desert.has(named) ? sunRelic(w,g) : relic(w,g)) : held(w, g);
  // The thrust fits its cell at full length. Radial clamping bends the tip off axis.
  return mark(body(DUMMY, g), w === 'thrust' || w === 'swing' || w === 'martial' ? parts : fitReach(parts));
};
export const toolFrame = (a, f) => { const g = rig(pose('sword', a, f)); return mark(body(DUMMY, g), fitReach(g.up(tool(a, g.R.hand, g.p.w * D)), a === "dig")); };

// Foreshorten only the extended end of a held item. Preserve the hand anchor
// and leave room for its outline in every camera direction.
function fitReach(parts, shovel = false) {
  for (const p of parts) {
    const [x,y,z] = p.c, r = Math.hypot(x,z);
    const reach = 1.375;
    p.c[1] = Math.min(2.52,Math.max(y,(Math.min(r,reach)*0.353-(shovel ? 0.12 : 0.265))/0.936));
    if (r > reach) {
      const scale = reach / r;
      p.c = [x * scale, p.c[1], z * scale];
    }
  }
  return parts;
}
