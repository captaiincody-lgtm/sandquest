import assert from 'node:assert/strict';
import { THRUST, weaponFrame, bodyFrame } from './characters.js';

for (const [move,count] of THRUST) {
  const tips = [];
  for (let f = 0; f < count; f++) {
    const parts = weaponFrame('thrust',move,f,'vanguard_spear').filter(p => p.own);
    const tip = parts.reduce((a,b) => a.c[2] > b.c[2] ? a : b).c;
    tips.push(tip);
    for (const female of [false,true]) {
      const hands = bodyFrame('fighter','thrust',move,f,null,female)
        .filter(p => p.col === '#f0bd94' && Math.abs(p.A?.[0] - .105) < 1e-6);
      assert.equal(hands.length,2);
      for (const h of hands) assert(Math.hypot(h.c[0]-tip[0],h.c[1]-tip[1]) < 1e-6);
      assert(Math.abs(hands[1].c[2]-hands[0].c[2]-.53) < 1e-6);
      assert(Math.abs(tip[2]-hands[0].c[2]-1.015) < 1e-6);
    }
  }
  assert(tips.every(p => Math.hypot(p[0]-tips[0][0],p[1]-tips[0][1]) < 1e-6));
  assert(tips[4][2]-tips[2][2] > .75);
  console.log(move, 'aligned');
}
