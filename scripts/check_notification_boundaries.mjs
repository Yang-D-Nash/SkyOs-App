import {readFileSync, readdirSync} from 'node:fs';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
const root = fileURLToPath(new URL('../', import.meta.url));
const read = path => readFileSync(resolve(root, path), 'utf8');
const violations = [];
const android = 'androidApp/src/main/java/com/nash/skyos/';
for (const file of ['model/chat/AppNotification.kt', 'ui/viewmodel/AppNotificationViewModel.kt', 'ui/screen/AppNotificationFeature.kt']) {
  const source = read(android + file);
  if (/^import com\.google\.firebase/m.test(source) || source.split('\n').length > 300) violations.push(file);
}
for (const file of ['Models/Settings/AppNotification.swift', 'ViewModels/Settings/AppNotificationStore.swift', 'Views/Settings/AppNotificationCenterView.swift']) {
  const source = read('Skydown App/' + file);
  if (/^import Firebase/m.test(source) || source.split('\n').length > 300) violations.push(file);
}
for (const file of readdirSync(resolve(root, 'functions/src/notifications')).filter(x => x.endsWith('.js'))) {
  if (read('functions/src/notifications/' + file).split('\n').length > 250) violations.push(file + ': module size');
}
const dispatch = read('functions/src/notifications/dispatch.js');
for (const required of ['NOTIFICATIONS_V1_ENABLED', 'config.enabled === true', 'config.globalDaily', 'config.userDaily', 'access.deliverable(item)', 'row.status !== "queued"']) {
  if (!dispatch.includes(required)) violations.push('dispatch missing ' + required);
}
const api = read('functions/src/notifications/api.js');
for (const required of ['!request.app', 'data.uid !== uid', 'data.generation', 'readAccountWriteLifecycle', 'revision !== revision']) {
  if (!api.includes(required)) violations.push('api missing ' + required);
}
if (!read('functions/src/notifications/exports.js').includes('enforceAppCheck: true')) violations.push('App Check export');
if (violations.length) { console.error(violations.join('\n')); process.exitCode = 1; }
else console.log('Notification boundaries OK (static only; no delivery/security acceptance).');
