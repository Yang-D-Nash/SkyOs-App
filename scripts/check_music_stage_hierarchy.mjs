// Source contracts only. Not native accessibility, gestures, playback or visual acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const ui = 'androidApp/src/main/java/com/nash/skyos/ui/';
const swift = read(ios + 'Views/Music/MusicStageActions.swift');
const kotlin = read(ui + 'component/MusicStageActions.kt');
assert(swift.includes('VStack(alignment: .leading') && kotlin.includes('Column(Modifier.fillMaxWidth()'),
  'Artist and external-provider routes stay vertically separated even at ordinary type sizes');
assert(swift.includes('hasSong ? .muted : .primary') && kotlin.includes('filled = !hasSong'),
  'Existing song transport remains primary; the artist route leads only without a song');
for (const s of [swift, kotlin]) {
  assert(s.indexOf('music.artist.open_page.') < s.indexOf('music.artist.open_spotify.'),
    'In-app discovery precedes provider handoff');
  assert(s.includes('if let onOpenSpotify') || s.includes('if (onOpenSpotify != null)'),
    'Do not render an unavailable external route as an enabled control');
  assert(!/lineLimit|maxLines\s*=\s*\d|TextOverflow|minimumScaleFactor/.test(s), 'Action text must reflow');
  assert(!/Timer|Task\.sleep|delay\(|repeatForever|infiniteRepeatable|Firestore|URLSession|openExternalLink|playPreview/.test(s),
    'Action leaf only dispatches callbacks; it owns no playback, IO or artificial waiting');
  assert(s.split('\n').length <= 80, 'Keep the route group focused');
}
assert(swift.includes('minimumTouchTarget') && kotlin.includes('SkydownActionTokens.minimumTarget'));
assert(swift.includes('arrow.up.right') && kotlin.includes('OpenInNew'), 'Provider handoff is explicitly external');
for (const p of [ios + 'Views/Music/MusicListeningStage.swift', ui + 'component/MusicListeningStage.kt']) {
  const s = read(p);
  assert(s.includes('MusicStageActions(') && s.includes('MusicFocusWork('));
  assert(s.includes('skydownCinematicArrival()'));
  assert(!s.includes('SkydownActionGroup') && !s.includes('MusicSpotifyAction('));
}
assert(read(ios + 'Views/Music/MusicListeningStage.swift').includes('.id(artist)') &&
  read(ui + 'component/MusicListeningStage.kt').includes('key(artist)'), 'Only decorative shot identity follows artist changes');
for (const p of [ios + 'Views/SkydownOpeningStage.swift', ui + 'component/SkydownOpeningStage.kt']) {
  const s = read(p);
  assert(!s.includes('SkydownLottieAccent('), 'Opening identity is not overlaid by another animated horizon');
  const mark = s.indexOf(p.endsWith('.swift') ? 'Image("SkydownBrandLogo")' : 'Image(painterResource');
  const breathingRoom = s.indexOf(p.endsWith('.swift') ? 'Color.clear.frame' : 'Spacer(Modifier.height');
  assert(mark >= 0 && mark < breathingRoom, 'Brand identity anchors the top of the shot, not the copy at its bottom');
}
console.log('Music stage hierarchy: separate local/external actions, bounded decorative shot, top-anchored opening identity. Source evidence only.');
