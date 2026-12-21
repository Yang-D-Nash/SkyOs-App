const preview = document.querySelector('.premiere video');
const toggle = document.querySelector('.live-actions button');
toggle.hidden = false;
toggle.addEventListener('click', async () => {
  if (!preview.paused) return preview.pause();
  if (preview.ended) preview.currentTime = 0;
  if (!preview.hasAttribute('src')) preview.src = preview.dataset.path;
  try {
    await preview.play();
  } catch (error) {
    if (error.name !== 'AbortError') toggle.hidden = true;
  }
});
preview.addEventListener('playing', () => {
  preview.classList.add('visible');
  toggle.textContent = 'Ⅱ Pause';
});
preview.addEventListener('pause', () => {
  toggle.textContent = '▶︎ Weiter';
});
preview.addEventListener('ended', () => {
  preview.classList.remove('visible');
  toggle.textContent = '▶︎ Vorschau';
});
preview.addEventListener('error', () => {
  preview.classList.remove('visible');
  toggle.hidden = true;
});
document.addEventListener('visibilitychange', () => {
  if (document.hidden) preview.pause();
});

// Never let an offscreen festival preview keep decoding on a phone.
if ('IntersectionObserver' in window) {
  const observer = new IntersectionObserver(([entry]) => {
    if (entry.intersectionRatio < 0.15) preview.pause();
  }, {threshold:0.15});
  observer.observe(preview);
}
