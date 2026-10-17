// Static guardrails for the shared playback contract. This does not prove media behaviour.
import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {resolve} from 'node:path';

const root = fileURLToPath(new URL('../', import.meta.url));
const read = name => readFileSync(resolve(root, name), 'utf8');
const violations = [];
const coordinator = read('Skydown App/Utilities/Audio/SkydownMediaPlaybackCoordinator.swift');
if (!coordinator.includes('registrations') || !coordinator.includes('func stopAll()') || coordinator.split('\n').length > 110) {
  violations.push('Media coordination: retain a small shared registration and app-wide stop boundary.');
}
for (const file of [
  'Skydown App/Utilities/Audio/AudioPlayManager.swift',
  'Skydown App/Views/Home/HomeMediaCluster.swift',
  'Skydown App/Views/Music/VideoHubView.swift',
]) {
  const source = read(file);
  if (!source.includes('playbackRegistration.activate()') || !source.includes('stopFromCoordinator')) {
    violations.push(`${file}: native player must participate in shared playback coordination.`);
  }
}
for (const file of [
  'Skydown App/Views/Music/SubView/ExternalVideoEmbedSurface.swift',
  'Skydown App/Views/Music/SubView/SpotifyEmbedPlayerView.swift',
]) {
  const source = read(file);
  if (!source.includes('pauseAllMediaPlayback') || !source.includes('playbackRegistration')) {
    violations.push(`${file}: embedded media must be pausable by the shared coordinator.`);
  }
}
if (!read('Skydown App/SkydownApp.swift').includes('SkydownMediaPlaybackCoordinator.shared.stopAll()')) {
  violations.push('App lifecycle: inactive/background must stop in-app media.');
}
if (violations.length) {
  process.stderr.write(`${violations.join('\n')}\n`);
  process.exitCode = 1;
} else {
  process.stdout.write('Media playback boundaries OK (source inspection only; no functional playback proof).\n');
}
