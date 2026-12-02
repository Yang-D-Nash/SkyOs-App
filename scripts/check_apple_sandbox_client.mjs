#!/usr/bin/env node
// Offline source/project inspection only. Does not launch, sign, buy, load receipts or contact a provider.
import {readFileSync, readdirSync, lstatSync, existsSync} from 'node:fs';
import {resolve, dirname} from 'node:path';
import {fileURLToPath} from 'node:url';
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const base = 'tools/AppleSandboxClient';
const read = name => readFileSync(resolve(root, name), 'utf8');
const assert = (ok, reason) => { if (!ok) throw Error(reason); };
const files = [];
function walk(relative) {
  for (const name of readdirSync(resolve(root, relative))) {
    assert(name !== 'xcuserdata', 'User-specific build inputs must stay outside the checked source tree');
    const path = `${relative}/${name}`, stat = lstatSync(resolve(root, path));
    assert(!stat.isSymbolicLink(), 'Sandbox source symlink is not permitted');
    if (stat.isDirectory()) walk(path); else files.push(path);
  }
}
walk(base);
assert(!files.some(p => /\.local\.xcconfig$|GoogleService-Info|\.storekit$|\.p8$|receipt\.json$/.test(p)), 'Private/armed/provider input found');
const names = ['SandboxPolicy', 'AttemptJournal', 'ProtectedReceiptStore', 'SandboxStoreKitGateway', 'SandboxCaptureStore', 'SandboxClientApp',
  'SandboxCaptureContracts', 'DeviceKeychainStorage', 'LocalReceiptFiles', 'DeviceReceiptProtection', 'SandboxClientComposition'];
