(() => {
  const gallery = document.querySelector('.stills');
  const viewer = document.querySelector('.frame-viewer');
  if (!gallery || !viewer?.showModal) return;
  const frames = [...gallery.querySelectorAll('img')];
  const image = viewer.querySelector('img');
  const counter = viewer.querySelector('output');
  const stillMotion = matchMedia('(prefers-reduced-motion: reduce)');
  let selected = 0;
  let transition;
  let revision = 0;
  function clearTransition() {
    revision++;
    transition?.remove();
    transition = null;
  }
  viewer.addEventListener('close', clearTransition);
  stillMotion.addEventListener('change', clearTransition);
  let start;
  function show(index) {
    clearTransition();
    const ticket = revision;
    const direction = index > selected ? 1 : -1;
    if (viewer.open && !stillMotion.matches && image.complete && image.naturalWidth && image.decode) {
      transition = image.cloneNode(false);
      transition.alt = '';
      transition.className = 'outgoing-frame';
      transition.setAttribute('aria-hidden', 'true');
      image.after(transition);
    }
    selected = (index + frames.length) % frames.length;
    const source = frames[selected];
    image.src = source.src;
    image.alt = source.alt;
    if (transition) {
      image.decode().then(() => {
        if (ticket !== revision || !transition) return;
        const old = transition;
        old.style.setProperty('--shift', (-direction * 12) + 'px');
        old.classList.add('leaving');
        old.addEventListener('animationend', () => old.remove(), {once:true});
        // Also release the layer if the browser suppresses CSS animations.
        setTimeout(() => old.remove(), 350);
      }).catch(() => {
        if (ticket === revision) clearTransition();
      });
    }
    counter.textContent = (selected + 1) + ' / ' + frames.length;
    const description = document.createElement('span');
    description.className = 'visually-hidden';
    description.textContent = ' – ' + source.alt;
    counter.append(description);
  }
  frames.forEach((still, index) => {
    const trigger = document.createElement('button');
    trigger.type = 'button';
    trigger.dataset.index = String(index + 1).padStart(2, '0');
    trigger.setAttribute('aria-haspopup','dialog');
    trigger.setAttribute('aria-label', 'Bild vergrößern · ' + still.alt);
    still.replaceWith(trigger);
    trigger.append(still);
    trigger.addEventListener('click', () => {
      show(index);
      viewer.showModal();
    });
  });
  document.querySelector('.frame-head span').hidden = false;
  viewer.querySelector('[data-close]').onclick = () => viewer.close();
  viewer.querySelector('[data-next]').onclick = () => show(selected + 1);
  viewer.querySelector('[data-prev]').onclick = () => show(selected - 1);
  viewer.addEventListener('keydown', event => {
    if (event.key === 'ArrowRight' || event.key === 'ArrowLeft') {
      event.preventDefault();
      show(selected + (event.key === 'ArrowRight' ? 1 : -1));
    }
  });
  image.addEventListener('touchstart', event => {
    start = event.touches.length === 1 ? event.touches[0] : null;
  }, {passive:true});
  image.addEventListener('touchend', event => {
    if (!start || event.touches.length) return;
    const end = event.changedTouches[0];
    const distance = end.clientX - start.clientX;
    if (Math.abs(distance) > Math.max(50, Math.abs(end.clientY - start.clientY))) {
      show(selected + (distance < 0 ? 1 : -1));
    }
    start = null;
  }, {passive:true});
})();
