(() => {
  const panel = document.querySelector('.framing');
  if (!panel) return;
  const image = panel.querySelector('img');
  const stage = panel.querySelector('.framing-stage');
  const frame = panel.querySelector('.framing-window');
  const position = panel.querySelector('input');
  const formats = panel.querySelector('.framing-formats');
  const [wide, vertical] = formats.querySelectorAll('button');
  const tools = panel.querySelector('.framing-tools');
  const request = tools.querySelector('.request-crop');
  const help = tools.querySelector('p');
  const instruction = help.textContent;

  // Fractions are relative to the source, so a phone and a desktop produce the same crop.
  function bounds() {
    const height = image.naturalHeight;
    const width = position.hidden ? image.naturalWidth : height * 9 / 16;
    return {height, width, x:(image.naturalWidth - width) * position.valueAsNumber / 100};
  }
  function draw() {
    const {x, width} = bounds();
    const start = x / image.naturalWidth;
    const span = width / image.naturalWidth;
    frame.style.left = 100 * start + '%';
    frame.style.width = 100 * span + '%';
    position.setAttribute('aria-valuetext', 'Bildmitte bei ' + Math.round(100 * (start + span/2)) + ' Prozent von links');
  }
  function setFormat(portrait) {
    position.hidden = !portrait;
    wide.setAttribute('aria-pressed', String(!portrait));
    vertical.setAttribute('aria-pressed', String(portrait));
    help.textContent = portrait ? instruction : 'Das ganze Bild im Querformat.';
    draw();
  }
  // Close the gate once when scrolling in. Never animate a restored selection.
  function reveal() {
    const reduced = matchMedia('(prefers-reduced-motion: reduce)');
    if (!window.IntersectionObserver || !frame.animate || reduced.matches ||
        stage.getBoundingClientRect().top < innerHeight || location.hash) return;
    let animation;
    const observer = new IntersectionObserver(([entry]) => {
      if (entry.intersectionRatio < .5) return;
      observer.disconnect();
      if (reduced.matches || position.hidden) return;
      animation = frame.animate([{left:'0%', width:'100%'}, {left:frame.style.left, width:frame.style.width}],
        {duration:780, easing:'cubic-bezier(.22,.82,.22,1)'});
    }, {threshold:.5});
    function stop() {
      observer.disconnect();
      animation?.cancel();
    }
    for (const event of ['pointerdown', 'focusin', 'input']) panel.addEventListener(event, stop, {once:true});
    reduced.addEventListener('change', stop, {once:true});
    observer.observe(stage);
  }
  function init() {
    if (!image.naturalWidth || !image.naturalHeight) return;
    frame.hidden = formats.hidden = tools.hidden = false;
    setFormat(true);
    reveal();
  }
  if (image.complete) init();
  else image.addEventListener('load', init, {once:true});
  wide.addEventListener('click', () => setFormat(false));
  vertical.addEventListener('click', () => setFormat(true));
  position.addEventListener('input', draw);

  // The range retains native keyboard access. Capture a drag anywhere inside the
  // gate without snapping its centre to the finger. Vertical scroll stays native.
  let drag;
  function follow(e) {
    if (drag?.id !== e.pointerId) return;
    const t = (e.clientX - drag.start - drag.grip) / drag.travel;
    position.value = Math.round(Math.max(0, Math.min(1, t)) * 100);
    draw();
  }
  stage.addEventListener('pointerdown', e => {
    if (position.hidden || drag || !e.isPrimary || e.button !== 0) return;
    e.preventDefault();
    const rect = stage.getBoundingClientRect();
    const {x, width} = bounds();
    const scale = rect.width / image.naturalWidth;
    const offset = e.clientX - rect.x - x * scale;
    const grip = offset >= 0 && offset <= width * scale ? offset : width * scale / 2;
    drag = {id:e.pointerId, grip, start:rect.x, travel:rect.width - width * scale, origin:position.value};
    stage.setPointerCapture(e.pointerId);
    if (e.pointerType !== 'touch') position.focus({preventScroll:true});
    stage.classList.add('adjusting');
    if (e.pointerType !== 'touch') follow(e);
  });
  stage.addEventListener('pointermove', follow);
  stage.addEventListener('pointerup', follow);
  stage.addEventListener('pointercancel', e => {
    if (drag?.id !== e.pointerId) return;
    position.value = drag.origin;
    draw();
  });
  stage.addEventListener('lostpointercapture', e => {
    if (drag?.id !== e.pointerId) return;
    drag = null;
    stage.classList.remove('adjusting');
  });
  request.addEventListener('click', () => {
    const crop = bounds();
    const label = position.hidden ? '16:9 · Vollbild' : '9:16 · ' + position.getAttribute('aria-valuetext');
    request.dispatchEvent(new CustomEvent('studio-crop', {detail:{image, crop, label}}));
  });
})();
