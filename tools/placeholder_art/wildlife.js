// Creature poses are authored in world units. Contact is local attack frame 4.
import { ell, ball, rod, turn, move, rotX, app } from './raster.js';
export const MOB = [['idle',8], ['move',10], ['attack',9], ['hurt',2]];
const ink='#261933', ivory='#fff1c6', tau=2*Math.PI;

export function slime(a,f) {
  const t=tau*f/(a==='idle'?8:10), idle=a==='idle', hop=a==='move', bite=a==='attack';
  const sq=idle?1+0.075*Math.sin(t):hop?[.77,.62,1.24,1.18,1.02,.95,1.08,1.23,.63,.84][f]:
    bite?[.87,.68,.55,.57,1.22,1.09,.66,.81,1.04][f]:[.56,1.09][f];
  const z=bite?[-.04,-.1,-.16,-.18,.34,.41,.23,.1,.02][f]:0;
  const y=hop?[0,0,.12,.34,.48,.52,.45,.24,0,0][f]:bite&&f===4?.22:0;
  const w=.61/Math.sqrt(sq), h=.53*sq, cy=h*.85+y;
  const P=[ell([0,cy,z],[w,h,w],'#5ddf77'),ell([0,y+h*.36,z],[w*1.04,h*.47,w*1.04],'#19a777')];
  for(let i=0;i<9;i++){
    const r=i*tau/9;
    P.push(ell([w*.81*Math.sin(r),y+h*.19,z+w*.81*Math.cos(r)],[w*.29,h*.26,w*.29],'#198171'));
  }
  for(const s of [-1,1]){
    const x=s*w*.33, blink=idle&&f===6, ey=cy+.12*h;
    P.push(ell([x,ey,z+.94*w],[.061,blink?.021:.114,.05],ink),
      ell([x*1.6,ey-.09,z+.86*w],[.067,.032,.035],'#ff9577'));
    if(!blink)P.push(ball([x-.013,ey+.048,z+.98*w],.026,'#fffff4'));
    if(bite&&f<4)P.push(...rod([x,ey+.05,z+w],[1.55*x,ey+.18,z+w*.88],.034,.02,ink));
  }
  P.push(ell([0,cy-h*.12,z+w],[.071,bite&&f>=4&&f<=5?.106:.027,.032],ink),
    ell([-.33*w,cy+h*.84,z+.3*w],[.145,.05,.093],'#efffc2'),ball([-.58*w,cy+h*.67,z+.45*w],.053,'#fffbd2'));
  for(let i=0;i<5;i++){
    const r=i*1.28+.5, b=.24+.1*Math.sin(t+i);
    P.push(ball([Math.sin(r)*w*.92,cy+h*b,z+Math.cos(r)*w*.92],.032+i*.006,'#b5ff99'));
  }
  // A little sprout trails the jump, then folds on landing.
  const top=cy+h*.97, tilt=.075*Math.sin(t-.65);
  P.push(...rod([0,top,z],[tilt,top+.13,z-.04],.046,.035,'#28754e'));
  for(const s of [-1,1])P.push(...rod([tilt,top+.1,z-.04],[tilt+s*.17,top+.2+s*tilt,z-.08],.086,.024,s<0?'#bcf941':'#7fc938'));
  return P;
}

