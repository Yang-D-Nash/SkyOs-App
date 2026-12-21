import { createInquiry } from './view-model.js';
import { mailLink } from './model.js';
import { bindReferences } from './reference-inputs.js';
import { copyText } from '../shared/clipboard.js';

const section = document.getElementById('kontakt');
const kind = document.getElementById('booking-kind');
const ref = document.getElementById('booking-ref');
const note = document.getElementById('booking-note');
const rights = document.getElementById('booking-rights');
const feedback = document.getElementById('booking-feedback');
const address = document.getElementById('booking-address').textContent.trim();
const art = section.querySelector('.booking-art img');
const defaultArt = art.getAttribute('src');
const moment = section.querySelector('.booking-moment');
const selected = moment.querySelector('strong');
const canvas = moment.querySelector('canvas');
const photo = moment.querySelector('.selected-photo');
const back = moment.querySelector('.return-scene');
function catalog(select) {
  return new Map([...select.options].filter(option => option.value).map(option =>
    [option.value, {label:option.textContent, ...option.dataset}]));
}
const inquiry = createInquiry(catalog(kind), catalog(ref), kind.value, ref.value);

function message() {
  return inquiry.message(note.value, rights.value);
}

function updateReview() {
  section.querySelector('.mail-review p').textContent = 'An ' + address + '\n\n' + message();
  feedback.replaceChildren();
}

function refresh() {
  updateReview();
  const image = photo.hidden ? ref.selectedOptions[0]?.dataset.path || defaultArt : photo.getAttribute('src');
  art.toggleAttribute('data-selected', !photo.hidden);
  if (image !== art.getAttribute('src')) art.src = image;
  note.placeholder = inquiry.prompt;
  const estimate = inquiry.estimate;
  document.getElementById('estimate-copy').textContent = estimate.description;
  const prices = document.getElementById('booking-prices');
  prices.textContent = estimate.label;
  prices.href = estimate.href;
}

function useReference(slug) {
  inquiry.chooseProject(slug);
  ref.value = inquiry.project;
  kind.value = inquiry.kind;
}

function applyProjectLink() {
  const match = location.hash.match(/^#anfrage-([a-z-]+?)(?:-bild-([1-4]))?$/);
  if (!match) return;
  const [,slug,number] = match;
  if (slug === 'schnitt' || slug === 'grading') {
    if (number) return;
    inquiry.chooseKind(slug === 'grading' ? 'Grading' : 'Postproduktion');
    useReference('');
  } else {
    if (![...ref.options].some(o => o.value && o.value === slug)) return;
    useReference(slug);
  }
  clearMoment(true);
  if (number) {
    const option = ref.selectedOptions[0];
    const label = option.dataset.scenes.split('|')[number - 1];
    const format = option.dataset.format;
    canvas.hidden = true;
    photo.src = number === '1' ? option.dataset.poster : 'assets/' + slug + '-' + (number - 2) + '.webp';
    photo.hidden = false;
    back.href = 'filme/' + slug + '.html#bild-' + number;
    back.hidden = false;
    selected.textContent = option.textContent.split(' · ')[0] + ' · Filmbild 0' + number + ' · ' + label + ' · ' + format;
    inquiry.setFrame(selected.textContent);
    moment.querySelector('p').textContent = 'Motiv und Format stehen im Entwurf. Das Bild wird nicht angehängt.';
    moment.querySelector('button').textContent = 'Bild entfernen';
    moment.hidden = false;
    revealMoment();
    return;
  }
  refresh();
  section.tabIndex = -1;
  section.focus({preventScroll:true});
  section.scrollIntoView({block: 'start', behavior: 'instant'});
}

function clearPhoto(keepLink = false) {
  if (!keepLink && !photo.hidden && /^#anfrage-[a-z-]+-bild-[1-4]$/.test(location.hash)) {
    history.replaceState(history.state, '', '#kontakt');
  }
  photo.hidden = true;
  photo.removeAttribute('src');
  back.hidden = true;
  back.removeAttribute('href');
}
function clearMoment(keepLink = false) {
  clearPhoto(keepLink);
  moment.hidden = true;
  selected.textContent = '';
  inquiry.setFrame('');
  canvas.width = 0;
  delete moment.dataset.look;
}
moment.querySelector('button').addEventListener('click', () => {
  clearMoment();
  refresh();
  ref.focus();
});
function showReference(film, title, look, crop) {
  clearPhoto();
  const portrait = crop ? crop.height > crop.width : film.videoHeight > film.videoWidth;
  canvas.width = portrait ? 180 : 320;
  canvas.height = portrait ? 320 : 180;
  const ctx = canvas.getContext('2d');
  canvas.hidden = !ctx || (!crop && film.readyState < 2);
  if (!canvas.hidden) {
    const area = crop || {x:0, width:film.videoWidth, height:film.videoHeight};
    ctx.drawImage(film, area.x, area.y ?? 0, area.width, area.height, 0, 0, canvas.width, canvas.height);
  }
  if (look) moment.dataset.look = look;
  else delete moment.dataset.look;
  inquiry.setFrame(title + (crop?.details || ''));
  selected.textContent = title;
  moment.querySelector('p').textContent = look
    ? 'Der Look steht als Farbreferenz im Entwurf. Die Vorschau bleibt auf deinem Gerät.'
    : crop ? 'Format und Ausschnitt stehen im Entwurf. Das Bild bleibt auf deinem Gerät.'
    : 'Film und Bildnummer stehen im Entwurf. Das Bild bleibt auf deinem Gerät.';
  moment.querySelector('button').textContent = look ? 'Look entfernen' : 'Bild entfernen';
  moment.hidden = false;
  revealMoment();
}
function revealMoment() {
  section.dispatchEvent(new Event('studio-inquiry'));
  refresh();
  moment.focus({preventScroll:true});
  section.scrollIntoView({block:'start', behavior:'instant'});
  if (moment.getBoundingClientRect().bottom > innerHeight) {
    moment.scrollIntoView({block:'center', behavior:'instant'});
  }
}

bindReferences({ref, canvas, useReference, showReference, chooseGrading() {
  inquiry.chooseKind('Grading');
}});
kind.addEventListener('change', () => { inquiry.chooseKind(kind.value); refresh(); });
ref.addEventListener('change', () => { clearMoment(); useReference(ref.value); refresh(); });
note.addEventListener('input', updateReview);
rights.addEventListener('input', updateReview);
document.getElementById('booking-open').addEventListener('click', event => {
  const subject = 'Projektanfrage · ' + kind.value;
  event.currentTarget.href = mailLink(address, subject, message());
});
document.getElementById('booking-copy').addEventListener('click', () =>
  copyText(message(), feedback, 'Anfrage kopiert'));
document.getElementById('booking-editor').hidden = false;
refresh();
window.addEventListener('hashchange', applyProjectLink);
applyProjectLink();
