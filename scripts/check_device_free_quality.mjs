// Local/CI static checks only. No functional tests, network calls, deployment or installation.
import {readdirSync} from 'node:fs';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
import {spawnSync} from 'node:child_process';

const root = fileURLToPath(new URL('../', import.meta.url));
const checks = [
  'check_apple_current_status.mjs',
  'check_payment_reconciliation.mjs',
  'check_android_webview_retirement.mjs',
  'check_owner_net_review.mjs',
  'check_apple_net_allocation.mjs',
  'check_store_net_import.mjs',
  'check_ai_funding_admission.mjs',
  'check_paid_ai_allocation.mjs',
  'check_google_play_rtdn.mjs',
  'check_membership_recovery.mjs',
  'check_annual_subscription_admission.mjs',
  'check_catalog_membership_flows.mjs',
  'check_store_category_parity.mjs',
  'check_catalog_account_world.mjs',
  'check_moderation_support_world.mjs',
  'check_admin_records_world.mjs',
  'check_owner_fulfillment_world.mjs',
  'check_orders_world_presentation.mjs',
  'check_cart_recovery_presentation.mjs',
  'check_cart_review_submission.mjs',
  'check_checkout_review_presentation.mjs',
  'check_cart_visual_continuity.mjs',
  'check_shop_visual_hierarchy.mjs',
  'check_media_visual_hierarchy.mjs',
  'check_youtube_player_load_states.mjs',
  'check_related_video_window.mjs',
  'check_artist_video_scene.mjs',
  'check_music_stage_hierarchy.mjs',
  'check_cinematic_arrival.mjs',
  'check_cinema_reference_pass.mjs',
  'check_direct_order_recovery.mjs',
  'check_cart_checkout_return.mjs',
  'check_shop_product_selection.mjs',
  'check_artist_catalog_workspace.mjs',
  'check_media_discovery_direction.mjs',
  'check_self_explanatory_world.mjs',
  'check_app_faq_boundaries.mjs',
  'check_operating_cost_policy.mjs',
  'check_reminder_delivery_boundaries.mjs',
  'check_interaction_ux.mjs',
  'check_consumer_spatial_ux.mjs',
  'check_home_composition.mjs',
  'check_owner_review_presentation.mjs',
  'check_media_shop_motion.mjs',
  'check_conversation_navigation.mjs',
  'check_chat_support_copy.mjs',
  'check_tab_context.mjs',
  'check_reminder_form_boundaries.mjs',
  'check_experience_scenes.mjs',
  'check_film_entry.mjs',
  'check_cart_media_handoff.mjs',
  'check_videohub_selection_truth.mjs',
  'check_action_interactions.mjs',
  'check_native_action_wrappers.mjs',
  'check_profile_owner_session.mjs',
  'check_feature_session_reset.mjs',
  'check_reference_flow_recovery.mjs',
  'check_music_reference_flow.mjs',
  'check_quickstart_boundaries.mjs',
  'check_notification_boundaries.mjs',
  'check_ai_boundaries.mjs', 'check_android_fulfillment_boundaries.mjs',
  'check_launch_briefing_boundaries.mjs', 'check_settings_boundaries.mjs',
  'check_artist_mutation_boundaries.mjs',
  'check_video_catalog_alias_search.mjs',
  'check_media_return_paths.mjs',
  'check_song_video_handoff.mjs',
  'check_youtube_resume.mjs',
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
  'check_premium_motion_boundaries.mjs',
  'check_skydown_lottie_assets.mjs',
  'check_rive_home_pilot.mjs',
  'check_feedback_boundaries.mjs',
  'check_secondary_screen_feedback.mjs',
  'check_admin_feedback_boundaries.mjs',
  'check_spatial_color_contract.mjs',
  'check_refined_brand_surfaces.mjs',
  'check_workspace_editor_surfaces.mjs',
  'check_connected_workspace_worlds.mjs',
  'check_prompt_experience_boundaries.mjs',
  'check_editorial_experience_boundaries.mjs',
  'check_account_experience_boundaries.mjs',
  'check_operations_experience_boundaries.mjs',
  'check_support_editor_experience.mjs',
  'check_android_catalog_prices.mjs',
  'check_bot_prompt_contract.mjs',
  'check_production_catalog_docs.mjs',
];
if (new Set(checks).size !== checks.length) throw new Error('Duplicate static check registration');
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
