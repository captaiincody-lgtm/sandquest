// Northern and Warren drops. Place trim in the same joint space as the base gear.
import { ball, ell, rod } from './raster.js';
export const armor = new Set([
  'winterfang','packleader_mantle','direclaw_gauntlets','howling_helm',
  'bearhide_cuirass','pickpocket_gloves','shadowstitch_cape','warpaint_greaves',
  'gorehorn_helm','bulwark_sabatons','unbroken_cuirass','fletcher_goggles',
  'hawkfeather_charm','crown_of_teeth'
]);
const bone='#fff0c4', brass='#ffbd4d', coal='#2c1e35', ruby='#fa4840', ice='#8ce8ff';
const shift=([x,y,z],a,b,c)=>[x+a,y+b,z+c];
export function trim(id,g) {
  const q=[], lower=[];
  for(const s of [-1,1]){
    const arm=s<0?g.R:g.L, leg=g.legs[s<0?0:1];
    switch(id){
      case 'howling_helm':
        q.push(...rod([s*.23,1.78,-.04],[s*.36,2.105,-.12],.165,.02,'#39364f'),
          ...rod([s*.24,1.82,.077],[s*.335,2.018,-.021],.066,.011,'#bb5671'),
          ...rod([s*.11,1.66,.396],[s*.32,1.75,.23],.058,.079,coal),
          ball([s*.2,1.673,.369],.044,ruby),...rod([s*.318,1.56,.27],[s*.33,1.31,.23],.083,.012,bone));
        break;
      case 'gorehorn_helm':
        q.push(...rod([s*.31,1.67,0],[s*.535,1.78,.04],.148,.103,brass),
          ...rod([s*.49,1.76,.04],[s*.608,2.06,.09],.105,.014,bone),
          ...rod([s*.325,1.59,.25],[s*.29,1.3,.25],.108,.05,'#752731'),
          ball([s*.332,1.5,.326],.04,brass));
        break;
      case 'crown_of_teeth':
        for(let j=0;j<4;j++){
          const a=(j+.5)*Math.PI/4,x=Math.sin(a)*s,z=Math.cos(a);
          q.push(...rod([x*.36,1.697,z*.355],[x*.433,1.955+(j%2)*.12,z*.39],.092,.008,bone),
            ball([x*.386,1.702,z*.374],.044,ruby));
        }
        break;
      case 'unbroken_cuirass':
        for(let j=0;j<3;j++)q.push(ell(shift(arm.sh,s*j*.034,.053-j*.077,0),[.212,.116,.212],j===1?brass:'#455572'),
          ...rod([s*.25,.96-j*.103,.166],[0,.82-j*.088,.272],.04,.033,j===0?brass:'#404362'));
        q.push(ball([s*.327,1.117,.192],.041,brass));break;
      case 'bearhide_cuirass':
      case 'packleader_mantle': {
        const fur=id==='bearhide_cuirass'?['#c68349','#764133']:['#eff3fa','#849bb6'];
        for(let j=0;j<5;j++){
          const x=s*(.08+.083*j),y=1.11+Math.sin(j*.8)*.07,z=.246-j*.037;
          q.push(...rod([x,y,z],[x+s*.086,y-.19-.04*(j%2),z+.08],.11,.01,fur[j%2]));
        }
        q.push(ball([s*.165,1.06,.331],.052,brass));break;
      }
      case 'direclaw_gauntlets':
      case 'pickpocket_gloves': {
        const dire=id==='direclaw_gauntlets';
        const wrist=arm.hand.map((v,i)=>v*.57+arm.elbow[i]*.43);
        q.push(ball(wrist,.145,dire?'#736784':'#ad633d'),ball(shift(wrist,0,0,.134),.045,dire?ruby:brass));
        for(let j=-1;j<=1;j++)q.push(...rod(shift(arm.hand,s*.09,j*.064,.032),shift(arm.hand,s*.115,j*.066,dire ? .207:.106),.043,.01,dire?bone:brass));
        break;
      }
      case 'warpaint_greaves':
        lower.push(ell(shift(leg.knee,0,0,.119),[.134,.139,.062],'#9b3131'),
          ...rod(shift(leg.knee,-.083,-.05,.171),shift(leg.knee,.071,.053,.171),.024,.022,bone));
        break;
      case 'bulwark_sabatons':
        lower.push(ell(shift(leg.foot,0,.02,.149),[.156,.103,.137],'#424860'),
          ell(shift(leg.foot,0,.074,.103),[.158,.084,.063],brass),ball(shift(leg.foot,s*.138,.095,.084),.046,ruby));break;
      case 'winterfang':
        q.push(...rod([s*.092,1.026,.246],[s*.042,.806,.348],.064,.008,bone),ball([s*.095,1.04,.276],.044,ice));break;
      case 'hawkfeather_charm':
        q.push(...rod([s*.026,.986,.292],[s*.144,.798,.33],.054,.009,s<0?'#fe7d42':brass));break;
      case 'fletcher_goggles':
        q.push(ell([s*.133,1.47,.36],[.101,.094,.063],brass),ball([s*.133,1.47,.395],.077,'#347877'),
          ball([s*.133-.02,1.49,.46],.03,'#d2ffbd'));break;
      case 'shadowstitch_cape':
        for(let j=3;j<=11;j+=2){
          const t=j/12,f=g.p.flow||0,w=Math.sin(6*t-f*6)*f*t;
          q.push(ball([w*.09+s*(.19+t*.13),1.08-t*(.9-f*.46)+w*.08,-.292-t*(.1+f*.74)],.033,brass));
        }
        q.push(ball([s*.19,1.14,.134],.061,ruby));break;
    }
  }
  if(id==='crown_of_teeth'||id==='gorehorn_helm')q.push(ball([0,1.68,.413],.1,brass),ball([0,1.68,.469],.066,'#42d490'));
  return [...g.up(q),...g.low(lower)];
}

