// Source/asset inspection only. Does not execute native players or establish visual/performance parity.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
const read = p => readFileSync(new URL('../' + p, import.meta.url), 'utf8');
const bytes = p => readFileSync(new URL('../' + p, import.meta.url));
const hash = value => createHash('sha256').update(value).digest('hex');
const manifest = JSON.parse(read('tools/motion/rive-home/asset-manifest.json'));
const source = read('tools/motion/rive-home/scene.rml');
const appleAsset = bytes('Skydown App/Resources/Motion/skydown_home_world.riv');
assert.deepEqual(appleAsset, bytes('androidApp/src/main/res/raw/skydown_home_world.riv'));
assert.equal(appleAsset.subarray(0, 4).toString(), 'RIVE');
assert.equal(appleAsset.length, manifest.assetBytes); assert(appleAsset.length < 16384);
assert.equal(hash(source), manifest.sourceSha256); assert.equal(hash(appleAsset), manifest.assetSha256);
assert(!/ScriptAsset|OpenUrlEvent|AudioAsset|FontAsset|ImageAsset|https?:|loopValue=/.test(source));
assert.equal((source.match(/<ViewModelPropertyBoolean /g) || []).length, 3);
assert.equal((source.match(/<Shape /g) || []).length, 6);
assert.equal((source.match(/<LinearAnimation /g) || []).length, 6);
assert(source.includes('clip="true"') && source.includes('name="LightWorld"'));
for (const property of manifest.booleanProperties) assert(source.includes(`name="${property}"`));
const ios = 'Skydown App/', kotlin = 'androidApp/src/';
const applePolicy = read(ios + 'Utilities/Design/SkydownHomeRivePolicy.swift');
assert(applePolicy.includes('#if DEBUG') && applePolicy.includes('static let enabled = false'));
for (const gate of ['assetAvailable', 'visible', 'foreground', 'reduceMotion', 'lowPower']) assert(applePolicy.includes(gate));
const appleHost = read(ios + 'Views/Home/HomeRiveLightWorld.swift');
assert(appleHost.includes('.paused(!policy.canRun)') && appleHost.includes('.frameRate(.fps(30))') &&
  appleHost.includes('.semantics(.off)') && appleHost.includes('.allowsHitTesting(false)') &&
  appleHost.includes('.accessibilityHidden(true)') && appleHost.includes('intersectsViewport') &&
  appleHost.includes('.clipped()') && appleHost.includes('guard !Task.isCancelled else { return }'));
const appleStore = read(ios + 'Services/Motion/HomeRiveLightWorldStore.swift');
assert(appleStore.includes('Bundle.main.url(forResource: assetName') && appleStore.includes('.local(Self.assetName, .main)') &&
  appleStore.includes('checkCurrent(attempt)') && appleStore.includes('applyLatestInputs()') && appleStore.includes('applied?.pressed'));
assert(!/https?:|URLSession|source:\s*\.url\(|Firebase|Timer|Task\.sleep|repeatForever/.test(appleStore + appleHost));
const appleBackdrop = read(ios + 'Views/Home/HomeCinemaBackdrop.swift');
assert(appleBackdrop.indexOf('HomeRiveLightWorld()') < appleBackdrop.indexOf('LinearGradient(stops:'), 'Text protection stays above the decorative world');
const debugHost = read(kotlin + 'debug/java/com/nash/skyos/ui/screen/HomeRiveLightWorld.kt');
const content = read(kotlin + 'debug/java/com/nash/skyos/ui/screen/HomeRiveContent.kt');
const release = read(kotlin + 'release/java/com/nash/skyos/ui/screen/HomeRiveLightWorld.kt');
const policy = read(kotlin + 'main/java/com/nash/skyos/ui/model/HomeRiveMotionPolicy.kt');
const androidBackdrop = read(kotlin + 'main/java/com/nash/skyos/ui/screen/HomeCinemaBackdrop.kt');
assert(androidBackdrop.indexOf('lightWorld()') < androidBackdrop.indexOf('Brush.verticalGradient('),
  'Android also keeps its native text scrim above the decorative world');
assert(debugHost.includes('HomeRivePilotEnabled = true') && release.includes('HomeRivePilotEnabled = false'));
assert(!/app\.rive|RiveRuntime|HomeRiveContent/.test(release), 'Release no-op cannot reference the optional native runtime');
for (const gate of ['visible', 'foreground', 'reduceMotion', 'lowPower']) assert(policy.includes(gate));
assert(debugHost.includes('contentMounted || decision.canInitialize') && debugHost.includes('clearAndSetSemantics {}') && debugHost.includes('.clipToBounds()'));
for (const part of ['R.raw.skydown_home_world', 'playing = inputs.active', 'autoPoll = inputs.active',
  'RivePointerInputMode.PassThrough', 'RiveSemanticsMode.Off', 'RiveFocusMode.Off', 'RiveFrameRate.Capped(30f)', 'inputs.changesSince(lastInputs)']) assert(content.includes(part));
assert(!/https?:|httpsCallable|URLSession|Timer|delay\(|infiniteRepeatable|pointerInput\(/.test(content + debugHost));
const gradle = read('androidApp/build.gradle.kts');
assert(gradle.includes('debugImplementation("app.rive:rive-android:11.16.0")'));
assert(!/^\s*(implementation|releaseImplementation)\("app.rive:/m.test(gradle));
assert(read('Skydown App.xcodeproj/project.pbxproj').includes('version = 6.29.0;'));
const pin = JSON.parse(read('Skydown App.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved')).pins.find(value => value.identity === 'rive-ios');
assert.equal(pin.state.version, '6.29.0');
for (const path of [ios + 'Resources/RiveRuntimeNotices.txt', kotlin + 'debug/assets/rive_runtime_notices.txt']) assert(read(path).includes('MIT License'));
console.log(`Rive Home pilot: identical ${appleAsset.length}-byte original vector, pinned runtimes, debug scope, lifecycle and native-control source boundaries. Not rendering/performance or whole-app acceptance.`);
