import { rgb } from './raster.js';
// Seamless 32x32 surface textures. 32 pixels cover 2 world units, matching the sprites' pixel size.
export const TILE = 32;
function rng(s) { return () => ((s = Math.imul(s ^ (s >>> 15), 2246822507) + 0x6d2b79f5 | 0), ((s ^ (s >>> 13)) >>> 0) / 4294967296); }
function make(seed, fn, w = TILE, h = TILE) {
  const c = document.createElement('canvas'); c.width = w; c.height = h; const x = c.getContext('2d'), r = rng(seed);
  const P = (i, j, col, W = 1, H = 1) => { x.fillStyle = col; for (let a = 0; a < W; a++) for (let b = 0; b < H; b++) x.fillRect(((i + a) % w + w) % w | 0, ((j + b) % h + h) % h | 0, 1, 1); };
  fn(P, r, x, w, h); return c;
}
const sh = (h, f) => `rgb(${rgb(h).map((v) => Math.min(255, v * f) | 0).join()})`;
const speckle = (base, spots, n) => (P, r, x, w, h) => { P(0, 0, base, w, h); for (let i = 0; i < n; i++) { const [c, W, H] = spots[i % spots.length]; P(r() * w | 0, r() * h | 0, c, W, H); } };
const bricks = (base, mortar, bw, bh) => (P, r, x, w, h) => {
  P(0, 0, mortar, w, h);
  for (let j = 0; j < h / bh; j++) for (let i = 0; i < w / bw; i++) { const f = 0.86 + r() * 0.26, X = i * bw + (j % 2) * bw / 2, Y = j * bh; P(X, Y, sh(base, f), bw - 1, bh - 1); P(X, Y, sh(base, f * 1.12), bw - 1, 1); P(X, Y + bh - 2, sh(base, f * 0.84), bw - 1, 1); for (let k = 0; k < 2; k++) P(X + 1 + r() * (bw - 4), Y + 1 + r() * (bh - 4), sh(base, f * 0.9), 2, 1); }
};
const cobble = (base, gap) => (P, r, x, w, h) => {
  const pts = Array.from({ length: 22 }, () => [r() * w, r() * h, 0.86 + r() * 0.25]);
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
    let a = 1e9, b = 1e9, f = 1, dy = 0;
    for (const p of pts) { let dx = Math.abs(p[0] - i), Y = j - p[1]; dx = Math.min(dx, w - dx); if (Y > h / 2) Y -= h; if (Y < -h / 2) Y += h; const d = Math.hypot(dx, Y); if (d < a) { b = a; a = d; f = p[2]; dy = Y; } else if (d < b) b = d; }
    P(i, j, b - a < 1.1 ? gap : sh(base, f * (dy < -1.2 ? 1.1 : dy > 1.6 ? 0.88 : 1)));
  }
};
const rock = (base) => (P, r, x, w, h) => { P(0, 0, base, w, h); for (let i = 0; i < 26; i++) { const X = r() * w | 0, Y = r() * h | 0, W = 4 + r() * 8 | 0; P(X, Y, sh(base, 1.1), W, 1); P(X, Y + 1, sh(base, 1.04), W, 2); P(X, Y + 3, sh(base, 0.78), W - 1, 1); } };
const planks = (base) => (P, r, x, w, h) => { for (let i = 0; i < 4; i++) { const f = 0.9 + r() * 0.2; P(i * 8, 0, sh(base, f), 8, h); P(i * 8, 0, sh(base, 0.6), 1, h); P(i * 8 + 1, 0, sh(base, f * 1.12), 1, h); for (let k = 0; k < 4; k++) P(i * 8 + 3 + r() * 4, r() * h, sh(base, f * 0.84), 1, 5); P(i * 8, (r() * 4 | 0) * 8, sh(base, 0.62), 8, 1); } };
const leafy = (base) => (P, r, x, w, h) => { P(0, 0, sh(base, 0.8), w, h); for (let i = 0; i < 90; i++) { const X = r() * w | 0, Y = r() * h | 0, f = 0.88 + r() * 0.34; P(X, Y, sh(base, f), 3, 2); P(X + 1, Y - 1, sh(base, f * 1.12), 1, 1); P(X, Y + 2, sh(base, 0.62), 2, 1); } };

