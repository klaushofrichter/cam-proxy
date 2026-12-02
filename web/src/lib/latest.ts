// Each call starts a request and returns its "still the latest?" check; an
// answer that arrives after a newer request began is dropped.
export function latestOnly(): () => () => boolean {
  let n = 0;
  return () => {
    const mine = ++n;
    return () => mine === n;
  };
}
