'use strict';

for (const reel of document.querySelectorAll('.author-reel')) {
  const stage = reel.querySelector('.author-frames');
  const frames = [...stage.querySelectorAll('a')];
  let current = 0;
  const nativeStrip = matchMedia('(pointer:coarse)').matches;
  const reduced = matchMedia('(prefers-reduced-motion:reduce)');
  if (nativeStrip) reel.classList.add('native-strip');
  // Decode the full frames near the gallery, before the next tap.
  if ('IntersectionObserver' in window && !navigator.connection?.saveData) {
    const prepare = new IntersectionObserver(entries => {
      if (!entries.some(entry => entry.isIntersecting)) return;
      prepare.disconnect();
      for (const image of stage.querySelectorAll('img')) {
        image.loading = 'eager';
        image.decode?.().catch(() => {});
      }
    }, {rootMargin:'240px'});
    prepare.observe(reel);
  }
  const selector = document.createElement('div');
  selector.className = 'author-selector';
  selector.setAttribute('role', 'group');
  selector.setAttribute('aria-label', 'Projekt auswählen');
  const buttons = frames.map((frame, i) => {
    const button = document.createElement('button');
    button.type = 'button';
    button.setAttribute('aria-label', frame.dataset.label + ' · ' + frame.querySelector('strong').textContent);
    button.append(frame.querySelector('img').cloneNode(), frame.dataset.label);
    button.addEventListener('click', () => select(i));
    button.addEventListener('keydown', event => {
      if (!['ArrowLeft','ArrowRight'].includes(event.key)) return;
      event.preventDefault();
      const target = (i + (event.key === 'ArrowRight' ? 1 : -1) + frames.length) % frames.length;
      select(target);
      buttons[target].focus({preventScroll:true});
    });
    selector.append(button);
    return button;
  });
  function select(index, navigate = true) {
    const previous = current;
    const target = (index + frames.length) % frames.length;
    if (nativeStrip && navigate) {
      stage.scrollTo({left: frames[target].offsetLeft - frames[0].offsetLeft, behavior: reduced.matches ? 'instant' : 'smooth'});
      if (!reduced.matches) return;
    }
    current = target;
    frames.forEach((frame, i) => {
      if (frame.hasAttribute('aria-hidden') && i !== previous && i !== current) return;
      frame.inert = i !== current;
      frame.setAttribute('aria-hidden', String(i !== current));
      buttons[i].setAttribute('aria-pressed', String(i === current));
    });
  }
  select(0, false);
  stage.setAttribute('aria-live','polite');
  reel.append(selector);
  reel.classList.add('is-changing');

  // Safari owns momentum, gesture cancellation and snapping. Only update
  // selection once scrolling settles, so intermediate panels never steal focus.
  if (nativeStrip) {
    let timer;
    function settled() {
      if (stage.clientWidth) select(Math.max(0, Math.min(frames.length - 1, Math.round(stage.scrollLeft / stage.clientWidth))), false);
    }
    if ('onscrollend' in stage) stage.addEventListener('scrollend', settled);
    else stage.addEventListener('scroll', () => {
      clearTimeout(timer);
      timer = setTimeout(settled, 140);
    }, {passive:true});
    new ResizeObserver(() => {
      stage.scrollLeft = frames[current].offsetLeft - frames[0].offsetLeft;
    }).observe(stage);
    continue;
  }

  let start;
  let swiped = false;
  stage.addEventListener('click', event => {
    if (swiped && event.detail) {
      event.preventDefault();
      event.stopPropagation();
    }
  }, true);
  stage.addEventListener('pointerdown', event => {
    swiped = false;
    start = event.isPrimary && event.pointerType === 'touch' ? event : null;
  });
  stage.addEventListener('pointercancel', () => {start = null;});
  stage.addEventListener('pointerup', event => {
    if (!start || start.pointerId !== event.pointerId) return;
    const dx = event.clientX - start.clientX;
    const dy = event.clientY - start.clientY;
    start = null;
    swiped = Math.abs(dx) > Math.max(50, Math.abs(dy) * 1.5);
    if (swiped) select(current + (dx < 0 ? 1 : -1));
  });
}
