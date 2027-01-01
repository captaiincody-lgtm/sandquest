import {ball,rod} from './raster.js';
import {ITEMS} from './catalog.js';

export const BRAWL=[['roundhouse',8],['hammer_drop',8]];
export const FISTS=[['lead',6],['cross',6],['hook',6],['backfist',8],['rush_fist',6],['uppercut',8]];
export const POWDER=[['draw_right',6],['draw_left',6],['double_shot',6],['broadside',6],['lob',8],['keg_toss',8]];

// Hands are in shoulder space. Connect each windup to the previous guard.
export function piratePose(move,f) {
  const guard=[.30,1.13,.34];
  let R=[-.3,1.09,.3],L=guard,twist=0,crouch=.07,drive=0,pivot=0,pitch=0;
  if (move==='roundhouse') {
    // Chamber the knee before extending the boot, then fold it underneath.
    const [k,y,z]=[[.41,.1,-.2],[.66,.31,.09],[.84,.48,.25],[.76,.78,.63],
      [.78,.97,.72],[.82,1.08,.67],[.76,.53,.28],[.43,.12,.18]][f];
    const reach=[0,.3,.65,.93,1,1,.55,0][f];
    return {twist:-35*reach,drive:-.16*reach,crouch:.07*(1-reach),legs:[0,-19],flow:reach,
      kick:{knee:[-.14,k,Math.min(.39,z*.5+.17)],foot:[-.14,y,z]},
      pirate:{move,f,R:[-.46,1.08,.19],L:[.35+.28*reach,.94,.29-.55*reach],pitch}};
  }
  if (move==='hammer_drop') {
    const [y,z,crouch,drive]=[[1,.34,.06,0],[.64,.32,.26,0],[1.18,.44,.13,-.08],
      [1.71,.08,.01,-.1],[1.64,.38,.02,0],[.59,.55,.24,.17],[.35,.39,.31,.18],[.87,.36,.13,.06]][f];
    return {crouch,drive,legs:[-38,37],tuck:f===3||f===4,flow:f===3?1:.3,
      pirate:{move,f,R:[-.15,y,z],L:[.15,y,z],pitch}};
  }
  if (move==='lob'||move==='keg_toss') {
    const big=move==='keg_toss';
    const [y,z]= (big ?
      [[.74,.35],[.65,.43],[1.05,.45],[1.53,.31],[1.31,.57],[.92,.56],[.74,.39],[.81,.28]]:
      [[.81,.24],[.85,-.35],[1.16,-.46],[1.51,-.12],[1.25,.58],[.88,.53],[.75,.39],[.84,.29]])[f];
    R=[big?-.23:-.4,y,z];
    L=big?[.23,y,z]:[.32,.94,[.29,.48,.51,.42,.12,-.23,-.08,.2][f]];
    twist=big?0:[-10,-28,-35,-21,12,35,20,3][f];
    crouch=[.09,.19,.14,.03,.01,.15,.17,.08][f]*(big?1:.65);
    drive=[0,-.04,-.09,-.07,.1,.16,.08,0][f];
  } else if (POWDER.some(([name])=>name===move)) {
    const both=move==='double_shot'||move==='broadside',heavy=move==='broadside';
    pitch=[-35,heavy?54:18,0,0,heavy?64:34,12][f];
    const arm=(s,active)=>active?[s*.28,[.78,1.01,1.09,1.08,1.23,.98][f],[.22,.31,.48,.53,.22,.31][f]]:
      [s*.37,.74,.14];
    R=arm(-1,both||move==='draw_right');
    L=arm(1,both||move==='draw_left');
    drive=[0,-.03,.02,.04,heavy?-.17:-.09,-.04][f];
    crouch=[.07,.13,.08,.07,.11,.08][f];
  } else if(move==='backfist') {
    twist=[-28,-97,-185,-284,-355,-404,-390,-360][f];
    pivot=[0,-55,-144,-238,-320,-376,-390,-360][f];
    R=[[-.34,1,.2],[-.28,1,.37],[-.12,1.1,.45],[-.79,1.09,.23],
       [-.24,1.14,.78],[.01,1.05,.58],[-.21,.93,.38],[-.31,1,.26]][f];
    crouch=[.12,.15,.09,.04,.03,.08,.14,.10][f];
  } else if(move==='uppercut') {
    const [y,z]=[[.97,.25],[.72,.03],[.61,-.15],[.7,.32],[1.2,.58],[1.66,.39],[1.44,.42],[1.03,.3]][f];
    R=[-.29,y,z]; twist=[-9,-21,-34,-14,18,32,22,6][f];
    crouch=[.09,.16,.24,.2,.045,-.03,.04,.10][f];
    drive=[0,-.04,-.09,.02,.16,.11,.04,0][f];
  } else {
    const left=move==='lead'||move==='hook',s=left?1:-1,rush=move==='rush_fist';
    twist=[-4,-18,-27,17,26,3][f]*-s;
    let hand=[s*.3,[1.03,.98,.95,1.13,1.11,1.08][f],[.32,.11,-.07,.74,.54,.32][f]];
    if(move==='hook') hand=[guard,[.61,1.04,.12],[.78,1.11,.18],[.34,1.16,.65],[-.13,1.07,.46],guard][f];
    if(left) L=hand; else R=hand;
    drive=[0,-.05,-.09,.16,.09,0][f]*(rush?1.72:1);
    crouch=[.08,.11,.15,.055,.09,.08][f]*(rush?1.4:1);
  }
  return {twist,pivot,crouch,drive,legs:[-31,27+drive*70],flow:Math.abs(drive)*3,
    pirate:{move,f,R,L,pitch}};
}

