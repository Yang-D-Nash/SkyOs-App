import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';

// Contract inspection only; visual/device acceptance is recorded separately.
const ios = readFileSync('Skydown App/Utilities/Design/SkydownLayout.swift', 'utf8');
const android = readFileSync('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownScreenLayout.kt', 'utf8');
const names = ['screenHorizontalPadding', 'screenTopPadding', 'cardPadding', 'panelPadding',
  'heroPadding', 'cardCornerRadius', 'heroCornerRadius', 'buttonCornerRadius',
  'iconActionSurfaceSize', 'iconActionContentSize', 'compactRadius', 'tightRadius',
  'denseRadius', 'messageBubbleRadius', 'catalogCornerRadius'];
for (const name of names) {
  const a = ios.match(new RegExp(`static let ${name}: CGFloat = (\\d+)`));
  const b = android.match(new RegExp(`val ${name} = (\\d+)\\.dp`));
  assert(a && b, `Missing design token: ${name}`);
  assert.equal(b[1], a[1], `Platform design mismatch: ${name}`);
}
console.log(`Platform design contract: ${names.length} layout tokens aligned (not a visual acceptance).`);

const iosColors = readFileSync('Skydown App/Utilities/Design/Appcolors.swift', 'utf8');
const androidColors = readFileSync('androidApp/src/main/java/com/nash/skyos/ui/theme/Color.kt', 'utf8');
const roles = {accent: 'Sky', accentMystic: 'Mystic', accentHighlight: 'Aurora', error: 'Error',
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
console.log('Platform colour contract: 18 light/dark roles aligned.');
