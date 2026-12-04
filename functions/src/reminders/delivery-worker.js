"use strict";

const {randomUUID, createHash} = require("node:crypto");

/** Bounded delivery worker. Transport acceptance is not device delivery or user completion.
 * A claimed attempt is never automatically repeated after an ambiguous crash/timeout.
 * Operations live outside user-writable reminder documents.
 */
const DELIVERY_WINDOW_MS = 24 * 60 * 60 * 1000;

function createReminderDeliveryWorker({firestore, timestampNow, timestampFromMillis, serverTimestamp, sendPush, logger,
  now = Date.now}) {
  return async () => {
    const dueAt = timestampNow();
    const deadline = now() + 90000;
    let cursor = null;
    let scanned = 0;
    let attempted = 0;
    // Existing documents do not have a delivery queue field. Scan bounded pages without
    // re-enqueuing settled attempts. A dedicated indexed queue is a later migration.
    // Audit 04.12.: processed reminders stay "scheduled" until the user completes them, so an unbounded
    // scan re-read every one of them every 5 minutes (and starved new ones past 1000). A push later than
    // the window is no longer useful; settled candidates are skipped before the claim transaction.
    const windowStart = timestampFromMillis(dueAt.toMillis() - DELIVERY_WINDOW_MS);
    for (let page = 0; page < 5 && now() < deadline; page += 1) {
      let query = firestore.collectionGroup("reminders")
          .where("status", "==", "scheduled").where("scheduledAt", ">", windowStart).where("scheduledAt", "<=", dueAt)
          .orderBy("scheduledAt", "asc").limit(200);
      if (cursor) query = query.startAfter(cursor);
      const rows = await query.get();
      if (rows.empty) break;
      for (const candidate of rows.docs) {
        if (now() >= deadline) break;
        scanned += 1;
        if (candidate.data().notificationStatus) continue;
        const ref = candidate.ref;
        const path = ref.path.split("/");
        if (path.length !== 4 || path[0] !== "users" || path[2] !== "reminders") continue;
        const uid = path[1];
        const key = createHash("sha256").update(ref.path).digest("hex");
        const operation = firestore.collection("reminderDeliveryOperations").doc(key);
        const attemptId = randomUUID();
        const claimed = await firestore.runTransaction(async (tx) => {
          const [snapshot, existing, account] = await Promise.all([
            tx.get(ref), tx.get(operation),
            tx.get(firestore.collection("accountCommerceLifecycle").doc(uid)),
          ]);
          if (!snapshot.exists || existing.exists || account.data()?.status === "deleting") return null;
          const data = snapshot.data();
          const scheduled = data.scheduledAt?.toMillis?.();
          if (data.status !== "scheduled" || !Number.isFinite(scheduled) || scheduled > dueAt.toMillis() ||
              data.notificationStatus) return null;
          tx.create(operation, {attemptId, status: "claimed", claimedAt: serverTimestamp(),
            reminderPath: ref.path, uid});
          return data;
        });
        if (!claimed) continue;
        attempted += 1;
        let outcome;
        try {
          // Recheck after claiming: cancellation/deletion may have won since the transaction.
          // There remains an unavoidable race between this read and the external push.
          const latest = await ref.get();
          if (!latest.exists || latest.data().status !== "scheduled" ||
              latest.data().scheduledAt?.toMillis?.() !== claimed.scheduledAt.toMillis()) {
            outcome = {notificationStatus: "skipped_changed"};
          } else {
            const result = await sendPush({uid, reminderId: ref.id,
              title: String(claimed.title || "Erinnerung fällig").slice(0, 120),
              body: String(claimed.body || "Deine Erinnerung ist fällig. Öffne 22kydwn für Details.").slice(0, 240)});
            outcome = {
              notificationStatus: result.noTokens ? "failed_no_tokens" :
                (result.sentCount > 0 ? "accepted_by_transport" : "failed_delivery"),
              notificationSentCount: result.sentCount,
              notificationFailedCount: result.failedCount,
              invalidPushTokenCount: result.invalidTokenIds.length,
            };
          }
        } catch {
          // Provider may already have accepted the push. No blind automatic resend.
          outcome = {notificationStatus: "review_required"};
        }
        await firestore.runTransaction(async (tx) => {
          const [record, reminder] = await Promise.all([tx.get(operation), tx.get(ref)]);
          if (record.data()?.attemptId !== attemptId) return;
          tx.update(operation, {status: outcome.notificationStatus, finishedAt: serverTimestamp()});
          if (reminder.exists && reminder.data().status === "scheduled" &&
              reminder.data().scheduledAt?.toMillis?.() === claimed.scheduledAt.toMillis()) {
            // Never recreate a deleted document or overwrite a user completion/cancellation.
            tx.update(ref, {...outcome, notificationProcessedAt: serverTimestamp()});
          }
        });
      }
      cursor = rows.docs.at(-1);
      if (rows.size < 200) break;
    }
    logger.info("Reminder delivery scan finished", {scanned, attempted,
      bounded: scanned >= 1000 || now() >= deadline});
  };
}

module.exports = {createReminderDeliveryWorker};
