// Read-only, masked Firestore readiness snapshot. Never print credentials or raw user data.
import {createRequire} from 'node:module';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot) throw new Error('Pass installed firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const project = 'skydown-a6add';
const decode = value => {
  if (!value) return null;
  if ('booleanValue' in value) return value.booleanValue;
  if ('integerValue' in value) return Number(value.integerValue);
  if ('doubleValue' in value) return value.doubleValue;
  if ('stringValue' in value) return value.stringValue;
  if ('timestampValue' in value) return value.timestampValue;
  return null;
};
const specs = [
  ['system/runtimeConfig', ['lockdown', 'budgetLockdownEnabled', 'directChatEnabled',
    'directChatModerationReady', 'directChatDeletionReady', 'directChatCostPolicy.dailyActions',
    'directChatCostPolicy.dailySendAttempts', 'directChatCostPolicy.perUserDailyActions',
    'directChatCostPolicy.perUserDailySendAttempts']],
  ['adminConfig/projectBillingSnapshot', ['monthKey', 'currency', 'totalActualCostMicros', 'updatedAt']],
  ['appConfig/founderBriefing', ['enableExternalMusicLookup']],
];
const command = new Command('operator:read-update-cost-readiness').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const rows = [];
  for (const [document, fields] of specs) {
    const queryParams = fields.map(field => `mask.fieldPaths=${encodeURIComponent(field)}`).join('&');
    try {
      const response = await client.get(`/projects/${project}/databases/(default)/documents/${document}?${queryParams}`);
      const data = response.body.fields || {};
      const selected = {};
      for (const field of fields) {
        let current = {mapValue: {fields: data}};
        for (const segment of field.split('.')) current = current?.mapValue?.fields?.[segment];
        selected[field] = decode(current);
      }
      rows.push({document, exists: true, fields: selected});
    } catch (error) {
      const status = error.status || error.statusCode || error.context?.response?.statusCode;
      rows.push({document, exists: status === 404 ? false : null,
        error: status === 404 ? 'not_found' : 'read_failed'});
    }
  }
  console.log(JSON.stringify({project, readOnly: true, observedAt: new Date().toISOString(), rows}, null, 2));
});
await command.runner()({project, nonInteractive: true});
