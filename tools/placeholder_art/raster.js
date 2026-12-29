// Tiny software renderer: draws 3D blobs into a small pixel frame with banded shading and a dark outline.
// It exists so placeholder characters get 8 consistent facings without hand-drawing 200 frames each.
export const PLAYER_FRAME = 72, PLAYER_PPU = 22;
export const PPU = 16;          // pixels per world unit
export const FRAME = 48;        // placeholder frame size in pixels (3 x 3 world units)
export const ORIGIN = [24, 41]; // where the feet sit inside a frame
const PITCH = 0.36;

export const rotY = (t) => { const c = Math.cos(t), s = Math.sin(t); return [c, 0, s, 0, 1, 0, -s, 0, c]; };
export const rotX = (t) => { const c = Math.cos(t), s = Math.sin(t); return [1, 0, 0, 0, c, -s, 0, s, c]; };
export const rotZ = (t) => { const c = Math.cos(t), s = Math.sin(t); return [c, -s, 0, s, c, 0, 0, 0, 1]; };
export const mul = (a, b) => { const r = []; for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) r.push(a[i * 3] * b[j] + a[i * 3 + 1] * b[3 + j] + a[i * 3 + 2] * b[6 + j]); return r; };
export const app = (m, v) => [m[0] * v[0] + m[1] * v[1] + m[2] * v[2], m[3] * v[0] + m[4] * v[1] + m[5] * v[2], m[6] * v[0] + m[7] * v[1] + m[8] * v[2]];
const inv = (m) => {
  const [a, b, c, d, e, f, g, h, i] = m, A = e * i - f * h, B = f * g - d * i, C = d * h - e * g, D = 1 / (a * A + b * B + c * C);
  return [A * D, (c * h - b * i) * D, (b * f - c * e) * D, B * D, (a * i - c * g) * D, (c * d - a * f) * D, C * D, (b * g - a * h) * D, (a * e - b * d) * D];
};

export const ell = (c, r, col, rot) => ({ c, A: rot ? mul(rot, [r[0], 0, 0, 0, r[1], 0, 0, 0, r[2]]) : [r[0], 0, 0, 0, r[1], 0, 0, 0, r[2]], col });
export const ball = (c, r, col) => ell(c, [r, r, r], col);
export const dot = (c, col, w = 1, h = 1) => ({ dot: true, c, col, w, h });
export function rod(a, b, r1, r2, col) {
  const L = Math.hypot(b[0] - a[0], b[1] - a[1], b[2] - a[2]), n = Math.max(2, Math.ceil(L / 0.07)), out = [];
  for (let i = 0; i <= n; i++) { const t = i / n; out.push(ball([a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t], r1 + (r2 - r1) * t, col)); }
  return out;
}
export function turn(prims, m, piv = [0, 0, 0]) {
  return prims.map((p) => {
    const v = app(m, [p.c[0] - piv[0], p.c[1] - piv[1], p.c[2] - piv[2]]);
    return { ...p, c: [v[0] + piv[0], v[1] + piv[1], v[2] + piv[2]], A: p.A && mul(m, p.A) };
  });
}
export const move = (prims, d) => prims.map((p) => ({ ...p, c: [p.c[0] + d[0], p.c[1] + d[1], p.c[2] + d[2]] }));

