// Static: source-level separation for independent Godai apps. Also inspect the packaged binaries before release.
import assert from 'node:assert/strict';
import {readFileSync, readdirSync} from 'node:fs';

const root = new URL('../', import.meta.url);
const read = file => readFileSync(new URL(file, root), 'utf8');
const xcode = read('godai/ios/Godai.xcodeproj/project.pbxproj');
const gradle = read('godai/android/build.gradle.kts');
const manifest = read('godai/android/src/main/AndroidManifest.xml');
const id = 'de.skydown.godai';
const binding = read('godai/model.gradle.kts');
const delivery = read('godai/delivery.gradle.kts');
const module = read('godai/godai_model/build.gradle.kts');
const settings = read('settings.gradle.kts');
const device = read('godai/core/android/qwen/GodaiDeviceModel.kt');
const pack = read('godai/core/android/qwen/GodaiModelFiles.kt');
const responder = read('androidApp/src/main/java/godai/local/GodaiResponder.kt');
const modelNames = ['model.onnx', 'tokenizer.json', 'genai_config.json', 'tokenizer_config.json',
  'config.json', 'chat_template.jinja'];
const archives = ['genai-0.14.0.aar', 'runtime.aar'];
const pins = read('godai/model.sha256').trimEnd().split(/\r?\n/).map(line => {
  const parsed = /^([a-f0-9]{64})  ([a-z0-9_.-]+)$/.exec(line);
  assert(parsed, 'Malformed Godai checksum');
  return parsed[2];
});
assert.deepEqual(pins.sort(), [...archives, ...modelNames].sort(), 'Exact Godai dependency pins');
for (const name of pins) {
  assert(binding.includes('"' + name + '"') && pack.includes('"' + name + '"'), name);
}
assert(settings.includes('project(":godai_model").projectDir = file("godai/godai_model")'));
assert(module.includes('id("com.android.ai-pack")') && module.includes('packName.set("godai_model")'));
assert(module.includes('deliveryType.set("install-time")') && module.includes('rootProject.file("godai/model.gradle.kts")'));
for (const project of [gradle, read('androidApp/build.gradle.kts')]) {
  assert(project.includes('apply(from = rootProject.file("godai/delivery.gradle.kts"))'));
  assert(project.includes('godaiSourceDirs.getValue("debug")') && project.includes('godaiSourceDirs.getValue("release")'));
  assert(project.includes('godaiSourceDirs["pack"]?.let { assetPacks.add(it) }'));
  assert(project.includes('godaiSourceDirs["assets"]?.let { assets.directories.add(it) }'));
  assert(project.includes('rootProject.file("godai/onnx-rules.pro")'));
  for (const abi of ['armeabi-v7a', 'x86']) {
    assert(project.includes('**/' + abi + '/libonnxruntime*.so'), 'Do not bundle 32-bit ONNX: ' + abi);
  }
  assert(!project.includes('prepare_godai_android_model'));
}
assert.match(read('godai/onnx-rules.pro'), /^-keep class ai\.onnxruntime\.\*\* \{ \*; \}/m);
for (const source of [binding, delivery, module]) {
  const logic = source.replace(/^\s*\/\/.*$/gm, '');
  assert.doesNotMatch(logic, /prepare_godai_android_model|https?:|java\.net|download|com\.microsoft\.onnxruntime:|mlkit|firebase|crashlytics/i,
    'Godai build logic must consume only local model and runtime artifacts');
}
assert(binding.includes('expected.keys == sources.map { it.name }.toSet()') &&
  binding.includes('sha256(staged) == expected.getValue(source.name)') &&
  binding.includes('NOFOLLOW_LINKS') && binding.includes('readBytes().contentEquals(manifestBytes)'));
assert(binding.includes('configurations.named("packElements")') &&
  binding.includes('it.dir("src/main/assets")') && binding.includes('builtBy(stage)'));
assert(binding.includes('it.name in setOf("model.onnx", "tokenizer.json")') &&
  binding.includes('assets - compressed.toSet() + manifest') && binding.includes('GZIPOutputStream(') &&
  binding.includes('GZIPInputStream('), 'Compress only graph/tokenizer and compare the original content hashes');
