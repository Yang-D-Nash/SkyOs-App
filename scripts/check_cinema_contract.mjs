// Targeted source contract, not rendering, contrast measurement or runtime acceptance.
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swift = read('Skydown App/Utilities/Design/SkydownCinema.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownCinema.kt');
const tokens = ['imageBreathingRoom', 'accessibleBreathingRoom', 'topInk', 'middleInk',
  'bottomInk', 'lightEdge', 'arrivalLogoHeight', 'accessibleLogoHeight', 'arrivalTitleInset'];
for (const token of tokens) {
  const apple = Number(swift.match(new RegExp(`let ${token}: [\\w]+ = ([\\d.]+)`))?.[1]);
  const android = Number(kotlin.match(new RegExp(`val ${token} = ([\\d.]+)f`))?.[1]);
  if (!Number.isFinite(apple) || apple !== android) throw new Error(`Cinema token mismatch: ${token}`);
}
for (const file of ['Skydown App/Views/Home/HomeHero.swift', 'Skydown App/Views/Music/VideoHubView.swift']) {
  if (!read(file).includes('cinematic: true')) throw new Error(`Missing cinema opt-in: ${file}`);
}
for (const file of ['HomeScreen.kt', 'VideoHubScreen.kt']) {
  if (!read(`androidApp/src/main/java/com/nash/skyos/ui/screen/${file}`).includes('cinematic = true'))
    throw new Error(`Missing cinema opt-in: ${file}`);
}
for (const file of ['Skydown App/Views/Music/MusicListeningStage.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/component/MusicListeningStage.kt']) {
  if (!read(file).includes('SkydownCinemaScrim')) throw new Error(`Missing shared scrim: ${file}`);
}
console.log('Cinema source contract: 9 tokens and targeted stage wiring aligned. Not visual/performance acceptance.');
