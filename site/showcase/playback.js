import { createFrameClock } from './frame-clock.js';
import { bindViewfinder } from './viewfinder.js';

export function bindPlayback({ stage, slides, film, premiere, motion, previewTrack, seek, useLook,
  timeline, view, controls, passiveMode, mobilePreview, reduced }) {
  const { starts, lastFrame, fps } = timeline;
  let selectedCrop = null;
  const finder = bindViewfinder(stage, film, slides, view, crop => {
    if (crop) paused = true;
    if (!!selectedCrop !== !!crop) {
      useLook.querySelector('.request-label').textContent = crop ? '9:16 anfragen' : 'Look anfragen';
      stage.classList.toggle('has-crop', !!crop);
    }
    selectedCrop = crop;
  });
  function showFrame(n, announce) {
    view.showFrame(n, announce);
    finder.draw();
  }
  const previewSource = () => mobilePreview.matches ? film.dataset.mobile : film.dataset.path;
  let pendingFrame = null;
  let paused = false;
  let onScreen = false;
  let hold = false;

  const clock = createFrameClock(film, fps, () => pendingFrame === null, n => {
    if (view.frame !== n) showFrame(n);
  });
  function displayState() {
    view.renderPlayback(motion);
    clock.sync();
  }
  function seekPreviewFrame(n, announce = false) {
    finder.clear();
    showFrame(n, announce);
    // A poster stands in for the selected chapter before consent to motion or while loading.
    if (!film.hasAttribute('src') || film.error) return;
    // Keep the ruler responsive while the decoder finishes its current seek.
    // Discard intermediate drag targets, never the final requested frame.
    if (film.readyState < 1 || film.seeking) {
      pendingFrame = n;
      return;
    }
    pendingFrame = null;
    useLook.disabled = true;
    const target = (n + .05) / fps;
    // Leave the decoder in view for buffered seeks. Fall back to the right
    // project's still when a remote byte range needs to arrive first.
    let buffered = false;
    for (let i = 0; i < film.buffered.length; i++) {
      if (film.buffered.start(i) <= target && target < film.buffered.end(i)) buffered = true;
    }
    if (!buffered) stage.classList.remove('has-picture');
    film.currentTime = target;
  }
  function startPreview(explicit = false) {
    if (premiere.open || film.error || document.hidden) return;
    if (!explicit && (!onScreen || paused || hold || passiveMode() || film.ended)) return;
    if (!film.hasAttribute('src')) {
      if (view.frame > 0) pendingFrame = view.frame;
      film.src = previewSource();
    }
    if (selectedCrop) finder.clear();
    film.muted = true;
    film.play().catch(displayState);
  }
  function selectProject(index) {
    stage.classList.remove('scrubbing');
    const next = (index + slides.length) % slides.length;
    if (next === view.current) return;
    // Manual selection always stays put so visitors can read the credits or open the film.
    paused = true;
    film.pause();
    seekPreviewFrame(starts[next], true);
    displayState();
  }
  film.addEventListener('loadedmetadata', () => {
    if (pendingFrame !== null) seekPreviewFrame(pendingFrame);
  });
  function pictureReady() {
    if (film.seeking || pendingFrame !== null || film.readyState < 2) return;
    stage.classList.add('has-picture');
    previewTrack.hidden = false;
    useLook.disabled = false;
    showFrame(Math.floor(film.currentTime * fps));
  }
  film.addEventListener('loadeddata', pictureReady);
  film.addEventListener('seeked', () => {
    if (pendingFrame !== null) seekPreviewFrame(pendingFrame);
    else pictureReady();
  });
  film.addEventListener('playing', () => { pictureReady(); displayState(); });
  film.addEventListener('pause', displayState);
  film.addEventListener('ended', () => { showFrame(lastFrame); displayState(); });
  film.addEventListener('error', () => {
    stage.classList.remove('has-picture');
    previewTrack.hidden = true;
    displayState();
  });
  motion.addEventListener('click', () => {
    stage.classList.remove('scrubbing');
    paused = !film.paused;
    if (paused) film.pause();
    else {
      if (film.ended || view.frame === lastFrame) seekPreviewFrame(0);
      startPreview(true);
    }
  });
  // Keep the target under the pointer or keyboard focus when a new chapter is due.
  for (const actions of stage.querySelectorAll('.film-actions')) {
    actions.addEventListener('pointerenter', event => {
      if (event.pointerType !== 'mouse') return;
      hold = true;
      film.pause();
    });
    actions.addEventListener('pointerleave', () => {
      if (!hold) return;
      hold = false;
      startPreview();
    });
    actions.addEventListener('focusin', () => {
      paused = true;
      film.pause();
    });
  }
  seek.addEventListener('input', () => {
    paused = true;
    film.pause();
    stage.classList.add('scrubbing');
    seekPreviewFrame(seek.valueAsNumber);
  });
  useLook.addEventListener('click', () => {
    if (pendingFrame !== null || film.seeking || film.readyState < 2) return;
    paused = true;
    film.pause();
    const slug = slides[view.current].dataset.project;
    useLook.dispatchEvent(new CustomEvent('studio-frame', {detail:{slug, frame:view.frame, film, crop:selectedCrop}}));
  });
  reduced.addEventListener('change', () => {
    if (reduced.matches) film.pause();
  });
  mobilePreview.addEventListener('change', () => {
    if (!film.hasAttribute('src') || film.getAttribute('src') === previewSource()) return;
    finder.clear();
    const resume = !film.paused;
    film.pause();
    stage.classList.remove('has-picture');
    previewTrack.hidden = true;
    // Preserve the exact selection on rotation, even while the preview is paused.
    pendingFrame = view.frame;
    film.preload = 'auto';
    film.src = previewSource();
    if (resume) startPreview(true);
  });
  function syncPlayback() {
    if (document.hidden || !onScreen) film.pause();
    else if (film.paused) startPreview();
  }
  document.addEventListener('visibilitychange', syncPlayback);
  if ('IntersectionObserver' in window) {
    new IntersectionObserver(([entry]) => {
      onScreen = entry.isIntersecting;
      syncPlayback();
    }).observe(stage);
  } else {
    onScreen = !location.hash || location.hash === '#inhalt';
    syncPlayback();
  }

  controls.hidden = false;
  showFrame(0);
  displayState();
  return { selectProject, syncPlayback };
}
