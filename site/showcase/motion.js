export function bindEntrances({ stage, seek, reduced, passiveMode }) {
  // Only the first visit to the top of the page gets the opening camera move.
  if (stage.querySelector('.feature')?.dataset.project === 'zweifel' && !passiveMode() && !location.hash && !window.scrollY && !document.hidden) {
    const opening = new AbortController();
    const finish = () => {
      stage.classList.remove('opening');
      opening.abort();
    };
    stage.classList.add('opening', 'first-shot');
    window.addEventListener('pagehide', finish, {once:true, signal:opening.signal});
    seek.addEventListener('input', finish, {once:true, signal:opening.signal});
    reduced.addEventListener('change', finish, {signal:opening.signal});
    stage.addEventListener('animationend', event => {
      if (event.animationName === 'opening-pull' && event.target.matches('.reel-screen')) finish();
    }, {signal:opening.signal});
    stage.addEventListener('animationcancel', event => {
      if (event.animationName === 'opening-pull' && event.target.matches('.reel-screen')) finish();
    }, {signal:opening.signal});
  }
}

// Grade the lettering over the last eight and first twelve frames of a cut.
// Derive both from the delivered frame. Never dim a manually selected still.
export function paintCredits(panel, current, frame, starts, playing) {
  const untilCut = (starts[current + 1] ?? Infinity) - frame;
  const sinceCut = current ? frame - starts[current] : Infinity;
  const phase = !playing ? 0 :
    Math.max(0, 1 - untilCut / 8, 1 - sinceCut / 12);
  if (!phase && !panel.style.getPropertyValue('--credit-light')) return;
  if (!phase) {
    panel.style.removeProperty('--credit-light');
    panel.style.removeProperty('--credit-offset');
    return;
  }
  const weight = phase * phase * (3 - 2 * phase);
  panel.style.setProperty('--credit-light', String(1 - .52 * weight));
  panel.style.setProperty('--credit-offset', (sinceCut < untilCut ? 6 : -6) * weight + 'px');
}
