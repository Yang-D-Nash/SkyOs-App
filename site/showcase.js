const premiere = document.querySelector(".premiere");
const stage = document.querySelector('.studio-hero');
const slides = [...stage.querySelectorAll('.feature')];
const controls = stage.querySelector('.feature-nav');
const buttons = [...controls.querySelectorAll('button')];
const motion = stage.querySelector('.motion-control');
const timeline = stage.querySelector('.playhead');
const seek = timeline.querySelector('input');
const [elapsed, total] = timeline.querySelectorAll('span');
const mobilePreview = matchMedia('(max-width: 700px)');
const reduced = matchMedia('(prefers-reduced-motion: reduce)');
let current = 0;
let paused = false;
let origin;
const activeFilm = () => slides[current].querySelector('video');
const clock = seconds => [Math.floor(seconds / 60), Math.floor(seconds % 60)]
  .map(part => String(part).padStart(2, '0')).join(':');

function updateTime() {
  const film = activeFilm();
  timeline.hidden = !Number.isFinite(film.duration) || film.duration <= 0 || !!film.error;
  if (timeline.hidden) return;
  const fraction = film.currentTime / film.duration;
  seek.value = Math.round(fraction * 1000);
  seek.style.setProperty('--played', fraction * 100 + '%');
  elapsed.textContent = clock(film.currentTime);
  total.textContent = clock(film.duration);
  seek.setAttribute('aria-valuetext', elapsed.textContent + ' von ' + total.textContent);
}
function displayState() {
  const film = activeFilm();
  motion.hidden = !!film.error;
  motion.classList.toggle('running', !film.paused);
  motion.textContent = !film.paused ? 'Pause' : film.ended ? 'Nochmal' :
    film.currentTime > 0 ? 'Weiter' : 'Vorschau';
  motion.setAttribute('aria-label', motion.textContent + ' – ' + slides[current].querySelector('h2').textContent);
  updateTime();
}
function startPreview(explicit) {
  if (premiere.open) return;
  if (!explicit && (paused || reduced.matches || navigator.connection?.saveData || document.hidden)) return;
  const film = activeFilm();
  const path = film.dataset.mobile && mobilePreview.matches
    ? film.dataset.mobile : film.dataset.path;
  if (!film.hasAttribute('src')) film.src = path;
  film.muted = true;
  film.play().catch(displayState);
}
function select(index) {
  const next = (index + slides.length) % slides.length;
  if (next === current) return;
  const previous = slides[current];
  const backwards = index === current - 1 || index === current + slides.length - 1;
  activeFilm().pause();
  current = next;
  slides.forEach((slide, i) => {
    slide.hidden = i !== current;
    buttons[i].setAttribute('aria-pressed', String(current === i));
  });
  const slide = slides[current];
  // Keep the outgoing frame beneath the cut, including on rapid reversals.
  for (const panel of slides) {
    panel.classList.remove('outgoing');
    panel.inert = panel !== slide;
    panel.getAnimations().forEach(animation => animation.cancel());
  }
  if (!reduced.matches && slide.animate) {
    previous.classList.add('outgoing');
    const edge = backwards ? '122% 0,122% 0,102% 100%,102% 100%' : '-2% 0,-2% 0,-22% 100%,-22% 100%';
    const full = backwards ? '-2% 0,100% 0,100% 100%,-22% 100%' : '0 0,122% 0,102% 100%,0 100%';
    const wipe = slide.animate([
      {clipPath:'polygon(' + edge + ')'},
      {clipPath:'polygon(' + full + ')'}
    ], {duration:600, easing:'cubic-bezier(.45,0,.18,1)'});
    wipe.onfinish = () => previous.classList.remove('outgoing');
  }
  controls.querySelector('output').textContent =
    [current + 1, slides.length].map(n => String(n).padStart(2, '0')).join(' / ');
  displayState();
  startPreview(false);
}
buttons.forEach((button, i) => button.addEventListener('click', () => select(i)));
controls.addEventListener('keydown', event => {
  if (!['ArrowLeft', 'ArrowRight'].includes(event.key)) return;
  event.preventDefault();
  select(current + (event.key === 'ArrowLeft' ? -1 : 1));
  buttons[current].focus();
});
stage.addEventListener('touchstart', event => {
  origin = event.touches.length === 1 && !event.target.closest('input,button,a,.transport') ? event.touches[0] : null;
}, {passive:true});
stage.addEventListener('touchend', event => {
  if (!origin || event.touches.length) return;
  const end = event.changedTouches[0];
  const delta = origin.clientX - end.clientX;
  if (Math.abs(delta) > Math.max(50, Math.abs(origin.clientY - end.clientY) * 2)) select(current + Math.sign(delta));
  origin = null;
});
slides.forEach(slide => {
  const film = slide.querySelector('video');
  for (const name of ['loadedmetadata','timeupdate','playing','pause','error','ended','seeked']) {
    film.addEventListener(name, () => {
      if (film !== activeFilm()) return;
      if (name === 'playing' || name === 'seeked') film.classList.add('playing');
      if (name === 'error') film.classList.remove('playing');
      displayState();
    });
  }
});
seek.addEventListener('input', () => {
  const film = activeFilm();
  if (!Number.isFinite(film.duration)) return;
  paused = true;
  const fraction = Number(seek.value) / 1000;
  film.pause();
  film.currentTime = film.duration * fraction;
  updateTime();
});
motion.addEventListener('click', () => {
  paused = !activeFilm().paused;
  if (paused) activeFilm().pause();
  else startPreview(true);
});
reduced.addEventListener('change', () => activeFilm().pause());
// Swap the actual cut on rotation so the landscape crop never replaces the mobile edit.
mobilePreview.addEventListener('change', () => {
  const film = slides[0].querySelector('video');
  if (!film.hasAttribute('src')) return;
  const resume = current === 0 && !film.paused;
  const position = film.currentTime;
  film.pause();
  film.classList.remove('playing');
  film.removeAttribute('src');
  film.load();
  if (current !== 0 || !resume) return;
  film.addEventListener('loadedmetadata', () => {
    if (Number.isFinite(film.duration)) film.currentTime = Math.min(position, film.duration);
  }, { once: true });
  startPreview(false);
});
let onScreen = false;
function syncPlayback() {
  const film = activeFilm();
  if (document.hidden || !onScreen) film.pause();
  else if (!film.ended && film.paused && !film.error) startPreview(false);
}
document.addEventListener('visibilitychange', syncPlayback);
if ('IntersectionObserver' in window) {
  new IntersectionObserver(([entry]) => {
    onScreen = entry.isIntersecting;
    syncPlayback();
  }).observe(stage);
}
controls.hidden = false;
displayState();
// Direct links to the lower sections should not fetch the hero video.
if (!('IntersectionObserver' in window)) {
  onScreen = !location.hash || location.hash === '#inhalt';
  syncPlayback();
}

