// Static palette/source inspection only: no rendered screenshots, device tests or SDK calls.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swift = read('Skydown App/Utilities/Design/SkydownAtmospherePalette.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownAtmospherePalette.kt');
const worlds = ['home', 'music', 'video', 'shop', 'intelligence', 'administration', 'connection', 'identity'];
const all = new Set();
for (const world of worlds) {
  const name = world[0].toUpperCase() + world.slice(1);
  const block = swift.split(`case .${world}:`)[1]?.split('case .')[0];
  const counterpart = kotlin.split(`SkydownAtmosphereWorld.${name} -> if (isDark)`)[1]?.split('SkydownAtmosphereWorld.')[0];
  const colors = [...(block ?? '').matchAll(/0x([A-F0-9]{6})/g)].map(match => match[1]);
  const androidColors = [...(counterpart ?? '').matchAll(/0xFF([A-F0-9]{6})/g)].map(match => match[1]);
  assert.equal(colors.length, 10, `Missing five-plane dark/light room palette: ${world}`);
  assert.deepEqual(androidColors, colors, `Room palette differs: ${world}`);
  all.add(colors.join(','));
  const geometry = swift.split(`case .${world}: return .init(`)[1]?.split(')')[0]?.match(/[\d.]+/g)?.map(Number);
  const androidGeometry = kotlin.split(`SkydownAtmosphereWorld.${name} -> SkydownAtmosphereGeometry(`)[1]?.split('\n')[0]?.match(/\.\d+|\d+\.\d+/g)?.map(Number);
  assert(geometry?.length === 7 && androidGeometry?.length === 6, `Missing room geometry: ${world}`);
  assert.deepEqual(geometry.slice(0, 6), androidGeometry, `Room geometry differs: ${world}`);
  const horizon = Number(kotlin.match(new RegExp(`${name}\\(Color\\(0xFF[A-F0-9]{6}\\), ([\\d.]+)f\\)`))?.[1]);
  assert.equal(geometry[6], horizon, `Room horizon differs: ${world}`);
}
assert.equal(all.size, worlds.length, 'Room identities must remain distinct');
for (const name of ['darkKeyAlpha', 'lightKeyAlpha', 'darkRimAlpha', 'lightRimAlpha',
  'darkArchitectureAlpha', 'lightArchitectureAlpha', 'darkHorizonAlpha', 'lightHorizonAlpha',
  'darkForegroundAlpha', 'lightForegroundAlpha', 'horizonBandFraction', 'darkPerspectiveAlpha', 'lightPerspectiveAlpha']) {
  const apple = Number(swift.match(new RegExp(`static let ${name}(?::[^=\\n]+)? = ([\\d.]+)`))?.[1]);
  const android = Number(kotlin.match(new RegExp(`const val ${name} = ([\\d.]+)`))?.[1]);
  assert(Number.isFinite(apple) && apple >= 0 && apple <= 1 && apple === android, `Lighting strength mismatch: ${name}`);
}
const colors = read('androidApp/src/main/java/com/nash/skyos/ui/theme/Color.kt');
const hex = name => {
  const value = colors.match(new RegExp(`val ${name} = Color\\(0xFF([A-F0-9]{6})\\)`))?.[1];
  assert(value, `Missing base color ${name}`);
  return value.match(/../g).map(channel => parseInt(channel, 16) / 255);
};
const luminance = rgb => rgb.map(value => value <= .04045 ? value / 12.92 : ((value + .055) / 1.055) ** 2.4)
  .reduce((sum, value, index) => sum + value * [.2126, .7152, .0722][index], 0);
