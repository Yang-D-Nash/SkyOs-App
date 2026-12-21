(() => {
  const dialog = document.querySelector('.product-view');
  const pair = dialog.querySelector('.pair');
  const tip = dialog.querySelector('.zoom-tip');
  const angles = [...dialog.querySelectorAll('.angles button')];
  let zoomed = false;
  function setZoom(value) {
    zoomed = value;
    pair.setAttribute('aria-pressed', String(value));
    tip.textContent = value ? 'Mit Finger, Maus oder Pfeiltasten bewegen. Erneut auswählen zum Verkleinern.' : 'Bild auswählen, um Details zu vergrößern';
  }
  function showSide(side) {
    setZoom(false);
    angles.forEach((angle, index) => {
      angle.setAttribute('aria-pressed', String(index === side));
      pair.children[index].hidden = index !== side;
    });
    pair.setAttribute('aria-label', pair.children[side].alt + ' – Detailzoom');
  }
  let x = .5;
  let y = .5;
  function position(left, top) {
    x = Math.max(0, Math.min(1, left));
    y = Math.max(0, Math.min(1, top));
    pair.style.setProperty('--x', x * 100 + '%');
    pair.style.setProperty('--y', y * 100 + '%');
  }
  pair.addEventListener('keydown', event => {
    if (!zoomed || event.altKey || event.ctrlKey || event.metaKey) return;
    const step = {ArrowLeft:[-.125,0],ArrowRight:[.125,0],ArrowUp:[0,-.125],ArrowDown:[0,.125]}[event.key];
    if (!step) return;
    event.preventDefault();
    position(x + step[0], y + step[1]);
  });
  function pointAt(event) {
    const box = pair.getBoundingClientRect();
    position(event ? (event.clientX - box.left) / box.width : .5,
      event ? (event.clientY - box.top) / box.height : .5);
  }
  let drag;
  let moved = false;
  pair.addEventListener('pointerdown', event => {
    moved = false;
    if (!zoomed || !event.isPrimary || event.pointerType === 'mouse') return;
    pair.setPointerCapture(event.pointerId);
    drag = {id:event.pointerId, left:event.clientX, top:event.clientY, x, y};
  });
  const endDrag = event => {
    if (drag?.id === event.pointerId) drag = null;
  };
  pair.addEventListener('lostpointercapture', endDrag);
  pair.addEventListener('pointercancel', endDrag);
  pair.addEventListener('click', event => {
    if (moved && event.detail) return;
    pointAt(event.detail ? event : null);
    setZoom(!zoomed);
  });
  pair.addEventListener('pointermove', event => {
    if (!zoomed) return;
    if (event.pointerType === 'mouse') return pointAt(event);
    if (drag?.id !== event.pointerId) return;
    const dx = event.clientX - drag.left;
    const dy = event.clientY - drag.top;
    if (!moved && Math.hypot(dx, dy) < 5) return;
    moved = true;
    position(drag.x - dx / pair.clientWidth, drag.y - dy / pair.clientHeight);
  });
  angles.forEach((angle, i) => angle.addEventListener('click', () => showSide(i)));
  for (const range of document.querySelectorAll('.range')) {
    const control = range.querySelector('[role="group"]');
    const sides = [...control.querySelectorAll('button')];
    const pieces = range.querySelectorAll('.piece');
    control.hidden = false;
    function selectView(i) {
      sides.forEach((button, j) => button.setAttribute('aria-pressed', String(i === j)));
      for (const piece of pieces) {
        piece.dataset.side = i;
        piece.setAttribute('aria-label', piece.children[i].alt + ' vergrößern');
      }
    }
    sides.forEach((side, i) => side.addEventListener('click', () => selectView(i)));
    selectView(sides.findIndex(side => side.getAttribute('aria-pressed') === 'true'));
  }
  for (const piece of document.querySelectorAll('.piece')) {
    piece.setAttribute('aria-haspopup', 'dialog');
    piece.addEventListener('click', () => {
      dialog.querySelector('h2').textContent = piece.dataset.name;
      pair.replaceChildren(...Array.from(piece.children, original => {
        const image = original.cloneNode();
        image.loading = 'eager';
        return image;
      }));
      angles.forEach((angle, i) => {
        const thumb = pair.children[i].cloneNode(false);
        thumb.alt = '';
        thumb.width = thumb.height = 42;
        angle.replaceChildren(thumb, i ? 'Hinten' : 'Vorne');
      });
      showSide(Number(piece.dataset.side || 0));
      dialog.showModal();
      dialog.scrollTop = 0;
    });
  }
  dialog.addEventListener('click', event => {
    if (event.target !== dialog) return;
    const rect = dialog.getBoundingClientRect();
    if (event.clientX < rect.left || event.clientX > rect.right ||
        event.clientY < rect.top || event.clientY > rect.bottom) dialog.close();
  });
})();