const sources = names.map(name => `${base}/Sources/${name}.swift`);
assert(files.filter(p => p.endsWith('.swift')).length === sources.length && sources.every(p => existsSync(resolve(root, p))), 'Unexpected source membership');
const allowedImports = new Set(['Foundation', 'SwiftUI', 'StoreKit', 'CryptoKit', 'Security', 'Combine']);
for (const source of sources) {
  const text = read(source);
  assert(text.split('\n').length <= 250, `Source module budget exceeded: ${source}`);
  for (const match of text.matchAll(/^import (\w+)$/gm)) assert(allowedImports.has(match[1]), 'Non-allowlisted SDK import');
  assert(!/URLSession|URLRequest|NWConnection|CFNetwork|WKWebView|https?:\/\/|\bprint\(|\bNSLog\(|\blogger\.|UIPasteboard|ShareLink|SecItemDelete|SecItemUpdate/.test(text), 'Transport/log/export/reset path found');
}
const policy = read(sources[0]), journal = read(sources[1]), evidence = read(sources[2]);
const gateway = read(sources[3]), store = read(sources[4]), ui = read(sources[5]);
const keychain = read(sources[7]), localFiles = read(sources[8]), protection = read(sources[9]), composition = read(sources[10]);
assert(policy.includes('#if DEBUG && SKYOS_APPROVED_SANDBOX_CAPTURE && !targetEnvironment(simulator)'), 'Explicit physical-debug compilation gate missing');
assert(policy.includes('guard compiledForPurchase else') && policy.includes('candidate == bundleID') &&
  policy.includes('until > now') && policy.includes('86_400') && policy.includes('SandboxOwnedBuyerConfirmed'), 'Local authorization gates missing');
const native = read('functions/src/payments/app-store-subscriptions.js');
const namespace = native.match(/APP_ACCOUNT_TOKEN_NAMESPACE_UUID = "([a-f0-9-]+)"/)?.[1].replaceAll('-', '');
const tuple = policy.match(/let namespace = UUID\(uuid: \(([^)]+)\)\)/s)?.[1];
assert(namespace && [...tuple.matchAll(/0x([a-f0-9]{2})/g)].map(m => m[1]).join('') === namespace, 'Account-token namespace drift');
assert(keychain.includes('SecItemAdd(') && keychain.includes('kSecAttrAccessibleWhenUnlockedThisDeviceOnly') &&
  keychain.includes('errSecDuplicateItem') && keychain.includes('kSecAttrSynchronizable: false') && journal.includes('storage.insert('), 'Durable exclusive local marker missing');
assert(localFiles.includes('.withoutOverwriting') && protection.includes('.completeFileProtection') && localFiles.includes('isExcludedFromBackup = true') &&
  evidence.includes('SHA256.hash(data: check)') && evidence.includes('decode(check).matches(receipt)'), 'Protected capture/readback missing');
assert(gateway.includes('AppTransaction.shared') && gateway.includes('app.environment == .sandbox') &&
  gateway.includes('transaction.environment == .sandbox') && gateway.includes('case .verified') &&
  gateway.includes('transaction.appAccountToken == context.accountToken') && gateway.includes('transaction.purchasedQuantity == 1'), 'Verified sandbox/binding checks missing');
assert((gateway.match(/\.purchase\(options:/g) || []).length === 1 && store.indexOf('try journal.reserve(value)') < store.indexOf('gateway.purchase('), 'Purchase lacks one-shot fence');
const finish = store.slice(store.indexOf('private func captureAndFinish'));
assert(finish.indexOf('evidence.save(') < finish.indexOf('gateway.finish(') && gateway.includes('captured.matches(receipt)'), 'Finish before protected capture or without bound transaction');
assert(store.includes('generation == expected') && store.includes('try authorize() == value') && store.includes('age <= 60') &&
  (store.match(/try requireFresh\(preparedAt\)/g) || []).length === 4, 'Async context/freshness gates missing');
assert(composition.includes('authorization: { try SandboxPolicy.authorize() }') && composition.includes('DeviceKeychainStorage()') &&
  composition.includes('DeviceReceiptProtection()') && composition.includes('SandboxStoreKitGateway()') &&
  ui.includes('SandboxClientComposition.makeDefault()'), 'App must only wire sealed device adapters');
assert(ui.includes('.disabled(store.buildSealed') && ui.includes('.confirmationDialog(') && !ui.includes('.task {'), 'UI must be explicit and sealed, with no startup IO');
assert((ui.match(/\.disabled\(store\.buildSealed \|\| store\.busy \|\| !store\.buyerConfirmed\)/g) || []).length === 2 &&
  ui.includes('.disabled(store.buildSealed || store.busy || !store.ready || !store.buyerConfirmed)'), 'Action disabled conditions must remain independent of presentation');
assert((ui.match(/SandboxActionLabel\(title:/g) || []).length === 3 && ui.includes('.buttonStyle(.plain)') &&
  ui.includes('unavailableReason == nil ? systemImage : "lock.fill"') &&
  ui.includes('unavailableReason == nil ? Color.primary : Color.secondary') &&
  ui.includes('.accessibilityValue(unavailableReason == nil ? "Verfügbar" : "Gesperrt")') &&
  ui.includes('In diesem Prüfbuild gesperrt.') && ui.includes('Prüfaktionen gesperrt'), 'Explicit disabled action presentation missing');
const projectPath = `${base}/AppleSandboxClient.xcodeproj/project.pbxproj`;
const project = JSON.parse(execFileSync('/usr/bin/plutil', ['-convert', 'json', '-o', '-', resolve(root, projectPath)], {encoding: 'utf8'}));
const objects = Object.values(project.objects);
const targets = objects.filter(o => o.isa === 'PBXNativeTarget');
assert(targets.length === 1 && targets[0].dependencies.length === 0, 'Project must have exactly one independent target');
assert(!objects.some(o => /ShellScript|Package|TargetDependency|ContainerItemProxy/.test(o.isa)), 'External dependency or executable build phase found');
assert(objects.find(o => o.isa === 'PBXProject').packageReferences.length === 0, 'Package reference found');
const references = objects.filter(o => o.isa === 'PBXFileReference').map(o => o.path);
assert(references.every(p => !p.includes('..') && !p.startsWith('/')), 'External source reference found');
assert(objects.find(o => o.isa === 'PBXSourcesBuildPhase').files.length === sources.length, 'Target source membership differs');
const defaults = read(`${base}/Config/SandboxDefaults.xcconfig`);
assert(defaults.includes('PRODUCT_BUNDLE_IDENTIFIER = com.skydown.sandbox-receipt-client') && defaults.includes('CODE_SIGNING_ALLOWED = NO') &&
  defaults.includes('SKYOS_SANDBOX_RUN_ID =\n') && defaults.includes('SKYOS_SANDBOX_APPROVED_UNTIL =\n') &&
  defaults.includes('SKYOS_SANDBOX_OWN_BUYER_CONFIRMED = NO'), 'Safe defaults drift');
assert(!objects.filter(o => o.isa === 'XCBuildConfiguration').some(o => JSON.stringify(o.buildSettings).includes('SKYOS_APPROVED_SANDBOX_CAPTURE')), 'Purchase flag enabled in checked build configuration');
const scheme = read(`${base}/AppleSandboxClient.xcodeproj/xcshareddata/xcschemes/AppleSandboxClient.xcscheme`);
assert(!/<(LaunchAction|TestAction|ArchiveAction|ProfileAction|ExecutionAction|StoreKitConfigurationFileReference)\b/.test(scheme), 'Scheme must remain build-only');
const rows = files.sort().map(p => [p, createHash('sha256').update(readFileSync(resolve(root, p))).digest('hex')]);
process.stdout.write(JSON.stringify({staticInspectionPassed: true, swiftModules: sources.length, independentTargets: 1,
  sdkImports: [...allowedImports].sort(), packageDependencies: 0, privateApprovalFilePresent: false,
  defaultPurchaseGateEnabled: false, applicationExecuted: false, functionalAcceptanceProven: false,
  sourceFingerprint: createHash('sha256').update(JSON.stringify(rows)).digest('hex'), fingerprintedFiles: rows.length}, null, 2) + '\n');