assert(delivery.includes('put("release", qwen.path)') && delivery.includes('rootProject.file("godai/core/android/qwen")'));
assert(delivery.includes('if (play) put("pack", ":godai_model") else put("assets", assetsDir)'));
assert(delivery.includes('":godai_model:stageGodaiModel"') && delivery.includes('.builtBy(stage)'));
for (const variant of ['debug', 'release']) assert(delivery.includes('dependencies.add("' + variant + 'Implementation", nativeArchives)'));
for (const archive of archives) assert(delivery.includes('"' + archive + '"'));
assert(pack.includes('noBackupFilesDir') && pack.includes('check(hash == expected)') &&
  pack.includes('digest(it, buffer) } == expected') && pack.includes('StandardCopyOption.ATOMIC_MOVE'));
assert(pack.includes('assets.list(ASSETS)') && pack.includes('AssetManager.ACCESS_STREAMING') && !pack.includes('openFd('),
  'Both compressed and uncompressed install-time assets must work');
assert(pack.includes('"model.onnx", "tokenizer.json" -> "$name.gzip"') &&
  pack.includes('MODEL_BYTES = 524_589_133L') && pack.includes('TOKENIZER_BYTES = 11_422_648L') &&
  pack.includes('files.map(::packedName)') && pack.includes('GZIPInputStream(raw,') &&
  pack.includes('check(total <= limit)') && pack.includes('digest(it, buffer, output, limit)'),
  'Verify bounded streaming inflation before any model file can be used');
assert(device.includes('GodaiModelFiles.verifiedDirectory(context)') && device.includes('Config(directory.absolutePath)'));
assert(responder.includes('GodaiLocalEngine.answer(') && responder.includes('GodaiDeviceModel.generate(') &&
  responder.includes('owner == generation && busy') && responder.includes('job?.cancel()'));
assert(device.includes('.setTelemetry(false)') && device.includes('config.clearProviders()'));
assert(device.includes('inference.withLock') && device.includes('generator.generateNextToken()') &&
  device.includes('currentCoroutineContext().ensureActive()'));
