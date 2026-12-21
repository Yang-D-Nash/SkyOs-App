(() => {
  const lab = document.querySelector('.look-lab');
  const view = lab.querySelector('.compare');
  const slider = view.querySelector('input');
  const clip = view.querySelector('video');
  const play = lab.querySelector('.lab-play');
  const label = view.querySelector('.look-tag');
  const looks = lab.querySelectorAll('button[data-look]');
  if (CSS.supports('backdrop-filter','contrast(1.2)') || CSS.supports('-webkit-backdrop-filter','contrast(1.2)')) {
    lab.hidden = false;
    function split() {
      const percent = Number(slider.value);
      view.style.setProperty('--split', percent + '%');
      slider.setAttribute('aria-valuetext', percent + '% Filmfassung, ' + (100-percent) + '% ' + label.textContent);
      const width = view.clientWidth;
      label.hidden = width * (100-percent)/100 < 140;
      view.querySelector('.source-tag').hidden = width * percent/100 < 114;
    }
    slider.addEventListener('input', split);
    if ('ResizeObserver' in window) new ResizeObserver(split).observe(view);
    else window.addEventListener('resize', split);
    split();
    looks.forEach(button => button.addEventListener('click', () => {
      view.dataset.look = button.dataset.look;
      label.textContent = button.textContent;
      looks.forEach(option => option.setAttribute('aria-pressed', String(option === button)));
      if (Number(slider.value) > 95) slider.value = slider.defaultValue;
      split();
    }));
    installScope();
    play.addEventListener('click', () => {
      if (!clip.paused) return clip.pause();
      document.querySelector('.studio-hero video')?.pause();
      if (!clip.hasAttribute('src')) clip.src = clip.dataset.path;
      clip.play().catch(() => { play.textContent = 'Erneut versuchen'; });
    });
    clip.addEventListener('playing', () => { play.textContent = 'Pause'; });
    clip.addEventListener('pause', () => { play.textContent = clip.ended ? 'Wiederholen' : 'Weiter'; });
    document.addEventListener('visibilitychange', () => { if (document.hidden) clip.pause(); });
    if ('IntersectionObserver' in window) {
      new IntersectionObserver(([entry]) => {
        if (!entry.isIntersecting) clip.pause();
      }).observe(lab);
    }
  }
  // Sample the source, before the CSS treatment. No frame data leaves this page.
  function installScope() {
    const panel = view.querySelector('.scope');
    const toggle = lab.querySelector('.scope-switch');
    const canvas = panel.querySelector('canvas');
    const plot = canvas.getContext('2d');
    const sample = document.createElement('canvas');
    const w = sample.width = canvas.width;
    const h = sample.height = canvas.height;
    const ctx = sample.getContext('2d', {willReadFrequently:true});
    if (!ctx || !plot) return;
    let enabled = false;
    let failed = false;
    let timer;
    function draw(source) {
      if (failed || (source === clip && clip.readyState < 2)) return;
      const isClip = source === clip;
      const width = isClip ? clip.videoWidth : source.naturalWidth;
      const height = isClip ? clip.videoHeight : source.naturalHeight;
      if (!width || !height || !view.clientWidth) return;
      const scale = Math.max(view.clientWidth/width, view.clientHeight/height);
      const sw = view.clientWidth/scale;
      const sh = view.clientHeight/scale;
      try {
        ctx.drawImage(source,(width-sw)/2,(height-sh)/2,sw,sh,0,0,w,h);
        const pixels = ctx.getImageData(0,0,w,h).data;
        plot.clearRect(0,0,w,h);
        plot.fillStyle = '#b3efff45';
        for (let i=0; i<pixels.length; i+=4) {
          const y = .2126*pixels[i] + .7152*pixels[i+1] + .0722*pixels[i+2];
          plot.fillRect((i/4)%w, Math.round((255-y)*(h-1)/255), 1, 1);
        }
        toggle.hidden = false;
      } catch {
        failed = true;
        panel.hidden = toggle.hidden = true;
        clearInterval(timer);
      }
    }
    const poster = new Image();
    poster.onload = () => { if (clip.readyState < 2) draw(poster); };
    poster.src = clip.poster;
    function sync() {
      clearInterval(timer);
      if (failed || !enabled) return;
      draw(clip.readyState >= 2 ? clip : poster);
      if (!failed && !clip.paused && !document.hidden) timer = setInterval(() => draw(clip),100);
    }
    toggle.addEventListener('click', () => {
      enabled = !enabled;
      toggle.setAttribute('aria-pressed',String(enabled));
      panel.hidden = !enabled;
      sync();
    });
    clip.addEventListener('loadeddata', () => { if (toggle.hidden) draw(clip); });
    for (const event of ['playing','pause','ended']) clip.addEventListener(event,sync);
    window.addEventListener('resize', sync);
    document.addEventListener('visibilitychange',sync);
  }
})();