// Keep previews local until the visitor explicitly requests YouTube.
if (premiere.showModal) {
  const screen = premiere.querySelector('.screen');
  const title = premiere.querySelector('h2');
  let resume = false;
  for (const button of stage.querySelectorAll('[data-film]')) {
    const id = button.dataset.film;
    if (!/^[a-zA-Z0-9_-]{11}$/.test(id)) continue;
    button.hidden = false;
    button.addEventListener('click', () => {
      const slide = button.closest('.feature');
      resume = !activeFilm().paused;
      activeFilm().pause();
      title.textContent = slide.querySelector('h2').textContent;
      premiere.classList.toggle('vertical', !!slide.querySelector('.portrait-reel'));
      premiere.querySelector('a').href = 'https://www.youtube.com/watch?v=' + id;
      premiere.showModal();
      const player = document.createElement('iframe');
      player.title = title.textContent;
      player.allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen';
      player.allowFullscreen = true;
      player.referrerPolicy = 'strict-origin-when-cross-origin';
      player.src = 'https://www.youtube-nocookie.com/embed/' + id + '?autoplay=1&playsinline=1';
      screen.replaceChildren(player);
    });
  }
  premiere.addEventListener('close', () => {
    screen.replaceChildren();
    if (resume) syncPlayback();
  });
}

// One entrance per object. A deep link or a restored scroll position opens at rest.
if ('IntersectionObserver' in window && !reduced.matches) {
  const arrive = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      arrive.unobserve(entry.target);
      if (!reduced.matches && entry.boundingClientRect.top > 0) {
        const object = entry.target;
        object.classList.add('arrived');
        // Drop the class after the longest entrance to avoid replays on focus changes.
        setTimeout(() => object.classList.remove('arrived'), 950);
      }
    }
  }, {threshold:0.18});
  for (const object of document.querySelectorAll('.app-art, .record-art, .proof-stack')) {
    if (object.getBoundingClientRect().top >= innerHeight) arrive.observe(object);
  }
  reduced.addEventListener('change', () => arrive.disconnect(), {once:true});
}

// Carry just the visible, matching film into the player on navigation.
function connectFilm(transition, entry) {
  if (!transition || !entry?.url || reduced.matches) return;
  const path = new URL(entry.url).pathname.replace(/\.html$/, '');
  const link = [...document.querySelectorAll('.proof a')].find(item =>
    new URL(item.href).pathname.replace(/\.html$/, '') === path);
  const image = link?.querySelector('.proof-images');
  if (!image) return;
  const bounds = image.getBoundingClientRect();
  if (bounds.top >= innerHeight || bounds.bottom <= 0) return;
  image.classList.add('in-transit');
  const clear = () => image.classList.remove('in-transit');
  transition.finished.then(clear, clear);
}
window.addEventListener('pageswap', event => connectFilm(event.viewTransition, event.activation?.entry));
window.addEventListener('pagereveal', event => connectFilm(event.viewTransition, window.navigation?.activation?.from));
