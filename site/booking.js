(() => {
  const section = document.getElementById('kontakt');
  const kind = document.getElementById('booking-kind');
  const ref = document.getElementById('booking-ref');
  const note = document.getElementById('booking-note');
  const rights = document.getElementById('booking-rights');
  const feedback = document.getElementById('booking-feedback');
  const address = document.getElementById('booking-address').textContent.trim();
  const art = section.querySelector('.booking-art img');
  const defaultArt = art.getAttribute('src');
  const prompts = {
    Musikvideo: 'Songlink, Drehort und Wunschtermin',
    Livefilm: 'Act, Venue, Showdatum und gewünschte Länge',
    Markenfilm: 'Produkt, Zielgruppe und Veröffentlichung',
    Recruiting: 'Unternehmen, ausgeschriebene Stellen und Drehort',
    YouTube: 'Kanal, Länge des Rohmaterials und gewünschte Fassungen',
    Grading: 'Kamera, Farbprofil, Laufzeit, Referenzlook und Zielformat',
    Reel: 'Rohmaterial in Minuten, gewünschte Länge und Plattform',
    Postproduktion: 'Material, gewünschter Look und Abgabetermin',
    'Freies Projekt': 'Was hast du vor und wann soll es losgehen?'
  };

  function message() {
    return ['Hallo Yang,', '', 'ich möchte ein Projekt mit dir besprechen.',
      'Bereich – ' + kind.selectedOptions[0].textContent,
      ...(ref.value ? ['Referenz – ' + ref.selectedOptions[0].textContent] : []),
      ...(rights.value.trim() ? ['Nutzung und Freigaben – ' + rights.value.trim()] : []),
      '', ...(note.value.trim() ? [note.value.trim(), ''] : []), 'Viele Grüße'].join('\r\n');
  }

  function updateReview() {
    section.querySelector('.mail-review p').textContent = 'An ' + address + '\n\n' + message();
    feedback.replaceChildren();
  }

  function refresh() {
    updateReview();
    const card = ref.value && document.querySelector('.proof.' + ref.value + ' img');
    const image = card ? card.getAttribute('src') : defaultArt;
    if (image !== art.getAttribute('src')) art.src = image;
    note.placeholder = prompts[kind.value];
    const {package: pkg, estimate} = kind.selectedOptions[0].dataset;
    document.getElementById('estimate-copy').textContent = estimate ||
      (kind.value === 'Grading'
        ? 'Der Aufwand richtet sich nach Laufzeit, Kameras und Ausgangsmaterial. Eine kurze Beschreibung reicht für die erste Einschätzung.'
        : 'Für dieses Projekt stimmen wir Umfang und Preis individuell mit dir ab.');
    document.getElementById('booking-prices').textContent = pkg ? 'Paket und Umfang ansehen ↗' : 'Zur Preisübersicht ↗';
    document.getElementById('booking-prices').href = 'produktion.html#' + (pkg || 'preise');
  }

  function applyProjectLink() {
    const slug = location.hash.slice('#anfrage-'.length);
    if (!location.hash.startsWith('#anfrage-')) return;
    if (slug === 'schnitt' || slug === 'grading') {
      ref.value = '';
      kind.value = slug === 'grading' ? 'Grading' : 'Postproduktion';
    } else {
      if (![...ref.options].some(o => o.value && o.value === slug)) return;
      ref.value = slug;
      kind.value = slug === 'in-litore' ? 'Livefilm' : 'Musikvideo';
    }
    refresh();
    section.tabIndex = -1;
    section.focus({preventScroll:true});
    section.scrollIntoView({block: 'start', behavior: 'instant'});
  }

  kind.addEventListener('change', refresh);
  ref.addEventListener('change', refresh);
  note.addEventListener('input', updateReview);
  rights.addEventListener('input', updateReview);
  document.getElementById('booking-open').addEventListener('click', event => {
    const subject = 'Projektanfrage · ' + kind.value;
    event.currentTarget.href = 'mailto:' + address + '?subject=' + encodeURIComponent(subject) +
      '&body=' + encodeURIComponent(message());
  });
  document.getElementById('booking-copy').addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(message());
      feedback.textContent = 'Anfrage kopiert';
    } catch {
      const field = document.createElement('textarea');
      field.readOnly = true;
      field.value = message();
      field.setAttribute('aria-label', 'Anfrage zum Kopieren');
      feedback.replaceChildren(field);
      field.focus();
      field.select();
    }
  });
  document.getElementById('booking-editor').hidden = false;
  refresh();
  window.addEventListener('hashchange', applyProjectLink);
  applyProjectLink();
})();
