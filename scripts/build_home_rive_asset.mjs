// Regenerate original local development assets only. No login, publish, upload or device operation.
import assert from 'node:assert/strict';
import {readFileSync, writeFileSync, mkdirSync} from 'node:fs';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
import {spawnSync} from 'node:child_process';
import {createHash} from 'node:crypto';
const root = fileURLToPath(new URL('../', import.meta.url));
const [cli, workOutput] = process.argv.slice(2);
assert(cli?.startsWith('/Volumes/SkyOS-Workspace/IDE/'));
assert(workOutput?.startsWith('/Volumes/SkyOS-Workspace/IDE/'));
mkdirSync(workOutput, {recursive: true});
const env = {...process.env, XDG_CONFIG_HOME: resolve(workOutput, 'config')};
function run(args) {
  const result = spawnSync(cli, args, {cwd: root, env, encoding: 'utf8', timeout: 20000});
  assert.equal(result.status, 0, result.stderr || result.stdout);
  return result.stdout;
}
assert.equal(run(['--version']).trim(), 'rive 1.8.0');
run(['analytics', 'off']);
const project = 'tools/motion/rive-home';
const report = JSON.parse(run([project, '--once', '--format=json']));
assert.equal(report.success, true);
const asset = readFileSync(resolve(root, project, 'build/skydown_home_world.riv'));
assert.equal(asset.subarray(0, 4).toString(), 'RIVE'); assert(asset.length < 16384);
const digest = value => createHash('sha256').update(value).digest('hex');
const manifestPath = resolve(root, project, 'asset-manifest.json');
const manifest = JSON.parse(readFileSync(manifestPath, 'utf8'));
manifest.sourceSha256 = digest(readFileSync(resolve(root, project, 'scene.rml')));
manifest.assetSha256 = digest(asset); manifest.assetBytes = asset.length;
for (const path of ['Skydown App/Resources/Motion/skydown_home_world.riv', 'androidApp/src/main/res/raw/skydown_home_world.riv']) {
  writeFileSync(resolve(root, path), asset);
}
writeFileSync(manifestPath, JSON.stringify(manifest, null, 2) + '\n');
console.log(`Offline Home asset rebuilt and paired: ${asset.length} bytes per platform; no publishing.`);
