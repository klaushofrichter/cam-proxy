import { describe, expect, it } from 'vitest';
import { latestOnly } from '../web/src/lib/latest';

describe('latestOnly (Maintenance power answers)', () => {
  it('drops the answer of a request a newer one has replaced', () => {
    const next = latestOnly();
    const old = next();
    const fresh = next();
    expect(old()).toBe(false);
    expect(fresh()).toBe(true);
  });
});