const ratio = (a, b) => (Math.max(luminance(a), luminance(b)) + .05) / (Math.min(luminance(a), luminance(b)) + .05);
let pairs = 0;
for (const mode of ['Light', 'Dark']) {
  for (const foreground of ['Text', 'TextMuted', 'Sky', 'Mystic', 'Aurora']) {
    for (const background of ['Background', 'Surface', 'SurfaceVariant']) {
      assert(ratio(hex(foreground + mode), hex(background + mode)) >= 4.5,
        `Opaque reading-plane contrast below 4.5: ${foreground}/${background}/${mode}`);
      pairs++;
    }
  }
}
const swiftBackground = read('Skydown App/Utilities/Design/AtmosphericBackground.swift');
const androidBackground = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownAtmosphereBackground.kt');
for (const source of [swift, kotlin, swiftBackground, androidBackground]) {
  assert(!/repeatForever|infiniteRepeatable|TimelineView|Timer\.|URLSession|Firebase|httpsCallable/.test(source),
    'World decoration must not add persistent animation or IO');
  assert(source.split('\n').length <= 240, 'Spatial leaves must stay bounded');
}
assert(swiftBackground.includes('accessibilityReduceMotion') && swiftBackground.includes('accessibilityReduceTransparency') &&
  swiftBackground.includes('colorSchemeContrast'), 'Missing native accessibility fallback');
assert(androidBackground.includes('rememberSkydownReduceMotion'), 'Missing Compose motion fallback');
assert(swiftBackground.includes('.allowsHitTesting(false)') && androidBackground.includes('.drawWithCache'),
  'Decorative worlds must not intercept taps or allocate a new renderer');
for (const [file, world] of [
  ['Skydown App/Views/AI/AIView.swift', 'intelligence'],
  ['Skydown App/Views/AI/AgentView.swift', 'intelligence'],
  ['Skydown App/Views/Music/ZweizweiTabView.swift', 'music'],
  ['Skydown App/Views/Settings/SettingsView.swift', 'administration'],
  ['Skydown App/Views/Settings/OwnerHubView.swift', 'administration'],
  ['Skydown App/Views/Chat/DirectChatView.swift', 'connection'],
  ['Skydown App/Views/Profile/ProfileView.swift', 'identity'],
  ['Skydown App/Views/Chat/SupportRequestDraftForm.swift', 'connection'],
]) {
  assert(read(file).includes(`world: .${world}`), `Expected explicit room not hidden by generic background: ${file}`);
}
for (const [file, world] of [
  ['androidApp/src/main/java/com/nash/skyos/ui/screen/DirectChatScreen.kt', 'Connection'],
  ['androidApp/src/main/java/com/nash/skyos/ui/screen/ProfileScreen.kt', 'Identity'],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/SupportRequestComposerDialog.kt', 'Connection'],
]) assert(read(file).includes(`world = SkydownAtmosphereWorld.${world}`), `Missing Android room: ${file}`);
assert(read('Skydown App/Views/Chat/SupportRequestsView.swift').includes('queue || assigned ? .administration : .connection'),
  'Support must separate customer and operator rooms');
assert(read('androidApp/src/main/java/com/nash/skyos/ui/screen/SupportChatScreen.kt')
  .includes('mode == "listMine") SkydownAtmosphereWorld.Connection else SkydownAtmosphereWorld.Administration'),
  'Android support must separate customer and operator rooms');
const appleHero = read('Skydown App/Utilities/Design/BrandSurface.swift');
const androidHero = read('androidApp/src/main/java/com/nash/skyos/ui/component/Branding.kt');
assert(appleHero.includes('let sceneKey = world?.palette') && androidHero.includes('val sceneKey = world?.palette'), 'Hero must accept decorative room lighting');
assert(!androidHero.includes('maxLines = if (cinematic) Int.MAX_VALUE else 2'), 'Editorial titles must wrap like iOS, not silently truncate');
assert(!androidHero.includes('maxLines = if (cinematic) Int.MAX_VALUE else if (autoCompactDensity) 1 else 2'), 'Hero descriptions must remain readable on compact devices');
assert(androidHero.includes('modifier = Modifier.semantics { heading() }'), 'Editorial title needs native heading semantics');
assert(appleHero.includes('if isCompactHero, let mark = marks.first') && androidHero.includes('if (autoCompactDensity) marks.firstOrNull()'), 'Compact hero must keep a fitted brand mark');
console.log(`Spatial source contract: ${worlds.length} room palettes, geometry and 13 lighting tokens aligned; ${pairs} opaque base text/accent pairs >=4.5. Not rendered contrast, accessibility or performance acceptance.`);
