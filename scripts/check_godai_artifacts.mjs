// Optional static inspection of the two Godai debug products. Never executes either app.
import {execFileSync} from 'node:child_process';
import {inventory, verifyLibraries, verifyModelAssets} from './check_godai_release.mjs';
import assert from 'node:assert/strict';
import {readFileSync, readdirSync} from 'node:fs';
import {join, resolve} from 'node:path';

const [bundlePath, apkPath, aaptPath, variant = 'qwen'] = process.argv.slice(2);
assert(['guide', 'qwen'].includes(variant));
assert(bundlePath && apkPath && aaptPath,
  'Usage: node scripts/check_godai_artifacts.mjs PATH/Godai.app PATH/Godai.apk PATH/aapt2 [qwen|guide]');
const bundle = resolve(bundlePath);
const apk = resolve(apkPath);
const aapt = resolve(aaptPath);
const run = (binary, ...args) => execFileSync(binary, args, {encoding: 'utf8', maxBuffer: 8 * 1024 * 1024});
const appId = 'de.skydown.godai';
const names = ['godai-public-works.json', 'production-package-copy.json', 'production-packages.json'];
const files = inventory(apk);
const entries = [...files.keys()];
const iosFiles = readdirSync(bundle);
const locales = ['de', 'en', 'es', 'fr', 'it', 'ja', 'nl', 'pl', 'pt', 'tr'];
assert.deepEqual(iosFiles.filter(f => f.endsWith('.json')).sort(), names);
const expected = names.map(name => 'assets/' + name);
const base = 'assets/godai-qwen/';
const hasModel = variant === 'qwen';
assert(!entries.some(path => /(?:^|\/)libmat\.so$/i.test(path)), 'Telemetry runtime bundled');
assert(!entries.some(path => /\.(?:aar|jar)$/i.test(path)), 'Do not embed dependency archives as app assets');
if (hasModel) {
  expected.push(...await verifyModelAssets(apk, files, base));
  await verifyLibraries(apk, files, '');
} else {
  assert(!entries.some(path => /(?:^|\/)libonnxruntime[^/]*\.so$/i.test(path)), 'Guide-only build contains ONNX');
  assert(!entries.some(path => /(?:^|\/)godai-qwen\/|\.onnx(?:\.gzip)?$|\/model\.sha256$/i.test(path)),
    'Unexpected model in guide-only build');
}
assert.deepEqual(entries.filter(f => f.startsWith('assets/')).sort(), expected.sort());
for (const name of names) {
  const iosJSON = readFileSync(join(bundle, name));
  const androidJSON = execFileSync('unzip', ['-p', apk, 'assets/' + name]);
  const source = new URL('../androidApp/src/main/assets/' + name, import.meta.url);
  assert(iosJSON.equals(androidJSON) && iosJSON.equals(readFileSync(source)), 'Different packaged data: ' + name);
}

const plist = JSON.parse(run('plutil', '-convert', 'json', '-o', '-', join(bundle, 'Info.plist')));
assert.equal(plist.CFBundleIdentifier, appId);
assert.equal(plist.CFBundleExecutable, 'Godai');
assert(!Object.keys(plist).some(k => /UsageDescription|UIBackgroundModes|CFBundleURLTypes/.test(k)));
assert(!iosFiles.some(name => /GoogleService|profile|PlugIns|Frameworks/.test(name)));
for (const name of iosFiles.filter(f => f === 'Godai' || f.endsWith('.dylib'))) {
  const dependencies = run('otool', '-L', join(bundle, name)).split('\n').filter(line => /^\s+/.test(line));
  for (const dep of dependencies) {
    assert(/^(\/System\/Library\/|\/usr\/lib\/|@rpath\/Godai\.debug\.dylib |@rpath\/__preview\.dylib )/.test(dep.trim()), dep);
  }
}
const resources = run(aapt, 'dump', 'resources', apk);
const translations = new Map();
for (const block of resources.split(/^\s*resource 0x[\da-f]+\s+/m)) {
  const key = block.match(/^string\/godai_local_(\w+)/)?.[1];
  if (!key) continue;
  for (const [, locale, value] of block.matchAll(/^\s*\((\w*)\) "(.+)"$/gm)) {
    translations.set((locale || 'en') + ':' + key, value);
  }
}
assert.equal(translations.size, locales.length * 32, 'Expected 32 packaged strings per language');
for (const language of locales) {
  const resource = join(bundle, language + '.lproj', 'Localizable.strings');
  const strings = JSON.parse(run('plutil', '-convert', 'json', '-o', '-', resource));
  assert.equal(Object.keys(strings).length, 32, language);
  assert(Object.keys(strings).every(key => key.startsWith('godai.local.')), language);
  for (const [key, value] of Object.entries(strings)) {
    const index = language + ':' + key.slice('godai.local.'.length);
    assert.equal(translations.get(index), value, index);
  }
}
assert.equal(run(aapt, 'dump', 'permissions', apk).trim(), 'package: ' + appId, 'Unexpected APK identity/permissions');
const tree = run(aapt, 'dump', 'xmltree', apk, '--file', 'AndroidManifest.xml');
assert(tree.includes(appId + '.GodaiActivity') && tree.includes('android.intent.category.LAUNCHER'));
assert.equal((tree.match(/E: activity /g) ?? []).length, 1);
assert.doesNotMatch(tree, /E: (?:uses-permission|receiver|service|provider|activity-alias)\b/);
assert.match(tree, /:allowBackup\([^)]*\)=false/);
assert.match(tree, /:usesCleartextTraffic\([^)]*\)=false/);
const dex = entries.filter(f => /^classes\d*\.dex$/.test(f));
assert(dex.length, 'No DEX files');
let hasGenerator = false;
for (const entry of dex) {
  const bytes = execFileSync('unzip', ['-p', apk, entry], {maxBuffer: 64 * 1024 * 1024});
  if (bytes.includes('Lai/onnxruntime/genai/Generator;')) hasGenerator = true;
  for (const pkg of ['com/google/firebase/', 'com/google/android/gms/', 'com/google/mlkit/', 'com/android/billingclient/',
    'com/microsoft/applications/events/', 'ai/onnxruntime/genai/TelemetryInitializer']) {
    assert(!bytes.includes('L' + pkg), entry + ' references ' + pkg);
  }
}
assert.equal(hasGenerator, hasModel, 'ONNX generator classes do not match the selected variant');
console.log('Godai debug: matching offline data, iOS frameworks/locales, APK manifest and DEX checks passed. No runtime tests.');
