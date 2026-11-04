// Approved local artwork checks only. No sign-in, publish, network, account or device operations.
import assert from 'node:assert/strict';
import {readFileSync, mkdirSync, writeFileSync} from 'node:fs';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
import {spawnSync} from 'node:child_process';
import {createHash} from 'node:crypto';

const root = fileURLToPath(new URL('../../', import.meta.url));
const [cli, output] = process.argv.slice(2);
assert(cli?.startsWith('/Volumes/SkyOS-Workspace/IDE/'), 'Use a reviewed portable CLI on the SSD');
assert(output?.startsWith('/Volumes/SkyOS-Workspace/IDE/'), 'Keep reports and captures on the SSD');
mkdirSync(output, {recursive: true});
const project = 'tools/motion/rive-home';
const environment = {...process.env, XDG_CONFIG_HOME: resolve(output, 'config')};
function run(args) {
  assert(!args.some(value => /publish|login|push|pull|serve|allow-net/.test(value)), 'Local build/capture only');
  const result = spawnSync(cli, args, {cwd: root, env: environment, encoding: 'utf8', timeout: 20000});
  assert.equal(result.status, 0, result.stderr || result.stdout || String(result.error));
  return result.stdout;
}
run(['analytics', 'off']);
assert.equal(run(['--version']).trim(), 'rive 1.8.0');
const summary = JSON.parse(run(['inspect', project, '--summary']));
assert.deepEqual(summary.problems, []);
assert.equal(summary.artboards.length, 1);
assert.equal(summary.artboards[0].name, 'SkydownLightWorld');
assert.equal(summary.artboards[0].types.StateMachine, 1);
assert.equal(summary.artboards[0].types.AnimationState, 6);
assert.equal(summary.artboards[0].types.Shape, 6);
assert.deepEqual(summary.events, []);
assert.equal(summary.roots.types.ViewModelPropertyBoolean, 3);
const source = readFileSync(resolve(root, project, 'scene.rml'), 'utf8');
assert(!/ScriptAsset|OpenUrlEvent|AudioAsset|FontAsset|ImageAsset|https?:|loopValue=/.test(source));

const captures = [];
const digest = bytes => createHash('sha256').update(bytes).digest('hex');
function capture(name, args, expected) {
  const png = resolve(output, name + '.png'), data = resolve(output, name + '.json');
  run([project, '--screenshot=' + png, '--data-dump=' + data, ...args]);
  const bytes = readFileSync(png), model = JSON.parse(readFileSync(data, 'utf8'));
  assert.equal(bytes.readUInt32BE(16), 960); assert.equal(bytes.readUInt32BE(20), 480);
  assert.equal(model.artboard, 'SkydownLightWorld'); assert.equal(model.stateMachine, 'LightWorld');
  assert.equal(model.viewModel.viewModel, 'LightWorldState');
  assert.equal(model.viewModel.properties.length, 3);
  for (const item of model.viewModel.properties) {
    assert.equal(item.type, 'boolean'); assert.equal(item.value, expected[item.name], item.name);
  }
  return {name, ...expected, sha256: digest(bytes)};
}
for (let flags = 0; flags < 8; flags++) {
  const state = {pressed: !!(flags & 1), lightTheme: !!(flags & 2), active: !!(flags & 4)};
  captures.push(capture('state-' + flags, [
    ...Object.entries(state).map(([name, value]) => `--data=${name}=${value}`), '--advance=400ms',
  ], state));
}
assert.equal(new Set(captures.map(value => value.sha256)).size, 8, 'All authored input combinations must produce distinct frames');
const roundTrip = capture('press-return', ['--data=pressed=false', '--data=lightTheme=false', '--data=active=true',
  '--advance=400ms', '--data=pressed=true', '--advance=250ms', '--data=pressed=false', '--advance=400ms'],
{pressed: false, lightTheme: false, active: true});
assert.equal(roundTrip.sha256, captures[4].sha256, 'Release must return to the original settled pose');
const lightRoundTrip = capture('theme-return', ['--data=pressed=false', '--data=active=true', '--data=lightTheme=false',
  '--advance=400ms', '--data=lightTheme=true', '--advance=300ms', '--data=lightTheme=false', '--advance=400ms'],
{pressed: false, lightTheme: false, active: true});
assert.equal(lightRoundTrip.sha256, captures[4].sha256, 'Theme return must not accumulate a shifted pose');
writeFileSync(resolve(output, 'report.json'), JSON.stringify({cli: '1.8.0', captures, roundTrip, lightRoundTrip,
  limits: 'CLI artwork only; not native renderer, lifecycle, accessibility, FPS or energy acceptance'}, null, 2));
console.log('Rive artwork: 8 rendered/data-bound states and press/theme round trips passed. No native runtime or device-performance acceptance.');
