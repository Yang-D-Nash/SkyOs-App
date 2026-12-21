// Only bridge the same photograph, never unrelated navigation or embedded players.
(() => {
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  function connect(transition, from, to) {
    if (!transition) return;
    // A skipped navigation rejects ready even though the link works normally.
    transition.ready.catch(() => {});
    if (reduced.matches || !from || !to) return transition.skipTransition();
    const routes = [from, to].map(value => new URL(value));
    const film = routes.find(url => /\/filme\/[a-z-]+(?:\.html)?$/.test(url.pathname));
    const archive = routes.some(url => /\/arbeiten(?:\.html)?$/.test(url.pathname));
    if (!archive || !film || !/^#bild-[234]$/.test(film.hash)) return transition.skipTransition();

    const still = document.body.classList.contains('archive')
      ? [...document.querySelectorAll('.scene-links a')].find(link =>
          link.pathname.replace(/\.html$/, '') === film.pathname.replace(/\.html$/, '') &&
          link.hash === film.hash)
      : document.querySelector('.studio-video-frame:not(:has(iframe))');
    if (!still || !still.getClientRects().length) return transition.skipTransition();
    const rect = still.getBoundingClientRect();
    if (rect.bottom <= 0 || rect.top >= innerHeight) return transition.skipTransition();

    still.classList.add('scene-bridge');
    const clear = () => still.classList.remove('scene-bridge');
    transition.finished.then(clear, clear);
  }

  window.addEventListener('pageswap', event =>
    connect(event.viewTransition, location.href, event.activation?.entry?.url));
  window.addEventListener('pagereveal', event =>
    connect(event.viewTransition, window.navigation?.activation?.from?.url, location.href));
})();
