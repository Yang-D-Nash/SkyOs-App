#!/usr/bin/env node
// Read-only local artifact inspection. Does not sign, launch, install, buy or contact app services.
import {readFileSync, readdirSync, lstatSync, realpathSync, existsSync} from 'node:fs';
import {resolve, relative, join, basename} from 'node:path';
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {fileURLToPath} from 'node:url';

const assert = (ok, reason) => { if (!ok) throw Error(reason); };
const sha256 = bytes => createHash('sha256').update(bytes).digest('hex');
const run = (tool, args, options = {}) => execFileSync(tool, args, {
  encoding: 'utf8', timeout: 20000, maxBuffer: 16000000, stdio: ['pipe', 'pipe', 'pipe'], ...options,
});
assert(process.argv.length === 4, 'Usage: node scripts/check_apple_sandbox_signed_artifact.mjs APP_PATH RESULT_BUNDLE');
const app = realpathSync(resolve(process.argv[2])), resultBundle = realpathSync(resolve(process.argv[3]));
assert(app.startsWith('/Volumes/SkyOS-Workspace/IDE/AppleSandboxSignedSealed.') && basename(app) === 'AppleSandboxClient.app', 'Unexpected app scope');
assert(resultBundle.startsWith('/Volumes/SkyOS-Workspace/IDE/AppleSandboxSignedSealed.') && resultBundle.endsWith('.xcresult'), 'Unexpected result scope');
const team = 'F3BNLG6L7P', bundle = 'com.skydown.ios';
const certificate = '19B6C1EDAE037BE06B7C227EE4A93E5007A9121C';
const profileID = '4ebc1b96-fcb9-4d73-b2a0-1a1f0db2ca3e';
const nashDeviceHash = '95cf45750918b4a01ab75e691e4fde870842c2a3052f2f24d162d59baf1df2cd';
const plist = path => JSON.parse(run('/usr/bin/plutil', ['-convert', 'json', '-o', '-', path]));
const info = plist(join(app, 'Info.plist'));
assert(info.CFBundleIdentifier === bundle && info.CFBundleExecutable === 'AppleSandboxClient', 'Wrong app identity');
assert(info.CFBundleShortVersionString === '0.0.1' && info.CFBundleVersion === '1' && info.DTPlatformName === 'iphoneos', 'Wrong isolated build/platform');
assert(info.SandboxApprovedRunID === '' && info.SandboxApprovedUntil === '' && info.SandboxOwnedBuyerConfirmed === 'NO', 'Private purchase approval must remain absent');
assert(existsSync(join(app, 'embedded.mobileprovision')), 'Embedded development profile missing');
const build = JSON.parse(run('xcrun', ['xcresulttool', 'get', 'build-results', '--path', resultBundle]));
assert(build.status === 'succeeded' && build.errorCount === 0 && build.warningCount === 0 && build.analyzerWarningCount === 0, 'Build is not clean');

const leafRequirement = `=anchor apple generic and certificate leaf = H"${certificate}"`;
run('/usr/bin/codesign', ['--verify', '--deep', '--strict', '--verbose=2', '-R', `${leafRequirement} and identifier "${bundle}"`, app]);
// Need both output streams without leaking arbitrary tool payloads on failure.
const {spawnSync} = await import('node:child_process');
function signature(path) {
  const value = spawnSync('/usr/bin/codesign', ['--display', '--verbose=4', path], {encoding: 'utf8', timeout: 20000});
  assert(value.status === 0, 'Signature display failed');
  const text = value.stderr;
  assert(text.includes(`TeamIdentifier=${team}\n`) && text.includes('Authority=Apple Development:'), 'Wrong development team/authority');
  assert(!text.includes('Signature=adhoc'), 'Ad-hoc signature is not developer signing');
  return {identifier: text.match(/^Identifier=(.+)$/m)?.[1], team,
    authority: text.match(/^Authority=(.+)$/m)?.[1], cdHash: text.match(/^CDHash=(.+)$/m)?.[1]};
}
function entitlements(path) {
  const xml = run('/usr/bin/codesign', ['--display', '--entitlements', '-', '--xml', path]);
  return JSON.parse(run('/usr/bin/plutil', ['-convert', 'json', '-o', '-', '-'], {input: xml}));
}
const claimed = entitlements(app);
const allowedKeys = ['application-identifier', 'com.apple.developer.team-identifier', 'get-task-allow', 'keychain-access-groups'];
assert(JSON.stringify(Object.keys(claimed).sort()) === JSON.stringify(allowedKeys), 'Unexpected claimed capability');
assert(claimed['application-identifier'] === `${team}.${bundle}` && claimed['com.apple.developer.team-identifier'] === team && claimed['get-task-allow'] === true, 'Incorrect development entitlements');
assert(JSON.stringify(claimed['keychain-access-groups']) === JSON.stringify([`${team}.${bundle}`]), 'Unexpected Keychain access group');

const cms = run('/usr/bin/security', ['cms', '-D', '-i', join(app, 'embedded.mobileprovision')], {encoding: 'buffer'});
// Parse CMS plist data/dates in memory, output only allowlisted metadata; never emit raw device IDs.
const parser = `import plistlib,sys,json,hashlib
p=plistlib.loads(sys.stdin.buffer.read()); e=p.get('Entitlements',{})
print(json.dumps({'uuid':p.get('UUID'),'name':p.get('Name'),'teams':p.get('TeamIdentifier',[]),
 'expires':p.get('ExpirationDate').isoformat()+'Z','entitlements':e,
 'allDevices':p.get('ProvisionsAllDevices',False),'platforms':p.get('Platform',[]),
 'deviceHashes':[hashlib.sha256(v.encode()).hexdigest() for v in p.get('ProvisionedDevices',[])],
 'certificateSHA1':[hashlib.sha1(v).hexdigest().upper() for v in p.get('DeveloperCertificates',[])]}))`;
