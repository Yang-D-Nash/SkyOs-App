// Static source/asset inspection only. No app, account, request or interaction is executed.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
const bytes = path => readFileSync(new URL(`../${path}`, import.meta.url));
const read = path => bytes(path).toString('utf8');
const approved = '7a48a0dbd450c80f8aac97e57161d6667d7a89d39b5f5ee79898edc915da76a8';
for (const file of ['docs/assets/skyos-logo.png',
  'Skydown App/Assets.xcassets/SkydownBrandLogo.imageset/skydown-logo.png',
  'androidApp/src/main/res/drawable-nodpi/skydown_brand_logo.png']) {
  const png = bytes(file);
  assert.equal(png.subarray(1, 4).toString(), 'PNG', `Missing native PNG: ${file}`);
  assert.equal(png[25], 6, `Primary Skydown mark must retain RGBA: ${file}`);
  // Approved local original inspected for real transparent pixels, not just an alpha flag.
  assert.equal(createHash('sha256').update(png).digest('hex'), approved, `Primary mark must match approved transparent original: ${file}`);
}
const approvedShop = '1ed4211bd89adb475ee229fc11efe46fe15a7f4c229cee43d06b5da05d6ffddc';
for (const file of [
  'Skydown App/Assets.xcassets/SkydownX22BrandLogo.imageset/skydown-x22-logo.png',
  'androidApp/src/main/res/drawable-nodpi/skydown_x22_brand_logo.png',
]) {
  const png = bytes(file);
  assert.equal(png.subarray(1, 4).toString(), 'PNG', `Missing Shop PNG: ${file}`);
  assert.equal(png[25], 6, `Shop logo must retain RGBA: ${file}`);
  assert(png.length <= 4 * 1024 * 1024, 'Bundled Shop logo exceeds its 4 MiB source budget');
  // Inspected existing mark: alpha 0…255, all outer edges transparent; not a fake alpha flag.
  assert.equal(createHash('sha256').update(png).digest('hex'), approvedShop,
    `Shop mark must match the inspected transparent original on both platforms: ${file}`);
}
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
const root = read(ios + 'Views/MainTabView.swift');
assert(root.includes('.background(SkydownScreenBackground(colorScheme: colorScheme, world: .intelligence))'), 'Hub must own one continuous room');
const swiftHeader = root.split('private struct AIHubCompactHeader: View {')[1]?.split('private var modeSelectionStrip')[0];
assert(swiftHeader && !swiftHeader.includes('.skydownPanelSurface('), 'Do not restore a frame around the AI mode rail');
const googleHeader = read(android + 'screen/AiHubScreen.kt').split('private fun AiHubCompactHeader(')[1]?.split('\n@Composable')[0];
assert(googleHeader && !/\.border\(|\.background\(|\.clip\(/.test(googleHeader), 'Android mode rail must not restore its enclosing painted box');
for (const file of ['AIView.swift', 'AgentView.swift']) {
  const background = read(ios + 'Views/AI/' + file).split('private var backgroundWorld: some View {')[1]?.split('\n    }')[0];
  assert(background?.includes('if showsNavigation') && background.includes('Color.clear'), `Embedded AI must inherit its room: ${file}`);
}
for (const file of ['AiScreen.kt', 'AgentScreen.kt']) {
  const source = read(android + 'screen/' + file);
  assert(source.includes('.then(if (showTopBar) Modifier.skydownAtmosphereBackground('), `Embedded Android AI must inherit its room: ${file}`);
}
const sh = read(ios + 'Views/AI/PromptStageHeader.swift').split('/// Optional')[0];
const kh = read(android + 'component/PromptStageHeader.kt').split('/** Optional')[0];
assert(sh.includes('Image("SkydownBrandLogo")') && kh.includes('R.drawable.skydown_brand_logo'), 'Use the transparent primary mark in both prompt headers');
assert(!sh.includes('.background') && !kh.includes('border =') && !kh.includes('drawWithCache'), 'Prompt heading stays open, not another outlined glow card');
for (const [file, marker] of [
  [ios + 'Utilities/Design/BrandSurface.swift', 'private struct BrandMarkTile: View'],
  [android + 'component/Branding.kt', 'private fun BrandArtworkTile('],
]) assert(!/\.background\(|\.shadow\(|\.border\(/.test(read(file).split(marker)[1]), 'Keep brand artwork free of an extra tile');
const palette = read(ios + 'Utilities/Design/SkydownAtmospherePalette.swift');
for (const [world, key] of Object.entries({home:'236FFF', music:'753CFF', video:'E46B37', shop:'E5A32A',
  intelligence:'00A9AF', administration:'6D8BA6', connection:'22C998', identity:'C45D9A'})) {
  const colors = [...palette.split(`case .${world}:`)[1].split('case .')[0].matchAll(/0x([A-F0-9]{6})/g)];
  assert.equal(colors[3]?.[1], key, `Keep expressive key light, not a grayscale redesign: ${world}`);
}
console.log('Refined brand source contract: approved transparent primary/Shop logos, paired open AI rooms/headers and retained colorful key lights. Not rendered visual acceptance.');