// Wrapped Voronoi slabs. Keep the floor quieter than the fractured cliff faces.
function strata(wall) {
  return make(wall?65:63,(P,r,x,w,h)=>{
    const cols=wall?4:5, rows=wall?7:5, seeds=[];
    const palette=wall?['#423952','#554963','#635675','#4e455f','#65566b']:['#544d63','#5e5468','#63596f','#574f62','#5e5163'];
    for(let j=0;j<rows;j++) for(let i=0;i<cols;i++)
      seeds.push([(i+.12+r()*.76)*w/cols,(j+.12+r()*.76)*h/rows,palette[Math.floor(r()*palette.length)]]);
    for(let j=0;j<h;j++)for(let i=0;i<w;i++){
      let best=1e3,next=1e3,color,dy;
      for(const [cx,cy,tint] of seeds){
        const a=(i-cx+1.5*w)%w-w/2,b=(j-cy+1.5*h)%h-h/2;
        const d=Math.hypot(a,b*(wall?1.52:1))+.19*(Math.abs(a)+Math.abs(b));
        if(d<best){next=best;best=d;color=tint;dy=b;}
        else if(d<next)next=d;
      }
      const rim=next-best;
      const value=rim<.82?(wall?.49:.76):rim<2.9?(dy<0?(wall?1.3:1.09):(wall?.73:.91)):1;
      P(i,j,sh(color,value));
    }
    for(let n=0;n<58;n++){
      const i=r()*w|0,j=r()*h|0;
      P(i,j,wall?'#403747':'#4b4358',1+(n%3));
      if(n%3===0)P(i,j+1,wall?'#847390':'#786c7b',2);
    }
  },64,64);
}
const undergrowth=()=>make(61,(P,r,x,w,h)=>{
  speckle('#345e49',[['#305541',5,3],['#41694a',3,2],['#294d42',6,2]],155)(P,r,x,w,h);
  for(let n=0;n<68;n++){
    const i=r()*w|0,j=r()*h|0;
    P(i-1,j+1,'#24463a',5);
    P(i,j,'#487749',3);
    P(i-1,j-1,n%7?'#67914c':'#ae7c45',2);
    P(i+3,j-1,'#4f804b');
  }
},64,64);
const leather=()=>make(69,(P,r,x,w,h)=>{
  speckle('#9e533b',[['#984933',5,3],['#b3603e',6,2],['#8f412f',4,1]],76)(P,r,x,w,h);
  for(let y=0;y<h;y++){
    const i=Math.round(Math.sin(y*Math.PI/16)*2)+2;
    P(i,y,'#482837',3);P(i+3,y,'#df955b');
    if(y%5===1){P(i-1,y,'#e8b576',5);P(i,y+1,'#77362d',4);}
    const d=Math.abs(16-y);
    if(d<=9)for(const s of [-1,1])P(17+s*(9-d),y,'#e2b06e',2);
    if(d<=5)P(18,y,'#5e302b',1);
  }
});
const ivory=()=>make(67,(P,r,x,w,h)=>{
  speckle('#e3cda8',[['#efdcba',2,5],['#d8ba94',1,3],['#f6ebd2',1,2]],50)(P,r,x,w,h);
  for(let i=0;i<5;i++){
    const u=r()*w|0,v=r()*h|0;
    for(let j=0;j<8;j++)P(u+(j>>2),v+j,'#bd9a77');
  }
});
const bullion=()=>make(71,(P,r,x,w,h)=>{
  for(let y=0;y<h;y++)for(let i=0;i<w;i++){
    const d=(i+2*y)%32;
    P(i,y,d<2?'#fff1ad':d<6?'#ffda69':d<18?'#ebaf42':d<23?'#cd822e':'#e59f32');
  }
  for(let n=0;n<21;n++)P(r()*w|0,r()*h|0,n%2?'#f9c251':'#b97330',2+n%3);
});

