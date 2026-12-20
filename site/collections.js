(() => {
  const dialog = document.querySelector('.product-view');
  const pair = dialog.querySelector('.pair');
  const tip = dialog.querySelector('.zoom-tip');
  const angles = [...dialog.querySelectorAll('.angles button')];
  let zoomed = false;
  function setZoom(value) {
    zoomed = value;
    pair.setAttribute('aria-pressed', String(value));
    tip.textContent = value ? 'Mit Pfeiltasten oder Maus bewegen. Zum Verkleinern erneut auswählen.' : 'Bild auswählen, um Details zu vergrößern';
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
  pair.addEventListener('click', event => {
    pointAt(event.detail ? event : null);
    setZoom(!zoomed);
  });
  pair.addEventListener('pointermove', event => {
    if (zoomed && event.pointerType === 'mouse') pointAt(event);
  });
  angles.forEach((angle, i) => angle.addEventListener('click', () => showSide(i)));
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
      showSide(0);
      dialog.showModal();
      dialog.scrollTop = 0;
    });
  }
  dialog.addEventListener('click', event => {
    if (event.target === dialog) dialog.close();
  });
})();
