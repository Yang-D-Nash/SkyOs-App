// Source contract only; native keyboard, Firestore transactions and OS notification delivery need separate acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
const swift = read(ios + 'Views/Home/HomeReminderComposerSheet.swift');
const kotlin = read(android + 'ui/component/HomeReminderCaptureSheet.kt');
for (const [source, limit] of [[swift, 180], [kotlin, 180],
  [read(android + 'productivity/ReminderCreationController.kt'), 110],
  [read(android + 'productivity/ReminderDateSelection.kt'), 80]]) {
  assert(source.split('\n').length <= limit, 'Keep reminder components focused');
  assert(!/import (Firebase|com\.google\.firebase)|URLSession|httpsCallable|repeatForever|infiniteRepeatable/.test(source),
    'Reminder UI/state must not own infrastructure or decoration loops');
}
assert(swift.includes('.safeAreaInset(edge: .bottom)') && swift.includes('isLoading: mutation.isSaving') &&
  swift.includes('if await mutation.perform') && swift.includes('let requestedDate = dueAt'),
  'iOS save stays visible, locks its payload and dismisses only after acknowledgement');
assert(swift.includes('common.cancel') && kotlin.includes('common_cancel') && kotlin.includes('endEditing(); dateOpen = true') &&
  kotlin.includes('endEditing(); timeOpen = true'), 'Cancel must be explicit; Android picker entry dismisses the keyboard');
const home = read(android + 'ui/screen/HomeScreen.kt');
assert(!home.includes('private fun HomeReminderCaptureSheet(') && home.includes('viewModel.createReminder(title, due) {') &&
  home.includes('!viewModel.reminderCreationState.value.saving') && home.includes('reminderDraftCurrent') &&
  home.includes('.imePadding().verticalScroll(reminderScroll)'), 'Reminder wiring must retain its draft until acknowledgement and reject stale session drafts');
for (const path of [ios + 'Services/App/FirebaseHomeReminderWriter.swift', android + 'data/repository/FirebaseReminderCreationWriter.kt']) {
  const source = read(path);
  assert(source.includes('runTransaction') && source.includes('request.id') && source.includes('scheduled'),
    'Explicit retries use the same document and must not reactivate an unrelated reminder');
  assert(source.split('\n').length < 100, 'Reminder adapter must remain focused');
}
const model = read(ios + 'ViewModels/Merchandise/MerchandiseViewModel.swift');
assert(model.includes('uid == expectedUID') && model.includes('guard isCurrentSession(), Auth.auth().currentUser?.uid == uid'),
  'iOS dispatch and completion retain current account context');
console.log('Reminder source contracts: explicit cancel, retained draft, account-bound acknowledgement, stable retry reference and bounded adapters. Not native/device or Rules proof.');
const captures = read(android + 'data/repository/FirebaseHomeCaptureWriter.kt');
const captureController = read(android + 'productivity/HomeCaptureController.kt');
assert(!/import (android\.|com\.google\.firebase)/.test(captureController) && captureController.split('\n').length < 110,
  'Capture state must remain SDK-free and focused');
assert(read(android + 'ui/viewmodel/HomeViewModel.kt').includes('captureController.create(session, collection, title, content, dueMillis)'),
  'Production must delegate to the tested state machine');
assert(captures.includes('runTransaction') && captures.includes('document(request.id)') &&
  captures.includes('payload.all') && captures.includes('check(session() == request.session)'),
  'Task/note capture keeps its frozen reference and checks the account around transaction reads');
assert(captures.split('\n').length < 100 &&
  !/com\.google\.firebase/.test(read(android + 'productivity/HomeCaptureRequest.kt')),
  'Capture request remains SDK-free and the writer focused');
