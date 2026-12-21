(() => {
  const section = document.querySelector('.helix');
  if (!section || !CSS.supports('transform-style', 'preserve-3d')) return;
  const view = section.querySelector('.helix-view');
  const reel = view.querySelector('.helix-reel');
  const link = section.querySelector('.helix-film');
  const title = link.querySelector('strong');
  const artist = link.querySelector('span');
  const [prev, next] = section.querySelectorAll('button');
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');

  // The directory owns titles, credits and destinations. Each middle still is a cover.
  const films = [...document.querySelectorAll('#works .cuts a[href^="filme/"]')].map(a => {
    const row = a.closest('article');
    return {href:a.href, title:row.querySelector('h2').textContent,
      artist:row.querySelector('p').textContent, slug:a.getAttribute('href').slice(6,-5)};
  }).filter(f => ['in-litore','crumble','zweifel','realtalk'].includes(f.slug));
  if (films.length < 3) return;
  const sequence = [2,0,1];
  const frames = films.flatMap(film => sequence.map(n => {
    const card = document.createElement('div');
    const image = new Image();
    image.alt = '';
    image.draggable = false;
    image.src = 'assets/' + film.slug + '-' + n + '.webp';
    // Each face reads the right way around even when seen through the spiral.
    card.append(image, image.cloneNode());
    reel.append(card);
    return card;
  }));
  const count = frames.length;
  const wrap = n => ((n % count) + count) % count;
  const distance = n => wrap(n + count/2) - count/2;
  const seek = document.createElement('input');
  seek.type = 'range';
  seek.min = 0;
  seek.max = count - 1;
  seek.setAttribute('aria-label', 'Filmbild auswählen');
  prev.after(seek);

  let position = 1, target = 1, raf, drag, wheelTimer, wheelOrigin;
  let active = -1;
  function paint(value) {
    position = value;
    frames.forEach((card, i) => {
      const d = distance(i - value);
      const depth = Math.cos(d * Math.PI / 3);
      card.style.transform = 'translateY(' + d * 31 + '%) rotateY(' + d * 60 + 'deg) translateZ(var(--radius))';
      // Fade the last tile out before it wraps to the opposite end of the helix.
      const light = (.66 + .34 * depth) * Math.max(0, Math.min(1, count/2 - Math.abs(d)));
      card.style.setProperty('--light', light.toFixed(3));
    });
    const index = wrap(Math.round(value));
    if (active === index) return;
    if (active >= 0) frames[active].classList.remove('front');
    frames[index].classList.add('front');
    const film = films[Math.floor(index / 3)];
    seek.value = index;
    seek.setAttribute('aria-valuetext', film.title + ', Bild ' + (index % 3 + 1) + ' von 3');
    link.href = film.href + '#bild-' + (sequence[index % sequence.length] + 2);
    if (Math.floor(active / 3) !== Math.floor(index / 3)) {
      section.dataset.film = film.slug;
      title.textContent = film.title;
      artist.textContent = film.artist;
    }
    active = index;
  }

  function interrupt() {
    cancelAnimationFrame(raf);
    clearTimeout(wheelTimer);
    wheelOrigin = undefined;
    link.setAttribute('aria-busy', 'true');
  }
  function settle() {
    paint(target);
    link.removeAttribute('aria-busy');
  }
  function turn(to) {
    interrupt();
    const start = performance.now(), from = position;
    target = to;
    if (reduced.matches || Math.abs(to - from) < .01) return settle();
    const duration = Math.min(790, 280 + Math.abs(to - from) * 165);
    function tick(now) {
      const t = Math.max(0, now - start) / duration;
      if (t >= 1) return settle();
      paint(from + (to - from) * (1 - (1 - t) ** 3));
      raf = requestAnimationFrame(tick);
    }
    raf = requestAnimationFrame(tick);
  }
  function step(direction) {
    // Limit rapid repeats to one revolution from the visible frame.
    const cover = Math.floor(target / 3) * 3 + 1 + direction * 3;
    turn(cover - Math.trunc((cover - position) / count) * count);
  }
  prev.onclick = () => step(-1);
  next.onclick = () => step(1);
  section.onkeydown = e => {
    // The native range supports individual frames, Home and End.
    if (e.target === seek || e.altKey || e.ctrlKey || e.metaKey) return;
    if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') {
      e.preventDefault();
      step(e.key === 'ArrowLeft' ? -1 : 1);
    }
  };
  seek.oninput = () => {
    interrupt();
    target = Math.round(position + distance(seek.valueAsNumber - position));
    settle();
  };

  // Coalesce high-resolution trackpad and pointer updates to one paint per frame.
  function scrub(value) {
    target = value;
    if (reduced.matches) return;
    cancelAnimationFrame(raf);
    raf = requestAnimationFrame(() => paint(target));
  }
  function snap(start, delta) {
    const nearest = Math.round(start + delta);
    // A deliberate short swipe should still advance a frame on a wide display.
    const step = nearest === Math.round(start) && Math.abs(delta) > .2 ? Math.sign(delta) : 0;
    turn(nearest + step);
  }
  view.addEventListener('wheel', e => {
    if (drag || e.ctrlKey || Math.abs(e.deltaX) <= Math.abs(e.deltaY)) return;
    e.preventDefault();
    if (wheelOrigin === undefined) {
      interrupt();
      wheelOrigin = position;
      target = position;
    }
    clearTimeout(wheelTimer);
    const unit = e.deltaMode === 1 ? 16 : e.deltaMode === 2 ? view.clientWidth : 1;
    scrub(target + e.deltaX * unit / reel.offsetWidth);
    wheelTimer = setTimeout(() => snap(wheelOrigin, target - wheelOrigin), 130);
  }, {passive:false});

  view.onpointerdown = e => {
    if (!e.isPrimary || e.button !== 0 || drag) return;
    interrupt();
    drag = {id:e.pointerId, x:e.clientX, y:e.clientY, start:position,
      width:reel.offsetWidth, frame:frames.indexOf(e.target.closest('.helix-reel > div'))};
    view.setPointerCapture(e.pointerId);
  };
  view.onpointermove = e => {
    if (drag?.id !== e.pointerId) return;
    const dx = drag.x - e.clientX;
    if (Math.hypot(dx, drag.y - e.clientY) > 7) drag.moved = true;
    if (drag.moved) scrub(drag.start + dx / drag.width);
  };
  view.onpointerup = e => {
    if (drag?.id !== e.pointerId) return;
    const {x,y,start,width,frame,moved} = drag;
    drag = null;
    const dx = x - e.clientX;
    if (!moved && Math.hypot(dx, y - e.clientY) <= 7 && frame >= 0) {
      if (frame === active) link.click();
      turn(Math.round(start + distance(frame - start)));
    } else snap(start, dx / width);
  };
  view.onlostpointercapture = e => {
    if (drag?.id !== e.pointerId) return;
    drag = null;
    turn(Math.round(position));
  };
  reduced.addEventListener('change', () => turn(Math.round(target)));
  section.hidden = false;
  paint(reduced.matches || location.hash ? 1 : 0);
  turn(1);
})();
