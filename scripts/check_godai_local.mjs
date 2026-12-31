// Static regression guard for the private entry point. No SDK, network, model or device execution.
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync, readdirSync} from 'node:fs';
const path = name => new URL('../' + name, import.meta.url);
const read = name => readFileSync(path(name), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/';
const proofRows = code => code.split('\n').map(l => l.trim()).filter(l => /^"[a-z]{2}\|/.test(l));
const proof = proofRows(read(ios + 'GodaiCore/GodaiProof.swift'));
assert.equal(proof.length, 10);
assert(proof.every(row => row.split('|').length === 10));
assert.deepEqual(proof, proofRows(read(android + 'java/godai/local/GodaiProof.kt')));
const kotlin = android + 'java/com/nash/skyos/';
const core = 'shared/src/commonMain/kotlin/godai/core/';
const sources = (dir, regex) => readdirSync(path(dir)).filter(n => regex.test(n)).map(n => dir + n);
const swift = read(ios + 'Views/MainTabView.swift');
import {readFeatureSource} from './home_video_sources.mjs';
const compose = readFeatureSource(kotlin + 'ui/SkydownApp.kt');
const appleGuide = read(ios + 'Views/AI/GodaiLocalView.swift');
const googleGuide = read(kotlin + 'ui/screen/GodaiLocalScreen.kt');
const appleModel = read(ios + 'Services/AI/GodaiDeviceModel.swift');

assert(swift.includes('GodaiLocalView(onBack:') && swift.includes('.id(authManager.currentSessionIdentity)'));
assert(compose.includes('GodaiLocalScreen(accountId =') &&
  compose.includes('AppSessionStore.sessionGeneration.collectAsStateWithLifecycle()'));
assert(!/\b(?:AIHubView|AiHubScreen)\s*\(/.test(swift + compose), 'Do not mount the cloud hub');
assert(!/AgentPendingQueueStore\.initialize/.test(read(kotlin + 'SkydownApplication.kt')));
assert(!/AIChatService\(|AgentChatService\(/.test(read(ios + 'Services/App/AppServices.swift')));
assert(appleGuide.includes('GodaiLocalEngine.answer(') && appleGuide.includes('scenePhase == .active') &&
  appleGuide.includes('!isCaptured') && appleGuide.includes('question?.id == current.id') &&
  appleGuide.includes('!Task.isCancelled') && appleGuide.includes('.onDisappear(perform: clear)'));
assert(appleModel.includes('SystemLanguageModel.default') && appleModel.includes('model.isAvailable') &&
  appleModel.includes('tools: []') && !appleModel.includes('PrivateCloudCompute'));
assert(appleModel.includes('session.streamResponse(') && appleModel.includes('maximumResponseTokens: profile.output'));
const profiles = read('godai/core/android/qwen/GodaiProfile.kt');
const androidModel = read('godai/core/android/qwen/GodaiDeviceModel.kt');
// Compare the actual default system texts, excluding the ONNX chat framing.
const appleSystem = appleModel.match(/let guidance = """\n([\s\S]*?)\n\s*"""/)?.[1]
  .replace(/\\\n\s*/g, '').trim();
const androidSystem = androidModel.match(/val system = ([\s\S]*?)\n\s*val current =/)?.[1]
  .split(/\s*\+\s*\n\s*/).map(fragment => JSON.parse(fragment)).join('')
  .replace(/^<\|im_start\|>system\n/, '').replace(/<\|im_end\|>\n$/, '');
assert(appleSystem?.includes('No internet, accounts or external actions.'));
assert.equal(appleSystem, androidSystem, 'Apple and ONNX default guidance diverged');
const openQuestions = ['phase04-free', 'phase04-free-transfer']
  .flatMap(file => JSON.parse(read('scripts/godai-bench/' + file + '.json')));
assert(openQuestions.length >= 18 && openQuestions.every(item =>
  item.group === 'free' && item.question.trim() && item.expected.trim()));
assert.equal(new Set(openQuestions.map(item => item.question)).size, openQuestions.length);
for (const [tier, tokens, threads, interval] of [['Lite', 192, 2, 100], ['Standard', 384, 3, 50], ['Advanced', 768, 4, 40]]) {
  const key = tier.toLowerCase();
  assert(profiles.includes(tier + '(' + [tokens, threads, interval].join(', ') + ')'));
  assert(appleModel.includes('case ' + key + ' = "' + tier + '"') &&
    appleModel.includes('case .' + key + ': ' + tokens) &&
    appleModel.includes('case .' + key + ': .milliseconds(' + interval + ')'));
}
assert(profiles.includes('isPowerSaveMode') && profiles.includes('THERMAL_STATUS_CRITICAL') &&
  profiles.includes('ram.availMem') && appleModel.includes('isLowPowerModeEnabled') &&
  appleModel.includes('thermal != .critical'));
assert(androidModel.includes('session(profile.threads)') && androidModel.includes('length + profile.output') &&
  androidModel.includes('until profile.output') && androidModel.includes('profile.intervalMs'));
assert(googleGuide.includes('ModelNotice(responder.profileName)') && appleGuide.includes('reply.modelNotice'));
assert(read('godai/ios/Sources/GodaiScreen.swift').includes('reply.modelNotice') &&
  read('godai/android/src/main/kotlin/de/skydown/godai/GodaiScreen.kt').includes('ModelNotice(responder.profileName)'));
assert(googleGuide.includes('responder.submit(') && googleGuide.includes('key(accountId, generation)') &&
  googleGuide.includes('Lifecycle.Event.ON_PAUSE') && googleGuide.includes('SecureFlagPolicy.SecureOn'));
const responder = read(android + 'java/godai/local/GodaiResponder.kt');
const androidPolicy = read(android + 'java/godai/local/GodaiLocalEngine.kt');
// Same context axes, stop words and decision thresholds for both offline targets.
const embeddingSpec = code => {
  const rows = [...code.matchAll(/^\s*"([^"]+)",$/gm)].map(m => m[1]);
  assert(rows.length >= 20 && code.includes('best >= 0.70 && best - second >= 0.12'));
  const stop = code.match(/let stop = Set\("([^"]+)"|val stop = "([^"]+)"/);
  assert(stop);
  return [rows, stop[1] ?? stop[2]];
};
assert.deepEqual(embeddingSpec(read(ios + 'GodaiCore/GodaiRelationEmbedding.swift')),
  embeddingSpec(read(android + 'java/godai/local/GodaiRelationEmbedding.kt')));
const memoryGrammar = code => code.split('\n').map(line => line.trim())
  .filter(line => line.startsWith('Field("')).map(line => line.replace(/,$/, ''));
const iosGrammar = memoryGrammar(read(ios + 'GodaiCore/GodaiConversationMemory.swift'));
assert(iosGrammar.length >= 10);
assert.deepEqual(iosGrammar, memoryGrammar(read(android + 'java/godai/local/GodaiConversationMemory.kt')));
for (const policy of [appleModel, androidPolicy]) {
  assert(policy.includes('relevant(GodaiConversationMemory.context(turns))'));
}
const termRows = code => code.split('\n').map(line => line.trim())
  .filter(line => /^[\p{L} -]+\|[\p{L} -]+$/u.test(line));
const terms = termRows(appleModel);
assert(terms.length >= 65 && new Set(terms.map(row => row.split('|')[0])).size === terms.length);
const glossary = terms.filter(row => !['de','en','sort','unique','count'].includes(row.split('|')[1]));
assert(glossary.length >= 47 && new Set(glossary.map(row => row.split('|')[1].toLowerCase())).size === glossary.length);
assert.deepEqual(terms, termRows(androidPolicy), 'Translation and workflow data must remain aligned');
for (const policy of [appleModel, androidPolicy]) {
  assert(policy.includes('workflow(input)') && policy.includes('matches') && policy.includes('2048'));
  assert(policy.includes('Preserve names, numbers and negation.'));
}
assert(responder.includes('lookup to result') && appleGuide.includes('current.text : nil'));
const priorFixtures = ['dialogue', 'transfer', 'phase04', 'phase04-controls']
  .flatMap(file => JSON.parse(read('scripts/godai-bench/' + file + '.json')));
const held = JSON.parse(read('scripts/godai-bench/phase04-unseen.json'));
const blind = JSON.parse(read('scripts/godai-bench/phase04-blind.json'));
assert.equal(blind.length, 18);
assert.equal(new Set(blind.map(item => JSON.stringify([item.history, item.question]))).size, blind.length);
const memory = blind.filter(item => item.group === 'memory');
assert.equal(memory.length, 6);
assert(memory.every(item => item.history.length === 8 && item.expected &&
  item.history.slice(0, 3).some(([question]) => question.includes(item.expected))));
assert(read('scripts/godai-bench/GodaiDialogue.swift').includes('GodaiTurnPolicy.context(history, for: item.question)'));
const norm = item => item.question.trim().toLowerCase().replace(/\s+/g, ' ');
const oldQuestions = new Set(priorFixtures.map(norm));
assert.equal(held.length, 24);
assert.equal(new Set(held.map(norm)).size, held.length);
assert(held.every(item => !oldQuestions.has(norm(item)) && item.expected.trim().length > 0),
  'Do not reuse development questions in the Phase 04 transfer sample');
const windowCode = read(ios + 'GodaiCore/GodaiLocalEngine.swift');
assert(!windowCode.slice(windowCode.indexOf('func context(for '), windowCode.indexOf('var pending')).includes('#if GODAI_GGUF'));
assert(windowCode.includes('exchanges.suffix(7)') && windowCode.includes('if case .failed = result, question != nil'));
assert(windowCode.includes('GodaiTurnPolicy.direct(input, previous)') &&
  responder.includes('GodaiTurnPolicy.direct(lookup, previous)') &&
  responder.includes('val instruction = grammar ?: revision ?: lookup') &&
  responder.includes('val request = GodaiTurnPolicy.guided(instruction)') &&
  responder.includes('grammar != null -> emptyList()') &&
  responder.includes('revision != null -> previous.takeLast(1)') &&
  responder.includes('GodaiDeviceModel.generate(appContext, request, GodaiTurnPolicy.context(contextTurns, instruction))'));
assert(windowCode.includes('GodaiReview.revision(input, previous: previous)') &&
  /grammar == nil && revision == nil\s*\? await GodaiE5\.preferred\(input, memory\?\.candidates\(input\) \?\? \[\]\) : nil/.test(windowCode) &&
  /grammar != nil \? \[\] : revision == nil\s*\? \(memory\?\.contextual\(previous, for: input, preferred: preferred\) \?\? previous\)\s*: Array\(previous.suffix\(1\)\)/.test(windowCode) &&
  responder.includes('GodaiE5.preferred(appContext, lookup, candidates) { isActive }') &&
  responder.includes('snapshot.contextual(previous, lookup, preferred)') &&
  windowCode.includes('return .composed(sentence)') && responder.includes('val composed = review.composed') &&
  responder.includes('composed?.let') && responder.includes('snapshot.answer(lookup)') && responder.includes('memory = snapshot.advance(lookup)') &&
  windowCode.includes('memory = memory.advance(pair.0)') &&
  windowCode.includes('$0.checked(input, previous.last?.0) ?? $0.answer(input)') &&
  responder.includes('snapshot.checked(lookup, previous.lastOrNull()?.first) ?: snapshot.answer(lookup)') &&
  windowCode.includes('GodaiConversationMemory.reply(input, previous: previous)'));
assert(appleModel.includes('localSession(model, GodaiTurnPolicy.context(previous, for: question), budget: budget)') &&
  appleModel.includes('let request = GodaiTurnPolicy.guided(question)') &&
  appleModel.includes('GodaiGGUF.stream(request, profile: profile, previous: GodaiTurnPolicy.context(previous, for: question)') &&
  appleModel.includes('entries.append(.prompt(') && appleModel.includes('entries.append(.response(') &&
  appleModel.includes('guard cost <= remaining else { break }') && appleModel.includes('localSession(.default, [], budget: 0).prewarm()'));
assert(androidModel.includes('format(tokenizer, prompt, previous)') &&
  androidModel.includes('val reserved = prefix.size + request.size') &&
  androidModel.includes('minOf(384, INPUT_TOKENS - reserved)') &&
  androidModel.includes('request.copyInto(result, offset)') &&
  androidModel.includes('generator.appendTokens(tokens)') &&
  androidModel.includes('plain(question)') && androidModel.includes('plain(answer)') &&
  androidModel.includes('require(length in 1..INPUT_TOKENS)'));
assert(responder.includes('Channel.CONFLATED') && responder.includes('renderer.join()') &&
  responder.includes('previous.takeLast(7)') && /fun stop\(\)[^}]*history = emptyList\(\)/.test(responder));
assert(responder.indexOf('GodaiLocalEngine.answer(') >= 0 &&
  responder.indexOf('GodaiLocalEngine.answer(') < responder.indexOf('GodaiDeviceModel.generate('));
assert(responder.includes('owner == generation') && responder.includes('job?.cancel()') &&
  responder.includes('Dispatchers.Main.immediate') && responder.includes("startsWith('#')"));
for (const tag of ['#skydown', '#music_video', '#prices', '#services', '#films']) {
  assert(appleGuide.includes('"' + tag + '"') && googleGuide.includes('"' + tag + '"'), tag);
}

const sdkHost = read(kotlin + 'ui/viewmodel/GodaiHostResponder.kt');
const sdkSwift = read(ios + 'Services/AI/GodaiSDKAdapter.swift');
const sdkKotlin = read(kotlin + 'data/GodaiSDKAdapter.kt');
for (const adapter of [sdkSwift, sdkKotlin]) {
  assert(adapter.includes('"#fact"') && adapter.includes('"#rule"'));
  assert(adapter.includes('Godai.ground(input)') && /Godai\.resolve\(\s*input,/.test(adapter));
  assert(adapter.includes('answer.source') && adapter.includes('answer.revision'));
  assert.match(adapter, /\.contradiction/i);
  assert.doesNotMatch(adapter, /Godai\.ask|GodaiDeviceModel|\.fields\b|\.glossary\b|history|previous/i);
}
assert(appleGuide.includes('GodaiSDKAdapter.reply(to: current.text, hint: seed)') &&
  appleGuide.indexOf('GodaiSDKAdapter.reply') < appleGuide.indexOf('GodaiLocalEngine.answer'));
assert(googleGuide.includes('GodaiHostResponder(GodaiResponder(responseResources, GodaiV21Context::select))'));
assert(appleGuide.includes('route: GodaiV21Context.route(forFreeQuestion: current.guideKey == nil)'));
assert(responder.includes('if (lookup == display) route?.invoke(lookup, previous, filtered)'));
assert(windowCode.includes('context = await route(input, previous, context)'));
assert(sdkHost.includes('if (request == null)') && sdkHost.includes('standard.clear()') &&
  sdkHost.includes('isActive && command === turn && turn.pending') && sdkHost.includes('old?.job?.cancel()'));
assert.equal(sdkHost.match(/standard\.submit\(/g)?.length, 1);
assert(!sdkHost.slice(sdkHost.indexOf('standard.clear()')).includes('standard.submit('));

assert(sdkSwift.includes('#if DEBUG && GODAI_ROUTER'));
assert(sdkKotlin.includes('BuildConfig.DEBUG && BuildConfig.GODAI_ROUTER'));
const contexts = [ios + 'Services/AI/GodaiDialogContext.swift', kotlin + 'data/GodaiDialogContext.kt'];
const comparisons = [ios + 'Services/AI/GodaiComparison.swift', kotlin + 'data/GodaiComparison.kt'];
const axes = comparisons.map(file => [...read(file).matchAll(/"([a-zäöüß ]+)", "([a-zäöüß ]+)"/g)]
  .map(match => match.slice(1)));
assert.equal(axes[0].length, 12);
assert.deepEqual(axes[0], axes[1]);
assert.match(appleSystem, /latest request and keep relevant facts from the conversation/);
assert.match(appleSystem, /Base your answer on evidence\. Do not invent details/);
assert.match(appleSystem, /If unsure, say what is missing/);
assert.match(appleSystem, /Check your conclusion against every constraint/);
for (const [index, adapter] of [sdkSwift, sdkKotlin].entries()) {
  const dialog = read(contexts[index]);
  const comparison = read(comparisons[index]);
  assert.equal(adapter.match(/GodaiComparison\.answer\(/g)?.length, 2);
  assert.equal(comparison.match(/Godai\.resolve\(/g)?.length, 1);
  assert.match(comparison, /tools: \[\.compare\]|setOf\(Godai.Tool.COMPARE\)/);
  assert.match(comparison, /result\.evidence == (Godai\.Evidence)?\.contradiction/i);
  assert.match(comparison, /result\.evidence == (Godai\.Evidence)?\.insufficient/i);
  assert.match(dialog, /what's your source/);
  assert.equal(adapter.match(/dialog\.route\(/g)?.length, 1);
  assert.equal(dialog.match(/GodaiRouter\.route\(/g)?.length, 1);
  assert.match(dialog, /(?:takeLast|suffix)\(1\)/);
  assert.match(dialog, /das vorletzte ergebnis/);
  assert.match(dialog, /the previous result/);
  assert.doesNotMatch(dialog, /GodaiDeviceModel|Godai\.ask|\.fields\b|\.glossary\b/);
  for (const kind of ['standard', 'fact', 'rule', 'abstain', 'command']) {
    assert.match(adapter, new RegExp('\\.' + kind + '\\b', 'i'));
  }
}
assert(sdkHost.indexOf('if (result == null) return@launch submitStandard()') > sdkHost.indexOf('isActive && command === turn'));
assert(sdkHost.indexOf('standard.clear()') > sdkHost.indexOf('if (result == null)'));
assert(appleGuide.includes('hint = local.hint') && sdkHost.includes('hint = result.hint'));
const routingRoot = 'godai/sdk/research/routing/';
const frozen = new Set(read(routingRoot + 'FREEZE-V21.sha256').split('\n'));
const v21 = [
  'GodaiRouter', 'GodaiClarifier', 'GodaiContext', 'GodaiDialogue', 'GodaiEntityGraph',
  'GodaiCoreference', 'GodaiTopics', 'GodaiLocalEmbedding', 'GodaiQuestionWeights',
  'GodaiEmbeddingWeights', 'GodaiEmbeddingV21',
];
const project = read('Skydown App.xcodeproj/project.pbxproj');
const gradle = read('androidApp/build.gradle.kts');
for (const name of v21) {
  for (const ext of ['kt', 'swift']) {
    const file = name + '.' + ext;
    const hash = createHash('sha256').update(readFileSync(path(routingRoot + file))).digest('hex');
    assert(frozen.has(hash + '  ' + file), 'V21 freeze mismatch: ' + file);
  }
  assert(project.includes(routingRoot + name + '.swift'), name);
  assert(gradle.includes('routing.resolve("' + name + '.kt")'), name);
}
assert(read('androidApp/build.gradle.kts').includes('from(routerSource)') &&
  !read('androidApp/build.gradle.kts').includes('kotlin.directories.add(routing.absolutePath)'));
const native = [
  comparisons[1],
  contexts[1],
  'godai/sdk/research/routing/GodaiRouter.swift', 'godai/sdk/research/routing/GodaiRouter.kt',
  kotlin + 'data/GodaiSDKAdapter.kt', kotlin + 'ui/viewmodel/GodaiHostResponder.kt',
  ...sources(ios + 'GodaiCore/', /\.swift$/), ...sources(core, /\.kt$/),
  ...sources(ios + 'Services/AI/', /^Godai.*swift$/), ...sources(ios + 'Views/AI/', /^Godai.*swift$/),
  ...sources(kotlin + 'ui/screen/', /^GodaiLocal.*kt$/), kotlin + 'data/GodaiPublicGuide.kt',
  ...sources(android + 'java/godai/local/', /\.kt$/),
];
const blocked = [
  /Firebase|Firestore|Crashlytics|Analytics|AppContainer|httpsCallable|AIChatServicing|AiChatClient/,
  /URLSession|URLConnection|OkHttp|WebView|Link\(|openURL|\bIntent\s*\(|ContentResolver|SpeechRecognizer|SFSpeech/,
  /FileManager|UserDefaults|SharedPreferences|AppStorage|SceneStorage|SavedStateHandle|rememberSaveable|DataStore/,
  /TextField\(|TextEditor\(|UIPasteboard|ClipboardManager|Log\.|print\(|logger\.|NSLog\(/,
];
for (const file of native) {
  const code = read(file).replace(/^\s*\/\/.*$/gm, '');
  for (const rule of blocked) assert.doesNotMatch(code, rule, file);
  if (file.startsWith(ios + 'GodaiCore/') || file.startsWith(core)) {
    assert(!/^import (?!Foundation$|kotlin\.)/m.test(code), 'Core must stay independent of host SDKs: ' + file);
  }
}

const source = read('shared/contracts/godai-public-works.json');
assert.equal(read(ios + 'Resources/godai-public-works.json'), source);
assert.equal(read(android + 'assets/godai-public-works.json'), source);
const works = JSON.parse(source);
const editorial = JSON.parse(read('shared/contracts/skydown-editorial.json'));
assert.deepEqual(works.films.map(f => f.title), editorial.films.map(f => f.title));
assert.equal(works.brand, 'SKYDOWN');
assert(!/[\w.+-]+@|https?:\/\/(?!www\.skydown\.de\/)|\/Volumes\/|\/Users\//i.test(source),
  'No email addresses, local paths or off-site URLs in the guide');
const catalog = JSON.parse(read('functions/src/requests/production-packages.json'));
assert.equal(catalog.bereiche.flatMap(g => g.pakete).length, 15);
assert.deepEqual(Object.keys(works.groupAliases).sort(), catalog.bereiche.map(g => g.pakete[0].id).sort());
const copy = JSON.parse(read('shared/contracts/production-package-copy.json'));
assert.equal(copy.version, catalog.stand);
for (const dir of [ios + 'Models/ProductionCalculator/', android + 'assets/']) {
  assert.deepEqual(JSON.parse(read(dir + 'production-packages.json')), catalog);
  assert.deepEqual(JSON.parse(read(dir + 'production-package-copy.json')), copy);
}
for (const lang of ['de', 'en', 'fr', 'es', 'it', 'pt', 'pl', 'nl', 'tr', 'ja']) {
  const apple = read(ios + lang + '.lproj/Localizable.strings');
  const google = read(android + 'res/values' + (lang === 'en' ? '' : '-' + lang) + '/godai_local.xml');
  const entries = (source, re) => [...source.matchAll(re)].map(m => [m[1], m[2]]).sort();
  const labels = entries(apple, /^"godai\.local\.(\w+)" = "(.+)";$/gm);
  const sdkXml = read(android + 'res/values' + (lang === 'en' ? '' : '-' + lang) + '/godai_sdk.xml');
  const sdkLabels = entries(apple, /^"godai\.sdk\.(\w+)" = "(.+)";$/gm);
  assert.deepEqual(sdkLabels.map(([key]) => key), ['conflict', 'hint', 'insufficient', 'missing', 'unavailable']);
  assert.deepEqual(sdkLabels, entries(sdkXml, /name="godai_sdk_(\w+)">(.+)<\/string>/g), lang);
  assert.equal(labels.length, 32, lang);
  assert.equal(new Set(labels.map(([name]) => name)).size, labels.length);
  assert.deepEqual(labels, entries(google, /name="godai_local_(\w+)">(.+)<\/string>/g), lang);
  const iosSubset = read('godai/strings/ios/' + lang + '.lproj/Localizable.strings');
  const androidSubset = read('godai/strings/android/values' + (lang === 'en' ? '' : '-' + lang) + '/godai_local.xml');
  assert.deepEqual(labels, entries(iosSubset, /^"godai\.local\.(\w+)" = "(.+)";$/gm), lang);
  assert.equal((iosSubset.match(/^"/gm) ?? []).length, labels.length, 'Only Godai keys belong in the subset');
  assert.equal(androidSubset, google, lang);
  for (const {id} of catalog.bereiche.flatMap(group => group.pakete)) {
    assert(copy.locales[lang]['package.' + id + '.name'], lang + '/' + id);
  }
}
console.log('Godai: private roots, isolated modules, bundled works, package parity and ten UI languages. Static only.');
