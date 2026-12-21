import {readFileSync, readdirSync} from 'node:fs';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
const root = fileURLToPath(new URL('../', import.meta.url));
const read = path => readFileSync(resolve(root, path), 'utf8');
const violations = [];
const android = 'androidApp/src/main/java/com/nash/skyos/';
const nativeStore = read('Skydown App/ViewModels/Settings/AppNotificationStore.swift');
const nativeInbox = read('Skydown App/Views/Settings/AppNotificationCenterView.swift');
const androidModel = read(android + 'ui/viewmodel/AppNotificationViewModel.kt');
const androidInbox = read(android + 'ui/screen/AppNotificationFeature.kt');
const androidInboxRow = read(android + 'ui/component/NotificationInboxRow.kt');
if (!nativeStore.includes('defer { if isCurrent(token) { busy = false } }') ||
    !androidModel.includes('finally { if (isCurrent(token))') || !androidModel.includes('accountIsCurrent()')) {
  violations.push('notification state: stale finally and replies must remain account/generation scoped');
}
for (const source of [nativeStore, androidModel]) {
  if (!source.includes('takePendingTarget()') || !source.includes('readWarning') || !source.includes('pendingTarget')) {
    violations.push('notification state: resolved target and unconfirmed read must remain separate');
  }
}
if (!nativeInbox.includes('store.bindSession(id: identity') || !nativeInbox.includes('account.currentSessionIdentity == identity') ||
    !nativeInbox.includes('Button(AppLocalized.text("settings.app_notification_center.open_target"') || !nativeInbox.includes('consumedInitialEventID != initialEventID') ||
    !androidInbox.includes('key(uid, sessionEpoch)') || !androidInbox.includes('rememberSaveableStateHolder()') ||
    !androidInbox.includes('inboxState.removeState("inbox")') || !androidInbox.includes('model.takePendingTarget()?.let(navigate)') ||
    !androidInbox.includes('consumedInitialEvent != initialEvent')) {
  violations.push('notification UI: session-bound route recovery, one-shot event consumption and scoped return state required');
}
if (!nativeInbox.includes('OrderView(initialOrderID: target.reference)') ||
    !androidInbox.includes('onOpenOrders = { order = it }') ||
    !androidInbox.includes('OrderScreen(onClose = { order = null }, initialOrderID = selectedOrder)') ||
    !androidInbox.includes('BackHandler { order = null }') ||
    !androidInbox.includes('inboxState.SaveableStateProvider("inbox")')) {
  violations.push('notification order routes must return to the same account-bound inbox');
}
if (!androidInboxRow.includes('.clickable(enabled = enabled, role = Role.Button, onClick = onOpen)') ||
    !androidInboxRow.includes('IconButton(onClick = onMarkRead, enabled = enabled') ||
    !androidInboxRow.includes('if (!item.read) stateDescription = unreadLabel')) {
  violations.push('notification row requires separate read and navigation actions and a spoken unread state');
}
for (const file of ['model/chat/AppNotification.kt', 'ui/viewmodel/AppNotificationViewModel.kt', 'ui/screen/AppNotificationFeature.kt',
  'ui/component/NotificationInboxRow.kt']) {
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
