import assert from 'node:assert/strict';
import { REAP, FURY, weaponFrame, bodyFrame } from './characters.js';

for (const [move,count] of [...REAP,...FURY]) {
  const pole = move === 'reap';
  for (let frame = 0; frame < count; frame++) {
    const weapon = weaponFrame('swing',move,frame,pole ? 'vanguard_spear' : 'ravager').filter(p => p.own);
    // The first rod is the continuous wooden shaft or leather-wrapped hilt.
    const hilt = weapon.filter(p => p.col === (pole ? '#ad6835' : '#553345'));
    const a = hilt[0].c, b = hilt.at(-1).c;
    for (const female of [false,true]) {
      const hands = bodyFrame('fighter','swing',move,frame,null,female)
        .filter(p => p.col === '#f0bd94' && Math.abs((p.A ? Math.hypot(...p.A.slice(0,3)) : 0) - .105) < 1e-6);
      assert.equal(hands.length,2);
      for (const [i,hand] of hands.entries()) {
        const offset = (i ? 1 : -1)*(pole ? .29 : .143);
        const t = pole ? (offset+.96)/1.69 : (offset+.35)/.65;
        assert(hand.c.every((x,j) => Math.abs(x-(a[j]+(b[j]-a[j])*t)) < 1e-6),move+' '+frame);
      }
    }
  }
  console.log(move, 'both grips aligned');
}

// Follow the blade in world space across the first two hits, including
// the wrap through 180 degrees. Reversing the second blow breaks the spin.
const tip = (move,f) => weaponFrame('swing',move,f,'ravager')
  .find(p => p.own && Math.abs(Math.hypot(...p.A.slice(0,3))-.04) < 1e-6).c;
let angle = 0;
for (const [move,first,last] of [['hew',6,9],['backswing',0,6]]) {
  for (let i=first; i<=last; i++) {
    const [x,,z] = tip(move,i);
    const yaw = Math.atan2(x,z);
    const delta = Math.atan2(Math.sin(yaw-angle),Math.cos(yaw-angle));
    assert(delta > -.05 && delta < 1.4, move+' '+i+' turn');
    angle += delta;
  }
}
assert(Math.abs(angle-2*Math.PI) < .12, 'full turn between hits');
console.log('Continuous spin between hits');
