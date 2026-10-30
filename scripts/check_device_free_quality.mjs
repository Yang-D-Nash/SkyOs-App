// Local/CI static checks only. No functional tests, network calls, deployment or installation.
import {readdirSync} from 'node:fs';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
import {spawnSync} from 'node:child_process';

const root = fileURLToPath(new URL('../', import.meta.url));
const checks = [
  'check_quickstart_boundaries.mjs',
  'check_notification_boundaries.mjs',
  'check_ai_boundaries.mjs', 'check_android_fulfillment_boundaries.mjs',
  'check_launch_briefing_boundaries.mjs', 'check_settings_boundaries.mjs',
  'check_screen_components.mjs', 'check_shop_boundaries.mjs', 'check_chat_boundaries.mjs',
  'check_reliability_boundaries.mjs', 'check_media_playback_boundaries.mjs', 'check_backend_syntax.mjs',
  'check_platform_design_parity.mjs',
  'check_merch_maintenance_boundaries.mjs',
  'check_android_checkout_pending.mjs',
  'check_legal_identity_boundaries.mjs',
  'check_collaboration_portfolio_boundaries.mjs',
  'check_artist_home_history_regressions.mjs',
  'check_youtube_sync_boundaries.mjs',
  'check_paid_ai_boundaries.mjs',
  'check_bundled_photo_assets.mjs',
  'check_cinema_contract.mjs',
];
let failed = false;
for (const check of checks) {
  const result = spawnSync(process.execPath, [resolve(root, 'scripts', check)], {cwd: root, stdio: 'inherit'});
  if (result.status !== 0) {
    failed = true;
    process.stderr.write(`${check}: failed${result.error ? ` (${result.error.message})` : ''}\n`);
  }
}
if (process.platform === 'darwin') {
  const appRoot = resolve(root, 'Skydown App');
  const strings = readdirSync(appRoot, {withFileTypes: true})
    .filter(entry => entry.isDirectory() && entry.name.endsWith('.lproj'))
    .map(entry => resolve(appRoot, entry.name, 'Localizable.strings')).sort();
  const result = spawnSync('plutil', ['-lint', ...strings, resolve(appRoot, 'PrivacyInfo.xcprivacy')],
    {cwd: root, stdio: 'inherit'});
  if (result.status !== 0) failed = true;
} else {
  process.stdout.write('Apple plist/strings syntax: skipped outside macOS (not verified).\n');
}
process.stdout.write('Static checks do not replace compilation, runtime/security tests or visual acceptance.\n');
if (failed) process.exitCode = 1;
