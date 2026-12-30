// Shared by every layer. Angles are in degrees, motion is in world units.
const mix = (a, b, t) => a + (b - a) * t;
function between(a, b, t) {
  const arm = (u, v) => ({ a: mix(u.a, v.a, t), s: mix(u.s, v.s, t) });
  const p = { armR: arm(a.armR, b.armR), armL: arm(a.armL, b.armL),
    legs: a.legs.map((v, i) => mix(v, b.legs[i], t)) };
  for (const k of ['w', 'side', 'twist', 'lean', 'draw', 'crouch', 'flow', 'y'])
    p[k] = mix(a[k] || 0, b[k] || 0, t);
  return p;
}

export function motion(base, w, anim, f, keys) {
  const arm = (a, s = 10) => ({ a, s });
  const phase = f * Math.PI / 4;
  if (anim === 'idle') return { ...base, blink: f === 6,
    armR: arm(24 + 5 * Math.sin(phase)), armL: arm(20 + 4 * Math.sin(phase - 1)),
    y: 0.027 * Math.sin(phase), twist: 3 * Math.cos(phase),
    flow: 0.08 + 0.06 * Math.cos(phase), w: base.w + 3 * Math.sin(phase) };
  if (anim === 'run') {
    // Contact, compression, passing, push-off, flight. The trailing heel folds up.
    const leg = i => [36, 12, -17, -43, -51, -37, -13, 19, 45, 51][i];
    const heel = i => [0, 0, 0, 0.035, 0.16, 0.28, 0.24, 0.13, 0.12, 0.08][i];
    const i = f % 5, other = (f + 5) % 10;
    const swing = Math.cos((f + 0.25) * Math.PI / 5);
    return { ...base, legs: [leg(f), leg(other)], lift: [heel(f), heel(other)],
      armR: arm(20 - swing * 46, 15), armL: arm(20 + swing * 46, 15),
      lean: [12, 16, 15, 13, 10][i], twist: -14 * swing,
      y: [0, -0.055, -0.02, 0.038, 0.073][i], flow: [0.77, 0.83, 0.68, 0.57, 0.63][i],
      w: base.w - swing * 21, stride: true };
  }
  if (anim === 'roll') return { ...base, legs: [75, 51], armR: arm(88, -8), armL: arm(70, -5),
    lean: [30, 55, 66, 68, 68, 61, 42, 18][f], crouch: [0.19,0.22,0.24,0.24,0.24,0.23,0.2,0.1][f],
    roll: [0, 34, 91, 151, 213, 274, 331, 0][f], flow: [0.4,0.45,0.16,0.1,0.1,0.13,0.26,0.4][f],
    rollY: [0,-0.03,0.14,0.08,-0.29,-0.24,-0.09,0][f], tuck: f > 0 && f < 7, hide: true };
  if (anim === 'jump') return { ...base, legs: [[28,-46],[54,-35],[19,-18],[-15,22]][f],
    lift: [[0.13,0.18],[0.22,0.19],[0.08,0.12],[0,0]][f],
    armR: arm([43,69,56,36][f], 31), armL: arm([19,46,79,42][f], 37),
    lean: [15,4,-6,21][f], flow: [0.52,0.68,0.85,0.36][f], crouch: f === 3 ? 0.17 : 0 };
  if (anim === 'hurt') return { ...base, legs: [-20,25], armR: arm(50,39), armL: arm(50,39),
    lean: f ? -7 : -23, twist: f ? 6 : -14, crouch: f ? 0.09 : 0, blink: !f };
  const [a,b,c,d] = keys;
  if (anim === "fish") return [between(base,a,0.55),a,between(a,b,0.32),b,
    between(b,c,0.7),c,between(c,d,0.65),d][f];
  // Frames 0..3 lead to contact, 4 strikes, 5..7 settle. Work loops return to their starting posture.
  const combat = anim === 'attack' || anim === 'heavy';
  const start = combat ? base : between(d, a, 0.45);
  const poses = [between(start,a,0.42),a,between(a,b,0.55),b,c,between(c,d,0.46),d,between(d,start,0.6)];
  const p = { ...poses[f] };
  if (["dig","mine","chop"].includes(anim)) p.grip = anim === "dig" ? -0.32 : 0.21;
  const force = anim === 'heavy' ? 1.25 : 0.8;
  p.flow = [0.17,0.24,0.36,0.43,0.54,0.64,0.42,0.23][f] * force;
  if (combat) {
    p.crouch = [0.02,0.07,0.06,0.02,0.09,0.08,0.045,0.01][f] * force;
    p.drive = [-0.02,-0.08,-0.07,0,0.105,0.085,0.035,0][f] * force;
    p.release = f === 4;
    if (w === 'bow' && f < 4) p.draw = Math.max(0.17,p.draw || 0);
  }
  return p;
}

// Pivot the whole skeleton about the chest. Pitching just the upper body
// would leave the boots hanging straight down during a dive.
export function waterPose(base, anim, f) {
  const t = f * Math.PI / 4, kick = Math.sin(t), roll = Math.cos(t);
  const tread = anim === 'tread', crawl = anim === 'swim';
  const pitch = {tread: 9, swim: 48, dive: 121, glide: 76, rise: -16}[anim];
  const arm = side => {
    if (tread) return {a: 64 + side * 26 * roll, s: 50 + 20 * kick};
    // Alternate the reach, catch, pull and high recovery on the surface.
    if (crawl) {
      const i = (f + (side < 0 ? 4 : 0)) % 8;
      return {a: [161,130,81,37,4,-31,-112,-176][i], s: [11,25,39,30,18,40,62,32][i]};
    }
    // Two-handed sweep, with a narrow glide after the recovery.
    return {a: [167,163,139,99,49,18,58,133][f], s: [5,9,38,68,56,23,14,10][f]};
  };
  const spread = tread ? 38 : 25;
  return {...base, water: pitch + (tread ? 2 : 5) * roll,
    bob: (crawl ? .28 : tread ? .05 : .16) + .05 * Math.sin(2*t-.6),
    armR: arm(-1), armL: arm(1), twist: (crawl ? 17 : 5) * kick,
    flow: .56 + .2 * roll, legs: [spread*kick, -spread*kick],
    lift: [.12 * Math.max(0, -roll), .12 * Math.max(0, roll)]};
}
