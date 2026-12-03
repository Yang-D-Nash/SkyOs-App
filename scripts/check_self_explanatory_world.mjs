// Static contracts only: no native rendering, behavior tests, accounts, network or paid activation.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/';
const kotlin = android + 'java/com/nash/skyos/ui/';
const appleIdentity = read(ios + 'Utilities/Design/SkydownWorldIdentity.swift');
const googleIdentity = read(kotlin + 'component/SkydownWorldIdentity.kt');
for (const token of ['symbolSize', 'symbolSlot', 'horizonHeight']) {
  const apple = Number(appleIdentity.match(new RegExp(`let ${token}: CGFloat = ([\\d.]+)`))?.[1]);
  const google = Number(googleIdentity.match(new RegExp(`val ${token} = ([\\d.]+)f`))?.[1]);
  assert(Number.isFinite(apple) && apple === google, `World identity token: ${token}`);
}
for (const world of ['home', 'music', 'video', 'shop', 'intelligence', 'administration', 'connection', 'identity']) {
  assert(appleIdentity.includes(`case .${world}: return`));
  assert(googleIdentity.includes(`SkydownAtmosphereWorld.${world[0].toUpperCase() + world.slice(1)} ->`));
}
// Design 2026-12-03 ("clean, not prototype"): the room rule is a static neutral hairline on both platforms;
// editorial entries get the longer, brighter rule, workspaces a quieter one. No colour gradient, no Lottie.
assert(appleIdentity.includes('if role == .editorial') &&
  googleIdentity.includes('role == SkydownWorldHeaderRole.Editorial'),
  'Editorial and workspace headers keep distinct room rules');
