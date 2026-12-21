import { bindPlayback } from './playback.js';
import { createTimeline } from './timeline.js';
import { createPresentation } from './presentation.js';
import { bindEntrances } from './motion.js';
import { bindNavigation } from './navigation.js';
import { bindPremiere } from './premiere.js';
import { bindRuler } from './ruler.js';

const premiere = document.querySelector('.premiere');
const stage = document.querySelector('.studio-hero');
const slides = [...stage.querySelectorAll('.feature')];
const controls = stage.querySelector('.feature-nav');
const motion = stage.querySelector('.motion-control');
const film = stage.querySelector('.reel-master');
const mobilePreview = matchMedia('(max-width: 559px), (max-aspect-ratio: 1/1)');
const reduced = matchMedia('(prefers-reduced-motion: reduce)');
const previewTrack = stage.querySelector('.preview-track');
const seek = previewTrack.querySelector('input');
const useLook = previewTrack.querySelector('.use-look');
const timeline = createTimeline({
  starts: slides.map(slide => Number(slide.dataset.start)),
  lastFrame: Number(seek.max),
  fps: Number(film.dataset.fps),
  columns: Number(seek.dataset.columns),
  rows: Number(seek.dataset.rows)
});
const view = createPresentation({ stage, slides, controls, previewTrack, timeline, film, reduced });
const passiveMode = () => reduced.matches || navigator.connection?.saveData;
const { selectProject, syncPlayback } = bindPlayback({
  stage, slides, film, premiere, motion, previewTrack, seek, useLook,
  timeline, view, controls, passiveMode, mobilePreview, reduced
});
bindEntrances({ stage, seek, reduced, passiveMode });
bindNavigation(stage, controls, slides.length, () => view.current, selectProject);
bindRuler({
  track: previewTrack, monitor: stage.querySelector('.cut-monitor'),
  timeline, slides, film, titleOf: view.titleOf
});
bindPremiere({ premiere, stage, film, syncPlayback });
