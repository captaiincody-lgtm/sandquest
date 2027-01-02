// Run with node creator.js. All layers share the actual combat skeleton.
import * as C from './characters.js';
import {ball,ell,rod,dot,drawFrame} from './raster.js';
import {mkdirSync,writeFileSync} from 'node:fs';
import {crc32,deflateSync} from 'node:zlib';
import {fileURLToPath} from 'node:url';
function png(w, h, rgba) {
  const raw = Buffer.alloc((w * 4 + 1) * h); for (let y = 0; y < h; y++) Buffer.from(rgba.buffer, rgba.byteOffset + y * w * 4, w * 4).copy(raw, y * (w * 4 + 1) + 1);
  const chunk = (t, d) => { const b = Buffer.concat([Buffer.from(t), d]), o = Buffer.alloc(b.length + 8); o.writeUInt32BE(d.length); b.copy(o, 4); o.writeUInt32BE(crc32(b) >>> 0, b.length + 4); return o; }, head = Buffer.alloc(13); head.writeUInt32BE(w); head.writeUInt32BE(h, 4); head.set([8, 6, 0, 0, 0], 8);
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', head), chunk('IDAT', deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
}
const skin='#ffba90', ink='#21192c', cloth='#413550', hair='#884131', light='#d17747';
const sheets={base:C.BASE,tools:C.TOOLS,water:C.WATER,wheel:C.WHEEL,swing:C.FURY,sweep:C.REAP,thrust:C.THRUST,martial:C.MARTIAL,archery:C.ARCHERY,salvo:C.SALVO,casting:C.CASTS,blades:C.BLADES,veil:C.VEIL,fists:C.FISTS,powder:C.POWDER,brawl:C.BRAWL};
for(const w of C.ALL_WEAPONS) sheets['attack_'+w]=C.ATTACK;
function parts(g,key){
  const up=[],low=[],face=[],locks=[],shirt=[],pants=[],hat=[],female=key==='woman';
  up.push(ell([0,1.46,0],[.335,.326,.31],skin),ell([0,.89,0],[female?.248:.28,.31,.195],skin),
    ell([0,.603,0],[.274,.146,.205],cloth),ell([0,.669,0],[.28,.044,.216],'#978794'));
  if(female) up.push(ell([0,.972,0],[.267,.124,.22],cloth));
  for(const a of [g.R,g.L]){
    up.push(...rod(a.sh,a.elbow,.116,.092,skin),...rod(a.elbow,a.hand,.095,.078,skin),ball(a.hand,.105,skin));
    shirt.push(...rod(a.sh,a.elbow,.14,.115,'#7796b5'),ball(a.elbow,.117,'#f2d298'));
  }
  for(const q of g.legs){
    low.push(...rod(q.hip,q.knee,.124,.098,skin),...rod(q.knee,q.foot,.1,.078,skin),ell([q.foot[0],q.foot[1],q.foot[2]+.05],[.112,.09,.154],skin));
    pants.push(...rod(q.hip,q.knee,.147,.125,'#4f5065'),...rod(q.knee,q.foot,.125,.10,'#393347'),ell([q.foot[0],q.foot[1],q.foot[2]+.047],[.124,.109,.18],'#754738'));
  }
  for(const s of [-1,1]){
    const x=s*.136;
    up.push(dot([x-.051,1.554,.286],ink,3,1),dot([x-.055,1.499,.297],ink,female?4:3,1));
    if(!g.p.blink) up.push(dot([x-.05,1.482,.3],ink,3,4),dot([x-.035,1.454,.306],'#00fffe',2,2),dot([x-.05,1.486,.3],'#fffce8'));
    face.push(ball([s*.324,1.414,0],.074,skin));
    if(key.endsWith('elf')) face.push(...rod([s*.337,1.4,0],[s*.557,1.57,-.06],.078,.014,skin),...rod([s*.352,1.41,.056],[s*.47,1.505,.02],.032,.007,'#cc6f54'));
  }
  if(!key.startsWith('grin')) face.push(dot([-.056,1.333,.29],'#692e38',3,1));
  if(key.startsWith('smile')) for(const s of [-1,1]) face.push(dot([s*.07-.014,1.369,.29],'#692e38'));
  if(key.startsWith('frown')) for(const s of [-1,1]) face.push(dot([s*.07-.014,1.298,.29],'#692e38'));
  if(key.startsWith('grin')) face.push(
    dot([-.086,1.37,.30],ink,6,2),dot([-.064,1.37,.31],'#fff7d6',4,1),
    dot([-.064,1.297,.31],'#f8dfbe',4,1));
  if(key.startsWith('hair')){
    const n=+key.slice(-1);
    locks.push(ell([0,1.602,-.06],[.365,.248,.352],hair),ell([0,1.446,-.163],[.345,.262,.227],hair));
    for(const s of [-1,1]){
      locks.push(...rod([s*.21,1.676,.15],[s*.31,n===2?1.18:1.399,.138],.113,.026,hair));
      if(n===2||n===5) locks.push(...rod([s*.245,1.55,-.15],[s*.29,n===5?.83:1.19,-.29],.15,.086,hair));
      if(n===4)locks.push(ball([s*.295,1.785,-.15],.178,hair),ball([s*.31,1.835,-.04],.066,light));
      if(n===6)for(let j=0;j<4;j++)locks.push(ball([s*.275,1.53-j*.14,-.24-j*.044],.095,hair));
    }
    // One continuous curtain, with a slightly tapered hem and a loose centre part.
    if(n===8){
      for(let j=-5;j<=5;j++){
        const t=j/5,x=.283*t,z=-.354+.112*t*t;
        const end=[x*1.07,.706+.143*t*t,z-.05-(g.p.flow||0)*.036];
        locks.push(...rod([x,1.58,z+.077],end,.095,.064,hair));
        if(j===-3||j===1||j===4) locks.push(...rod([x,1.52,z-.021],[end[0],end[1]+.136,end[2]-.069],.016,.009,light));
      }
      for(const s of [-1,1]) locks.push(...rod([s*.24,1.62,.168],[s*.34,.971,.178],.091,.027,hair));
    }
    if(n===3)locks.push(ball([0,1.78,-.31],.154,light),...rod([0,1.84,-.35],[0,1.24,-.66-(g.p.flow||0)*.03],.172,.046,hair));
    for(let j=-2;j<=2;j++){
      const x=j*.111;
      if(n===1)locks.push(...rod([x,1.69,.01],[x*1.54,2.036-Math.abs(x),-.21],.122,.009,hair));
      if(n===6)locks.push(ball([x,1.719-Math.abs(x)*.27,.198],.139,hair));
      const y=n===8?1.697-Math.abs(x)*.69:n===5?1.68-Math.abs(x)*.6:n===0?1.61:1.56+Math.abs(x)*.27;
      locks.push(...rod([x+.054,1.731,.144],[x-.045,y,.305-Math.abs(x)*.24],.085,.02,hair),
        ...rod([x+.055,1.787,.184],[x-.008,y+.071,.314-Math.abs(x)*.24],.023,.01,light));
    }
  }
  shirt.push(ell([0,.866,0],[.308,.342,.23],'#7796b5'),ell([0,1.114,.014],[.257,.083,.24],'#f4d38e'),ell([0,.645,0],[.32,.066,.246],'#674135'),ball([0,.65,.235],.06,'#ffc057'));
  hat.push(ell([0,1.745,-.045],[.391,.165,.379],'#6783a1'),ell([0,1.68,-.015],[.403,.052,.383],'#f4ce87'),ball([.27,1.69,.293],.055,'#fff6c1'));
  const base=[...g.up(up),...g.low(low)];
  if(key==='man'||female)return base;
  const layer=key==='pants'?g.low(pants):g.up(key==='shirt'?shirt:key==='cap'?hat:key.startsWith('hair')?locks:face);
  return [...base,...layer.map(v=>({...v,own:true}))];
}
const root=fileURLToPath(new URL('../../assets/sprites/player/creator/',import.meta.url));
for(const key of ['man','woman','shirt','pants','cap',...Array.from({length:7},(_,i)=>'hair'+i),'hair8',...['plain','smile','grin','frown'].flatMap(m=>[m,m+'elf'])]){
  if(process.argv.length>2&&!process.argv.slice(2).includes(key))continue;
  mkdirSync(root+key,{recursive:true});
  for(const [sheet,cols] of Object.entries(sheets)){
    const w=sheet==='sweep'?'swing':['base','water','tools'].includes(sheet)?'sword':sheet.replace('attack_','');
    const width=cols.reduce((a,c)=>a+c[1],0)*96,img=new Uint8ClampedArray(width*768*4);
    let k=0;
    for(const [a,count] of cols)for(let f=0;f<count;f++,k++){
      const q=parts(C.rig(C.pose(w,a,f)),key);
      for(let d=0;d<8;d++)drawFrame(img,width,k*96,d*96,q,d*Math.PI/4,!['man','woman'].includes(key),false,true,96);
    }
    writeFileSync(root+key+'/'+sheet+'.png',png(width,768,img));
  }
  console.log(key);
}
