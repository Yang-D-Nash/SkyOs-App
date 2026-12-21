// One unit is the angular distance between two consecutive covers.
export function mountOrbit(deck, selectors) {
  const ring = deck.querySelector('.chapter-orbit');
  const covers = [...ring.querySelectorAll('a')];
  const panel = deck.closest('#app');
  const scenes = panel.querySelectorAll('.app-backdrop img');
  const lines = panel.querySelectorAll('.chapter-lines p');
  const motion = matchMedia('(prefers-reduced-motion: reduce)');
  const count = covers.length;
  const wrap = i => (i % count + count) % count;
  const mark = selectors(deck.querySelector('.chapter-selector'), select);
  let target = 0, position = 0, frame = 0, gesture, dragged = false;

  const turns = [-1, 1].map(step => {
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'chapter-turn';
    button.dataset.place = step < 0 ? 'left' : 'right';
    button.addEventListener('click', () => select(target + step));
    ring.append(button);
    return button;
  });

  function paint(value) {
    position = value;
    covers.forEach((card, i) => {
      const angle = (i - value) * Math.PI * 2 / count;
      const side = Math.sin(angle);
      const depth = Math.cos(angle);
      card.style.transform = 'translateX(' + side * 81 + '%) rotateY(' + side * -40 +
        'deg) scale(' + (.86 + depth * .14) + ')';
      card.style.zIndex = String(Math.round(12 + depth * 10));
    });
  }

  function settle() {
    cancelAnimationFrame(frame);
    const from = position;
    if (motion.matches || from === target) return paint(target);
    const start = performance.now();
    function animate(now) {
      const t = Math.max(0, Math.min(1, (now - start) / 560));
      paint(target + (from - target) * (1 - t) ** 3);
      if (t < 1) frame = requestAnimationFrame(animate);
    }
    frame = requestAnimationFrame(animate);
  }

  function select(index) {
    const active = wrap(index);
    const delta = wrap(index - target);
    target += delta > count / 2 ? delta - count : delta;
    deck.dataset.active = active;
    covers.forEach((card, i) => {
      const offset = wrap(i - active);
      card.inert = !!offset;
      card.dataset.place = ['center', 'right', 'left'][offset];
      scenes[i].toggleAttribute('data-lit', !offset);
      lines[i].setAttribute('aria-hidden', String(!!offset));
      if (offset) turns[offset === 1 ? 1 : 0].setAttribute('aria-label',
        card.querySelector('span').textContent + ' ins Zentrum drehen');
    });
    mark(active);
    settle();
  }

  // Capture only after horizontal intent. A normal tap still follows the link.
  ring.addEventListener('pointerdown', e => {
    if (!e.isPrimary || e.button !== 0) return;
    dragged = false;
    gesture = {id:e.pointerId, x:e.clientX, y:e.clientY, width:ring.clientWidth};
  });
  ring.addEventListener('pointermove', e => {
    if (gesture?.id !== e.pointerId) return;
    const dx = gesture.x - e.clientX;
    if (!dragged) {
      if (Math.abs(dx) < 8) return;
      if (Math.abs(dx) < Math.abs(gesture.y - e.clientY)) { gesture = null; return; }
      dragged = true;
      ring.setPointerCapture(e.pointerId);
      ring.dataset.dragging = '';
      cancelAnimationFrame(frame);
      gesture.origin = position;
    }
    gesture.shift = Math.min(1, Math.max(-1, dx / (gesture.width * .55)));
    if (!motion.matches) paint(gesture.origin + gesture.shift);
  });
  function finish(e) {
    // Implicit touch capture transfers from the nested image to the ring.
    if (e.type === 'lostpointercapture' && e.target !== ring) return;
    if (gesture?.id !== e.pointerId) return;
    const shift = gesture.shift;
    gesture = null;
    delete ring.dataset.dragging;
    if (dragged) select(target + (e.type === 'pointerup' && Math.abs(shift) > .21 ? Math.sign(shift) : 0));
  }
  for (const type of ['pointerup','pointercancel','lostpointercapture']) ring.addEventListener(type, finish);
  ring.addEventListener('click', e => {
    if (dragged && e.detail) { e.preventDefault(); e.stopPropagation(); }
  }, true);
  ring.addEventListener('dragstart', e => e.preventDefault());
  motion.addEventListener('change', settle);
  ring.dataset.ready = '';
  select(0);
}
