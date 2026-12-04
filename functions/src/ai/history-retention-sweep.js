"use strict";

// Server-side backstop for AI chat history retention. The apps prune to the user's 1/3/7/30-day choice
// while they are in use; this weekly sweep removes what inactive accounts leave behind beyond the
// 30-day maximum, so no history outlives the longest retention a user can pick.
const MAX_RETENTION_DAYS = 30;
const PAGE_SIZE = 400;
const MAX_PAGES_PER_GROUP = 50;
const DAY_MILLIS = 24 * 60 * 60 * 1000;
const GROUPS = Object.freeze([["aiEntries", "createdAt"], ["aiSessions", "updatedAt"]]);

function createAiHistoryRetentionSweep({firestore, logger, timestampFromMillis, now = () => Date.now()}) {
  return async () => {
    const cutoff = timestampFromMillis(now() - MAX_RETENTION_DAYS * DAY_MILLIS);
    const deleted = {aiEntries: 0, aiSessions: 0};
    let truncated = false;
    for (const [group, field] of GROUPS) {
      for (let page = 0; ; page += 1) {
        if (page >= MAX_PAGES_PER_GROUP) {
          truncated = true;
          break;
        }
        const snapshot = await firestore.collectionGroup(group).where(field, "<", cutoff).limit(PAGE_SIZE).get();
        if (snapshot.empty) break;
        const batch = firestore.batch();
        snapshot.docs.forEach((document) => batch.delete(document.ref));
        await batch.commit();
        deleted[group] += snapshot.size;
        if (snapshot.size < PAGE_SIZE) break;
      }
    }
    // A truncated run continues next week; the per-run cap bounds cost and runtime.
    logger.info("AI history retention sweep", {deleted, truncated, maxRetentionDays: MAX_RETENTION_DAYS});
    return {deleted, truncated};
  };
}

module.exports = {createAiHistoryRetentionSweep, MAX_RETENTION_DAYS};
