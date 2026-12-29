// Cosmetics in rig coordinates. Both looks share sockets with the equipment sheets.
import { ball, ell, rod, dot, rotZ } from './raster.js';

const palettes = {
  fighter:  ['#893d2b','#ea8751','#ac293a','#ffaf67','#419bd6'],
  ranger:   ['#c07a31','#ffdc70','#713b26','#f79d43','#4fc085'],
  thief:    ['#ada7cd','#fff7ff','#39254f','#ae7ee9','#dc4d8c'],
  magician: ['#e4b558','#fff1ab','#84cada','#e4fdff','#8255d3'],
  pirate:   ['#342333','#875149','#592b3d','#c06655','#35bdb4'],
};
const gold = '#ffc65c', ink = '#20162e';

export function heroDetails(cls, female, look, rig) {
  const p = rig.p, top = [], legs = [];
  const colors = palettes[cls], hair = colors[female ? 2 : 0], light = colors[female ? 3 : 1];
  const accent = colors[4], flow = p.tuck ? 0 : p.flow || 0;
  const strand = (start, end, radius, color = hair) => top.push(...rod(start,end,radius,0.014,color));
  // Temple locks, swept fringe and highlights break up the round head.
  top.push(ell([0,1.565,-0.058],[0.363,0.274,0.358],hair),
    ell([0,1.425,-0.16],[0.348,0.293,0.23],hair));
  for (const side of [-1,1]) {
    const x = side * 0.138;
    top.push(ball([side*0.316,1.418,0],0.072,look.skin));
    strand([side*0.215,1.65,0.18],[side*0.292,female?1.255:1.397,0.158],0.101);
    strand([side*0.24,1.66,0.226],[side*0.31,1.48,0.174],0.028,light);
    strand([side*0.15,1.62,-0.234],[side*0.28,1.16,-0.182],0.121);
    const eye = [x-0.037,1.492,0.299];
    top.push(dot([x-0.051,1.555,0.284],female?'#61373e':ink,3,1),
      dot([x-0.055,1.497,0.297],ink,female?4:3,1));
    if (!p.blink) top.push(dot(eye,ink,3,4),dot([x-0.028,1.429,0.295],accent,2,1),dot(eye,'#fffce8'));
    top.push(dot([side*0.202-0.032,1.383,0.244],female?'#dc716e':'#c87958',female?3:1,1));
    if (female || cls === 'pirate') top.push(ball([side*0.349,1.355,0.04],0.041,gold),
      ball([side*0.347,1.302,0.042],0.035,accent));
    if (!female && ['fighter','pirate'].includes(cls)) {
      strand([side*0.266,1.37,0.1],[side*0.143,1.209,0.138],0.067);
      strand([side*0.12,1.253,0.202],[0,1.146,0.169],0.066);
    }
  }
  top.push(dot([-0.045,1.335,0.286],'#7d3942',2,1));
  for (let i=0; i<4; i++) {
    const x = i*0.11-0.16, arc = Math.abs(x);
    strand([x+0.072,1.718,0.145],[x-0.072,1.565-arc*0.23,0.315-arc*0.24],0.088);
    strand([x+0.049,1.716,0.222],[x-0.047,1.641,0.282],0.028,light);
  }
  if (!female && ['fighter','thief'].includes(cls)) {
    for (let i=-2; i<=2; i++) {
      const peak = [i*0.179,1.985-0.067*Math.abs(i),-0.138];
      strand([i*0.099,1.724,-0.01],peak,0.129);
      strand([i*0.116,1.805,0.057],peak,0.039,light);
    }
  }
  if (female && !p.tuck) {
    if (cls === 'fighter') {
      // A high tied tail lifts and sweeps back behind the helmet line.
      top.push(ball([0,1.756,-0.317],0.133,gold));
      for(let i=-1;i<=1;i++) {
        const start=[0.09*i,1.794,-0.44], bend=[0.12*i,1.59+flow*0.16,-0.60];
        top.push(...rod(start,bend,0.106,0.116,hair));
        strand(bend,[i*0.16,1.15+flow*0.47,-0.52-flow*0.43],0.116);
      }
    } else if (cls === 'ranger' || cls === 'magician') {
      // Ranger's single braid and magician's twin braids sit outside the collar.
      for (const side of cls === 'ranger' ? [-1] : [-1,1]) {
        for(let i=0;i<7;i++) {
          const x = side*(0.322+0.036*(i%2)+i*0.015);
          const z = 0.06-i*flow*0.071;
          top.push(ball([x,1.39-i*0.085,z],0.102-i*0.006,i===5?gold:hair),
            ball([x,1.405-i*0.085,z+0.071-i*0.004],0.026,light));
        }
      }
    } else {
      const curls = cls === 'pirate';
      for(let i=-3;i<=3;i++) {
        const x=i*0.116, z=-0.34+0.026*i*i;
        const end=[x*1.26, (curls?0.78:1.08)+flow*0.21+0.04*(i%2),z-0.11-flow*0.45];
        strand([x,1.54,z],end,0.118);
        if (curls) top.push(ball(end,0.092,hair),ball([end[0],end[1]+0.13,end[2]],0.104,hair));
      }
    }
  }
  // Small accents remain readable under the shared armor and weapons.
  for(const side of [-1,1]) {
    top.push(...rod([side*0.197,1.12,0.157],[0,0.97,0.243],0.038,0.022,look.trim));
    if (cls === 'fighter') {
      top.push(ell([side*0.331,1.075,0],[female ? 0.15 : 0.183,0.135,0.185],'#8399b7'),
        ell([side*0.345,1.046,0],[female ? 0.153 : 0.19,0.038,0.195],gold),
        ball([side*0.334,1.111,0.165],0.041,'#f6f6ff'));
    }
    if (cls === 'pirate') {
      for (let i=0;i<3;i++) top.push(ball([side*0.149,0.808+i*0.089,0.229],0.027,gold));
      top.push(ell([0,0.702,0],[0.31,0.05,0.256],look.vest));
    }
    if (cls === 'ranger' || cls === 'thief') {
      top.push(ell([side*0.255,0.655,0.133],[0.097,0.102,0.087],'#754336'),
        ball([side*0.255,0.668,0.218],0.027,gold));
    }
  }
  top.push(ball([0,0.984,0.265],0.069,gold),ball([0,0.982,0.314],0.046,accent));
  if (cls === 'pirate') {
    top.push(...rod([-0.15,1.627,0.274],[0.27,1.396,0.183],0.024,0.022,ink),
      ell([0.134,1.462,0.298],[0.106,0.091,0.039],ink,rotZ(-0.18)));
  }
  if (cls === 'thief') {
    top.push(ell([0,1.173,0.051],[0.281,0.116,0.235],look.trim));
    for(const side of [-1,1]) strand([0,1.15,-0.2],[side*0.22,0.89+flow*0.35,-0.48-flow*0.53],0.093,look.trim);
  }
  if (cls === 'fighter') top.push(ell([0,1.589,0],[0.369,0.037,0.352],look.trim));
  for(const a of [rig.R,rig.L]) {
    const cuff=a.hand.map((v,i)=>v*0.62+a.elbow[i]*0.38);
    top.push(ball(cuff,0.106,'#553042'),ball(cuff.map((v,i)=>v*0.68+a.elbow[i]*0.32),0.104,look.trim));
  }
  for(const leg of rig.legs) {
    const [x,y,z] = leg.foot;
    legs.push(ell([x,y-0.042,z+0.051],[0.134,0.067,0.183],'#352333'),
      ell([x,y+0.063,z+0.114],[0.121,0.036,0.075],look.trim));
  }
  return {top, legs};
}
