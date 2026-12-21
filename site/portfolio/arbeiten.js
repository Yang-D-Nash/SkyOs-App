(() => {
  const works = [...document.querySelectorAll('#works article')];
  const search = document.querySelector('#find-work');
  const list = document.querySelector('#artists');
  const artistPanel = list.closest('details');
  const compact = matchMedia('(max-width:980px)');
  artistPanel.open = !compact.matches;
  compact.addEventListener('change', () => { artistPanel.open = !compact.matches; });
  const bar = document.querySelector('.filter-line');
  const clear = bar.querySelector('button');
  const fold = text => text.normalize('NFKD').toLowerCase().replace(/[^a-z0-9]/g, '');
  const index = works.map(row => ({
    row,
    artists: row.querySelector('p').textContent.split(' · '),
    text: fold(row.textContent + ' ' + row.dataset.kind)
  }));
  const names = [...new Set(index.flatMap(entry => entry.artists))].sort((a,b) => a.localeCompare(b,'de'));
  const types = document.querySelector('.work-types');
  const selection = document.querySelector('#selection');
  const params = new URLSearchParams(location.search);
  let kind = works.some(row => row.dataset.kind === params.get('format')) ? params.get('format') : '';
  let active = index.some(({row, artists}) => (!kind || kind === row.dataset.kind) &&
    artists.includes(params.get('artist'))) ? params.get('artist') : '';
  if (location.hash === '#app-studio') kind = active = '';
  for (const value of ['', ...new Set(works.map(row => row.dataset.kind))]) {
    const button = document.createElement('button');
    button.type = 'button';
    button.dataset.kind = value;
    button.textContent = value === 'App' ? 'App & KI' : value || 'Alle';
    button.addEventListener('click', () => {
      kind = value;
      active = '';
      search.value = '';
      render();
    });
    types.append(button);
  }
  types.hidden = false;
  for (const name of names) {
    const button = document.createElement('button');
    button.type = 'button';
    button.textContent = name;
    button.addEventListener('click', () => {
      active = active === name ? '' : name;
      search.value = '';
      render();
      if (compact.matches) artistPanel.open = false;
      const results = document.querySelector('#works');
      if (compact.matches || results.getBoundingClientRect().top < 0 || results.getBoundingClientRect().top > innerHeight * .65) {
        results.focus({preventScroll:true});
        results.scrollIntoView({block:'start'});
      }
    });
    list.append(button);
  }
  function render() {
    const terms = search.value.split(/\s+/).map(fold).filter(Boolean);
    for (const button of types.children) button.setAttribute('aria-pressed',String(button.dataset.kind === kind));
    const visibleArtists = new Set();
    let count = 0;
    for (const {row,artists,text} of index) {
      const matches = !kind || row.dataset.kind === kind;
      if (matches) artists.forEach(name => visibleArtists.add(name));
      row.hidden = !matches || (active ? !artists.includes(active) : !terms.every(term => text.includes(term)));
      if (!row.hidden) count++;
    }
    for (const button of list.children) {
      button.hidden = !visibleArtists.has(button.textContent);
      button.setAttribute('aria-pressed',String(button.textContent === active));
    }
    // Share only known filter labels, never free text or tracking parameters.
    const filters = new URLSearchParams();
    if (kind) filters.set('format', kind);
    if (active) filters.set('artist', active);
    selection.hidden = !!search.value || !(kind || active);
    selection.querySelector('.share-bar').dataset.filters = filters.toString();
    selection.querySelector('[role=status]').replaceChildren();
    clear.hidden = !active && !search.value && !kind;
    bar.querySelector('output').textContent = clear.hidden ? 'Alle Arbeiten' : (active ? active + ' · ' : '') + count + (count === 1 ? ' Arbeit' : ' Arbeiten');
    document.querySelector('#no-work').hidden = count > 0;
  }
  window.addEventListener('hashchange', () => {
    if (location.hash !== '#app-studio') return;
    kind = active = '';
    search.value = '';
    render();
  });
  search.addEventListener('input', () => {active = ''; render();});
  clear.addEventListener('click', () => {kind = active = ''; search.value = ''; render(); search.focus();});
  search.closest('label').hidden = list.closest('aside').hidden = bar.hidden = false;
  render();
})();
