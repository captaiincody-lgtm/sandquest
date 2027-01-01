import { rod, ball } from './raster.js';
import { ITEMS } from './catalog.js';

export const BLADES = ['quick_cut','return_cut','blade_turn','low_lunge','star_cast'].map(a=>[a,8]);
const D = Math.PI/180;
// Hand keys are lateral offset, height, reach, yaw and elevation in torso space.
// The rear hand can carry a second blade, brace a lunge or throw a star.
const guard = [-.36,.85,.25,-25,30], open = [.35,.88,.23,25,12];
const pull = [-.56,1.20,-.12,-74,55], reach = [-.18,1.04,.56,12,-6];
const through = [.07,.78,.34,52,-20], back = [.51,.86,-.21,80,-30];
const mirror = ([x,y,z,yaw,pitch]) => [-x,y,z,-yaw,pitch];
const mix = (a,b,t) => a.map((v,i)=>v+(b[i]-v)*t);
const cuts = {
  quick_cut: [
    [guard,guard,pull,mix(pull,reach,.35),reach,through,through,guard],
    [open,open,[.16,1.12,.38,8,26],open,back,back,open,open],
    [-8,-24,-49,-29,11,45,51,12]],
  return_cut: [
    [through,through,[.06,.79,.39,50,-18],[-.14,.84,.47,26,-7],
      [-.25,1.04,.53,-4,16],[-.49,1.16,.32,-30,43],pull,guard],
    [open,back,mirror(pull),mirror(mix(pull,reach,.3)),mirror(reach),mirror(through),open,open],
    [15,37,48,29,-9,-39,-43,-12]],
  blade_turn: [
    [guard,[-.33,.91,.33,-15,20],[-.64,.91,.19,-56,5],[-.73,.93,.02,-78,0],
      [-.76,.98,.01,-86,0],[-.73,.96,.02,-80,3],[-.66,.89,.18,-48,8],guard],
    null,[-10,-43,-16,48,124,207,296,351]],
  low_lunge: [
    [guard,[-.4,.84,.1,-8,4],[-.38,.87,-.16,0,0],[-.32,.94,.10,0,0],
      [-.21,1.01,.57,0,0],[-.21,1.01,.53,0,0],[-.3,.88,.27,-8,3],guard],
    [open,[.21,1.03,.4,7,14],[.14,1.12,.48,3,12],open,back,back,open,open],
    [0,-16,-26,-11,0,1,4,0]],
  star_cast: [
    [guard,guard,[-.32,.82,.22,-35,35],guard,[-.42,.78,-.07,-75,-18],mirror(back),guard,guard],
    [open,[.49,1.2,.36,0,0],[.48,1.46,.27,0,0],[.42,1.33,.48,0,0],
      [.19,1.11,.64,0,0],[.05,.97,.56,0,0],[.16,.82,.36,0,0],open],
    [4,21,37,19,-13,-25,-18,0]]
};

export function bladePose(move,f) {
  const [r,l,turn] = cuts[move];
  const spin = move === 'blade_turn', dash = move === 'low_lunge';
  const crouch = (dash ? [.08,.16,.25,.21,.18,.2,.16,.08] :
    spin ? [.08,.17,.15,.09,.05,.06,.15,.09] : [.06,.1,.12,.08,.04,.12,.14,.06])[f];
  const drive = (dash ? [0,-.09,-.14,-.02,.24,.21,.09,0] : [0,-.03,-.06,0,.07,.07,.03,0])[f];
  return {twist:turn[f],crouch,drive,flow:spin ? .77 : dash ? .53 : .25,
    legs:spin ? [-18,19] : [-32,dash ? 32+drive*110 : 33],
    pivot:spin ? [0,-12,11,64,114,186,263,342][f] : 0,
    lift:spin ? [[0,0],[0,0],[.09,0],[.16,0],[.04,0],[0,.14],[0,.08],[0,0]][f] : [0,0],
    blades:{R:r[f],L:l ? l[f] : mirror(r[f]),star:move==='star_cast' && f<4}};
}

