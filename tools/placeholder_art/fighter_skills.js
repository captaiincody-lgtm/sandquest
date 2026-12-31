import {ball,ell,move,turn,rotY} from './raster.js';

export const MARTIAL=[['brace',6],['shield_drop',8],['plunge',10],['maul',8]];

// Shield hand height and reach, compression, weight shift, shoulders, stride.
const shieldKeys={
  brace:[[.81,.23,.08,0,12,0],[1.03,.32,.16,-.06,17,0],[1.19,.48,.12,-.04,4,0],
    [1.12,.63,.14,.09,-12,0],[1.07,.59,.16,.13,-8,42],[1.13,.57,.11,.12,-14,-42]],
  shield_drop:[[.85,.28,.07,0,9,0],[1.2,.29,.14,-.06,14,0],[1.61,.26,.04,-.09,8,0],
    [1.44,.52,.06,.04,-4,0],[.57,.61,.21,.17,-13,0],[.54,.59,.22,.15,-13,0],
    [.68,.47,.19,.1,-5,0],[.91,.33,.09,0,6,0]]
};
// Two closed grips share a rigid shaft. Set the pitch in world space before
// turning the shoulders. The spear point stops at boot level on landing.
const dive=[
  [24,.86,.4,.14,-.05],[43,.88,.4,.22,-.08],[62,1.12,.41,.05,0],
  [38,1.22,.48,0,.02],[2,1.16,.51,0,.04],[-29,1.13,.44,.02,.07],
  [-61,1.06,.39,.03,.08],[-81,1.01,.39,.06,.11],[-83,1.13,.4,.18,.14],[-52,.98,.43,.12,.06]
];
export function martialPose(anim,f) {
  if(shieldKeys[anim]) {
    const [y,z,crouch,drive,twist,stride]=shieldKeys[anim][f];
    return {crouch,drive,twist,legs:stride?[-stride,stride]:[-34,39],
      lift:[stride<0?.11:0,stride>0?.11:0],
      guard:{L:[.12,y,z],R:[-.28,1.01+(y-1)*.43,.27]}};
  }
  const pole=anim==='plunge';
  const [pitch,y,z,crouch,drive]=pole?dive[f]:[
    [-16,.94,.39,.11,0],[-9,.9,.42,.17,0],[0,.94,.45,.16,0],[7,1.02,.46,.1,0],
    [15,1.06,.44,.07,0],[9,1,.43,.09,0],[1,.97,.4,.12,0],[-12,.93,.39,.13,0]
  ][f];
  const b=pitch*Math.PI/180,s=Math.sin(b),c=Math.cos(b);
  const at=(t,u=0)=>pole?[-.32,y+t*s+u*c,z+t*c-u*s]:
    [-.08-.85*(t*c-u*s),y+t*s+u*c,z+.527*(t*c-u*s)];
  const flight=pole&&f>=2&&f<=7;
  return {crouch,drive,twist:pole?0:8,legs:pole?[-32,36]:[-22,27],
    lift:flight?[.22,.12]:pole?[0,0]:[.13*Math.max(0,Math.sin(f*Math.PI/4)),.13*Math.max(0,-Math.sin(f*Math.PI/4))],
    swing:{at,pole,half:pole?.28:.143}};
}

export function shield(g) {
  const [x,y,z]=g.L.hand;
  const q=[ell([0,0,0],[.39,.45,.09],'#acbed2'),ell([0,0,.045],[.35,.41,.09],'#305086'),
    ell([0,0,.13],[.29,.047,.02],'#e5af55'),ell([0,0,.13],[.046,.36,.02],'#ffd674'),
    ball([0,0,.15],.126,'#ffce69'),ball([0,.02,.21],.075,'#edffff')];
  for(let i=0;i<8;i++) q.push(ball([.326*Math.cos(i*Math.PI/4),.38*Math.sin(i*Math.PI/4),.095],.033,'#fff3c3'));
  return g.up(move(turn(q,rotY(.41)),[x,y+.035,z+.08]));
}
