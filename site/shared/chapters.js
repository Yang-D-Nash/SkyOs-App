(() => {
const dock = document.querySelector('.chapter-dock');
const menu = document.getElementById('chapters');
if (menu?.showPopover && 'IntersectionObserver' in window) {
  const links = [...menu.querySelectorAll('a[href^="#"]')];
  const sections = links.map(a => document.querySelector(a.hash));
  let lastActive = -1;
  function syncChapter(force = false) {
    const active = sections.findLastIndex(section =>
      !section.hidden && section.getBoundingClientRect().top <= window.innerHeight * .42);
    if (!force && active === lastActive) return;
    lastActive = active;
    links.forEach((link, i) => {
      link.hidden = sections[i].hidden;
      if (i === active) link.setAttribute('aria-current', 'location');
      else link.removeAttribute('aria-current');
    });
  }
  if (document.body.classList.contains('home')) {
    const trigger = dock.querySelector('button');
    const label = trigger.querySelector('span');
    let pending = false;
    const updateDock = () => {
      pending = false;
      if (dock.hidden) return;
      const length = document.documentElement.scrollHeight - innerHeight;
      trigger.style.setProperty('--chapter-position', Math.min(1, Math.max(0, scrollY / (length || 1))));
      syncChapter();
      const name = links.find(link => link.hasAttribute('aria-current'))?.textContent || 'Übersicht';
      if (label.textContent !== name) {
        label.textContent = name;
        trigger.setAttribute('aria-label', name + ' – Übersicht der Startseite öffnen');
      }
    };
    const schedule = () => {
      if (!pending) requestAnimationFrame(updateDock);
      pending = true;
    };
    window.addEventListener('scroll', schedule, {passive:true});
    window.addEventListener('resize', schedule);
    new MutationObserver(schedule).observe(dock, {attributes:true, attributeFilter:['hidden']});
    schedule();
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
    if (event.newState === 'open') syncChapter(true);
  });
  menu.addEventListener('click', event => {
    if (event.target.closest('a')) menu.hidePopover();
  });
  const visible = new Set();
  function updateVisibility() {
    dock.hidden = visible.size > 0 && !dock.matches(':focus-within') && !menu.matches(':popover-open');
  }
  dock.addEventListener('focusout', () => requestAnimationFrame(updateVisibility));
  menu.addEventListener('toggle', updateVisibility);
  const observer = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (entry.isIntersecting) visible.add(entry.target);
      else visible.delete(entry.target);
    }
    updateVisibility();
  });
  for (const target of document.querySelectorAll('.studio-hero, .dept-intro, .sd-directory, .studio-footer, .home #kontakt')) observer.observe(target);
}

})();