export function bladeArms(g,R,L) {
  for (const [arm,key,side] of [[R,g.R,-1],[L,g.L,1]]) {
    arm.hand=key.slice(0,3);
    arm.elbow=arm.sh.map((v,i)=>(v+arm.hand[i])*.5);
    arm.elbow[0]+=side*.10;
    arm.elbow[1]-=.105;
  }
}

export function bladeWeapon(g,id,off=false) {
  const {R,L,star}=g.p.blades;
  const [x,y,z,yaw,pitch]=off ? L : R;
  const [,steel,trim]=ITEMS[id||'rusty_dagger'].icon;
  const tanto=id==='moonlit_tanto';
  const len=tanto ? .79 : id==='hushblade' ? .88 : .59;
  const a=yaw*D,b=pitch*D;
  const at=(t,u=0)=>[x+Math.sin(a)*(t*Math.cos(b)-u*Math.sin(b)),
    y+t*Math.sin(b)+u*Math.cos(b),z+Math.cos(a)*(t*Math.cos(b)-u*Math.sin(b))];
  const q=[...rod(at(-.15),at(.16),.048,.048,trim),ball(at(-.15),.055,'#efbd61'),
    ...rod(at(.14,-.12),at(.14,.12),.037,.037,tanto?'#efbd61':trim)];
  const w=tanto ? .065 : .085;
  q.push(...rod(at(.16),at(len-.15),w,w,steel),
    ...rod(at(len-.15),at(len,tanto ? .055 : 0),w,.01,steel),
    ...rod(at(.19,-w+.01),at(len-.15,-w+.01),.02,.02,'#ffffff'));
  if(g.p.blades.bomb && !off) {
    const [x,y,z]=g.L.hand;
    q.push(ball([x,y+.08,z+.09],.16,"#514675"),ball([x,y+.25,z+.1],.054,"#ffbe48"));
  }
  if (star && !off) {
    const h=g.L.hand;
    const point=t=>[h[0],h[1]+.08+.16*Math.sin(t),h[2]+.06+.16*Math.cos(t)];
    for(let i=0;i<4;i++) q.push(...rod([h[0],h[1]+.08,h[2]+.06],point(i*Math.PI/2+.3),.07,.01,'#d7e8ff'));
  }
  return g.up(q);
}

// Hands cross at different heights so the paired edges clear each other.
export const VEIL=[['scissor_cut',8],['smoke_drop',8],['unfurl',8]];
export function veilPose(move,f) {
  const smoke=move==='smoke_drop', cut=move==='scissor_cut';
  const sequence=cut ? [guard,[-.49,.93,.1,-42,24],pull,[-.45,1.24,.38,-28,23],
    [-.18,1.16,.58,41,-17],[.21,.91,.45,68,-20],[.04,.74,.36,54,-14],guard] :
    smoke ? [guard,[-.4,.81,.13,-34,10],pull,[-.65,1.16,.02,-62,18],
    [-.58,1.01,-.22,-81,4],[-.56,.94,-.17,-63,8],[-.42,.91,.07,-28,12],guard] :
    [guard,[-.14,.88,.37,24,30],[.05,1.11,.44,42,38],[.1,1.26,.4,53,49],
    [-.42,1.44,.23,-32,65],[-.7,1.24,.1,-71,28],[-.63,1.04,.14,-61,10],guard];
  const R=sequence[f],L=mirror(R);
  if(smoke) L.splice(1,2,[.87,1.21,1.53,1.28,.62,.55,.71,.9][f],[.27,.34,.14,.39,.52,.47,.32,.24][f]);
  else L[1]-=cut?.26:.14;
  return {twist:(smoke?[0,17,29,13,-19,-28,-14,0]:[0,-7,-12,-9,0,8,4,0])[f],
    crouch:(smoke?[.07,.08,.05,.13,.26,.29,.2,.1]:cut?[.1,.18,.23,.16,.09,.14,.15,.08]:[.08,.14,.21,.24,.05,.02,.06,.1])[f],
    drive:cut?[0,-.06,-.12,.03,.22,.18,.1,0][f]:0,legs:[-37,42],flow:f===4?.96:.38,
    blades:{R,L,bomb:smoke&&f<4}};
}
