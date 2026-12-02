// Call `load` now and then every `ms`, skipping the timer while the tab is
// hidden and catching up when it is shown again. Returns the stop function
// (an onMount cleanup).
export function every(load: () => unknown, ms: number): () => void {
  void load();
  const t = setInterval(() => document.visibilityState !== 'hidden' && void load(), ms);
  const onVisible = () => document.visibilityState === 'visible' && void load();
  document.addEventListener('visibilitychange', onVisible);
  return () => {
    clearInterval(t);
    document.removeEventListener('visibilitychange', onVisible);
  };
}
