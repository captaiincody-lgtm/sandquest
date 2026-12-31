import { rod,ball } from './raster.js';
import { ITEMS } from './catalog.js';

// Right-hand height and reach, weapon pitch, torso turn, crouch and weight shift.
// The lead hand traces the spell while the weapon winds up.
const keys = {
  ember_cast:[[.86,.25,65,-12,.09,0],[1.04,.14,105,-30,.12,-.06],[1.26,.19,70,-22,.05,-.04],
    [1.04,.56,3,9,.09,.12],[.85,.5,-12,20,.16,.09],[.84,.32,40,4,.08,0]],
  fire_surge:[[.78,.3,37,-5,.1,0],[.75,.14,81,-36,.2,-.08],[1.14,.05,105,-49,.13,-.11],[1.35,.24,81,-21,.03,-.04],
    [1.09,.51,6,12,.12,.1],[.84,.51,-11,27,.21,.1],[.8,.4,3,20,.18,.05],[.87,.28,51,3,.08,0]],
  spark_cast:[[.91,.34,34,0,.04,0],[1.04,.2,86,-26,.1,-.04],[1.19,.27,52,-11,.04,0],
    [1.02,.53,0,12,.05,.08],[1.18,.43,36,15,.07,.01],[.91,.33,28,0,.04,0]],
  storm_cast:[[.86,.24,62,-15,.07,0],[1.09,.04,104,-38,.11,-.06],[1.32,.22,80,-24,.03,-.05],
    [1,.55,1,12,.06,.1],[1.12,.46,32,25,.12,.05],[.92,.29,48,2,.05,0]],
  sun_cast:[[.9,.29,68,0,.04,0],[1.12,.29,84,-9,.05,-.02],[1.38,.26,85,-14,.01,0],
    [1.09,.5,12,5,.04,.06],[1,.44,24,12,.07,.05],[.91,.29,65,0,.04,0]],
  sun_smite:[[.89,.29,62,0,.06,0],[1.11,.08,121,-35,.13,-.06],[1.34,-.08,137,-50,.07,-.10],[1.4,.21,72,-22,.02,-.03],
    [.84,.48,-19,16,.17,.13],[.74,.34,-20,45,.22,.13],[.79,.32,0,30,.14,.07],[.92,.28,53,6,.07,0]]
};
export const CASTS=Object.entries(keys).map(([k,v])=>[k,v.length]);

export function castPose(move,f) {
  const frames=keys[move], contact=frames.length/2;
  const [y,z,pitch,twist,crouch,drive]=frames[f];
  const charge=f<contact ? (f+1)/contact : 0;
  const holy=move.startsWith('sun'), fire=move.startsWith('fire') || move.startsWith('ember');
  const reach=move==='sun_smite' ? -.19 : holy ? .43 : fire ? .35 : .21;
  return {twist,crouch,drive,legs:[-28,27+drive*120],flow:charge*.58,
    cast:{pitch:pitch*Math.PI/180,holy,fire,charge,f,
      R:[-.34,y,z],L:[.32,.72+charge*(holy ? .54:.39),.1+charge*reach]}};
}

export function castArms(c,R,L) {
  for (const [arm,hand,side] of [[R,c.R,-1],[L,c.L,1]]) {
    arm.hand=hand;
    arm.elbow=arm.sh.map((v,i)=>(v+hand[i])*.5);
    arm.elbow[0]+=.11*side;
    arm.elbow[1]-=.12;
    arm.elbow[2]-=.08;
  }
}

export function castWeapon(g,id) {
  const c=g.p.cast, [x,y,z]=c.R, sin=Math.sin(c.pitch), cos=Math.cos(c.pitch);
  const item=ITEMS[id], wand=item.held?.[0]==='wand'||id==='willow_wand';
  const [,wood,crystal]=item.held?.[1]?item.held:item.icon;
  const len=wand ? .44:.73;
  const at=(t,u=0,v=0)=>[x+v,y+sin*t+cos*u,z+cos*t-sin*u];
  const q=[...rod(at(wand?-.12:-.57),at(len),wand ? .036:.048,.049,wood),
    ball(at(wand?-.12:-.57),.065,'#efbd61'),ball(at(len-.16),.077,'#ffcd79')];
  for(const side of [-1,1]) {
    q.push(...rod(at(len-.12),at(len+.035,side*(wand ? .09:.15)),.055,.02,crystal));
  }
  q.push(ball(at(len),wand ? .092:.13,crystal),ball(at(len,.04,-.06),.051,'#fffde0'));
  // Tiny embers, forked lightning and a rotating sunburst stay attached to the focus.
  const hot=c.fire?'#ff7033':c.holy?'#ffd255':'#66caff';
  if(c.charge) {
    const r=.09+.17*c.charge;
    const orb=(a,d)=>at(len+d*Math.cos(a),d*Math.sin(a),-.07);
    for(let i=0;i<(c.holy?8:5);i++) {
      const a=i*Math.PI*2/(c.holy?8:5)+c.f*.42;
      if(c.holy) q.push(...rod(orb(a,.155),orb(a,r),.031,.015,hot));
      else if(c.fire) {
        const p=orb(a,r*.75);
        q.push(...rod(p,[p[0],p[1]+r*.72,p[2]-.04],.06,.017,hot));
      } else {
        const mid=orb(a+.38,r*.8);
        q.push(...rod(at(len),mid,.027,.03,hot),...rod(mid,orb(a,r*1.16),.027,.016,'#d6faff'));
      }
    }
    q.push(ball(at(len,0,-.07),.06+.072*c.charge,'#fffce5'));
  }
  return g.up(q);
}