for (const source of [appleIdentity, googleIdentity])
  assert(!/LottieAccent|LottieCue|LinearGradient\(colors: \[key|horizontalGradient\(listOf\(key/.test(source),
    'Room rule stays a static neutral hairline, not an animated or brand-gradient stroke');
for (const source of [appleIdentity, googleIdentity]) {
  assert(!/https?:|URLSession|Firebase|Firestore|Timer|Task\.sleep|delay\(|repeatForever|infiniteRepeatable/.test(source),
    'Wayfinding is local decoration, not IO, a loop or a startup delay');
  assert(!/\.pending|Cue.Pending|\.confirmation|Cue.Confirmation/.test(source),
    'A room identifier cannot manufacture activity or success');
}
const appleHeader = read(ios + 'Utilities/Design/SkydownWorldSectionHeader.swift');
const googleHeader = read(kotlin + 'component/SkydownWorldSectionHeader.kt');
assert(appleHeader.includes('world.orientationSymbol') && googleHeader.includes('world.orientationSymbol'));
assert(appleHeader.includes('Text(section)') && googleHeader.includes('Text(section,'), 'Icons do not replace readable orientation');
assert(appleHeader.includes('.accessibilityHidden(true)') && googleHeader.includes('contentDescription = null'));
const appleLaunch = JSON.parse(read(ios + 'Assets.xcassets/SkydownLaunchBackground.colorset/Contents.json'));
const hex = color => ['red', 'green', 'blue'].map(key => color.color.components[key].slice(2)).join('').toUpperCase();
assert.equal(hex(appleLaunch.colors[0]), 'E8EAF0');
assert.equal(hex(appleLaunch.colors[1]), '0C1119');
for (const [qualifier, value] of [['values', 'E8EAF0'], ['values-night', '0C1119']]) {
  assert(read(android + `res/${qualifier}/colors.xml`).includes(`name="skydown_launch_background">#${value}</color>`));
}
assert(read('SkydownApp-Info.plist').includes('<string>SkydownLaunchBackground</string>'));
assert(read(android + 'res/values/themes.xml').includes('parent="Theme.Skydown.Base"'));
assert(read(android + 'res/values-v31/themes.xml').includes('android:windowSplashScreenBackground'));
const arrival = [read(ios + 'Views/SkydownLaunchArrivalView.swift'), read(kotlin + 'component/LaunchArrivalScreen.kt')];
for (const source of arrival) {
  assert(source.includes('onOpenHome') && source.includes('onOpenMusic') && source.includes('onOpenVideography') &&
    source.includes('onOpenShop') && source.includes('onReplayIntro'), 'All actual entry actions remain reachable');
  assert(!/Task\.sleep|delay\(|Timer|infiniteRepeatable|repeatForever|httpsCallable|URLSession/.test(source));
  assert(!/lineLimit|maxLines|minimumScaleFactor|TextOverflow/.test(source), 'Arrival labels reflow instead of shrinking');
}
assert(arrival[0].includes('typeSize') && arrival[0].includes('horizontalDestinations') &&
  arrival[1].includes('fontScale') && arrival[1].includes('compact'), 'Both arrivals adapt to width and text size');
const intro = read(ios + 'Views/LaunchScreenView.swift');
assert(intro.includes('showIntroUnavailable = true') && intro.includes('launch.intro.unavailable.message'),
  'An unavailable optional intro explains the failure instead of silently doing nothing');
assert(intro.includes('introOwnership.$interruptedAttempt') && intro.includes('self.player === player') &&
  intro.includes('attempt == introOwnership.currentAttempt'), 'Intro interruptions are bound to the current native attempt');
const googleIntro = read(kotlin + 'screen/IntroScreen.kt');
assert(googleIntro.includes('if (currentIntroSource() && !hasFinished)') &&
  googleIntro.includes('OneShotMediaPlaybackLifecycle(player, uri, currentIntroSource, finishOnce)') &&
  googleIntro.includes('ON_PAUSE) { finishOnce() }'), 'An interrupted optional intro returns instead of leaving an inert player');
const capture = [read(ios + 'Views/Home/HomeCaptureShortcuts.swift'), read(kotlin + 'screen/HomeCaptureShortcuts.kt')];
for (const source of capture) {
  assert(!/lineLimit|maxLines|minimumScaleFactor|TextOverflow/.test(source), 'Capture labels stay readable');
  assert(source.includes('compact') && source.includes('320'), 'Capture layout retains a narrow-width fallback');
}
const admin = read(ios + 'Views/Settings/SettingsAdminWorkspaceNavigation.swift');
const sections = [
  ['payments', 'payments', 'Zahlungen'], ['users', 'users', 'User'], ['artists', 'artists', 'Artists'],
  ['headers', 'headers', 'Header'], ['commerce', 'commerce', 'Versand'], ['visuals', 'visuals', 'Visuals'],
  ['automation', 'automation', 'Automation'], ['aiPrompts', 'ai_prompts', 'KI Prompts'],
  ['membershipOps', 'membership', 'Membership Ops'],
];
assert(admin.includes('var displayTitle: String') && admin.includes('var id: String { rawValue }'));
assert(!admin.includes('Text(section.rawValue)'), 'Display copy is not the persisted route identity');
for (const [key, , raw] of sections) assert(admin.includes(`case ${key} = "${raw}"`), `Stable saved route: ${key}`);
const xml = value => value.replaceAll('&amp;', '&').replaceAll('&lt;', '<').replaceAll('&gt;', '>');
for (const lang of ['de', 'en']) {
  const apple = read(ios + `${lang}.lproj/Localizable.strings`);
  const google = read(android + `res/${lang === 'de' ? 'values-de' : 'values'}/strings.xml`);
  const appleValue = key => {
    const escaped = key.replaceAll('.', '\\.');
    const matches = [...apple.matchAll(new RegExp(`^"${escaped}" = "([^"\\n]*)";`, 'gm'))];
    assert.equal(matches.length, 1, `Exactly one ${lang} copy entry: ${key}`);
    return matches[0][1];
  };
  const googleValue = key => {
    const matches = [...google.matchAll(new RegExp(`<string name="${key}">([^<]*)</string>`, 'g'))];
    assert.equal(matches.length, 1, `Exactly one ${lang} Android entry: ${key}`);
    return xml(matches[0][1]);
  };
  for (const [key, androidKey] of sections) for (const field of ['title', 'subtitle']) {
    assert.equal(appleValue(`settings.admin.workspace.${key}.${field}`),
      googleValue(`settings_admin_ws_${androidKey}_${field}`), `Admin copy parity: ${key}/${field}/${lang}`);
  }
  for (const key of ['home.destination.film.detail', 'home.destination.shop.detail', 'home.destination.studio.detail',
    'home.capture.reminder.detail', 'home.capture.task.detail', 'home.capture.note.detail',
    'ai.hub.mode.core_ai', 'ai.hub.mode.core_ai.subtitle', 'ai.hub.mode.agent.subtitle']) {
    assert.equal(appleValue(key), googleValue(key.replaceAll('.', '_')), `Guidance copy parity: ${key}/${lang}`);
  }
  appleValue('launch.intro.unavailable.title'); appleValue('launch.intro.unavailable.message');
}
console.log('Self-explanatory world source contract: native launch colors, 8 room identities, finite entry cues, responsive actions, stable admin routes and paired DE/EN copy. Not visual/device/performance acceptance.');
