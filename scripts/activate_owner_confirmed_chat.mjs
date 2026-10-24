// Narrow, explicitly owner-authorized first rollout. Dry-run unless --apply.
import {createRequire} from 'node:module';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot) throw new Error('Pass installed firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const project = 'skydown-a6add';
const root = `projects/${project}/databases/(default)/documents`;
const policy = {dailyActions: 3000, dailySendAttempts: 500, perUserDailyActions: 200, perUserDailySendAttempts: 50};
const integer = value => ({integerValue: String(value)});
const text = value => ({stringValue: value});
const trueValue = {booleanValue: true};
const command = new Command('operator:activate-confirmed-chat').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const runtime = (await client.get(`/${root}/system/runtimeConfig`)).body;
  const fields = runtime.fields || {};
  if (fields.lockdown?.booleanValue === true || fields.userWritesEnabled?.booleanValue === false) {
    throw new Error('Global lockdown/write stop active; do not override.');
  }
  const previousRevision = Number(fields.directChatOperationsRevision?.integerValue ?? 0);
  if (!Number.isSafeInteger(previousRevision) || previousRevision < 0) throw new Error('Invalid revision.');
  const alreadyConfigured = ['directChatEnabled', 'directChatModerationReady', 'directChatDeletionReady']
    .every(key => fields[key]?.booleanValue === true) && Object.entries(policy)
    .every(([key, value]) => Number(fields.directChatCostPolicy?.mapValue?.fields?.[key]?.integerValue) === value);
  console.log(JSON.stringify({project, policy, alreadyConfigured, apply: process.argv.includes('--apply'),
    scope: 'chat only; no messages, account changes, billing, Rules or other flags'}));
  if (alreadyConfigured || !process.argv.includes('--apply')) return;
  const selected = {
    directChatEnabled: trueValue, directChatModerationReady: trueValue, directChatDeletionReady: trueValue,
    directChatCostPolicy: {mapValue: {fields: Object.fromEntries(Object.entries(policy).map(([key, value]) => [key, integer(value)]))}},
    directChatOperationsRevision: integer(previousRevision + 1),
    directChatSupportEmail: text('skydownent@gmail.com'),
    directChatRetentionMode: text('until_account_deletion_shared_history_removed_for_both'),
    directChatRolloutBasis: text('owner-confirmed-in-chat-2026-10-24; 17 local and 6 emulator tests; no EUR cap'),
  };
  await client.post(`/projects/${project}/databases/(default)/documents:commit`, {writes: [
    {update: {name: `${root}/system/runtimeConfig`, fields: selected},
      updateMask: {fieldPaths: Object.keys(selected)}, currentDocument: {updateTime: runtime.updateTime}},
    {update: {name: `${root}/directChatOperationAudit/owner-first-rollout-20261024`, fields: {
      action: text('owner_confirmed_first_rollout'), note: text('Explicit owner consent in current chat'),
      policy: selected.directChatCostPolicy, revision: integer(previousRevision + 1),
      at: {timestampValue: new Date().toISOString()}, supportEmail: selected.directChatSupportEmail,
      retentionMode: selected.directChatRetentionMode,
    }}, currentDocument: {exists: false}},
  ]});
  console.log('Confirmed chat rollout committed atomically; reread required.');
});
await command.runner()({project, nonInteractive: true});
