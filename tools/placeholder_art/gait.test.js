import assert from 'node:assert/strict';
import { CREATURES } from './characters.js';
import { FOES } from './foes.js';
import { MOB } from './wildlife.js';

// Check the actual paw centers after torso pitch, including the loop seam.
const count = MOB.find(([name]) => name === 'move')[1];
for (const id of ['wolf', 'direwolf', 'coyote', 'bear', 'giant_rat']) {
  const rig = FOES[id] || CREATURES[id];
  const frames = Array.from({length: count}, (_, i) =>
    rig.frame('move', i).filter(p => p.paw).map(p => p.c));
  for (const frame of frames) assert.equal(frame.length, 4, id);
  for (let leg = 0; leg < 4; leg++) {
    const path = frames.map(frame => frame[leg]);
    const floor = Math.min(...path.map(p => p[1]));
    const planted = p => p[1] < floor + 1e-6;
    const contact = [];
    for (const [i, p] of path.entries()) {
      const next = path[(i + 1) % count];
      const dz = next[2] - p[2]; // nose points toward +Z
      if (planted(p) && planted(next)) contact.push(dz);
      if (!planted(p) && !planted(next)) assert.ok(dz > 0, id + ' airborne paw moving backward');
    }
    assert.ok(contact.length >= 4, id + ' insufficient ground contact');
    assert.ok(contact.every(d => d < 0 && Math.abs(d - contact[0]) < 1e-6), id + ' uneven or reversed push');
  }
  console.log(id, 'all four paws passed');
}
