export function createFrameClock(film, fps, ready, onFrame) {
  // Drive the typography from delivered picture timestamps, even when decoding stalls.
  let callback;
  function stopClock() {
    if (callback == null) return;
    if (film.cancelVideoFrameCallback) film.cancelVideoFrameCallback(callback);
    else cancelAnimationFrame(callback);
    callback = null;
  }
  function clock(now, info) {
    callback = null;
    if (film.paused) return;
    if (!film.seeking && ready()) {
      const n = info ? Math.round(info.mediaTime * fps) : Math.floor(film.currentTime * fps);
      onFrame(n);
    }
    callback = film.requestVideoFrameCallback ?
      film.requestVideoFrameCallback(clock) : requestAnimationFrame(clock);
  }
  return {
    sync() {
      if (film.paused) stopClock();
      else if (callback == null) clock();
    }
  };
}
