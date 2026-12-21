import { copyText } from './clipboard.js';

for (const bar of document.querySelectorAll('.share-bar, .package-share, .channel-share')) {
  const page = new URL(document.querySelector('link[rel="canonical"]').href);
  const item = bar.closest('.price-group details[id], .network-row[id]');
  if (item) page.hash = item.id;
  const native = bar.querySelector('.native-share');
  const status = bar.querySelector('[role=status]');
  function shareData() {
    page.search = bar.dataset.filters || '';
    if (bar.dataset.filters) page.hash = 'works';
    if (bar.hasAttribute('data-scene')) {
      page.hash = /^bild-[1-4]$/.test(bar.dataset.scene) ? bar.dataset.scene : '';
    }
    const channel = item?.querySelector('.channel-title h2');
    const title = channel ? channel.textContent + ' · Offizielle Kanäle' : document.title;
    return {title, url: page.href};
  }
  // Keep file paths, staging hosts and campaign parameters out of messages.
  if (location.protocol === 'https:' && location.origin === page.origin) {
    bar.hidden = false;
    if (native) native.hidden = !(navigator.share && (!navigator.canShare || navigator.canShare(shareData())));
    native?.addEventListener('click', async () => {
      status.textContent = '';
      try { await navigator.share(shareData()); }
      catch (error) {
        if (error.name !== 'AbortError') status.textContent = 'Bitte kopiere den Link.';
      }
    });
    bar.querySelector('.copy-link').addEventListener('click', () =>
      copyText(shareData().url, status, 'Link kopiert', true));
  }
}
