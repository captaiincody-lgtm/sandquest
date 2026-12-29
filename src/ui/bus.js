const on = {};
export const bus = { on: (k, f) => (on[k] ||= []).push(f), emit: (k, v) => (on[k] || []).forEach((f) => f(v)) };
