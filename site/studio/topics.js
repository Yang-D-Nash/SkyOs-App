// Real fragment links also work when scripting is unavailable.
const nav = document.querySelector('.studio-topics');
const links = [...nav.querySelectorAll('a')];
const panels = links.map(link => document.getElementById(link.hash.slice(1)));
const notes = document.getElementById('entwicklung');
const booking = document.getElementById('kontakt');
const app = document.getElementById('app');
let current;

function panelFor(hash) {
  if (hash.startsWith('#anfrage-')) return booking;
  const target = document.getElementById(hash.slice(1));
  if (notes.contains(target)) return app;
  return panels.find(panel => panel.contains(target));
}

function show(panel) {
  if (current === panel) return;
  current?.querySelectorAll('video').forEach(video => video.pause());
  current = panel;
  panels.forEach((element, index) => {
    element.toggleAttribute('data-away', element !== panel);
    if (element === panel) links[index].setAttribute('aria-current', 'location');
    else links[index].removeAttribute('aria-current');
  });
  notes.toggleAttribute('data-away', panel !== app);
  current.setAttribute('tabindex','-1');
}

function restore() {
  const panel = panelFor(location.hash);
  show(panel || panels[0]);
  if (!panel || location.hash.startsWith('#anfrage-')) return;
  const target = document.getElementById(location.hash.slice(1));
  if (target === notes) notes.querySelector('details').open = true;
  target.scrollIntoView({block:'start', behavior:'instant'});
}

// Reveal before native fragment navigation, including clicks on the active tab.
document.addEventListener('click', event => {
  const link = event.target.closest('a[href]');
  if (!link || !link.hash || event.defaultPrevented || event.button ||
      event.metaKey || event.ctrlKey || event.altKey || event.shiftKey ||
      link.target || link.origin !== location.origin || link.pathname !== location.pathname ||
      link.search !== location.search) return;
  const panel = panelFor(link.hash);
  if (panel) show(panel);
});

booking.addEventListener('studio-inquiry', () => {
  show(booking);
  if (panelFor(location.hash) !== booking) history.pushState(null, '', '#kontakt');
});
window.addEventListener('hashchange', restore);
nav.addEventListener('keydown', event => {
  if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;
  const items = links.filter(link => !link.hidden);
  const index = items.indexOf(event.target);
  if (index < 0) return;
  const next = {ArrowLeft:index - 1, ArrowRight:index + 1, Home:0, End:items.length - 1}[event.key];
  if (next == null) return;
  event.preventDefault();
  items[(next + items.length) % items.length].focus();
});
nav.parentElement.classList.add('has-topics');
restore();
document.addEventListener('DOMContentLoaded', () => {
  // The optional grading lab decides its support in a deferred script.
  links.forEach((link, index) => { link.hidden = panels[index].hidden; });
}, {once:true});
