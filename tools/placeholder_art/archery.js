import { ball, rod, rotX, turn } from './raster.js';
import { ITEMS } from './catalog.js';

// First four frames draw the string. Frame four is the instant the projectile leaves.
export const ARCHERY = ['snap_shot','triple_shot','full_draw','bolt_shot','span_crossbow'].map(a=>[a,8]);
const shift = (p,x,y,z) => [p[0]+x,p[1]+y,p[2]+z];
export function archeryPose(move,f) {
  const loading = move === 'span_crossbow', cross = loading || move === 'bolt_shot';
  const long = move === 'full_draw', fan = move === 'triple_shot';
  const recoil = cross && !loading ? [0,0,0,0,.22,.13,.05,0][f] : 0;
  const height = loading ? [1,.89,.8,.79,.84,.9,.96,1][f] :
    cross ? [.91,1,1.04,1.04,1.16,1.12,1,.90][f] :
    [.88,1.01,1.12,1.14,1.16,1.10,.96,.84][f];
  const gap = long ? [.38,.55,.78,.95,.21,.30,.26,.24][f] : [.32,.48,.64,.76,.17,.25,.21,.2][f];
  const grip = [-.145,height,cross ? .54-recoil : (long ? .65 : .57)];
  const nock = shift(grip,0,.034,-gap);
  const pull = loading ? [.54,.52,.46,.30,.12,-.04,-.04,-.04][f] : f<4 ? -.04 : .53;
  const R = loading ? [-.145,height+.125,pull] : cross ? shift(grip,0,-.02,-.47) :
    f<4 ? nock : [[-.31,1.16,-.28],[-.43,1.08,-.38],[-.47,.95,-.16],[-.32,.85,.13]][f-4];
  const crouch = loading ? [0,.05,.12,.18,.16,.10,.05,0][f] :
    cross ? .09+recoil*.34 : long ? .06 : [.12,.08,.04,.02,.01,.04,.09,.12][f];
  return {legs:long ? [-42,38] : cross ? [-30,37] : [-25,25],crouch,
    drive: cross ? -recoil*.42 : long ? [0,-.03,-.07,-.11,.02,.07,.05,0][f] : .04,
    archery:{grip,R,nock,gap,cross,long,fan,loading,pull,f}};
}

export function archeryArms(g,R,L) {
  if(g.pitch!==undefined) {
    const c=Math.cos(g.pitch),s=Math.sin(g.pitch);
    const pitch=([x,y,z])=>[x,1+(y-1)*c+s*z,z*c-(y-1)*s];
    g={...g,grip:pitch(g.grip),R:pitch(g.R)};
    if(g.call) {
      const [y,z]=[[.85,.2],[1.14,.28],[1.38,.16],[1.69,.06],[1.58,.43],[1.29,.58],[1.07,.51],[.87,.3]][g.signal];
      g.R=[-.36,y,z];
    }
  }
  R.hand=g.R;
  L.hand=g.grip;
  L.sh=[.14,1.06,.18];
  R.sh=[-.25,1.06,-.12];
  L.elbow=shift(g.grip,.18,-.1,-.21);
  R.elbow=g.cross ? shift(R.hand,-.21,-.19,-.19) :
    shift(R.hand,-.24,-.04,-.24);
}

export function archeryWeapon(g,id) {
  const {grip,nock,gap,cross,long,fan,loading,pull,f}=g.p.archery;
  const [,wood,metal]=ITEMS[id]?.held?.[1] ? ITEMS[id].held : ITEMS[id||'hunting_bow'].icon;
  const q=[];
  const line=(a,b,w,c,end=w)=>q.push(...rod(a,b,w,end,c));
  const arrow=(back,length,dy=0)=>{
    const tip=shift(back,0,dy,length);
    line(back,tip,.022,'#ffda98');
    line(shift(back,0,0,.02),shift(back,0,dy*.15,.13),.047,'#ff8254',.023);
    line(shift(tip,0,0,-.105),tip,.062,'#fff9da',.012);
  };
  if (cross) {
    const at=(x,y,z)=>shift(grip,x,y,z);
    line(at(0,0,-.8),at(0,0,-.29),.105,wood,.069);
    line(at(0,.04,-.34),at(0,.04,.42),.079,metal);
    line(at(0,.13,-.37),at(0,.13,.41),.04,'#44344b');
    const catchPoint=at(0,.13,pull-.54);
    for (const s of [-1,1]) {
      const tip=at(s*.53,.115,-.12+pull*.25);
      line(at(0,.08,.23),at(s*.32,.085,.16),.079,wood,.065);
      line(at(s*.32,.085,.16),tip,.067,metal,.036);
      line(tip,catchPoint,.026,'#fff3c9');
      q.push(ball(tip,.047,'#ffbd54'));
    }
    line(at(0,.1,-.19),at(0,.24,-.19),.033,'#f3ae48');
    if (loading ? f>=6 : f<4) arrow(shift(catchPoint,0,.046,0),1.10);
  } else {
    const span=(long ? .94 : .69)-gap*.115;
    const cant=fan ? .52 : long ? .04 : .26;
    for (const s of [-1,1]) {
      let prev=grip;
      for(let i=1;i<=6;i++){
        const t=i/6;
        const pt=shift(grip,s*t*cant,s*span*t,.125*Math.sin(t*3.8)-gap*.22*t*t);
        line(prev,pt,i===3 || i===6 ? .061 : .048,i===3 || i===6 ? metal : wood);
        prev=pt;
      }
      line(prev,nock,.026,'#ffeec3');
    }
    if (f<4 && !g.p.archery.call) for (const dy of fan ? [-.17,0,.17] : [0]) arrow(nock,long ? 1.13 : .97,dy);
  }
  const pitch=g.p.archery.pitch;
  return g.up(pitch ? turn(q,rotX(-pitch),[0,1,0]) : q);
}

// Rotate the bow and the two grips together about the shoulder. The hawk
// command instead frees the string hand and lowers the undrawn bow.
export const SALVO=['siege','hawk_call','loft'].map(name=>[name,8]);
export function salvoPose(move,f) {
  const siege=move==='siege', call=move==='hawk_call';
  const p=archeryPose(siege?'bolt_shot':call?'snap_shot':'full_draw',call?7:f);
  const a=p.archery;
  const degrees=(siege?[0,-9,-4,0,19,12,4,0]:call?[-16,-26,-34,-42,-45,-41,-30,-17]:
    [4,16,36,57,64,56,32,12])[f];
  a.pitch=degrees*Math.PI/180;
  a.call=call;
  a.signal=f;
  p.legs=siege?[-50,38]:[-34,36];
  p.crouch=(siege?[.12,.21,.24,.22,.16,.20,.18,.11]:call?[.09,.13,.12,.08,.02,.06,.11,.1]:
    [.1,.14,.1,.06,.02,.04,.08,.1])[f];
  p.drive=(siege?[0,.08,.14,.13,-.19,-.1,-.04,0]:[0,0,-.04,-.07,-.1,-.03,.03,0])[f];
  return p;
}
