export function bindPremiere({ premiere, stage, film, syncPlayback }) {
  // Keep previews local until the visitor explicitly requests YouTube.
  if (premiere?.showModal) {
    const screen = premiere.querySelector('.screen');
    const title = premiere.querySelector('h2');
    let resume = false;
    for (const button of stage.querySelectorAll('[data-film]')) {
      const id = button.dataset.film;
      if (!/^[a-zA-Z0-9_-]{11}$/.test(id)) continue;
      button.hidden = false;
      button.addEventListener('click', () => {
        const slide = button.closest('.feature');
        resume = !film.paused;
        film.pause();
        title.textContent = slide.querySelector('h2').textContent;
        premiere.classList.toggle('vertical', slide.hasAttribute('data-portrait'));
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
}
