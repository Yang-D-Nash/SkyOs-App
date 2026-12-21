(() => {
  const menu = document.querySelector('.sd-more');
  if (!menu) return;
  // Keep the same links and current-page state when rotating the device.
  const nav = menu.parentElement;
  const direct = [...nav.querySelectorAll(':scope > a')];
  const drawer = menu.querySelector(':scope > div');
  const label = menu.querySelector('summary');
  const original = label.textContent;
  const compact = matchMedia('(max-width:760px)');
  function arrange() {
    const focus = document.activeElement;
    menu.open = false;
    nav.closest('.sd-bar').classList.toggle('compact', compact.matches);
    label.textContent = compact.matches ? 'Menü' : original;
    if (compact.matches) drawer.prepend(...direct);
    else nav.prepend(...direct);
    if (drawer.contains(focus)) label.focus({preventScroll:true});
    else if (direct.includes(focus)) focus.focus({preventScroll:true});
  }
  compact.addEventListener('change', arrange);
  arrange();
  document.addEventListener('click', event => {
    if (!menu.contains(event.target) || event.target.closest('a')) menu.open = false;
  });
  document.addEventListener('focusin', event => {
    if (!menu.contains(event.target)) menu.open = false;
  });
  document.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !menu.open) return;
    menu.open = false;
    menu.querySelector('summary').focus();
  });
})();

// Direct links and history restoration land immediately. Only animate an
// intentional jump inside the document, never a cross-page deep link.
(() => {
  const root = document.documentElement;
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  const reset = () => root.classList.remove('sd-local-jump');
  let timer;
  document.addEventListener('click', event => {
    const link = event.target.closest('a[href^="#"]');
    if (!link || !link.hash || event.defaultPrevented || reduced.matches ||
        event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    if (!document.getElementById(link.hash.slice(1))) return;
    root.classList.add('sd-local-jump');
    clearTimeout(timer);
    timer = setTimeout(reset, 1500);
  });
  window.addEventListener('pagehide', reset);
  document.addEventListener('scrollend', reset);
})();