const profile = JSON.parse(run('/usr/bin/python3', ['-c', parser], {input: cms}));
assert(profile.uuid === profileID && profile.teams.includes(team) && profile.certificateSHA1.includes(certificate), 'Embedded profile/certificate mismatch');
assert(Date.parse(profile.expires) > Date.now() && profile.platforms.includes('iOS') && !profile.allDevices, 'Expired or unsuitable development profile');
assert(profile.deviceHashes.includes(nashDeviceHash), 'Nash device absent from embedded profile');
for (const [key, value] of Object.entries(claimed)) {
  const allowed = profile.entitlements[key];
  if (Array.isArray(value)) {
    assert(Array.isArray(allowed) && value.every(v => allowed.some(a => a === v || a.endsWith('*') && v.startsWith(a.slice(0, -1)))), 'Claimed group exceeds profile');
  } else assert(allowed === value, 'Claimed entitlement exceeds profile');
}

const files = [];
function walk(path) {
  for (const entry of readdirSync(path)) {
    const full = join(path, entry), stat = lstatSync(full);
    assert(!stat.isSymbolicLink(), 'Bundle symlink requires separate review');
    if (stat.isDirectory()) walk(full); else files.push(full);
  }
}
walk(app);
assert(!files.some(p => /GoogleService-Info|\.p8$|\.storekit$|receipt\.json$|\.local\.xcconfig$/.test(p)), 'Private/provider configuration in bundle');
assert(!files.some(p => /Firebase|Genkit|\.appex\/|\/PlugIns\//i.test(relative(app, p))), 'Unexpected embedded runtime');
const binaries = [join(app, info.CFBundleExecutable), ...files.filter(p => p.endsWith('.dylib'))];
assert(binaries.length === 3 && binaries.every(p => ['AppleSandboxClient', 'AppleSandboxClient.debug.dylib', '__preview.dylib'].includes(basename(p))), 'Unexpected executable composition');
const binaryResults = binaries.map(path => {
  run('/usr/bin/codesign', ['--verify', '--strict', '-R', leafRequirement, path]);
  assert(run('xcrun', ['lipo', '-archs', path]).trim() === 'arm64', 'Unexpected binary architecture');
  const dependencies = run('xcrun', ['otool', '-L', path]).split('\n').slice(1).map(s => s.trim().split(' (')[0]).filter(Boolean);
  assert(dependencies.every(p => p.startsWith('/System/Library/') || p.startsWith('/usr/lib/') || p.startsWith('@rpath/libswift') || p.startsWith('@rpath/AppleSandboxClient.')), 'Non-Apple/runtime dependency');
  return {file: relative(app, path), ...signature(path), sha256: sha256(readFileSync(path)), dependencyCount: dependencies.length};
});

// Inspect the concrete arm64 Debug gate without executing any iOS code.
const assembly = run('xcrun', ['otool', '-tvV', join(app, 'AppleSandboxClient.debug.dylib')]).split('\n');
const gateIndex = assembly.findIndex(s => /^_\$s.*compiledForPurchaseSbvgZ:$/.test(s));
assert(gateIndex >= 0, 'Compiled purchase gate symbol missing');
const gate = assembly.slice(gateIndex + 1, gateIndex + 4).map(s => s.replace(/^[a-f0-9]+\s+/, '').replace(/\s+/g, ' ').trim());
assert(JSON.stringify(gate) === JSON.stringify(['mov w8, #0x0', 'and w0, w8, #0x1', 'ret']), 'Gate is not the expected constant-false arm64 function; manual review required');
const rows = files.map(p => [relative(app, p), sha256(readFileSync(p))]).sort((a, b) => a[0].localeCompare(b[0], 'en'));
const root = resolve(fileURLToPath(new URL('..', import.meta.url)));
const source = JSON.parse(run(process.execPath, [join(root, 'scripts/check_apple_sandbox_client.mjs')]));
assert(!source.defaultPurchaseGateEnabled && !source.privateApprovalFilePresent && source.swiftModules === 11, 'Current client sources are not sealed');
assert(source.sourceFingerprint === 'dcd79ebb017dd17807f89508a142ab386a5c4a9d81289e3b64a7cadac4b782e8', 'Client sources changed since this signing checkpoint; re-review required');

process.stdout.write(JSON.stringify({signedArtifactInspectionPassed: true, applicationExecuted: false,
  appPath: app, resultBundle, buildStatus: build.status, compilerErrors: 0, compilerWarnings: 0, analyzerWarnings: 0,
  bundleID: bundle, version: info.CFBundleShortVersionString, build: info.CFBundleVersion, architecture: 'arm64',
  strictDeepSignatureValid: true, pinnedAppleDevelopmentSignerValid: true, developmentCertificateSHA1: certificate,
  signature: signature(app), binaries: binaryResults, claimedEntitlements: claimed,
  profile: {uuid: profile.uuid, name: profile.name, expires: profile.expires, team,
    certificateIncluded: true, nashDeviceIncluded: true, registeredDeviceCount: profile.deviceHashes.length},
  purchaseGateConstantFalseInBinary: true, gateInstructions: gate, runAndExpiryEmpty: true, buyerConfirmation: 'NO',
  onlyAppleOrOwnDynamicLinkageObserved: true, bundleFileCount: rows.length,
  signedBundleFingerprint: sha256(JSON.stringify(rows)), sourceFingerprint: source.sourceFingerprint,
  fullProviderAcceptanceProven: false, deviceAcceptanceProven: false, onlineRevocationOrCapabilityAcceptanceProven: false,
}, null, 2) + '\n');
