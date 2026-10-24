"use strict";
const {LIMITS, draftFromVideo} = require("./youtube-sync-policy");

/** Private staging only. No publication, deletion, public catalog mutation or media storage. */
function createYouTubeSyncDraftRepository({firestore}) {
  const drafts = firestore.collection("youtubeCatalogDraftsPrivate");
  return {
    async listPending() {
      const snapshot = await drafts.where("status", "==", "pending_review")
          .orderBy("observedAtMillis", "desc").limit(20).get();
      return snapshot.docs.map(doc => ({id: doc.id, ...doc.data()}));
    },
    async saveNew(preview) {
      if (preview.paused) return {created: 0};
      if (!Array.isArray(preview.drafts) || preview.drafts.length > LIMITS.draftsPerRun)
        throw new Error("sync_draft_write_limit");
      const normalized = preview.drafts.map(draft => {
        if (!Number.isFinite(draft.source?.publishedAtMillis) || !Number.isFinite(draft.observedAtMillis))
          throw new Error("sync_draft_invalid");
        const checked = draftFromVideo({id: draft.source.videoId,
          snippet: {channelId: draft.source.channelId, title: draft.source.title,
            publishedAt: new Date(draft.source.publishedAtMillis).toISOString()},
          status: {privacyStatus: "public", embeddable: draft.source.embeddable}}, draft.observedAtMillis);
        if (!checked || checked.id !== draft.id || checked.sourceFingerprint !== draft.sourceFingerprint)
          throw new Error("sync_draft_invalid");
        return checked;
      });
      if (new Set(normalized.map(draft => draft.id)).size !== normalized.length) throw new Error("sync_draft_duplicate");
      if (!normalized.length) return {created: 0};
      return firestore.runTransaction(async tx => {
        const refs = normalized.map(draft => drafts.doc(draft.id));
        const existing = await tx.getAll(...refs);
        let created = 0;
        normalized.forEach((draft, index) => {
          // Preserve reviewed/rejected/edited drafts across repeated discovery and retries.
          if (existing[index].exists) return;
          tx.create(refs[index], draft);
          created++;
        });
        return {created};
      });
    },
  };
}
module.exports = {createYouTubeSyncDraftRepository};
