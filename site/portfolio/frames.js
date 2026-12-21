(() => {
  const section = document.querySelector('.studio-work');
  const viewer = document.querySelector('.frame-viewer');
  if (!section || !viewer) return;
  const slug = document.body.dataset.film;
  const gallery = section.querySelector('.stills');
  const poster = section.querySelector('.studio-video-frame img');
  const light = section.querySelector('.screen-light img');
  const caption = section.querySelector('.frame-caption');
  const expand = caption.querySelector('button');
  const image = viewer.querySelector('img');
  const requests = document.querySelectorAll('.request-scene');
  const projectLinks = document.querySelectorAll('a[href$="#anfrage-' + slug + '"]:not(.request-scene)');
  const sharing = section.querySelector('.share-bar');
  const motion = matchMedia('(prefers-reduced-motion: reduce)');
  const frames = [poster.cloneNode(), ...gallery.querySelectorAll('img')];
  let selected = 0;
  let displayed = 0;
  let revision = 0;

  // Keep the same poster node when the external player opens and closes.
  const buttons = frames.map((still, index) => {
    const trigger = document.createElement('button');
    trigger.type = 'button';
    trigger.setAttribute('aria-label', 'Filmbild ' + (index + 1) + ' – ' + still.alt);
    trigger.addEventListener('click', () => select(index));
    trigger.addEventListener('keydown', event => {
      if (event.altKey || event.metaKey || event.ctrlKey) return;
      const to = {ArrowRight:index+1,ArrowDown:index+1,ArrowLeft:index-1,ArrowUp:index-1,Home:0,End:frames.length-1}[event.key];
      if (to == null) return;
      event.preventDefault();
      select(to);
      buttons[selected].focus({preventScroll:true});
    });
    trigger.append(still);
    return trigger;
  });
  gallery.replaceChildren(...buttons);
  gallery.classList.add('ready');
  caption.hidden = false;
  expand.hidden = !viewer.showModal;

  let fade;
  function endFade() {
    fade?.remove();
    fade = null;
  }
  viewer.addEventListener('close', endFade);
  motion.addEventListener('change', endFade);
  function select(index, remember = true) {
    selected = (index + frames.length) % frames.length;
    const source = frames[selected];
    const ticket = ++revision;
    const number = selected + 1;
    const label = String(number).padStart(2, '0') + ' / 0' + frames.length + ' · ' + source.dataset.scene;

    const project = '../index.html#anfrage-' + slug;
    const link = project + '-bild-' + number;
    const explicit = remember || location.hash === '#bild-' + number;
    function setLinks(ready) {
      for (const request of requests) {
        request.href = ready ? link : project;
        request.hidden = !ready;
      }
      for (const item of projectLinks) item.href = ready && explicit ? link : project;
      sharing.dataset.scene = ready && explicit ? 'bild-' + number : '';
    }
    // Keep the last complete still on screen during a fast sequence of changes.
    const paint = () => {
      if (ticket !== revision) return;
      const target = viewer.open ? image : poster;
      endFade();
      if (remember && target.src !== source.src && target.naturalWidth && !motion.matches && target.animate) {
        const old = target.cloneNode(false);
        old.className = 'outgoing-frame';
        old.alt = '';
        old.setAttribute('aria-hidden','true');
        target.after(old);
        fade = old;
        const transition = old.animate([{opacity:1},{opacity:0}],{duration:320, easing:'ease-out',fill:'forwards'});
        transition.onfinish = () => old.remove();
      }
      displayed = selected;
      buttons.forEach((button, i) => button.setAttribute('aria-pressed',String(i === displayed)));
      setLinks(true);
      gallery.style.setProperty("--shot", String(selected));
      caption.querySelector('output').textContent = label;
      viewer.querySelector('output').textContent = label;
      if (remember) history.replaceState(history.state,'','#bild-' + number);
      for (const photo of [poster, image, light]) {
        photo.src = source.src;
        if (photo !== light) photo.alt = source.alt;
      }
    };
    if (source.complete && source.naturalWidth) paint();
    else {
      if (!poster.naturalWidth) setLinks(false);
      source.decode().then(paint, () => {
        if (ticket !== revision) return;
        selected = displayed;
        caption.querySelector('output').textContent = 'Filmbild nicht verfügbar';
        viewer.querySelector('output').textContent = 'Filmbild nicht verfügbar';
      });
    }
  }

  function followLink() {
    const link = location.hash.match(/^#bild-([1-4])$/);
    select(link ? Number(link[1]) - 1 : 0, false);
  }
  // The thumbnail is already in the HTML. Start the deep-linked shot before
  // the first paint, keeping the original poster clone for frame one.
  const initial = location.hash.match(/^#bild-([2-4])$/);
  if (initial) {
    const first = frames[Number(initial[1]) - 1];
    poster.src = first.src;
    poster.alt = first.alt;
    light.src = first.src;
  }
  followLink();
  window.addEventListener('hashchange', followLink);
  expand.addEventListener('click', () => viewer.showModal());
  viewer.querySelector('[data-close]').onclick = () => viewer.close();
  viewer.querySelector('[data-next]').onclick = () => select(selected + 1);
  viewer.querySelector('[data-prev]').onclick = () => select(selected - 1);
  viewer.addEventListener('keydown', event => {
    if (event.key === 'ArrowRight' || event.key === 'ArrowLeft') {
      event.preventDefault();
      select(selected + (event.key === 'ArrowRight' ? 1 : -1));
    }
  });

  for (const surface of [section.querySelector('.studio-video-frame'),image]) {
    let start;
    surface.addEventListener('touchstart', event => {
      start = event.touches.length === 1 ? event.touches[0] : null;
    }, {passive:true});
    surface.addEventListener('touchcancel', () => {start = null});
    surface.addEventListener('touchend', event => {
      if (!start) return;
      const end = event.changedTouches[0];
      const distance = end.clientX - start.clientX;
      const vertical = end.clientY - start.clientY;
      start = null;
      if (Math.abs(distance) < Math.max(42,1.6 * Math.abs(vertical))) return;
      if (event.cancelable) event.preventDefault();
      select(selected + (distance < 0 ? 1 : -1));
    }, {passive:false});
  }
})();
