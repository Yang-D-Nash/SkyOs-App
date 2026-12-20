for (const bar of document.querySelectorAll('.share-bar, .package-share, .channel-share')) {
  const page = new URL(document.querySelector('link[rel="canonical"]').href);
  const item = bar.closest('.price-group details[id], .network-row[id]');
  if (item) page.hash = item.id;
  const native = bar.querySelector('.native-share');
  const status = bar.querySelector('[role=status]');
  const data = {title: document.title, url: page.href};
  // Keep file paths, staging hosts and campaign parameters out of messages.
  if (location.protocol === 'https:' && location.origin === page.origin) {
    bar.hidden = false;
    if (native) native.hidden = !(navigator.share && (!navigator.canShare || navigator.canShare(data)));
    native?.addEventListener('click', async () => {
      status.textContent = '';
      try { await navigator.share(data); }
      catch (error) {
        if (error.name !== 'AbortError') status.textContent = 'Bitte kopiere den Link.';
      }
    });
    bar.querySelector('.copy-link').addEventListener('click', async () => {
      try {
        await navigator.clipboard.writeText(page.href);
        status.textContent = 'Link kopiert';
      } catch {
        const field = document.createElement('input');
        field.readOnly = true;
        field.value = page.href;
        field.setAttribute('aria-label', 'Link zum Kopieren');
        status.replaceChildren(field);
        field.focus();
        field.select();
      }
    });
  }
}