// Coordinate along the weapon, then across its guard in the swing plane.
export function relic(type,g,off=false){
  const p=g.p;
  if(p.hide)return [];
  const h=off?g.L.hand:g.R.hand,w=(off?p.w2??p.w:p.w)*Math.PI/180,side=(off?1:-1)*(p.side||0)*Math.PI/180;
  const C=Math.cos,S=Math.sin;
  const at=(t,u=0)=>shift(h,S(side)*t+C(side)*u,-C(w)*(C(side)*t-S(side)*u),S(w)*(C(side)*t-S(side)*u));
  const q=[];
  if(type==='bow'){
    const c=g.L.hand;
    for(const s of [-1,1]){
      const tip=shift(c,0,s*.63,-.18),elbow=shift(c,0,s*.39,.076);
      q.push(...rod(c,elbow,.067,.078,'#923634'),...rod(elbow,tip,.082,.021,bone),
        ...rod(elbow,shift(elbow,0,s*.126,.14),.055,.008,brass),
        ...rod(tip,p.draw?h:shift(c,0,0,-.17),.018,.018,bone));
    }
    if(p.draw)q.push(...rod(h,shift(c,0,0,.35),.028,.028,brass));
  }else if(type==='gloves'){
    for(const hand of [g.R.hand,g.L.hand]){
      q.push(ball(hand,.186,'#7e4333'));
      for(let j=-1;j<=1;j++)q.push(ball(shift(hand,j*.096,0,.126),.083,brass),ball(shift(hand,j*.096,0,.19),.033,coal));
    }
  }else if(type==='pistol'){
    q.push(...rod(at(-.085),at(.22),.076,.101,'#784236'),...rod(at(.18),at(.565),.091,.109,brass),
      ball(at(.33),.122,'#713444'),ball(at(.57),.13,brass),ball(at(.64),.083,coal),ball(at(.24,.098),.047,ruby));
    if(p.release)q.push(ball(at(.73),.12,'#ffe38e'));
  }else if(type==='wand'||type==='staff'){
    const staff=type==='staff',len=staff ? .84:.53;
    q.push(...rod(at(staff?-.56:-.06),at(len-.075),.05,.071,staff?'#804434':bone),ball(at(len-.182),.09,brass));
    for(const s of [-1,1])q.push(...rod(at(len-.168),at(len,s*.153),.073,.048,staff?'#5c342c':brass),
      ...rod(at(len,s*.153),at(len+.168,s*.108),.055,.009,bone));
    q.push(ball(at(len+.013),.123,staff?'#8ef14b':'#ff5847'),ball(at(len+.077,-.04),.068,'#fff9c6'));
  }else{
    const big=type==='sword',len=big ? .97:.57;
    q.push(...rod(at(-.13),at(.22),.054,.056,coal),ball(at(-.133),.076,brass),
      ...rod(at(.17,-.21),at(.17,.21),.06,.065,big?ruby:brass),ball(at(.17),.091,brass),
      ...rod(at(.25),at(len-.095),.089,big ? .124:.066,big?'#bcc7cc':'#80d840'),
      ...rod(at(.268,.071),at(len,.104),.04,.018,bone));
    if(big)for(let i=0;i<4;i++)q.push(...rod(at(.4+i*.15,-.056),at(.49+i*.15,-.207),.083,.014,bone));
  }
  return g.up(q);
}
