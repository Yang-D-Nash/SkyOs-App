"use strict";
const {VIDEO_ID, approvalPlan} = require("./youtube-sync-policy");

/** Proposal for a separate revision-checked writer; never a title-based auto replacement. */
function replacementPlan({existing, draft, review, now}) {
  if (!existing || typeof existing.id !== "string" || !/^[A-Za-z0-9_-]{1,160}$/.test(existing.id) ||
      !VIDEO_ID.test(existing.sourceFileID || "") || existing.sourceProvider !== "youtube" ||
      typeof existing.version !== "string" || !existing.version || existing.version.length > 256)
    throw new Error("replacement_existing_invalid");
  if (review?.confirmedExistingVideoId !== existing.sourceFileID || review?.expectedVersion !== existing.version)
    throw new Error("replacement_confirmation_required");
  if (draft?.source?.videoId === existing.sourceFileID) throw new Error("replacement_same_video");
  const approved = approvalPlan(draft, {...review, replacesVideoId: undefined}, now);
  // Source-only patch: curated title, song/work IDs, participants and owner visibility survive.
  return {kind: "replace_source_proposal", documentId: existing.id, expectedVersion: existing.version,
    sourceFingerprint: approved.sourceFingerprint, draftId: approved.draftId,
    sourcePatch: {sourceFileID: approved.sourceFileID, sourceChannelID: approved.sourceChannelID,
      sourceContentKind: approved.sourceContentKind, externalURL: approved.externalURL, embedURL: approved.embedURL},
    previousSource: {videoId: existing.sourceFileID,
      url: `https://www.youtube.com/watch?v=${existing.sourceFileID}`},
    preserveFields: ["id", "title", "catalogSongID", "catalogSongTitle", "catalogArtistNames",
      "catalogCategory", "isPublic", "isHomeFeatured"],
    requiresFreshProviderCheck: true, requiresDuplicateSourceCheck: true,
    automaticallyPublished: false};
}
module.exports = {replacementPlan};
