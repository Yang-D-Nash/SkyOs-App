for (const button of document.querySelectorAll('button[data-video-id]')) {
  const id = button.dataset.videoId;
  if (!/^[\w-]{11}$/.test(id)) continue;
  const frame = button.closest('.studio-video-frame');
  const poster = frame.querySelector('img');
  const stills = frame.parentElement.querySelector('.stills');
  const close = document.createElement('button');
  close.type = 'button';
  close.textContent = 'Player schließen';
  close.className = 'stop-player';
  close.hidden = true;
  frame.after(close);
  button.hidden = false;
  button.addEventListener('click', () => {
    const player = document.createElement('iframe');
    player.src = 'https://www.youtube-nocookie.com/embed/' + id + '?autoplay=1&playsinline=1';
    player.title = button.dataset.videoTitle;
    player.allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen';
    player.allowFullscreen = true;
    player.referrerPolicy = 'strict-origin-when-cross-origin';
    frame.replaceChildren(player);
    if (stills) stills.inert = true;
    close.hidden = false;
    player.focus();
  });
  close.addEventListener('click', () => {
    frame.replaceChildren(poster, button);
    if (stills) stills.inert = false;
    close.hidden = true;
    button.focus();
  });
}
