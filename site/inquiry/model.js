export const prompts = {
  Musikvideo: 'Songlink, Drehort und Wunschtermin',
  Livefilm: 'Act, Venue, Showdatum und gewünschte Länge',
  Markenfilm: 'Produkt, Zielgruppe und Veröffentlichung',
  Recruiting: 'Unternehmen, ausgeschriebene Stellen und Drehort',
  YouTube: 'Kanal, Länge des Rohmaterials und gewünschte Fassungen',
  Grading: 'Kamera, Farbprofil, Laufzeit, Referenzlook und Zielformat',
  Reel: 'Rohmaterial in Minuten, gewünschte Länge und Plattform',
  Interview: 'Länge der Aufnahmen, Tonspuren, Untertitel und gewünschte Filmlänge',
  Postproduktion: 'Material, gewünschter Look und Abgabetermin',
  'Freies Projekt': 'Was hast du vor und wann soll es losgehen?'
};

export function estimateFor(kind, {package: pkg, estimate}) {
  return {
    description: estimate || (kind === 'Grading'
      ? 'Der Aufwand richtet sich nach Laufzeit, Kameras und Ausgangsmaterial. Eine kurze Beschreibung reicht für die erste Einschätzung.'
      : 'Für dieses Projekt stimmen wir Umfang und Preis individuell mit dir ab.'),
    label: pkg ? 'Paket und Umfang ansehen ↗' : 'Zur Preisübersicht ↗',
    href: 'produktion.html#' + (pkg || 'preise')
  };
}

export function projectMessage({kind, reference, frame, rights, note}) {
  return ['Hallo Yang,', '', 'ich möchte ein Projekt mit dir besprechen.',
    'Bereich – ' + kind,
    ...(reference ? ['Referenz – ' + reference] : []),
    ...(frame ? ['Bildreferenz – ' + frame] : []),
    ...(rights.trim() ? ['Nutzung und Freigaben – ' + rights.trim()] : []),
    '', ...(note.trim() ? [note.trim(), ''] : []), 'Viele Grüße'].join('\r\n');
}

export function packageMessage(title, entries) {
  const lines = entries.filter(([, value]) => value.trim()).map(([label, value]) => label + ' – ' + value.trim());
  return ['Hallo SKYDOWN,', '', 'ich interessiere mich für „' + title + '“.', '',
    ...lines, ...(lines.length ? [''] : []), 'Viele Grüße'].join('\r\n');
}

export function mailLink(address, subject, body) {
  return 'mailto:' + address + '?subject=' + encodeURIComponent(subject) + '&body=' + encodeURIComponent(body);
}
