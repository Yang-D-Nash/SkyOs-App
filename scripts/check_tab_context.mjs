// Source contracts only: not native navigation, screen-reader, pixel-parity or frame-time acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const swift = read('Skydown App/Views/MainTabView.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/ui/SkydownApp.kt');
assert(swift.includes('TabView(selection: selectedTabBinding)'), 'Keep native iOS tab ownership');
assert(/SkydownAtmosphereBackdrop\(colorScheme: currentScheme, world: atmosphereWorld\)\s*\.animation\(accessibilityReduceMotion \? nil : SkydownMotion.tabContextTransition,\s*value: atmosphereWorld\)/.test(swift),
  'Tab context animation must stay on the atmosphere, with a no-motion option');
assert(!swift.includes('.id(atmosphereWorld)'), 'Lighting must not recreate the navigation subtree');
assert(kotlin.includes('.selectableGroup()') && kotlin.includes('role = Role.Tab') &&
  kotlin.includes('selected = selected') && kotlin.includes('onClick = { onDestinationClick(destination) }'),
  'Android must expose selected tabs without adding a second navigation handler');
assert(kotlin.includes('targetValue = if (selected) 1f else 0f') &&
  kotlin.includes('animationSpec = dockIconMotion') && kotlin.includes('color = Color.White.copy(alpha = selectedBorderAlpha)'),
  'Selection fill and outline must settle rather than abruptly vanish');
assert(kotlin.includes('val dockIconMotion: FiniteAnimationSpec<Float> = if (reduceMotion)') &&
  kotlin.includes('snap()'), 'Reduced motion must retain an immediate selection state');
console.log('Tab context: atmosphere-scoped iOS motion, semantic Android tabs and finite selection feedback. Not device acceptance.');