const rgbCache = {};
export const rgb = (h) => rgbCache[h] ||= h.length === 4 ? [1, 2, 3].map((i) => parseInt(h[i] + h[i], 16)) : [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
const TONES = [[0.5, 0.46, 0.62], [0.76, 0.72, 0.82], [1, 1, 1], [1.16, 1.14, 1.06]]; // shadows lean cool, lights lean warm
const LIGHT = [-0.42, 0.74, 0.52];

// With `seam` set, only shapes flagged own:true are written out; the rest just hide what is behind them.
export function drawFrame(img, W, ox, oy, prims, yaw, layered = false, seam = false, player = false, cell = player ? PLAYER_FRAME : FRAME, density = 16) {
  const S = cell, PPU = player ? PLAYER_PPU * cell / PLAYER_FRAME : density, ORIGIN = [S / 2, S * 41 / 48], own = new Uint8Array(S * S), z = new Float32Array(S * S).fill(-1e9), px = new Uint8ClampedArray(S * S * 3), M = mul(rotX(PITCH), rotY(yaw));
  for (const p of prims) {
    if (p.dot) continue;
    const c = app(M, p.c), A = mul(M, p.A), B = inv(A), q = [B[2], B[5], B[8]], qq = q[0] ** 2 + q[1] ** 2 + q[2] ** 2, base = rgb(p.col);
    const rx = Math.hypot(A[0], A[1], A[2]), ry = Math.hypot(A[3], A[4], A[5]);
    const x0 = Math.max(0, Math.floor(ORIGIN[0] + (c[0] - rx) * PPU)), x1 = Math.min(S - 1, Math.ceil(ORIGIN[0] + (c[0] + rx) * PPU));
    const y0 = Math.max(0, Math.floor(ORIGIN[1] - (c[1] + ry) * PPU)), y1 = Math.min(S - 1, Math.ceil(ORIGIN[1] - (c[1] - ry) * PPU));
    for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
      const vx = (x + 0.5 - ORIGIN[0]) / PPU - c[0], vy = (ORIGIN[1] - y - 0.5) / PPU - c[1];
      const o = [B[0] * vx + B[1] * vy, B[3] * vx + B[4] * vy, B[6] * vx + B[7] * vy];
      const b = o[0] * q[0] + o[1] * q[1] + o[2] * q[2], k = o[0] ** 2 + o[1] ** 2 + o[2] ** 2 - 1, D = b * b - qq * k;
      if (D < 0) continue;
      const t = (-b + Math.sqrt(D)) / qq, d = c[2] + t, i = y * S + x;
      if (d <= z[i]) continue;
      z[i] = d; own[i] = p.own ? 1 : 0;
      const h = [o[0] + t * q[0], o[1] + t * q[1], o[2] + t * q[2]];
      const n = [B[0] * h[0] + B[3] * h[1] + B[6] * h[2], B[1] * h[0] + B[4] * h[1] + B[7] * h[2], B[2] * h[0] + B[5] * h[1] + B[8] * h[2]];
      const l = (n[0] * LIGHT[0] + n[1] * LIGHT[1] + n[2] * LIGHT[2]) / Math.hypot(...n);
      const tone = TONES[l < -0.05 ? 0 : l < 0.38 ? 1 : l < 0.9 ? 2 : 3];
      for (let j = 0; j < 3; j++) px[i * 3 + j] = base[j] * tone[j];
    }
  }
  for (const p of prims) if (p.dot) {
    const c = app(M, p.c), X = Math.floor(ORIGIN[0] + c[0] * PPU), Y = Math.floor(ORIGIN[1] - c[1] * PPU), col = rgb(p.col);
    for (let y = Y; y < Y + p.h; y++) for (let x = X; x < X + p.w; x++) {
      const i = y * S + x;
      if (x >= 0 && y >= 0 && x < S && y < S && z[i] > -1e8 && c[2] > z[i] - 0.09) { px.set(col, i * 3); own[i] = p.own ? 1 : 0; }
    }
  }
  const at = (x, y) => (x < 0 || y < 0 || x >= S || y >= S ? -1e9 : z[y * S + x]), mine = (x, y) => x >= 0 && y >= 0 && x < S && y < S && own[y * S + x];
  for (let y = 0; y < S; y++) for (let x = 0; x < S; x++) {
    // Most of a padded cell is transparent. Skip it before allocating neighbor data.
    const atPixel = y*S+x;
    if (z[atPixel] < -1e8 && !(x && z[atPixel-1]>-1e8 || x+1<S && z[atPixel+1]>-1e8 || y && z[atPixel-S]>-1e8 || y+1<S && z[atPixel+S]>-1e8)) continue;
    const i = y * S + x, o = ((oy + y) * W + ox + x) * 4, N = [[x - 1, y], [x + 1, y], [x, y - 1], [x, y + 1]], near = Math.max(...N.map((n) => at(...n)));
    if (z[i] > -1e8) {
      if (layered && !own[i]) continue;
      let f = near - z[i] > 0.24 ? 0.55 : 1; // inner contour where one part overlaps another
      if (seam && f === 1 && N.some((n) => at(...n) > -1e8 && !mine(...n))) f = 0.62; // edge between armor and what it covers
      img[o] = px[i * 3] * f; img[o + 1] = px[i * 3 + 1] * f; img[o + 2] = px[i * 3 + 2] * f; img[o + 3] = 255;
    } else if (near > -1e8 && (!layered || N.some((n) => mine(...n)))) { img[o] = 32; img[o + 1] = 22; img[o + 2] = 36; img[o + 3] = 255; }
  }
}
