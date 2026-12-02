import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';

// Contract inspection only; visual/device acceptance is recorded separately.
const ios = readFileSync('Skydown App/Utilities/Design/SkydownLayout.swift', 'utf8');
const android = readFileSync('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownScreenLayout.kt', 'utf8');
const names = ['screenHorizontalPadding', 'screenTopPadding', 'cardPadding', 'panelPadding',
  'heroPadding', 'cardCornerRadius', 'heroCornerRadius', 'buttonCornerRadius',
  'iconActionSurfaceSize', 'iconActionContentSize', 'compactRadius', 'tightRadius',
  'denseRadius', 'messageBubbleRadius', 'catalogCornerRadius', 'stateIconSurfaceSize', 'stateIconContentSize'];
for (const name of names) {
  const a = ios.match(new RegExp(`static let ${name}: CGFloat = (\\d+)`));
  const b = android.match(new RegExp(`val ${name} = (\\d+)\\.dp`));
  assert(a && b, `Missing design token: ${name}`);
  assert.equal(b[1], a[1], `Platform design mismatch: ${name}`);
}
console.log(`Platform design contract: ${names.length} layout tokens aligned (not a visual acceptance).`);

const iosColors = readFileSync('Skydown App/Utilities/Design/Appcolors.swift', 'utf8');
const androidColors = readFileSync('androidApp/src/main/java/com/nash/skyos/ui/theme/Color.kt', 'utf8');
const roles = {accent: 'Sky', accentMystic: 'Mystic', accentHighlight: 'Aurora', error: 'Error', success: 'Success',
  primaryBackground: 'Background', secondaryBackground: 'SurfaceVariant', cardBackground: 'Surface',
  text: 'Text', secondaryText: 'TextMuted'};
for (const [role, name] of Object.entries(roles)) {
  const body = iosColors.split(`static func ${role}(`)[1]?.split('static func ')[0];
  assert(body, `Missing iOS colour: ${role}`);
  for (const [mode, suffix] of [['light', 'Light'], ['dark', 'Dark']]) {
    const values = body.match(new RegExp(`case \\.${mode}:[\\s\\S]*?Color\\(red: (\\d+)/255, green: (\\d+)/255, blue: (\\d+)/255\\)`));
    assert(values, `Missing colour components: ${role}/${mode}`);
    const hex = values.slice(1).map(value => Number(value).toString(16).padStart(2, '0')).join('').toUpperCase();
    const target = androidColors.match(new RegExp(`val ${name}${suffix} = Color\\(0xFF([A-F0-9]{6})\\)`));
    assert.equal(target?.[1], hex, `Colour mismatch: ${role}/${mode}`);
  }
}
console.log(`Platform colour contract: ${Object.keys(roles).length * 2} light/dark roles aligned.`);
const panel = readFileSync('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownCard.kt', 'utf8');
const controls = readFileSync('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownPremiumControls.kt', 'utf8');
const swiftState = readFileSync('Skydown App/Utilities/Design/SkydownStatePanel.swift', 'utf8');
assert(panel.includes('enum class SkydownPanelAppearance { Cinematic, Quiet }') &&
  panel.includes('appearance == SkydownPanelAppearance.Quiet') && panel.includes('.copy(alpha = 1f), shape)'),
  'Android must provide a quiet opaque reading plane without replacing cinematic defaults');
assert(swiftState.includes('appearance: .quiet') &&
  controls.slice(controls.indexOf('fun SkydownPremiumStatePanel(')).includes('appearance = SkydownPanelAppearance.Quiet'),
  'State presentation uses quiet surfaces on both platforms');
const field = controls.slice(controls.indexOf('fun SkydownPremiumTextField('), controls.indexOf('fun SkydownPremiumStatePanel('));
assert(field.includes('appearance = SkydownPanelAppearance.Quiet') && field.includes('SolidColor(borderColor)') &&
  field.includes('val borderColor by animateColorAsState(activeAccent.copy(alpha = borderAlpha)') &&
  field.includes('if (reduceMotion) snap()') &&
  field.includes('labelContent == null && label.isNotBlank()') && field.includes('contentDescription = label') &&
  field.includes('supportingContent == null && !supportingText.isNullOrBlank()') && field.includes('error(supportingText)'),
  'Shared input keeps readable focus/error contours and native validation semantics');
console.log('Reading-plane source contract aligned; not screenreader/contrast or whole-app visual acceptance.');
