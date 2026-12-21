// Only animate elements entering from below. Everything is readable before
// JS, on restored scroll positions and when arriving through a direct link.
const motion = matchMedia('(prefers-reduced-motion: no-preference)');
const cues = new Map([
  ['title', '.index-heading > div, .studio-section-head h2, .lab-heading > div, .author-name, .proof-book header, .record-title h4, #record-heading, .app-intro h2, #dev-title, #contact-title, .dept-heading h2, .sheet h2, .range h2, .archive-head h1, .channel-title h2, .sd-directory strong'],
  ['copy', '.index-lead, .lab-heading p, .author-copy p, .proof-book .record-copy > p, .app-intro > p, .craft-levels h3'],
  ['plate', '.stories a img, .look-campaign > img, .booking-art > img, .studio-film-card img'],
  ['vinyl', '.record-art .disc']
]);

function watchEntries() {
  const running = new Set();
  const controller = new AbortController();
  const {signal} = controller;
  function clear(node) {
    running.delete(node);
    delete node.dataset.entrance;
  }
  function stop() {
    for (const node of running) clear(node);
  }
  const observer = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      const node = entry.target;
      observer.unobserve(node);
      if (document.hidden || document.documentElement.classList.contains('sd-local-jump') ||
          entry.boundingClientRect.top < innerHeight * .3 || node.closest(':focus-within:not(body,html,main,section)')) continue;
      running.add(node);
      node.dataset.entrance = node.dataset.cue;
    }
  }, {rootMargin:'0px 0px -24px 0px'});
  for (const [type, selector] of cues) {
    for (const node of document.querySelectorAll(selector)) {
      if (node.getBoundingClientRect().top < innerHeight) continue;
      node.dataset.cue = type;
      observer.observe(node);
    }
  }
  function complete(event) {
    if (event.animationName.startsWith('sd-enter-')) clear(event.target);
  }
  document.addEventListener('animationend', complete, {signal});
  document.addEventListener('animationcancel', complete, {signal});
  // Direct interaction takes priority over a staged entrance.
  function settleControl(event) {
    // A swipe on the page must not snap nearby images to their final pose.
    const control = event.target.closest('a,button,summary,input,textarea,select,[tabindex]');
    if (!control) return;
    for (const node of running) {
      if (node.contains(control) || control.contains(node)) clear(node);
    }
  }
  document.addEventListener('focusin', settleControl, {signal});
  document.addEventListener('pointerdown', settleControl, {signal, passive:true});
  window.addEventListener('pagehide', stop, {signal});
  return () => {
    observer.disconnect();
    controller.abort();
    stop();
  };
}

if ('IntersectionObserver' in window) {
  let dispose;
  function syncMotion() {
    dispose?.();
    dispose = motion.matches ? watchEntries() : undefined;
  }
  motion.addEventListener('change', syncMotion);
  syncMotion();
}