export const TILES = {
  grass: () => make(3, (P, r, x, w, h) => { speckle('#76b255', [['#6da84f', 3, 2], ['#7fba5b', 4, 2], ['#72ad52', 2, 3]], 46)(P, r, x, w, h); for (let i = 0; i < 15; i++) { const X = r() * w | 0, Y = r() * h | 0; P(X, Y, '#91c868', 1, 2); P(X + 1, Y + 1, '#619a48', 1, 1); } }),
  meadow: () => make(9, (P, r, x, w, h) => { speckle('#8cc45a', [['#82ba53', 3, 2], ['#98cf64', 4, 2]], 46)(P, r, x, w, h); for (let i = 0; i < 10; i++) { const X = r() * w | 0, Y = r() * h | 0; P(X, Y, ['#fff6d8', '#ffd76a', '#f7b7d2'][i % 3], 1, 1); P(X, Y + 1, '#6fa848', 1, 1); } }),
  forest: () => make(5, speckle('#5a8f4c', [['#527f45', 4, 2], ['#649952', 3, 2], ['#7a6a45', 2, 1], ['#6fa356', 1, 2]], 60)),
  dirt: () => make(7, speckle('#b98d5e', [['#ad8155', 4, 2], ['#c59a6b', 3, 1], ['#9a7049', 1, 1]], 54)),
  path: () => make(11, cobble('#c2b6a3', '#8d7f6c')),
  sand: () => make(13, speckle('#ead29a', [['#e0c68b', 5, 1], ['#f3deaa', 4, 1], ['#cfb279', 1, 1]], 44)),
  redsand: () => make(15, speckle('#d58f5c', [['#c98252', 5, 1], ['#e09d69', 4, 1], ['#b56e44', 2, 1]], 50)),
  gravel: () => make(17, cobble('#a39c98', '#7d7571')),
  rock: () => make(19, rock('#9a938f')),
  redrock: () => make(21, rock('#b9643f')),
  ruin: () => make(23, bricks('#a5a897', '#73755f', 16, 8)),
  moss: () => make(25, (P, r, x, w, h) => { bricks('#9da08c', '#6d705b', 16, 16)(P, r, x, w, h); for (let i = 0; i < 26; i++) P(r() * w, r() * h, ['#6f9a52', '#82ad5e'][i % 2], 3, 2); }),
  brick: () => make(27, bricks('#8d8a92', '#5f5c68', 16, 8)),
  planks: () => make(29, planks('#b37f4b')),
  darkwood: () => make(31, planks('#7a5236')),
  plaster: () => make(33, (P, r, x, w, h) => { speckle('#efe0c0', [['#e6d5b2', 4, 2], ['#f6ead0', 3, 1]], 30)(P, r, x, w, h); P(0, 0, '#7a5236', w, 3); P(0, 2, '#5c3b26', w, 1); P(0, 0, '#7a5236', 3, h); P(2, 0, '#5c3b26', 1, h); }),
  roof: () => make(35, (P, r, x, w, h) => { for (let j = 0; j < 4; j++) for (let i = 0; i < 4; i++) { const f = 0.88 + r() * 0.24, X = i * 8 + (j % 2) * 4, Y = j * 8; P(X, Y, sh('#c4573f', f), 8, 8); P(X, Y + 6, sh('#c4573f', 0.62), 8, 2); P(X, Y, sh('#c4573f', 0.7), 1, 7); P(X + 1, Y, sh('#c4573f', f * 1.15), 6, 1); } }),
  slate: () => make(37, (P, r, x, w, h) => { for (let j = 0; j < 4; j++) for (let i = 0; i < 4; i++) { const f = 0.88 + r() * 0.24, X = i * 8 + (j % 2) * 4, Y = j * 8; P(X, Y, sh('#5f7f97', f), 8, 8); P(X, Y + 6, sh('#5f7f97', 0.62), 8, 2); P(X, Y, sh('#5f7f97', 0.7), 1, 7); } }),
  bark: () => make(39, (P, r, x, w, h) => { P(0, 0, '#85593a', w, h); for (let i = 0; i < 26; i++) P(r() * w, r() * h, i % 2 ? '#6b452c' : '#9a6c48', 1 + i % 2, 6); }),
  leaf: () => make(41, leafy('#5aa046')),
  oak: () => make(43, leafy('#d99a3c')),
  pine: () => make(45, leafy('#3f8060')),
  deadleaf: () => make(47, leafy('#a8a04a')),
  metal: () => make(49, speckle('#6a7480', [['#7d8894', 5, 1], ['#59626e', 4, 1]], 30)),
  ember: () => make(51, speckle('#ff8a2e', [['#ffc84a', 4, 2], ['#e2452c', 4, 2], ['#fff0a0', 2, 1]], 50)),
  copper: () => make(53, (P, r, x, w, h) => { rock('#8f8884')(P, r, x, w, h); for (let i = 0; i < 9; i++) { const X = r() * w | 0, Y = r() * h | 0; P(X, Y, '#e08a4c', 4, 3); P(X, Y, '#ffc08a', 2, 1); P(X, Y + 3, '#8d4a26', 4, 1); } }),
  water: () => make(55, (P, r, x, w, h) => { speckle('#4fa3c4', [['#489aba', 7, 1], ['#5aaecd', 6, 1]], 34)(P, r, x, w, h); for (let i = 0; i < 6; i++) P(r() * w, r() * h, '#a5dcea', 4, 1); }),
  deepwood: undergrowth, cave: () => strata(false), caverock: () => strata(true),
  bone: ivory, hide: leather, gold: bullion,
  soil: () => make(59, (P, r, x, w, h) => { speckle('#7d5638', [['#6b482e', 5, 2], ['#93694a', 3, 1], ['#573a26', 2, 2]], 60)(P, r, x, w, h); }),
  stonegem: () => make(57, (P, r, x, w, h) => { bricks('#8f95a3', '#626878', 16, 8)(P, r, x, w, h); P(-4, 9, '#5fe0d0', 8, 14); P(-2, 6, '#5fe0d0', 4, 20); P(-1, 10, '#d8fff8', 2, 11); }),
  // The Sunscar
  dune: () => make(81, (P, r, x, w, h) => { speckle('#e2c193', [['#dbb886', 6, 1], ['#ebcfa6', 5, 1], ['#d3ad7a', 2, 1]], 34)(P, r, x, w, h); for (let k = 0; k < 4; k++) for (let i = 0; i < w; i++) { const y = k * 16 + 6 + Math.round(Math.sin(i / w * Math.PI * 4 + k * 1.7) * 2.4); P(i, y, '#cfa672'); P(i, y - 1, '#f0d9b2'); if ((i + k * 9) % 23 < 15) P(i, y + 1, '#d9b382'); } }, 64, 64),
  paving: () => make(83, (P, r, x, w, h) => { bricks('#dcc194', '#a98a5e', 16, 16)(P, r, x, w, h); for (let i = 0; i < 14; i++) P(r() * w, r() * h, i % 3 ? '#ecc98a' : '#b99a6c', 2 + r() * 3 | 0, 1); }),
  sandstone: () => make(85, (P, r, x, w, h) => { bricks('#d3a76a', '#8f6a3e', 32, 16)(P, r, x, w, h); for (let i = 0; i < 26; i++) P(r() * w, r() * h, i % 2 ? '#c4975a' : '#e2ba80', 3 + r() * 5 | 0, 1); }, 64, 64),
  tombfloor: () => make(87, (P, r, x, w, h) => { bricks('#a88a60', '#6b5238', 16, 16)(P, r, x, w, h); for (let i = 0; i < 22; i++) P(r() * w, r() * h, i % 3 ? '#c9a872' : '#8a6c48', 1 + r() * 4 | 0, 1); }),
  // Carved bands: eyes, birds, water, suns. One row every meter.
  tombwall: () => make(89, (P, r, x, w, h) => {
    bricks('#a37e50', '#5f4528', 32, 32)(P, r, x, w, h);
    const G = [['..###..', '.#...#.', '#..#..#', '.#...#.', '..###..', '...#...', '..##...'], ['.#.....', '###....', '.####..', '..####.', '..#.#..', '..#.#..', '.##.##.'], ['.......', '#..#..#', '.##.##.', '.......', '#..#..#', '.##.##.', '.......'], ['..###..', '.#####.', '.#####.', '..###..', '.......', '#.#.#.#', '.#.#.#.'], ['...#...', '..#.#..', '..#.#..', '...#...', '.#####.', '...#...', '...#...']];
    for (const [Y, dye] of [[4, '#3f8f92'], [36, '#b8503a']]) { P(0, Y - 3, '#d9b06a', w, 1); P(0, Y + 9, '#d9b06a', w, 1); P(0, Y + 10, '#5f4528', w, 1); for (let k = 0; k < 7; k++) { const g = G[(k * 3 + (Y > 9 ? 2 : 0)) % 5]; g.forEach((row, j) => [...row].forEach((c, i) => { if (c === '#') { P(k * 9 + 1 + i, Y + j, k % 3 ? '#5f4326' : dye); P(k * 9 + 1 + i, Y + j + 1, '#c49a62'); } })); g.forEach((row, j) => [...row].forEach((c, i) => { if (c === '#') P(k * 9 + 1 + i, Y + j, k % 3 ? '#54391f' : dye); })); } }
  }, 64, 64),
  adobe: () => make(91, (P, r, x, w, h) => { speckle('#e6b987', [['#deae7a', 6, 2], ['#efc897', 5, 1], ['#d6a26c', 3, 1]], 44)(P, r, x, w, h); for (let i = 0; i < 5; i++) { const X = r() * w | 0, Y = r() * h | 0; for (let k = 0; k < 5; k++) P(X + k, Y + (k * 7 % 3), '#bd8a58'); } }),
  awning: () => make(93, (P, r, x, w, h) => { for (let i = 0; i < w; i++) { const on = (i >> 3) % 2; P(i, 0, on ? '#c9503f' : '#f3e2be', 1, h); if (i % 8 === 0) P(i, 0, on ? '#a83c32' : '#dcc598', 1, h); } for (let i = 0; i < 24; i++) P(r() * w, r() * h, i % 2 ? '#d9685a' : '#e6d0a0', 1, 3); }),
  awning2: () => make(95, (P, r, x, w, h) => { for (let i = 0; i < w; i++) { const on = (i >> 3) % 2; P(i, 0, on ? '#2f8f8a' : '#f3e2be', 1, h); if (i % 8 === 0) P(i, 0, on ? '#24736f' : '#dcc598', 1, h); } for (let i = 0; i < 24; i++) P(r() * w, r() * h, i % 2 ? '#46aaa2' : '#e6d0a0', 1, 3); }),
  palmleaf: () => make(97, (P, r, x, w, h) => { P(0, 0, '#4f9448', w, h); for (let j = 0; j < h; j += 4) for (let i = 0; i < w; i++) { P(i, j + (i % 4 >> 1), '#3a7a3e'); P(i, j + 2 + (i % 4 >> 1), i % 5 ? '#6db357' : '#95cf6a'); } }),
  cactus: () => make(99, (P, r, x, w, h) => { for (let i = 0; i < w; i++) P(i, 0, ['#3f7d3c', '#549a49', '#68ad55', '#7dc264', '#68ad55', '#549a49', '#4a8b43', '#3f7d3c'][i % 8], 1, h); for (let i = 0; i < 8; i++) for (let j = 0; j < 4; j++) { P(i * 8 + 3, j * 8 + (i % 2) * 4, '#fff1c6', 1, 2); P(i * 8 + 2, j * 8 + (i % 2) * 4 + 1, '#e8d9a0', 3, 1); } }),
  turquoise: () => make(101, (P, r, x, w, h) => { bricks('#2f9c96', '#1f6f6e', 8, 8)(P, r, x, w, h); for (let i = 0; i < 16; i++) P(r() * w, r() * h, i % 3 ? '#5cc4b8' : '#e0b04a', 2, 1); }),
  sunsteel: () => make(103, (P, r, x, w, h) => { rock('#a8794f')(P, r, x, w, h); for (let i = 0; i < 11; i++) { const X = r() * w | 0, Y = r() * h | 0; P(X, Y, '#ffd65a', 5, 3); P(X, Y, '#fff6c8', 3, 1); P(X, Y + 3, '#b8752f', 5, 1); } }),
};
// Cut-out plants placed as crossed cards.
const plant = (fn, w = 16, h = 16) => make(77, fn, w, h);
export const PLANTS = {
  tuft: () => plant((P) => { for (const [x, t, c] of [[3, 7, '#5f9a47'], [5, 4, '#78b456'], [7, 8, '#548c40'], [9, 3, '#86c261'], [11, 6, '#6aa54d'], [13, 9, '#5f9a47']]) { P(x, t, c, 1, 16 - t); P(x + (x % 4 === 1 ? 1 : -1), t + 2, c, 1, 14 - t); } }),
  flower: () => plant((P) => { P(5, 8, '#5f9a47', 1, 8); P(10, 6, '#5f9a47', 1, 10); P(4, 6, '#ff8fb4', 3, 3); P(5, 7, '#ffe08a'); P(9, 4, '#fff', 3, 3); P(10, 5, '#ffcf4a'); P(7, 11, '#78b456', 2, 2); }),
  tallgrass: () => plant((P) => { for (let i = 0; i < 15; i++) { const x = 1 + i * 1.5, t = 1 + (i * 7) % 9, c = ['#5f9a47', '#86c261', '#4f8a3c', '#a3d873'][i % 4], lean = i < 5 ? -1 : i > 9 ? 1 : 0; for (let y = t; y < 24; y++) P(x + (y < t + 6 ? lean : 0) + (y < t + 3 ? lean : 0), y, y < t + 3 ? '#c4ea8c' : y > 18 ? '#3f7434' : c, y > t + 5 ? 2 : 1, 1); } for (const [x, y] of [[4, 3], [12, 0], [18, 4]]) { P(x, y, '#e8d98a', 2, 5); P(x, y + 1, '#c7ac5c', 1, 3); } }, 24, 24),
  drygrass: () => plant((P) => { for (let i = 0; i < 13; i++) { const x = 1 + i * 1.7, t = 2 + (i * 5) % 10, c = ['#c9a25a', '#e2c078', '#b58c4a'][i % 3], lean = i < 5 ? -1 : i > 8 ? 1 : 0; for (let y = t; y < 24; y++) P(x + (y < t + 7 ? lean : 0) + (y < t + 3 ? lean : 0), y, y < t + 2 ? '#fff0c0' : y > 18 ? '#8f6c38' : c, y > t + 6 ? 2 : 1, 1); } }, 24, 24),
  dry: () => plant((P) => { for (const [x, t] of [[3, 9], [6, 5], [8, 8], [10, 4], [12, 8]]) { P(x, t, '#c9a25a', 1, 16 - t); P(x + 1, t + 1, '#e2c078', 1, 2); } }),
  sage: () => plant((P, r) => { for (let i = 0; i < 26; i++) { const a = r() * 6.28, d = r() * 9; const X = 12 + Math.cos(a) * d, Y = 13 + Math.sin(a) * d * 0.8; P(X, Y, ['#7fd08a', '#5cb37a', '#a4e6a0'][i % 3], 4, 2); P(X, Y + 2, '#3a7a58', 3, 1); } P(11, 14, '#4a7a48', 2, 10); for (const [x, y] of [[6, 6], [12, 3], [17, 8]]) { P(x, y, '#d9b3ff', 2, 3); P(x, y, '#fff', 1, 1); } }, 24, 24),
  sunbloom: () => plant((P, r) => { for (let i = 0; i < 18; i++) { const a = r() * 6.28, d = r() * 8; const X = 12 + Math.cos(a) * d, Y = 17 + Math.sin(a) * d * 0.55; P(X, Y, ['#7f9a4a', '#5f7f3c', '#a3b85c'][i % 3], 4, 2); P(X, Y + 2, '#46602f', 3, 1); } for (const [x, y] of [[4, 8], [10, 3], [16, 7], [12, 11]]) { P(x + 2, y + 4, '#5f7f3c', 1, 10); P(x, y + 1, '#ff8a2e', 5, 3); P(x + 1, y, '#ffb03a', 3, 5); P(x + 2, y + 1, '#fff0a8', 1, 3); P(x + 1, y + 2, '#fff0a8', 3, 1); } }, 24, 24),
};
