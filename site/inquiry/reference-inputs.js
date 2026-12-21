// Adapts the film player, crop demo and grading lab to the same inquiry.
export function bindReferences({ref, canvas, useReference, showReference, chooseGrading}) {
  const request = document.querySelector('.use-look');
  if (request) {
    request.hidden = false;
    request.addEventListener('studio-frame', event => {
      const {slug, frame, film, crop} = event.detail;
      const option = [...ref.options].find(item => item.value === slug);
      if (!option) return;
      useReference(slug);
      const format = film.videoHeight > film.videoWidth ? '9:16' : '16:9';
      const title = option.textContent.split(' · ')[0] + ' · Bild ' + frame;
      if (!crop) return showReference(film, title + ' · ' + format);
      const rect = [crop.x, crop.y, crop.width, crop.height].map(Math.round);
      const details = ' aus ' + film.videoWidth + '×' + film.videoHeight +
        ' px · Ausschnitt ' + rect[2] + '×' + rect[3] + ' px ab (' + rect[0] + ', ' + rect[1] + ')';
      const apply = () => showReference(film, title + ' · 9:16', null, {...crop, details});
      const finder = document.querySelector('.phone-glass canvas');
      if (!finder || !document.startViewTransition || matchMedia('(prefers-reduced-motion: reduce)').matches) {
        return apply();
      }
      finder.style.viewTransitionName = 'selected-cut';
      const transition = document.startViewTransition(() => {
        finder.style.viewTransitionName = '';
        apply();
        canvas.style.viewTransitionName = 'selected-cut';
      });
      transition.finished.finally(() => { canvas.style.viewTransitionName = ''; });
    });
  }
  document.querySelector('.request-crop')?.addEventListener('studio-crop', event => {
    const {image, crop, label} = event.detail;
    useReference('zweifel');
    showReference(image, 'Zweifel · Blaulicht · ' + label, null, crop);
  });
  const lab = document.querySelector('.look-lab');
  lab?.querySelector('.request-grade')?.addEventListener('click', () => {
    const film = lab.querySelector('video');
    const look = lab.querySelector('[data-look][aria-pressed="true"]');
    film.pause();
    chooseGrading();
    useReference('zweifel');
    showReference(film, 'Zweifel · Farblook „' + look.textContent + '“', look.dataset.look);
  });
}
