// Native source/geometry roles only. Not screenshots, text measurements or accessibility acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const ui = 'androidApp/src/main/java/com/nash/skyos/ui/';
const swift = read(ios + 'Views/Music/MusicVideoClipRow.swift');
const kotlin = read(ui + 'component/MusicVideoClipRow.kt');
const values = {};
for (const name of ['titleSize', 'metadataSize', 'artworkWidth', 'artworkHeight', 'compactBreakpoint', 'playIconSize']) {
  const pattern = new RegExp(`(?:let|val) ${name}[^=\\n]*= ([\\d.]+)`);
  const a = Number(swift.match(pattern)?.[1]), b = Number(kotlin.match(pattern)?.[1]);
  assert(Number.isFinite(a) && a === b, `Clip geometry differs: ${name}`); values[name] = a;
}
assert.equal(values.artworkWidth / values.artworkHeight, 16 / 9, 'Real film aspect, not square album artwork');
assert(swift.includes('AnyLayout(VStackLayout') && swift.includes('typeSize >= .xxLarge') && swift.includes('availableWidth < MusicVideoClipTokens.compactBreakpoint'));
assert(kotlin.includes('maxWidth < MusicVideoClipTokens.compactBreakpoint.dp') && kotlin.includes('fontScale >= 1.3f'));
assert(!/lineLimit|minimumScaleFactor/.test(swift) && !/maxLines|TextOverflow/.test(kotlin), 'Clip identity must wrap rather than shrink/truncate');
assert(swift.includes('.accessibilityValue(visibleMetadata ?? "")') && swift.includes('.isSelected') &&
  kotlin.includes('selected = isSelected') && kotlin.includes('clearAndSetSemantics {}'), 'Visible selection badge must not duplicate explicit screen-reader selection copy');
assert(read(ios + 'Views/Music/SubView/MusicSharedComponents.swift').includes('var aspectRatio: CGFloat = 1') &&
  read(ui + 'component/MusicVideoThumbnail.kt').includes('MusicVideoClipTokens.artworkWidth.dp, MusicVideoClipTokens.artworkHeight.dp'),
  'Album art stays square by default; clip art receives explicit dimensions');
const type = read(ui + 'theme/Type.kt');
assert(type.includes('internal val SkydownCinemaEditorialTextStyle = SkydownSectionTitleTextStyle.copy(') &&
  type.includes('fontSize = SkydownCinemaTokens.editorialTitleSize.sp, lineHeight = 52.sp'));
for (const p of ['component/MusicListeningStage.kt', 'component/MusicFocusWork.kt', 'screen/ArtistPageWorldHero.kt', 'component/VideoSceneHeading.kt'])
  assert(read(ui + p).includes('style = SkydownCinemaEditorialTextStyle'), `Use one cinematic title role: ${p}`);
for (const name of ['PrimaryAction', 'ListTitle', 'ListMeta']) assert(type.includes(`Skydown${name}TextStyle`));
const appleType = read(ios + 'Utilities/Design/AppTypography.swift');
assert(appleType.includes('static var primaryAction: Font') && appleType.includes('interfaceFont(size: 17, relativeTo: .body, weight: .semibold)'));
for (const p of ['Views/Home/HomeHero.swift', 'Views/Music/MusicFocusWork.swift']) assert(read(ios + p).includes('AppTypography.primaryAction'));
assert(read(ui + 'screen/HomeScreen.kt').includes('style = com.nash.skyos.ui.theme.SkydownPrimaryActionTextStyle') &&
  read(ui + 'component/MusicFocusWork.kt').includes('style = SkydownPrimaryActionTextStyle'));
for (const s of [swift, kotlin]) assert(!/Firestore|httpsCallable|repeatForever|infiniteRepeatable|createSkydownMediaPlayer|playPreview\(/.test(s));
console.log('Media visual hierarchy: matched film previews, adaptive single-target rows and shared editorial/action roles. Source evidence only.');
