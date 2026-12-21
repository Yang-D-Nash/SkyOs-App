import { paintCredits } from './motion.js';

export function createPresentation({ stage, slides, controls, previewTrack, timeline, film, reduced }) {
  const { starts, chapter, lastFrame, timecode } = timeline;
  const seek = previewTrack.querySelector('input');
  const readout = previewTrack.querySelector('span');
  const titleOf = index => slides[index].querySelector('h2').textContent;
  const pad = n => String(n).padStart(2, '0');
  let current = 0;
  let frame = 0;

  function syncCredits() {
    paintCredits(slides[current], current, frame, starts, !film.paused && !reduced.matches);
  }

  function showFrame(index, announce = false) {
    frame = timeline.clamp(index);
    const next = chapter(frame);
    if (next !== current || !stage.dataset.activeFilm) {
      if (next !== current) {
        stage.classList.remove('opening', 'first-shot');
        slides[current].hidden = true;
      }
      slides[next].hidden = false;
      current = next;
      stage.dataset.activeFilm = slides[next].dataset.project;
      stage.toggleAttribute('data-portrait', slides[next].hasAttribute('data-portrait'));
      controls.querySelector('.slide-count').textContent = pad(next + 1) + ' / ' + pad(slides.length);
    }
    if (announce) {
      controls.querySelector('output').textContent =
        slides[next].querySelector('.project-artist').textContent + ' – ' + titleOf(next);
    }
    syncCredits();
    seek.value = frame;
    seek.setAttribute('aria-valuetext', titleOf(next) + ', ' + timecode(frame) + ', Bild ' + frame);
    readout.textContent = timecode(frame);
    previewTrack.style.setProperty('--preview-progress', String(frame / lastFrame));
  }

  function renderPlayback(motion) {
    syncCredits();
    motion.hidden = !!film.error;
    motion.classList.toggle('running', !film.paused);
    motion.textContent = film.ended ? 'Vorschau wiederholen' :
      film.paused ? 'Vorschau starten' : 'Vorschau pausieren';
    motion.setAttribute('aria-label', motion.textContent);
  }

  return { showFrame, renderPlayback, titleOf, get frame() { return frame; }, get current() { return current; } };
}
