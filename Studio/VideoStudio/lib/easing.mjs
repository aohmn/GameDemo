// lib/easing.mjs — Interpolation curves & keyframe evaluator.

export const clamp01 = v => (v <= 0 ? 0 : v >= 1 ? 1 : v);

export const EASINGS = {
  linear: t => t,
  step: t => (t < 1 ? 0 : 1),
  easeIn: t => t * t,
  easeOut: t => 1 - (1 - t) * (1 - t),
  easeInOut: t => (t < 0.5 ? 2 * t * t : 1 - ((-2 * t + 2) ** 2) / 2),
  cubicIn: t => t * t * t,
  cubicOut: t => 1 - (1 - t) ** 3,
  cubicInOut: t => (t < 0.5 ? 4 * t * t * t : 1 - ((-2 * t + 2) ** 3) / 2),
  backOut: t => {
    const c1 = 1.70158, c3 = c1 + 1;
    return 1 + c3 * (t - 1) ** 3 + c1 * (t - 1) ** 2;
  },
  spring: t => {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    return 1 - Math.cos(t * Math.PI * 4.5) * Math.exp(-t * 6);
  },
};

export function easeValue(t, name = 'linear') {
  const fn = EASINGS[name] || EASINGS.linear;
  return fn(clamp01(t));
}

export function lerp(a, b, t) {
  return a + (b - a) * t;
}

/**
 * Evaluate numeric property from either a static number or keyframes array:
 * [{ t: 0, v: 0, ease: 'easeOut' }, { t: 1.5, v: 100 }]
 */
export function evalTrack(valueOrKeys, timeSec, fallback = 0) {
  if (typeof valueOrKeys === 'number' && Number.isFinite(valueOrKeys)) return valueOrKeys;
  if (!Array.isArray(valueOrKeys) || !valueOrKeys.length) return fallback;
  const keys = valueOrKeys;
  if (timeSec <= (keys[0].t ?? 0)) return Number(keys[0].v ?? fallback);
  const last = keys[keys.length - 1];
  if (timeSec >= (last.t ?? 0)) return Number(last.v ?? fallback);
  for (let i = 0; i < keys.length - 1; i++) {
    const a = keys[i], b = keys[i + 1];
    const ta = Number(a.t ?? 0), tb = Number(b.t ?? ta);
    if (timeSec >= ta && timeSec <= tb) {
      const span = tb - ta;
      const u = span > 1e-6 ? (timeSec - ta) / span : 1;
      const e = easeValue(u, b.ease || a.ease || 'easeInOut');
      return lerp(Number(a.v ?? fallback), Number(b.v ?? fallback), e);
    }
  }
  return fallback;
}
