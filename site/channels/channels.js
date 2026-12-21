// The same anchors and profiles remain a readable directory without JavaScript.
(() => {
  const stage = document.querySelector('.channel-stage');
  const nav = stage.querySelector('.channel-jump');
  const tabs = [...nav.querySelectorAll('a')];
  const panels = tabs.map(tab => document.getElementById(tab.hash.slice(1)));
  if (!panels.length || panels.some(panel => !panel)) return;

  let current = 0;
  const fromHash = () => tabs.findIndex(tab => tab.hash === location.hash);
  function select(index, {focus = false, write = false} = {}) {
    current = (index + tabs.length) % tabs.length;
    stage.style.setProperty('--tracks', tabs.map((_, i) => i === current ? '6fr' : '1fr').join(' '));
    tabs.forEach((tab, i) => {
      const active = i === current;
      tab.setAttribute('aria-selected', String(active));
      tab.tabIndex = active ? 0 : -1;
      panels[i].inert = !active;
    });
    if (focus) tabs[current].focus({preventScroll:true});
    if (write && location.hash !== tabs[current].hash) {
      history.replaceState(history.state, '', tabs[current].hash);
    }
  }

  nav.setAttribute('role','tablist');
  tabs.forEach((tab, i) => {
    const panel = panels[i];
    tab.id = 'select-' + panel.id;
    tab.setAttribute('role','tab');
    tab.setAttribute('aria-controls',panel.id);
    panel.setAttribute('role','tabpanel');
    panel.setAttribute('aria-labelledby',tab.id);
    panel.style.setProperty('--slot', i+1);
    tab.style.setProperty('--slot', i+1);
    const label = document.createElement('span');
    label.textContent = tab.textContent;
    const number = document.createElement('span');
    number.setAttribute('aria-hidden','true');
    number.textContent = String(i+1).padStart(2,'0');
    const thumb = panel.querySelector('.channel-cover').cloneNode();
    thumb.className = 'channel-thumb';
    thumb.removeAttribute('fetchpriority');
    tab.replaceChildren(number, thumb, label);
    tab.addEventListener('click', event => {
      if (event.ctrlKey || event.metaKey || event.altKey || event.shiftKey) return;
      event.preventDefault();
      select(i, {write:true, focus:true});
    });
    tab.addEventListener('keydown', event => {
      const next = {ArrowLeft:i-1, ArrowRight:i+1, Home:0, End:tabs.length-1, ' ':i}[event.key];
      if (typeof next !== 'number' || event.shiftKey || event.altKey || event.metaKey || event.ctrlKey) return;
      event.preventDefault();
      select(next, {write:true, focus:true});
    });
  });
  select(Math.max(0,fromHash()));
  stage.classList.add('interactive');

  // Shared links open the right profile. Other anchors keep native scrolling.
  window.addEventListener('hashchange', () => {
    const next = fromHash();
    if (next === -1) return;
    select(next);
    stage.scrollIntoView({block:'nearest'});
  });

  let start;
  stage.addEventListener('pointerdown', event => {
    if (event.pointerType !== 'touch' || !event.isPrimary || event.target.closest('a,button,input')) {
      start = null;
      return;
    }
    start = {x:event.clientX, y:event.clientY, id:event.pointerId};
  });
  stage.addEventListener('pointercancel', () => {start = null;});
  stage.addEventListener('pointerup', event => {
    if (!start || event.pointerId !== start.id) return;
    const dx = event.clientX - start.x, dy = event.clientY - start.y;
    start = null;
    if (Math.abs(dx) > Math.max(50, Math.abs(dy)*1.6)) select(current + (dx < 0 ? 1 : -1), {write:true});
  });
})();