export function beast(o,a,f) {
  const rat=!!o.round&&!o.tailLen,bear=!!o.tailLen,big=o.body[2]>.7;
  const k=big?1.4:1, run=a==='move',attack=a==='attack',idle=a==='idle';
  const t=tau*f/(run?10:8), breathe=idle?.029*Math.sin(t):0;
  const leap=attack?[0,0,0,0,.17,.13,-.04,-.025,0][f]:0;
  const crouch=attack?[.03,.09,.145,.16,0,0,.06,.03,0][f]:0;
  const lean=attack?[3,7,11,12,-12,-6,6,3,0][f]:run?-4*Math.sin(t):a==='hurt'?-12+f*7:0;
  const unpitch = rotX(-lean * Math.PI / 180);
  const thrust=attack?[-.03,-.08,-.13,-.15,.22,.23,.1,.04,0][f]:0;
  const bite=attack?[0,.1,.32,.76,1,.22,.05,0,0][f]:0;
  const [bw,bh,bl]=o.body, [hx,hy,hz]=o.head, y=o.leg+bh*.71+breathe+(run?.055*Math.cos(2*t):0)-crouch;
  const Y=y+o.headUp+(idle?.035*Math.sin(t+.6):0), Z=bl+o.neck;
  const dark=o.mane||(rat?'#644857':'#492c33'), pale=rat?'#f1c7b0':bear?'#dfa064':o.belly;
  const P=[ell([0,y,-.05],o.body,o.col),ell([0,y-bh*.29,0],[bw*.91,bh*.83,bl*.9],o.belly),
    ell([0,y+.065,bl*.49],[bw*1.08,bh*1.05,bl*.55],o.col),
    ell([0,y+bh*.76,-.03],[bw*.65,bh*.34,bl*.81],dark),
    ...rod([0,y+.06,bl*.5],[0,Y,Z],bw*.86,hx*.86,o.col),ell([0,Y,Z],o.head,o.col)];
  for (const s of [-1,1]) {
    // Staggered fore and hind feet, articulated hocks, planted contact half-cycle.
    for(const q of [-1,1]){
      // +Z is the nose. Swing forward in the air, then push straight
      // back at constant speed while planted, including across frame 9 -> 0.
      const phase = (t + (s < 0 ? Math.PI : 0) + (q < 0 ? Math.PI + .57 : 0)) % tau / Math.PI;
      const x = s*bw*.69, z = q*bl*.62;
      const stride = run ? (phase < 1 ? -Math.cos(Math.PI*phase) : 3 - 2*phase) * o.leg*.65 : 0;
      const lift = run ? Math.max(0, Math.sin(Math.PI*phase)) * o.leg*.49 : 0;
      const foot = [x, .06*k+lift, z+stride+q*leap];
      const knee = [x, (y+lift)*.44, z+stride*.45-q*.087*k];
      // Cancel the torso pitch at the ankle so contact stays level.
      if (run) {
        const local = app(unpitch, [x, foot[1]-y, foot[2]]);
        foot[1] = local[1]+y;
        foot[2] = local[2];
      }
      const r=o.legR;
      P.push(...rod([x,y,z],knee,r*1.6,r,o.col),...rod(knee,foot,r,r*.74,o.legCol||dark));
      const paw = [ell([x,foot[1],foot[2]+.044*k],[r*1.22,.075*k,r*1.68],rat?o.legCol:dark)];
      paw[0].paw = true; // Track the final contact points in the gait test.
      if(bear)for(let j=-1;j<=1;j++)paw.push(ball([x+j*.086,foot[1]-.03,foot[2]+.295],.038,ivory));
      P.push(...(run ? turn(paw, unpitch, foot) : paw));
    }
    const ear=idle?.045*Math.sin(t*s+.5):run?.042*Math.sin(t-.5):-.045*bite;
    if(o.round) {
      P.push(ball([s*hx*.84,Y+hy*.86,Z-.07],hx*.64,dark),ell([s*hx*.84,Y+hy*.86+ear,Z+.005],[hx*.45,hx*.47,.06],o.inner));
    } else {
      P.push(...rod([s*.12*k,Y+.1*k,Z-.06],[s*.185*k,Y+.42*k+ear,Z-.1],.114*k,.024,dark),
        ...rod([s*.134*k,Y+.17*k,Z+.012],[s*.18*k,Y+.34*k+ear,Z-.045],.062*k,.011,'#e58977'));
      for(let j=0;j<3;j++)P.push(...rod([s*hx*.64,Y-j*.084*k,Z],[s*hx*(1.44-j*.15),Y-(.09+j*.099)*k,Z-.105],.105*k,.018,j?pale:dark));
    }
    const X=s*hx*.66;
    P.push(ell([X,Y+.06*k,Z+hz*.67],[.082*k,.087*k,.071*k],ink),
      ell([X,Y+.066*k,Z+hz*.87],[.045*k,idle&&f===6?.012:.051*k,.04*k],bear?'#ffab48':o.eye),
      ...rod([X*.51,Y+.103*k,Z+hz*.86],[X*1.42,Y+.159*k,Z+hz*.48],.035*k,.052*k,dark));
    if(rat)for(let j=-1;j<=1;j++)P.push(...rod([s*.075,Y-.07,Z+.29],[s*.41,Y-.06+j*.094,Z+.31],.017,.012,ivory));
    if(bite>.2||rat)P.push(...rod([s*.055*k,Y-.112*k,Z+o.snout-.024],[s*.061*k,Y-.216*k,Z+o.snout],.042*k,.012,ivory));
  }
  P.push(...rod([0,Y-.06,Z+.1],[0,Y-.085*k,Z+o.snout],.136*k,.089*k,pale),
    ball([0,Y-.053*k,Z+o.snout+.057*k],.065*k,rat?'#ff8083':ink),
    ...rod([0,Y-.13*k,Z+.1],[0,Y-(.174+bite*.122)*k,Z+o.snout-.03],.09*k,.067*k,pale));
  if(bite>.2) {
    P.push(ell([0,Y-(.139+bite*.046)*k,Z+o.snout-.04],[.085*k,.082*k*bite,.09*k],ink));
    for(const s of [-1,1]) P.push(ball([s*.064*k,Y-(.154+bite*.091)*k,Z+o.snout-.02],.03*k,ivory));
  }
  let prev=[0,y+.06,-bl*.85];
  for(let i=1;i<=8;i++){
    const u=i/8, sway=Math.sin(t-.26*i), len=bear?.18:rat?.85:.76*k;
    const next=[u*sway*(rat?.37:.21)*k,y+.06+u*(rat?.18:-.15)*k-.17*Math.sin(u*Math.PI)+u*.09*sway,-bl*.85-len*u];
    const r=rat?.073-.048*u:bear?.096:(.08+.075*Math.sin(u*Math.PI))*k;
    P.push(...rod(prev,next,r,r*.89,i>6&&o.tip?o.tip:o.tailCol));prev=next;
  }
  return move(turn(P,rotX(lean*Math.PI/180),[0,y,0]),[0,leap,thrust]);
}
