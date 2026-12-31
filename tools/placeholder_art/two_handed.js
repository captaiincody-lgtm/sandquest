// Columns are the windup, contact (6), follow-through and recovery.
// Each key sets torso yaw, weapon yaw relative to the shoulders, elevation,
// grip height and forward reach, knee compression and body drive.
export const REAP = [['reap',10]];
export const FURY = ['hew','backswing','cleave','rupture'].map(name => [name,10]);
const keys = {
  reap: [
    [-18,-18,  4,.93,.37,.07,0], [-41,-38,  6,.96,.34,.11,-.07],
    [-54,-49,  8,.98,.33,.13,-.11], [-30,-28,  5,.95,.41,.10,0],
    [  4, -4,  0,.91,.46,.08,.10], [ 40, 28, -3,.88,.42,.09,.09],
    [ 61, 46, -1,.91,.35,.09,.04], [ 18, 22,  5,.94,.36,.07,0]],
  hew: [
    [-12,-14, 30,.91,.38,.06,0], [-35,-35, 44,1.03,.32,.10,-.06],
    [-52,-53, 51,1.09,.31,.13,-.11], [-43,-46, 44,1.13,.37,.09,-.05],
    [  8,-10,-10,.90,.40,.13,.08], [ 36, 19,-23,.87,.38,.16,.09],
    [ 56, 31,-23,.84,.34,.18,.07], [ 71, 33,-18,.87,.34,.16,.03]],
  // Angles stay unwrapped through the turn. The first cut drags the
  // shoulders around, then the planted leg drives them ahead of the steel.
  backswing: [
    [ 71, 33,-18,.87,.34,.16,.03], [122, 18,-14,.87,.36,.18,.02],
    [182,  4,-12,.91,.39,.15,0],  [245,-12, -9,.93,.42,.10,-.03],
    [370,-10,  2,.95,.41,.10,.06], [394, 13, 14,1.02,.37,.11,.07],
    [416, 24, 23,1.05,.35,.12,.04], [424, 30, 28,1.08,.35,.13,.02]],
  cleave: [
    [ 64, 30, 28,1.08,.35,.13,.02], [ 57, 39, 47,1.13,.35,.10,0],
    [ 41, 40, 80,1.32,.39,.04,-.06], [ 18, 22, 74,1.33,.41,.05,-.04],
    [ -4,  2,-15,.83,.37,.18,.13], [-21,-14,-19,.76,.36,.22,.16],
    [-25,-16,-18,.77,.36,.20,.11], [-10, -8,  3,.85,.40,.10,.02]],
  rupture: [
    [-11,-13,  8,.85,.40,.15,0], [-23,-22, 64,1.11,.37,.11,-.04],
    [-19,-12, 90,1.44,.44,.02,-.10], [-12, -6, 81,1.45,.44,.01,-.06],
    [  0,  0,-17,.81,.36,.19,.18], [  0,  0,-16,.78,.36,.23,.17],
    [  0,  0,-17,.76,.36,.21,.15], [ -6,-10,  2,.84,.4,.10,.02]]
};

// Ease out of the windup, then move quickly through the last part of the arc.
// Frame six is contact, independent of attack speed.
for (const frames of Object.values(keys)) {
  const between = t => frames[3].map((v,i) => v+(frames[4][i]-v)*t);
  frames.splice(4,0,between(.27),between(.61));
}

// Pelvis, rear and lead stride angles, then the height of each boot.
// Ease the stance in for the pivot, widen it again to arrest the blade.
const steps = {
  hew: [[0,-37,32],[0,-37,32],[0,-37,32],[0,-37,32],[0,-37,32],[0,-37,32],
    [0,-37,40],[8,-27,37,.07],[18,-19,33,.14],[34,-15,27,.13]],
  backswing: [[34,-15,27,.13],[87,-9,14,.07],[153,-12,11],[215,-20,6,0,.12],
    [271,-25,8,0,.17],[315,-27,19,0,.10],[350,-34,35],[364,-34,36],
    [378,-30,36,.08],[388,-24,35,.07]],
  cleave: [[28,-24,35,.07],[22,-27,35,.04],[14,-32,35],[6,-33,35],[3,-34,39],
    [0,-35,44],[0,-37,50],[0,-37,50],[0,-37,50],[0,-37,34]]
};

export function swingPose(move,frame) {
  const [twist,yaw,pitch,y,z,crouch,drive] = keys[move][frame];
  const a = yaw*Math.PI/180, b = pitch*Math.PI/180, pole = move === 'reap';
  const axis = [Math.sin(a)*Math.cos(b),Math.sin(b),Math.cos(a)*Math.cos(b)];
  const edge = [-Math.sin(a)*Math.sin(b),Math.cos(b),-Math.cos(a)*Math.sin(b)];
  const center = [Math.sin(a)*.14,y,pole ? Math.max(z,.48) : z];
  const at = (t,u=0) => center.map((v,i) => v+t*axis[i]+u*edge[i]);
  const [pivot,rear,lead,r=0,l=0] = steps[move]?.[frame] ?? [0,-37,32+drive*95];
  return { twist,crouch,drive,pivot,legs:[rear,lead],lift:[r,l], swing:{at,pole,half: pole ? .29 : .143} };
}

export function swingWeapon(g,metal,trim,{rod,ball}) {
  const {at,pole,half} = g.p.swing;
  const parts = [];
  const line = (t,end,r,s,color,u=0) => parts.push(...rod(at(t,u),at(end,u),r,s,color));
  if (pole) {
    line(-.96,.73,.043,.043,'#ad6835');
    parts.push(ball(at(-.96),.058,'#efbd61'));
    for (const h of [-half,half]) line(h-.14,h+.14,.05,.05,trim);
    parts.push(...rod(at(.70,-.11),at(.70,.11),.034,.034,'#efbd61'));
    line(.71,.81,.05,.115,metal);
    line(.81,.96,.115,.012,metal);
    line(.77,.96,.034,.01,'#ffffff');
  } else {
    line(-.35,.30,.053,.053,'#553345');
    parts.push(ball(at(-.35),.083,trim),...rod(at(.29,-.22),at(.29,.22),.055,.055,trim));
    for (const side of [-1,1]) line(.36,.86,.112,.122,metal,side*.089);
    line(.85,1.015,.175,.04,metal);
    line(.36,.87,.042,.035,'#ffe4ac',.186);
    line(.41,.83,.039,.031,trim,-.17);
    parts.push(ball(at(.3),.082,'#ffc451'));
  }
  return g.up(parts);
}