assert(settings.includes('project(":godaiAndroid").projectDir = file("godai/android")'));
assert(gradle.includes('applicationId = "' + id + '"') && xcode.includes('PRODUCT_BUNDLE_IDENTIFIER = ' + id));
assert.doesNotMatch(xcode + gradle.replace(/^\s*\/\/.*$/gm, ''), /firebase|google-services|crashlytics|mlkit|billingclient|XCRemoteSwiftPackageReference|PBXShellScriptBuildPhase|implementation\(project\(/i, 'Standalone dependencies and build phases');
assert.match(manifest, /android:allowBackup="false"/);
assert.match(manifest, /android:usesCleartextTraffic="false"/);
for (const tag of manifest.match(/<uses-permission[^>]*>/g) ?? []) {
  assert(tag.includes('tools:node="remove"'), 'Godai does not request permissions: ' + tag);
}

const appleSources = [...xcode.matchAll(/path = "([^"]+\.swift)";/g)].map(m => m[1]);
const sharedSwift = [
  'GodaiCore/GodaiConversationMemory.swift',
  'GodaiCore/GodaiRelationEmbedding.swift',
  'GodaiCore/GodaiProof.swift',
  'GodaiCore/GodaiReflectionRun.swift',
  'GodaiCore/GodaiGuideIndex.swift', 'GodaiCore/GodaiLocalEngine.swift', 'Services/AI/GodaiPublicGuide.swift',
  'Services/AI/GodaiDeviceModel.swift', 'Views/AI/GodaiKeypad.swift',
  'Models/ProductionCalculator/ProductionPackageCatalog.swift', 'Models/ProductionCalculator/ProductionPackageCopy.swift',
];
const sharedKotlin = [
  'androidApp/src/main/java/godai/local/GodaiConversationMemory.kt',
  'androidApp/src/main/java/godai/local/GodaiRelationEmbedding.kt',
  'androidApp/src/main/java/godai/local/GodaiProof.kt',
  'shared/src/commonMain/kotlin/godai/core/GuideIndex.kt',
  'androidApp/src/main/java/com/nash/skyos/ui/model/ProductionPackageCatalog.kt',
  'androidApp/src/main/java/com/nash/skyos/ui/model/ProductionPackageCopy.kt',
  'androidApp/src/main/java/com/nash/skyos/data/GodaiPublicGuide.kt',
  'androidApp/src/main/java/godai/local/GodaiLocalEngine.kt',
  'androidApp/src/main/java/godai/local/GodaiKeypad.kt',
  'androidApp/src/main/java/godai/local/GodaiResponder.kt',
];
assert.deepEqual(appleSources.filter(s => s.includes('/')).sort(), [...sharedSwift, '../native/apple/GodaiGGUF.swift', '../native/e5/GodaiE5.swift'].sort());
assert.deepEqual([...gradle.matchAll(/"([^"]+\.kt)"/g)].map(m => m[1]).sort(), sharedKotlin.slice().sort());
const assets = ['godai-public-works.json', 'production-package-copy.json', 'production-packages.json'];
for (const file of assets) assert(gradle.includes('"' + file + '"') && xcode.includes(file + ' in Resources'), file);
const ios = 'godai/ios/Sources/';
const android = 'godai/android/src/main/';
const files = (dir, extension) => readdirSync(new URL(dir, root), {recursive: true})
  .filter(name => name.endsWith(extension)).map(name => dir + name);
const swiftFiles = files(ios, '.swift');
const androidFiles = files(android, '.kt');
assert.deepEqual(appleSources.filter(s => !s.includes('/')).sort(),
  swiftFiles.map(file => file.slice(ios.length)).sort(), 'Compile exactly the standalone Swift sources');
const mobile = [...swiftFiles, ...androidFiles];
for (const group of [swiftFiles, androidFiles]) {
  const platform = group.map(read).join('\n');
  for (const tag of ['#skydown', '#music_video', '#prices', '#services', '#films', '#count ', '18 * (42 + 8)']) {
    assert(platform.includes('"' + tag + '"'), group[0] + ' missing shortcut ' + tag);
  }
  assert(platform.includes(group === swiftFiles ? 'GodaiLocalEngine.answer(' : 'responder.submit('), group[0]);
  assert(platform.includes(group === swiftFiles ? 'godai.local.stop' : 'godai_local_stop'), group[0]);
  assert(platform.includes('GodaiDraft()'), group[0] + ' must use the shared draft guard');
}
const code = mobile.map(read).join('\n');
assert.match(code, /phase == \.active && !captured/);
assert.match(code, /question\?\.id == request\.id/);
assert.match(code, /FLAG_SECURE/);
assert.match(code, /override fun onPause\(\)\s*\{\s*session\.clear\(\)/);
for (const file of [...mobile, ...sharedSwift.map(s => 'Skydown App/' + s), ...sharedKotlin,
  ...files('godai/core/android/', '.kt'), ...files('godai/native/android/', '.kt'),
  'godai/native/e5/GodaiE5.swift', 'godai/native/e5/GodaiE5.java', 'godai/native/e5/E5Files.java',
  'godai/native/apple/GodaiGGUF.swift', 'godai/native/android/GodaiGGUF.java']) {
  const text = read(file).replace(/^\s*\/\/.*$/gm, '');
  assert.doesNotMatch(text, /Firebase|Firestore|Crashlytics|Analytics|AppContainer|httpsCallable|AIChatServicing|AiChatClient|GoogleApi|CloudCompute|MLKit/i, file);
  assert.doesNotMatch(text, /URLSession|URLConnection|OkHttp|WebView|Link\(|openURL|Intent\(|ContentResolver|SpeechRecognizer|SFSpeech/, file);
  assert.doesNotMatch(text, /java\.net\.|android\.net\.|https?:\/\/|import Network\b|\bNWConnection\b|CloudKit|NSUbiquitousKeyValueStore/, file);
  assert.doesNotMatch(text, /UserDefaults|SharedPreferences|AppStorage|SceneStorage|SavedStateHandle|rememberSaveable|DataStore/, file);
  assert.doesNotMatch(text, /TextField\(|TextEditor\(|UIPasteboard|ClipboardManager|Log\.|print\(|logger\.|NSLog\(/, file);
}
console.log('Godai standalone: host-independent targets, shared source allowlist, local input and session lifecycle. Static only.');
