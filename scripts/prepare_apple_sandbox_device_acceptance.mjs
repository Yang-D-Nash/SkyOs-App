#!/usr/bin/env node
// Read-only Nash preflight. No backup, container copy, launch, installation or restore mode.
import {execFileSync, spawnSync} from 'node:child_process';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

const root = resolve(fileURLToPath(new URL('..', import.meta.url)));
const assert = (ok, reason) => { if (!ok) throw Error(reason); };
assert(process.argv.length === 2, 'No action flags accepted; this command only inspects');
const expectedDeviceHash = '95cf45750918b4a01ab75e691e4fde870842c2a3052f2f24d162d59baf1df2cd';
const digest = data => createHash('sha256').update(data).digest('hex');
const signed = JSON.parse(readFileSync(resolve(root, 'docs/release/apple-sandbox-client-signed-sealed-2026-11-07.json'), 'utf8'));
const artifact = JSON.parse(execFileSync(process.execPath, [resolve(root, 'scripts/check_apple_sandbox_signed_artifact.mjs'),
  signed.artifact.appPath, signed.build.resultBundle], {encoding: 'utf8', timeout: 20000, maxBuffer: 2000000}));
assert(artifact.signedArtifactInspectionPassed && artifact.purchaseGateConstantFalseInBinary &&
  artifact.signedBundleFingerprint === signed.artifact.signedBundleFingerprint, 'Signed sealed artifact no longer matches');

const inventoryResult = spawnSync('xcrun', ['xcdevice', 'list', '--timeout', '5'], {encoding: 'utf8', timeout: 15000, maxBuffer: 3000000});
assert(inventoryResult.status === 0, 'Device inventory unavailable; no fallback to another phone');
const inventory = JSON.parse(inventoryResult.stdout);
const devices = inventory.filter(d => !d.simulator && typeof d.identifier === 'string' && digest(d.identifier) === expectedDeviceHash);
assert(devices.length === 1 && devices[0].available, 'Exact Nash device unavailable; no fallback or pairing action');
const device = devices[0];
const appsResult = spawnSync('xcrun', ['devicectl', 'device', 'info', 'apps', '--device', device.identifier,
  '--bundle-id', 'com.skydown.ios', '--include-default-apps', '--timeout', '15', '--json-output', '-'],
{encoding: 'utf8', timeout: 20000, maxBuffer: 3000000});
// Never dump raw CLI arguments, hardware IDs, container paths or device service errors.
assert(appsResult.status === 0, 'Targeted app metadata unavailable; no device mutation attempted');
const apps = JSON.parse(appsResult.stdout).result?.apps;
assert(Array.isArray(apps) && apps.every(a => a.bundleIdentifier === 'com.skydown.ios') && apps.length <= 1, 'Unexpected app query scope');
const current = apps[0];
const installed = current ? {
  name: current.name, bundleID: current.bundleIdentifier, version: current.version,
  build: current.bundleVersion, builtByDeveloper: current.builtByDeveloper,
  containerAccessible: current.containerAccessible,
} : null;
for (const [path, expected] of [
  ['/Volumes/SkyOS-Workspace/IDE/Release-1.0.8-10060/export/22kydwn.ipa', signed.production.ipaSHA256],
  ['/Volumes/SkyOS-Workspace/IDE/Release-1.0.8-10060/android/androidApp-release.aab', signed.production.aabSHA256],
]) assert(digest(readFileSync(path)) === expected, 'Protected 10060 artifact changed');

process.stdout.write(JSON.stringify({
  status: 'DEVICE_PREFLIGHT_PREPARED_DATA_PRESERVATION_UNVERIFIED',
  snapshotUtc: new Date().toISOString(),
  target: {name: device.name, model: device.modelName, os: device.operatingSystemVersion, exactPinnedNashDevice: true},
  installedApp: installed,
  installedAppMatchesRecordedBaseline: installed?.version === '1.0.6' && installed?.build === '10058',
  testClient: {bundleID: artifact.bundleID, version: artifact.version, build: artifact.build,
    fingerprint: artifact.signedBundleFingerprint, signatureValid: true, purchaseGateClosed: true},
  sameBundleIdCollision: installed?.bundleID === artifact.bundleID,
  backupEvidence: {inspectedByThisCommand: false, exists: null, encrypted: null, date: null,
    passwordRecoveryConfirmed: false, coverageConfirmed: false, restoreProven: false},
  decisions: {deviceDataPreservationProven: false,installationApproved: false,launchApproved: false,
    purchaseApproved: false,readiness: 'NO_GO'},
  openGates: ['current_encrypted_backup_evidence', 'backup_storage_capacity_and_password_recovery',
    'app_data_and_keychain_coverage', 'credible_app_return_path', 'separate_device_installation_authority'],
  protectedBuild10060Unchanged: true,
  operations: {appStarts: 0,installations: 0,backupsCreated: 0,backupContentsRead: 0,
    containersCopied: 0,restores: 0,deviceSettingsChanged: 0,purchases: 0,deployments: 0,pushes: 0},
}, null, 2) + '\n');
