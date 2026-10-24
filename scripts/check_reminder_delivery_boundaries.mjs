// Static source guard only; does not execute delivery, Firebase or tests.
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const worker = read('functions/src/reminders/delivery-worker.js');
const root = read('functions/index.js');
const failures = [];
if (worker.split('\n').length > 180) failures.push('Keep delivery module focused.');
if (/status:\s*["']completed["']/.test(worker)) failures.push('Delivery must not complete user work.');
for (const required of ['tx.create(operation', 'existing.exists', 'attemptId', 'review_required',
  'accepted_by_transport', 'reminder.exists', 'page < 5', '.limit(200)', 'accountCommerceLifecycle']) {
  if (!worker.includes(required)) failures.push(`Missing delivery constraint: ${required}`);
}
if (!root.includes('}, createReminderDeliveryWorker({')) failures.push('Worker not wired.');
if (failures.length) { process.stderr.write(failures.join('\n') + '\n'); process.exitCode = 1; }
else console.log('Reminder delivery source boundaries OK; no runtime, safety or delivery guarantee.');
