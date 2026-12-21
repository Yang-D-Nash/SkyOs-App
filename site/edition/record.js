(() => {
  const section = document.querySelector('.record');
  const sleeves = [...section.querySelectorAll('.sleeve')];
  const rows = [...section.querySelectorAll('li')];
  const disc = section.querySelector('.disc');
  const nextButton = section.querySelector('.vinyl-next');
  const status = section.querySelector('[role="status"]');
  const play = section.querySelector('.record-play');
  const dialog = section.querySelector('dialog');
  const frame = dialog.querySelector('.screen-frame');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  let selected = 0;
  function selectSong(index, manual = true) {
    const next = (index + rows.length) % rows.length;
    const change = selected !== next;
    selected = next;
    if (manual && rows[next].id && location.hash !== '#' + rows[next].id) {
      history.replaceState(history.state, '', '#' + rows[next].id);
    }
    rows.forEach((row, i) => {
      row.querySelector('button').setAttribute('aria-pressed',String(i === next));
      sleeves[i].hidden = i !== next;
    });
    const name = rows[next].querySelector('b').textContent;
    section.dataset.song = rows[next].id.slice(6);
    nextButton.setAttribute('aria-label', 'Nächster Titel – ' + rows[(next + 1) % rows.length].querySelector('b').textContent);
    if (change) status.textContent = name + ' · ' + rows[next].querySelector('small').textContent;
    play.textContent = name + ' auf YouTube abspielen';
    if (!change || calm.matches || !disc.animate) return;
    disc.getAnimations().forEach(animation => animation.cancel());
    disc.animate([{transform:'translateX(-22%) rotate(-140deg)'},{transform:'none'}],
      {duration:850,easing:'cubic-bezier(.16,1,.3,1)'});
    sleeves[next].animate([{transform:'perspective(900px) rotateY(-12deg) translateX(-6%)',opacity:.25},
      {transform:'none',opacity:1}], {duration:510,easing:'ease-out'});
  }
  rows.forEach((row, i) => {
    const button = row.querySelector('button');
    button.hidden = false;
    row.querySelector('a span').hidden = true;
    button.addEventListener('click', () => selectSong(i));
    button.addEventListener('keydown', event => {
      if (!['ArrowDown','ArrowUp'].includes(event.key)) return;
      event.preventDefault();
      selectSong(i + (event.key === 'ArrowDown' ? 1 : -1));
      rows[selected].querySelector('button').focus();
    });
  });
  nextButton.hidden = false;
  nextButton.addEventListener('click', () => selectSong(selected + 1));
  // Film links select the matching record without starting external playback.
  function followTrack() {
    const index = rows.findIndex(row => row.id && '#' + row.id === location.hash);
    if (index >= 0) selectSong(index, false);
  }
  selectSong(0, false);
  followTrack();
  window.addEventListener('hashchange', followTrack);
  if (!dialog.showModal) return;
  play.hidden = false;
  section.querySelector('.record-note').hidden = false;
  play.addEventListener('click', () => {
    const row = rows[selected];
    const id = row.dataset.clip;
    if (!/^[\w-]{11}$/.test(id)) return;
    document.querySelectorAll('video').forEach(video => video.pause());
    const player = document.createElement('iframe');
    player.title = row.querySelector('small').textContent + ' – ' + row.querySelector('b').textContent;
    player.allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen';
    player.referrerPolicy = 'strict-origin-when-cross-origin';
    player.src = 'https://www.youtube-nocookie.com/embed/' + id + '?autoplay=1&playsinline=1';
    dialog.querySelector('h3').textContent = player.title;
    dialog.querySelector('a').href = 'https://www.youtube.com/watch?v=' + id;
    dialog.classList.toggle('portrait',row.hasAttribute('data-portrait'));
    frame.replaceChildren(player);
    dialog.showModal();
  });
  dialog.querySelector('button').addEventListener('click', () => dialog.close());
  dialog.addEventListener('close', () => frame.replaceChildren());
})();
