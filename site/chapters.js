(() => {
const dock = document.querySelector('.chapter-dock');
const menu = document.getElementById('chapters');
if (menu?.showPopover && 'IntersectionObserver' in window) {
  const links = [...menu.querySelectorAll('a[href^="#"]')];
  const sections = links.map(a => document.querySelector(a.hash));
  function syncChapter() {
    const active = sections.findLastIndex(section =>
      !section.hidden && section.getBoundingClientRect().top <= window.innerHeight * .42);
    links.forEach((link, i) => {
      link.hidden = sections[i].hidden;
      if (i === active) link.setAttribute('aria-current', 'location');
      else link.removeAttribute('aria-current');
    });
  }
  // Keep the floating switcher clear of keyboard focus without removing it from the tab order.
  document.addEventListener('focusin', event => {
    if (dock.hidden || dock.contains(event.target) || !event.target.matches(':focus-visible')) return;
    const target = event.target.getBoundingClientRect();
    const obstacle = dock.getBoundingClientRect();
    if (target.bottom >= obstacle.top - 8 && target.right >= obstacle.left - 8) {
      event.target.scrollIntoView({block:'center', behavior:'instant'});
    }
  });
  menu.addEventListener('beforetoggle', event => {
    if (event.newState === 'open') syncChapter();
  });
  menu.addEventListener('click', event => {
    if (event.target.closest('a')) menu.hidePopover();
  });
  const visible = new Set();
  const observer = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (entry.isIntersecting) visible.add(entry.target);
      else visible.delete(entry.target);
    }
    dock.hidden = visible.size > 0;
    if (dock.hidden && menu.matches(':popover-open')) menu.hidePopover();
  });
  for (const target of document.querySelectorAll('.studio-hero, .dept-intro, .sd-directory, .studio-footer')) observer.observe(target);
}

})();
