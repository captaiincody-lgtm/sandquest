// Money is stored as one whole number of copper. Each tier is worth 100 of the one before it.
export const COINS = [
  ['Copper', '#d98a4e'], ['Silver', '#cfd8de'], ['Gold', '#f2c84b'], ['Platinum', '#a8e6df'], ['Mithral', '#7fa8ff'], ['Adam', '#6fcf7a'], ['Dragon', '#ff5a4a'],
].map(([name, color], i) => ({ name, color, worth: 100 ** i }));
export function split(n) {
  const out = [];
  for (let i = COINS.length - 1; i >= 0; i--) {
    const q = i === COINS.length - 1 ? Math.floor(n / COINS[i].worth) : Math.floor(n / COINS[i].worth) % 100;
    if (q) out.push([i, q]);
  }
  return out.length ? out : [[0, 0]];
}
export const coinHTML = (n) => `<span class="coins">${split(n).map(([i, q]) => `<span class="coin" title="${COINS[i].name}"><i style="background:${COINS[i].color}"></i>${q}</span>`).join('')}</span>`;
