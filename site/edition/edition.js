import { mountOrbit } from './app-orbit.js';

(() => {
  // Leave vertical scrolling, pinch zoom and single taps to the browser.
  function swipe(surface, move) {
    let start;
    surface.addEventListener('touchstart', event => {
      start = event.touches.length === 1 ? event.touches[0] : null;
    }, {passive:true});
    surface.addEventListener('touchcancel', () => { start = null; });
    surface.addEventListener('touchend', event => {
      if (!start) return;
      const dx = event.changedTouches[0].clientX - start.clientX;
      const dy = event.changedTouches[0].clientY - start.clientY;
      start = null;
      if (Math.abs(dx) < 40 || Math.abs(dx) < Math.abs(dy) * 1.6) return;
      if (event.cancelable) event.preventDefault();
      move(dx < 0 ? 1 : -1);
    }, {passive:false});
  }

  function selectors(group, select) {
    const buttons = [...group.querySelectorAll('button')];
    group.hidden = false;
    buttons.forEach((button, i) => {
      button.addEventListener('click', () => select(i));
      button.addEventListener('keydown', event => {
        if (event.altKey || event.metaKey || event.ctrlKey) return;
        const to = {ArrowLeft:i - 1, ArrowRight:i + 1, Home:0, End:buttons.length - 1}[event.key];
        if (to == null) return;
        event.preventDefault();
        const index = (to + buttons.length) % buttons.length;
        select(index);
        buttons[index].focus({preventScroll:true});
      });
    });
    return index => buttons.forEach((button, i) => button.setAttribute('aria-pressed', String(i === index)));
  }

  const record = document.querySelector('.record-art');
  const tracks = [...document.querySelectorAll('.record-list li button')];
  swipe(record, step => {
    const active = tracks.findIndex(button => button.getAttribute('aria-pressed') === 'true');
    tracks[(active + step + tracks.length) % tracks.length].click();
  });

  const stage = document.querySelector('.look-stage');
  const pieces = [...stage.querySelectorAll('.look-product')];
  const markLine = selectors(stage.querySelector('.look-lines'), selectLine);
  const markSide = selectors(stage.querySelector('.look-sides'), selectSide);
  let current = 0;
  function selectSide(side) {
    const piece = pieces[current].querySelector('.piece');
    piece.dataset.side = side;
    markSide(side);
    const description = piece.children[side].alt;
    piece.setAttribute('aria-label', description + ' vergrößern');
    stage.querySelector('[role="status"]').textContent = description;
  }
  function selectLine(index) {
    current = (index + pieces.length) % pieces.length;
    stage.dataset.line = pieces[current].dataset.line;
    pieces.forEach((item, i) => { item.hidden = i !== current; });
    markLine(current);
    selectSide(Number(pieces[current].querySelector('.piece').dataset.side));
  }
  selectLine(0);
  swipe(stage.querySelector('.look-display'), step => selectLine(current + step));

  mountOrbit(document.querySelector('.chapter-deck'), selectors);
})();

// Deep links from the navigation and the profile open the technical notes.
const notes = document.querySelector('#entwicklung .dev-notes');
if (notes) {
  function revealNotes() {
    if (location.hash === '#entwicklung') notes.open = true;
  }
  revealNotes();
  window.addEventListener('hashchange', revealNotes);
  document.querySelectorAll('a[href="#entwicklung"]').forEach(link => {
    link.addEventListener('click', () => { notes.open = true; });
  });
}
