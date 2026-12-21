// The strip samples the same local contact sheet as the phone monitor.
// No second decoder, and hovering never moves the actual playhead.
export function bindRuler({track, monitor, timeline, slides, film, titleOf}) {
  const { starts, lastFrame, chapter, timecode, spritePosition, spriteSize } = timeline;
  const seek = track.querySelector('input');
  const strip = track.querySelector('.edit-strip');
  const sample = monitor.querySelector('.cut-window div');
  const title = monitor.querySelector('b');
  const clock = monitor.querySelector('em');
  const ruler = seek.parentElement;
  let active = false;
  let pointer = null;
  let frame = -1;
  let timer;
  sample.style.backgroundSize = spriteSize;

  // Only replace the contact sheet after the decoder has landed on the
  // requested frame. Hovering over a different cut must not seek the film.
  const detail = document.createElement('canvas');
  const ctx = detail.getContext('2d', {alpha:false});
  detail.hidden = true;
  sample.after(detail);
  function sharpen() {
    detail.hidden = true;
    if (!active || !ctx || !film.paused || film.seeking || film.readyState < 2 ||
        timeline.clamp(Math.floor(film.currentTime * timeline.fps)) !== frame) return;
    const portrait = monitor.hasAttribute('data-portrait');
    const strip = portrait && film.videoWidth > film.videoHeight;
    const width = strip ? film.videoHeight * 9 / 16 : film.videoWidth;
    const left = strip ? film.videoWidth * .315 - width / 2 : 0;
    const vertical = width < film.videoHeight;
    detail.toggleAttribute('data-vertical', vertical);
    detail.width = vertical ? 360 : 640;
    detail.height = vertical ? 640 : 360;
    ctx.drawImage(film, left, 0, width, film.videoHeight, 0, 0, detail.width, detail.height);
    detail.hidden = false;
  }
  film.addEventListener('seeked', sharpen);
  film.addEventListener('pause', sharpen);

  for (const start of starts.slice(1)) {
    const marker = document.createElement('i');
    marker.style.left = (100 * start / lastFrame) + '%';
    marker.setAttribute('aria-hidden', 'true');
    seek.after(marker);
  }
  function populate() {
    const count = Math.max(3, Math.min(20, Math.round(seek.clientWidth / 48)));
    if (count === strip.childElementCount) return;
    const cells = Array.from({length:count}, (_, index) => {
      const cell = document.createElement('div');
      cell.style.backgroundSize = spriteSize;
      cell.style.backgroundPosition = spritePosition(Math.round((index + .5) * lastFrame / count));
      return cell;
    });
    strip.replaceChildren(...cells);
  }
  function show(n) {
    clearTimeout(timer);
    if (!active) {
      populate();
      active = true;
      ruler.classList.add('inspecting');
      monitor.hidden = false;
    }
    if (frame === n) return;
    frame = n;
    const index = chapter(n);
    sample.style.backgroundPosition = spritePosition(n);
    monitor.toggleAttribute('data-portrait', slides[index].hasAttribute('data-portrait'));
    title.textContent = titleOf(index);
    clock.textContent = timecode(n);
    strip.style.setProperty('--cursor', n / lastFrame);
    sharpen();
  }
  function hide() {
    clearTimeout(timer);
    active = false;
    frame = -1;
    pointer = null;
    ruler.classList.remove('inspecting');
    monitor.hidden = true;
  }
  function preview(event) {
    if (event.pointerType !== 'mouse' && pointer !== event.pointerId) return;
    const rect = seek.getBoundingClientRect();
    show(timeline.clamp((event.clientX - rect.left - 1) * lastFrame / Math.max(1, rect.width - 2)));
  }
  seek.addEventListener('pointerdown', event => {
    if (!event.isPrimary) return;
    pointer = event.pointerId;
    preview(event);
  });
  seek.addEventListener('pointermove', preview);
  seek.addEventListener('pointerleave', () => { if (pointer === null) hide(); });
  seek.addEventListener('pointerup', event => {
    pointer = null;
    show(seek.valueAsNumber);
    if (event.pointerType !== 'mouse' || !seek.matches(':hover')) timer = setTimeout(hide, 700);
  });
  seek.addEventListener('input', () => {
    show(seek.valueAsNumber);
    if (pointer === null) timer = setTimeout(hide, 1400);
  });
  seek.addEventListener('keydown', event => {
    if (event.key === 'Escape') hide();
  });
  seek.addEventListener('pointercancel', hide);
  seek.addEventListener('blur', hide);
  window.addEventListener('blur', hide);
  window.addEventListener('resize', hide);
}
