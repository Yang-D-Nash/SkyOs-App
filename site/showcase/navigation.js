export function bindNavigation(stage, controls, count, current, selectProject) {
  const buttons = controls.querySelectorAll('button');
  let origin;
  buttons[0].addEventListener('click', () => selectProject(current() - 1));
  buttons[1].addEventListener('click', () => selectProject(current() + 1));
  controls.addEventListener('keydown', event => {
    if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;
    const destination = {
      ArrowLeft: current() - 1, ArrowRight: current() + 1, Home: 0, End: count - 1
    }[event.key];
    if (!Number.isInteger(destination)) return;
    event.preventDefault();
    selectProject(destination);
  });
  stage.addEventListener('touchstart', event => {
    origin = event.touches.length === 1 && !event.target.closest('input,button,a,.hero-controls') ? event.touches[0] : null;
  }, {passive:true});
  stage.addEventListener('touchend', event => {
    if (!origin || event.touches.length) return;
    const end = event.changedTouches[0];
    const delta = origin.clientX - end.clientX;
    if (Math.abs(delta) > Math.max(50, Math.abs(origin.clientY - end.clientY) * 2)) selectProject(current() + Math.sign(delta));
    origin = null;
  });
  stage.addEventListener('touchcancel', () => {origin = null;});
}
