// No browser dependencies. Frame numbers are zero-based, with an inclusive end.
export function createTimeline({ starts, lastFrame, fps, columns, rows }) {
  const positive = n => Number.isSafeInteger(n) && n > 0;
  if (![lastFrame, fps, columns, rows].every(positive) || columns * rows <= lastFrame) {
    throw new RangeError('Ungültige Bildrate, Länge oder Vorschaugröße');
  }
  if (starts[0] !== 0 || starts.some((n, i) =>
    !Number.isSafeInteger(n) || n > lastFrame || (i > 0 && n <= starts[i - 1]))) {
    throw new RangeError('Schnittmarken müssen bei 0 beginnen und aufsteigend sein');
  }
  const cuts = Object.freeze([...starts]);
  const clamp = n => Math.max(0, Math.min(lastFrame, Math.round(n)));
  const chapter = n => cuts.findLastIndex(start => start <= clamp(n));
  const percent = (index, count) => 100 * index / Math.max(1, count - 1);
  return Object.freeze({
    starts: cuts, lastFrame, fps, clamp, chapter,
    timecode: n => (clamp(n) / fps).toFixed(2).replace('.', ',') + ' s',
    spriteSize: columns * 100 + '% ' + rows * 100 + '%',
    spritePosition(n) {
      const frame = clamp(n);
      return percent(frame % columns, columns) + '% ' +
        percent(Math.floor(frame / columns), rows) + '%';
    }
  });
}
