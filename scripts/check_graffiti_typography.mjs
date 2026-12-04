// Graffiti typography contract (iOS + Android). Source checks only: no rendered layout, contrast or device proof.
import assert from 'node:assert/strict';
import {existsSync, readFileSync, readdirSync, statSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {join} from 'node:path';

const root = new URL('../', import.meta.url).pathname;
const read = p => readFileSync(join(root, p), 'utf8');
const hash = p => createHash('sha256').update(readFileSync(join(root, p))).digest('hex');
const walk = (dir, ext) => readdirSync(join(root, dir)).flatMap(name => {
  const rel = `${dir}/${name}`;
  return statSync(join(root, rel)).isDirectory() ? walk(rel, ext) : rel.endsWith(ext) ? [rel] : [];
});

const ios = 'Skydown App/';
const android = 'androidApp/src/main/';
const theme = `${android}java/com/nash/skyos/ui/theme/`;

// 1. Same google/fonts files and licence texts on both platforms, lowercase_with_underscores.
const fonts = ['sedgwick_ave_display_regular', 'rubik_spray_paint_regular', 'caveat_brush_regular',
  'permanent_marker_regular', 'inter_regular', 'inter_medium', 'inter_semibold'];
for (const font of fonts) {
  const a = `${android}res/font/${font}.ttf`, i = `${ios}Resources/Fonts/${font}.ttf`;
  assert(existsSync(join(root, a)) && existsSync(join(root, i)), `Bundle ${font}.ttf on both platforms`);
  assert.equal(hash(a), hash(i), `${font}.ttf is the identical file on iOS and Android`);
}
const licences = ['sedgwick_ave_display', 'rubik_spray_paint', 'caveat_brush', 'permanent_marker', 'inter'];
for (const licence of licences) {
  const a = `${android}res/raw/license_${licence}.txt`, i = `${ios}Resources/Licenses/license_${licence}.txt`;
  assert.equal(hash(a), hash(i), `license_${licence}.txt is shipped identically on both platforms`);
  assert(/License/.test(read(a)), `license_${licence}.txt carries the licence text`);
}

// 2. Material mapping (Android) and slot mapping (iOS).
const type = read(`${theme}Type.kt`);
const slot = (name, family) => new RegExp(`${name} = displayStyle\\(SkydownFonts\\.${family},`).test(type);
for (const s of ['displayLarge', 'displayMedium', 'displaySmall', 'headlineLarge']) assert(slot(s, 'display'), `${s} → Sedgwick`);
for (const s of ['headlineMedium', 'headlineSmall', 'titleLarge']) assert(slot(s, 'brush'), `${s} → Caveat Brush`);
for (const s of ['titleMedium', 'titleSmall', 'bodyLarge', 'bodyMedium', 'bodySmall', 'labelLarge', 'labelMedium', 'labelSmall'])
  assert(new RegExp(`${s} = interStyle\\(`).test(type), `${s} → Inter`);
assert(/val spray: TextStyle = displayStyle\(\s*SkydownFonts\.spray/.test(type) &&
  /val marker: TextStyle = displayStyle\(\s*SkydownFonts\.marker/.test(type), 'AppTextStyles.spray / .marker exist');
assert(!type.includes('FontFamily.Default') && !type.includes('R.font.'), 'Type.kt uses SkydownFonts only (Inter replaces the platform default)');
assert(type.includes('fontSynthesis = FontSynthesis.None'), 'Single-weight display faces are never faux-bolded');

const swiftStyles = read(`${ios}Utilities/Design/AppTextStyles.swift`);
const swiftSlot = (name, face) => new RegExp(`case \\.${name}: return Spec\\(face: SkydownFonts\\.${face},`).test(swiftStyles);
for (const s of ['displayLarge', 'displayMedium', 'displaySmall', 'headlineLarge']) assert(swiftSlot(s, 'display'), `iOS ${s} → Sedgwick`);
for (const s of ['headlineMedium', 'headlineSmall', 'titleLarge']) assert(swiftSlot(s, 'brush'), `iOS ${s} → Caveat Brush`);
for (const s of ['titleMedium', 'titleSmall', 'bodyLarge', 'bodyMedium', 'bodySmall', 'labelLarge', 'labelMedium', 'labelSmall'])
  assert(new RegExp(`case \\.${s}: return Spec\\(face: SkydownFonts\\.inter`).test(swiftStyles), `iOS ${s} → Inter`);
assert(swiftSlot('spray', 'spray') && swiftSlot('marker', 'marker'), 'iOS AppTextStyles.spray / .marker exist');

// 3. Floors and display line height: ≥ 24 (spray ≥ 30), 1.1–1.2.
const floor = family => family === 'spray' ? 30 : 24;
for (const m of type.matchAll(/displayStyle\(\s*SkydownFonts\.(\w+), size = ([\d.]+)f, lineHeightFactor = ([\d.]+)f/g)) {
  const [, family, size, factor] = m;
  assert(Number(size) >= floor(family), `Android ${family} at ${size} sp is below its floor`);
  assert(Number(factor) >= 1.1 && Number(factor) <= 1.2, `Android ${family} line height ${factor} outside 1.1–1.2`);
}
// iOS display faces scale with .largeTitle; at the smallest Dynamic Type size largeTitle is 31/34 of its default.
const xSmall = 31 / 34;
for (const m of swiftStyles.matchAll(/Spec\(face: SkydownFonts\.(display|brush|spray|marker), size: ([\d.]+), relativeTo: \.(\w+), lineHeight: ([\d.]+)/g)) {
  const [, face, size, relativeTo, lineHeight] = m;
  assert.equal(relativeTo, 'largeTitle', `iOS ${face} scales with .largeTitle`);
  assert(Number(size) * xSmall >= floor(face), `iOS ${face} at ${size} pt falls below ${floor(face)} pt at xSmall Dynamic Type`);
  assert(Number(lineHeight) >= 1.1 && Number(lineHeight) <= 1.2, `iOS ${face} line height ${lineHeight} outside 1.1–1.2`);
}
const appTypography = read(`${ios}Utilities/Design/AppTypography.swift`);
for (const [role, size] of [['heroTitle', 38], ['cinemaSignature', 52]])
  assert(appTypography.includes(`brushFont(size: ${size}, relativeTo: .largeTitle)`) && size * xSmall >= 30, `${role} stays ≥ 30 pt`);
assert(appTypography.includes('displayFont(size: 31, relativeTo: .largeTitle') && 31 * xSmall >= 24, 'sectionTitle stays ≥ 24 pt');
assert(appTypography.includes('Font.inter(size: size, weight: weight.swiftUIWeight, relativeTo: textStyle)') &&
  !appTypography.includes('Font.system(textStyle'), 'iOS interface roles are Inter and follow Dynamic Type');
assert(read(`${ios}SkydownApp.swift`).includes('.font(.inter(.body))'), 'Inter is the default face at the app root');

// 4. One place to swap faces; no direct font resources on Android screens.
for (const file of walk(`${android}java`, '.kt').filter(f => !f.startsWith(theme)))
  assert(!read(file).includes('R.font.'), `${file}: load faces through SkydownFonts, not R.font`);

// 5. Call sites: display styles wrap (no single-line clipping) and never carry prices or errors.
const androidDisplay = {
  display: /typography\.(displayLarge|displayMedium|displaySmall|headlineLarge)\b|SkydownSectionTitleTextStyle|SkydownCinemaEditorialTextStyle|ChapterTitleStyle|SkydownFonts\.display/,
  brush: /typography\.(headlineMedium|headlineSmall|titleLarge)\b|SkydownAccentTitleTextStyle/,
  spray: /SkydownHeroTitleTextStyle|SkydownCompactHeroTitleTextStyle|AppTextStyles\.spray/,
  marker: /AppTextStyles\.marker/,
};
const anyAndroidDisplay = new RegExp(Object.values(androidDisplay).map(r => r.source).join('|'));
const textCalls = code => {
  const calls = [];
  for (let i = code.indexOf('Text('); i >= 0; i = code.indexOf('Text(', i + 5)) {
    if (/\w/.test(code[i - 1] ?? '')) continue;
    let depth = 0, j = i + 4;
    for (; j < code.length; j++) {
      if (code[j] === '(') depth++;
      else if (code[j] === ')' && --depth === 0) break;
    }
    calls.push(code.slice(i, j + 1));
  }
  return calls;
};
const uiFiles = walk(`${android}java/com/nash/skyos/ui`, '.kt').filter(f => !f.startsWith(theme));
for (const file of uiFiles) {
  const code = read(file);
  for (const call of textCalls(code).filter(c => anyAndroidDisplay.test(c))) {
    assert(!/maxLines = 1\b/.test(call) && !/TextOverflow\.Ellipsis/.test(call),
      `${file}: display text must wrap at 200 % instead of clipping\n${call.slice(0, 160)}`);
    assert(!/formatEuro|price|Price|amount|errorMessage|\.error\b/.test(call.split('style')[0]),
      `${file}: prices, amounts and errors use Inter\n${call.slice(0, 160)}`);
  }
}

// 6. Screen budget (file-level approximation): at most two display faces per file.
const budget = (file, code, faces) => {
  const used = Object.entries(faces).filter(([, r]) => r.test(code)).map(([k]) => k);
  assert(used.length <= 2, `${file} mixes ${used.join(' + ')}: at most two display faces per screen`);
};
for (const file of uiFiles) budget(file, read(file), androidDisplay);
const iosDisplay = {
  display: /AppTypography\.(sectionTitle|cinemaEditorialTitle|cinemaEntryTitle)|AppTextStyles\.(displayLarge|displayMedium|displaySmall|headlineLarge)|appTextStyle\(\.(displayLarge|displayMedium|displaySmall|headlineLarge)\)/,
  brush: /AppTextStyles\.(headlineMedium|headlineSmall|titleLarge)|appTextStyle\(\.(headlineMedium|headlineSmall|titleLarge)\)/,
  spray: /AppTypography\.(heroTitle|cinemaSignature)|AppTextStyles\.spray|appTextStyle\(\.spray\)/,
  marker: /AppTextStyles\.marker|appTextStyle\(\.marker\)/,
};
const iosExempt = new Set(['AppTextStyles.swift', 'AppTypography.swift', 'TypographyPreview.swift']);
const iosFiles = walk(ios.slice(0, -1), '.swift').filter(f => !iosExempt.has(f.split('/').pop()));
for (const file of iosFiles) budget(file, read(file), iosDisplay);

// 7. iOS: semantic system text styles are Inter (symbols keep SF; DirectChat views follow once their session lands).
const semantic = /\.font\(\.(largeTitle|title3|title2|title|headline|subheadline|body|callout|footnote|caption2|caption)\b/;
let pendingDirectChat = 0;
for (const file of iosFiles) {
  const lines = read(file).split('\n');
  lines.forEach((line, index) => {
    if (!semantic.test(line)) return;
    let head = index;
    while (head > 0 && lines[head].trimStart().startsWith('.')) head--;
    const receiver = line.trimStart().startsWith('.') ? lines[head] : line.slice(0, line.indexOf('.font('));
    if (receiver.includes('Image(systemName') && !receiver.includes('Text(')) return;
    if (file.split('/').pop().startsWith('DirectChat')) { pendingDirectChat++; return; }
    assert.fail(`${file}:${index + 1} uses a system text style; use .inter(...) or AppTypography`);
  });
}

// 8. Licence screen reachable from Settings, preview with all styles.
const kotlinFonts = read(`${theme}SkydownFonts.kt`);
const swiftFonts = read(`${ios}Utilities/Design/SkydownFonts.swift`);
for (const licence of licences) {
  assert(kotlinFonts.includes(`R.raw.license_${licence}`) && swiftFonts.includes(`"license_${licence}"`), `${licence} listed in the licence screen`);
}
assert(read(`${android}java/com/nash/skyos/ui/screen/SettingsScreen.kt`).includes('OpenSourceLicensesSheet(') &&
  read(`${ios}Views/Settings/SettingsView.swift`).includes('OpenSourceLicensesView()'), 'Settings opens the open-source licences');
const kPreview = read('androidApp/src/debug/java/com/nash/skyos/ui/theme/TypographyPreview.kt');
const sPreview = read(`${ios}Utilities/Design/TypographyPreview.swift`);
assert(kPreview.includes('AppTextStyles.spray') && kPreview.includes('AppTextStyles.marker') &&
  (kPreview.match(/@Preview\(/g) ?? []).length === 4 && kPreview.includes('fontScale = 2f') && kPreview.includes('UI_MODE_NIGHT_YES'),
  'Android TypographyPreview: all styles, light/dark × 1.0/2.0');
assert(sPreview.includes('AppTextStyle.allCases') && (sPreview.match(/#Preview\(/g) ?? []).length === 4 &&
  sPreview.includes('.accessibility2') && sPreview.includes('.dark'), 'iOS TypographyPreview: all styles, light/dark × 1.0/≈2.0');

console.log(`Graffiti typography contract: identical google/fonts files + licences, slot mapping, floors, wrap rules, ` +
  `two-face budget per file, Inter default. ${pendingDirectChat} DirectChat system-style uses left for the chat session. ` +
  'Not rendered, contrast or device acceptance.');
