const brief = document.querySelector('.brief');
const fields = [...brief.querySelectorAll('input, textarea')];
const draft = brief.querySelector('.draft');
const feedback = brief.querySelector('.brief-status');
const [place, people] = brief.querySelectorAll('label span');
// Only keep separate drafts in this document. Never put visitor input in storage.
const packageDrafts = new Map();
const review = brief.querySelector('.mail-review');
let currentRequest;
let body;

function openLinkedPackage() {
  const packageId = new URLSearchParams(location.search).get('paket');
  const validPackageId = packageId && /^[a-z0-9][a-z0-9-]{0,62}$/.test(packageId);
  const id = location.hash ? location.hash.slice(1) : (validPackageId ? 'paket-' + packageId : '');
  const item = document.getElementById(id);
  if (!item?.matches('.price-group details[id]')) return;
  item.open = true;
  item.querySelector('summary').focus({preventScroll:true});
  item.scrollIntoView({block: 'start'});
}
window.addEventListener('hashchange', openLinkedPackage);
openLinkedPackage();

function updateDraft() {
  const template = new URL(currentRequest.href);
  const title = brief.querySelector('h2').textContent;
  const labels = ['Projekt', 'Fassungen', 'Termin', place.textContent, people.textContent, 'Nutzung und Freigaben'];
  const lines = fields.map((field, i) => field.value.trim() ? labels[i] + ' – ' + field.value.trim() : '');
  body = ['Hallo SKYDOWN,', '', 'ich interessiere mich für „' + title + '“.', '',
    ...lines.filter(Boolean), ...(lines.some(Boolean) ? [''] : []), 'Viele Grüße'].join('\r\n');
  draft.href = 'mailto:' + template.pathname + '?subject=' +
    encodeURIComponent(template.searchParams.get('subject')) + '&body=' + encodeURIComponent(body);
  review.querySelector('p').textContent = 'An ' + template.pathname + '\n\n' + body;
  feedback.replaceChildren();
}

if (typeof brief.showModal === 'function') {
  document.querySelectorAll('.price-group .request').forEach(link => {
    link.addEventListener('click', event => {
      if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
      event.preventDefault();
      const item = link.closest('details');
      const set = item.dataset.mode === 'set';
      const saved = packageDrafts.get(item.id);
      fields.forEach((field, i) => field.value = saved?.[i] ?? '');
      review.open = false;
      const more = brief.querySelector('.brief-more');
      more.open = [...more.querySelectorAll('input, textarea')].some(field => field.value.trim());
      more.querySelector('summary').textContent = set ? 'Beteiligte und Freigaben' : 'Kameras und Nutzungsrechte';
      currentRequest = link;
      brief.querySelector('h2').textContent = item.querySelector('summary strong').textContent;
      brief.querySelector('.brief-meta').textContent = item.querySelector('summary span').textContent;
      place.textContent = set ? 'Drehort' : 'Rohmaterial in Minuten';
      people.textContent = set ? 'Beteiligte' : 'Anzahl der Kameras';
      fields[1].placeholder = set ? 'Format, Anzahl und Länge' : 'Zum Beispiel drei Hochkantclips';
      fields[3].placeholder = set ? 'Stadt oder Location' : 'Alle Kameras zusammen';
      fields[4].placeholder = set ? 'Artists, Team oder Gäste' : 'Zum Beispiel zwei Kameras';
      fields[5].placeholder = set ? 'Zum Beispiel Hafen, Drehgenehmigung offen, YouTube und Ads' : 'Zum Beispiel Social Ads, Musiklizenz noch offen';
      updateDraft();
      brief.showModal();
      brief.scrollTop = 0;
    });
  });
}
brief.addEventListener('input', event => {
  if (!fields.includes(event.target)) return;
  packageDrafts.set(currentRequest.closest('details').id, fields.map(field => field.value));
  updateDraft();
});
brief.querySelector('.dismiss').addEventListener('click', () => brief.close());
brief.querySelector('.copy-brief').addEventListener('click', async () => {
  try {
    await navigator.clipboard.writeText(body);
    feedback.textContent = 'Text kopiert';
  } catch {
    const fallback = document.createElement('textarea');
    fallback.readOnly = true;
    fallback.value = body;
    fallback.setAttribute('aria-label', 'Anfrage zum Kopieren');
    feedback.replaceChildren(fallback);
    fallback.focus();
    fallback.select();
  }
});
