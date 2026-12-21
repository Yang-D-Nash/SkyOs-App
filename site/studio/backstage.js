// The original links stay keyboard accessible even without the project picker.
const strip = document.querySelector('#einblicke .stories');
const projects = [...strip.querySelectorAll('a')];
const picker = document.createElement('div');
picker.className = 'story-picker';
picker.setAttribute('role','group');
picker.setAttribute('aria-label','Backstage-Projekt auswählen');
const reduced = matchMedia('(prefers-reduced-motion: reduce)');
const buttons = projects.map((project, index) => {
  const button = document.createElement('button');
  button.type = 'button';
  button.textContent = project.querySelector('strong').textContent;
  button.setAttribute('aria-pressed', String(index === 0));
  button.addEventListener('click', () => {
    strip.scrollTo({
      left:project.offsetLeft - projects[0].offsetLeft,
      behavior:reduced.matches ? 'instant' : 'smooth'
    });
  });
  picker.append(button);
  return button;
});
strip.before(picker);
strip.addEventListener('scroll', () => {
  const step = projects[1].offsetLeft - projects[0].offsetLeft;
  if (!step || !picker.offsetWidth) return;
  const index = Math.max(0, Math.min(buttons.length - 1, Math.round(strip.scrollLeft / step)));
  if (buttons[index].getAttribute('aria-pressed') === 'true') return;
  buttons.forEach((button, i) => button.setAttribute('aria-pressed', String(i === index)));
}, {passive:true});
