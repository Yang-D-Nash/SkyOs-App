// Reuse the hero decoder. The two concert/performance cuts occupy only the
// portrait strip in the desktop master, with decorative plates on both sides.
export function bindViewfinder(stage, film, slides, view, onSelection) {
  const link = stage.querySelector('.film-phone');
  const glass = link.querySelector('.phone-glass');
  const canvas = document.createElement('canvas');
  canvas.width = 432;
  canvas.height = 768;
  canvas.setAttribute('aria-hidden', 'true');
  const ctx = canvas.getContext('2d', {alpha:false});
  if (!ctx) return {draw() {}, clear() {}};
  glass.append(canvas);
  const clamp = n => Math.max(0, Math.min(1, n));
  let active = false, horizontal = .5, pointer, dragged = false, locked = false, pending;

  function draw() {
    if (!active) return;
    const live = stage.classList.contains('has-picture') && film.readyState >= 2 && !film.seeking;
    const slide = slides[view.current];
    const source = live ? film : slide.querySelector('.studio-hero-image');
    const width = live ? film.videoWidth : source.naturalWidth;
    const height = live ? film.videoHeight : source.naturalHeight;
    if (!width || !height) {
      link.classList.remove('framing-live');
      return;
    }
    const strip = live && width > height && slide.hasAttribute('data-portrait');
    const area = strip ? height * .55 : width;
    const left = strip ? width * .315 - area / 2 : 0;
    const h = Math.min(height, area * 16 / 9) * (area > height ? 1 : .79);
    const w = h * 9 / 16;
    const x = left + (area - w) * horizontal;
    const y = (height - h) * .38;
    if (locked && live) onSelection({x, y, width:w, height:h});
    ctx.drawImage(source, x, y, w, h, 0, 0, canvas.width, canvas.height);
    // Draw the thirds inside the crop, excluding the phone's taller bezel.
    ctx.fillStyle = 'rgba(255,255,255,.32)';
    for (const third of [1/3, 2/3]) {
      ctx.fillRect(canvas.width * third, 0, 2, canvas.height);
      ctx.fillRect(0, canvas.height * third, canvas.width, 2);
    }
    link.classList.add('framing-live');
  }

  function frame(value, commit = false) {
    if (commit && stage.classList.contains('has-picture') && !film.seeking) {
      locked = true;
      film.pause();
    }
    active = true;
    horizontal = clamp(value);
    if (!pending) pending = requestAnimationFrame(() => {
      pending = null;
      draw();
    });
  }
  function close() {
    if (locked) onSelection(null);
    locked = false;
    active = false;
    link.classList.remove('framing-live');
  }
  link.addEventListener('pointerdown', e => {
    if (!e.isPrimary || e.button !== 0) return;
    dragged = false;
    pointer = {id:e.pointerId,x:e.clientX,y:e.clientY};
  });
  link.addEventListener('pointermove', e => {
    if (!e.isPrimary) return;
    if (pointer?.id === e.pointerId) {
      const dx = Math.abs(e.clientX - pointer.x);
      if (!dragged && (dx < 6 || dx < Math.abs(e.clientY - pointer.y))) return;
      if (!dragged) link.setPointerCapture(e.pointerId);
      dragged = true;
    } else if (locked || e.pointerType !== 'mouse') return;
    const rect = link.getBoundingClientRect();
    frame((e.clientX - rect.left) / rect.width, dragged && !!pointer);
  });
  link.addEventListener('pointerup', e => {
    if (pointer?.id !== e.pointerId) return;
    pointer = null;
    if (dragged && !locked) close();
  });
  link.addEventListener('pointercancel', () => { pointer = null; close(); });
  link.addEventListener('pointerleave', e => {
    if (!locked && !pointer && e.pointerType === 'mouse') close();
  });
  link.addEventListener('click', e => {
    if (dragged && e.detail) { e.preventDefault(); return; }
    close();
  });
  link.addEventListener('dragstart', e => e.preventDefault());
  link.addEventListener('keydown', e => {
    if (e.key === 'Escape') close();
    if (e.altKey || e.ctrlKey || e.metaKey || !['ArrowLeft','ArrowRight'].includes(e.key)) return;
    e.preventDefault();
    frame((active ? horizontal : .5) + (e.key === 'ArrowLeft' ? -.1 : .1), true);
  });
  link.addEventListener('blur', () => { if (!locked) close(); });
  stage.addEventListener('keydown', e => { if (locked && e.key === 'Escape') close(); });
  return {draw, clear:close};
}
