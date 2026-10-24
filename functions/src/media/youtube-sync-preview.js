"use strict";
const {LIMITS, CHANNELS, VIDEO_ID, enabled, draftFromVideo} = require("./youtube-sync-policy");
const {createYouTubeSyncClient} = require("./youtube-sync-client");
const {AVAILABILITY_WRITES_PER_RUN, classifyAvailability, nextAvailability} = require("./youtube-availability-policy");

/** No catalog writes. The caller supplies a transactional reservation and bounded inventories. */
async function buildYouTubeSyncPreview({config, existing = [], pendingDraftIds = [], availabilityStates = {}, reserve,
  apiKey, fetchImpl, now = Date.now()}) {
  if (!enabled(config)) return {paused: true, requests: 0, drafts: [], availabilityReview: []};
  if (!Array.isArray(existing) || existing.length > LIMITS.existingVideos ||
      !Array.isArray(pendingDraftIds) || pendingDraftIds.length > 300 ||
      !availabilityStates || typeof availabilityStates !== "object" || Array.isArray(availabilityStates))
    throw new Error("sync_inventory_limit");
  if (existing.some(row => !VIDEO_ID.test(row.videoId || ""))) throw new Error("sync_existing_id_invalid");
  const client = createYouTubeSyncClient({apiKey, fetchImpl});
  if (typeof reserve !== "function") throw new Error("sync_reservation_required");
  await reserve(now); // A failed attempt consumes the reservation; never silently retry.
  const channelPage = await client.channels(CHANNELS.map(channel => channel.id));
  const expected = new Set(CHANNELS.map(channel => channel.id));
  if (channelPage.items.length !== expected.size || channelPage.items.some(row => !expected.delete(row.id)) || expected.size)
    throw new Error("sync_channel_identity_mismatch");
  const discovered = new Set(), incompleteChannels = [];
  for (const channel of channelPage.items) {
    const page = await client.recent(channel.contentDetails?.relatedPlaylists?.uploads || "");
    for (const row of page.items) {
      const id = row.contentDetails?.videoId;
      if (!VIDEO_ID.test(id || "")) throw new Error("sync_discovery_id_invalid");
      discovered.add(id);
    }
    // This is a bounded recent window, never proof an older upload was deleted.
    if (page.nextPageToken) incompleteChannels.push(channel.id);
  }
  const ids = [...new Set([...discovered, ...existing.map(row => row.videoId)])];
  const details = new Map();
  for (let offset = 0; offset < ids.length; offset += 50) {
    const requested = ids.slice(offset, offset + 50);
    const page = await client.videos(requested);
    for (const row of page.items) {
      if (!requested.includes(row.id) || details.has(row.id)) throw new Error("sync_metadata_identity_mismatch");
      details.set(row.id, row);
    }
  }
  const known = new Set(existing.map(row => row.videoId)), pending = new Set(pendingDraftIds);
  const drafts = [], deferredIds = [];
  for (const id of discovered) {
    if (known.has(id) || pending.has(`youtube-${id}`)) continue;
    const draft = draftFromVideo(details.get(id), now);
    if (!draft) continue;
    if (drafts.length < LIMITS.draftsPerRun) drafts.push(draft);
    else deferredIds.push(id);
  }
  const availabilityProposals = [...known].map(videoId => nextAvailability({videoId,
    previous: availabilityStates[videoId] || null,
    observation: classifyAvailability(videoId, details.get(videoId), true), now})).filter(Boolean);
  // Check every existing ID within the same metadata batches; cap persistence proposals separately.
  availabilityProposals.sort((a, b) => Number(b.needsOwnerReview) - Number(a.needsOwnerReview) || a.videoId.localeCompare(b.videoId));
  const availabilityChanges = availabilityProposals.slice(0, AVAILABILITY_WRITES_PER_RUN);
  const deferredAvailabilityIds = availabilityProposals.slice(AVAILABILITY_WRITES_PER_RUN).map(row => row.videoId);
  const availabilityReview = availabilityChanges.filter(row => row.needsOwnerReview);
  return {paused: false, requests: client.requests, drafts, deferredIds, incompleteChannels,
    availabilityReview, availabilityChanges, deferredAvailabilityIds,
    automaticallyPublished: false, automaticallyHidden: false};
}
module.exports = {buildYouTubeSyncPreview};