export function pirateWeapon(g,id) {
  const {move,f,R,L,pitch}=g.p.pirate;
  const [,a,b]=ITEMS[id]?.icon||['','#adb6c9','#be4436'];
  const q=[];
  if(move==='lob'||move==='keg_toss') {
    const big=move==='keg_toss';
    q.push(...rod([0,.82,-.36],[0,1.34,-.38],.25,.25,a));
    for(const y of [.92,1.22]) q.push(...rod([0,y,-.37],[0,y+.06,-.37],.272,.272,b));
    // The live projectile takes over on frame four.
    if(f<4) {
      const [x,y,z]=R,c=[big?0:x,y+.09,z],r=big?.245:.157;
      const top=[c[0],c[1]+r,c[2]],tip=[c[0]+.07,c[1]+r+.09,c[2]-.05];
      q.push(ball(c,r,'#393350'),ball([c[0]-.08,c[1]+.07,c[2]+r*.68],.057,'#a9c6d6'),
        ...rod(top,tip,.034,.023,'#ffc153'),ball(tip,.06,'#ff6e20'),ball(tip,.038,'#fffec3'));
    }
  } else if(FISTS.some(([name])=>name===move)) {
    for(const arm of [g.R,g.L]) {
      const h=arm.hand;
      q.push(...rod(h,h.map((v,i)=>v*.45+arm.elbow[i]*.55),.126,.113,b),ball(h,.17,a));
      for(const i of [-1,0,1]) q.push(ball([h[0]+i*.081,h[1]+.052,h[2]+.125],.055,'#ffca63'));
    }
  } else {
    const left=id==='other_pistol',active=move!==(left?'draw_right':'draw_left');
    const [x,y,z]=left?L:R,t=(active?pitch:-51)*Math.PI/180;
    const at=(d,u=0)=>[x,y+.07+d*Math.sin(t)+u*Math.cos(t),z+d*Math.cos(t)-u*Math.sin(t)];
    q.push(...rod(at(-.04,-.18),at(.02),.058,.07,b),...rod(at(-.05),at(.41),.069,.05,a),
      ball(at(.1),.096,'#d99939'),ball(at(.40),.068,'#e9b74e'),ball(at(.44),.046,'#302738'));
    if(active&&f===3) {
      const reach=move==='broadside'?.81:.69;
      for(const i of [-1,0,1]) q.push(...rod(at(.45),at(reach-Math.abs(i)*.12,i*.136),.067,.014,'#ff9f2c'));
      q.push(...rod(at(.47),at(reach-.055),.053,.023,'#fffad5'));
    }
  }
  return g.up(q);
}
