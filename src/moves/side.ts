import { keepDaysOf } from './retention';

// What the move classes (source, target, returns, copier, sync) each need of
// their deps in the same way.

// The injected clock, or the real one.
export const nowOf = (d: { now?: () => number }): number => (d.now ?? Date.now)();

// This proxy's id, or null when not known.
export const selfOf = (d: { proxyId?: () => string }): string | null => d.proxyId?.() || null;

// The keepDays a tombstone carries, from the retention settings when given.
export const keepFields = (d: { retention?: () => Parameters<typeof keepDaysOf>[0] }): { keepDays?: number } => {
  const r = d.retention?.();
  return r ? { keepDays: keepDaysOf(r) } : {};
};
