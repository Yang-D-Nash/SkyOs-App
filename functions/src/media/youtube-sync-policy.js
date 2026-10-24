"use strict";

const {createHash} = require("node:crypto");
const LIMITS = Object.freeze({runsPerDay: 1, requestsPerRun: 20, channels: 4,
  recentPerChannel: 50, existingVideos: 300, draftsPerRun: 30, availabilityWritesPerRun: 30,
  approvalsPerDay: 30, responseBytes: 1024 * 1024});
const CHANNELS = Object.freeze([
  {id: "UC_xjbhg6i1BGUf8KT81n0hw", name: "Skydown"},
  {id: "UCZvmwF2LfoymceARTsyXSUw", name: "ZweiZwei"},
  {id: "UCHeJwXBz7aMFiwgzCL_nqGQ", name: "Adnan"},
  {id: "UC7CFoMiZa5fOg5tdlNvHGcQ", name: "Tangajoe007"},
]);
const VIDEO_ID = /^[A-Za-z0-9_-]{11}$/;
function enabled(config) {
  return config?.enabled === true && config?.costPolicyReviewed === "youtube-sync-v1";
}
function reserveDay(previous = {}, now) {
  if (!Number.isFinite(now)) throw new Error("sync_clock_invalid");
  const day = new Date(now).toISOString().slice(0, 10);
  if (previous.day === day && (!Number.isSafeInteger(previous.runs) || previous.runs >= LIMITS.runsPerDay))
    throw new Error("sync_daily_limit");
  // Reserve the full allowance before any provider IO. No automatic refunds/retries.
  const approvals = previous.day === day ? previous.approvals ?? 0 : 0;
  if (!Number.isSafeInteger(approvals) || approvals < 0 || approvals > LIMITS.approvalsPerDay)
    throw new Error("sync_budget_invalid");
  return {day, runs: 1, reservedRequests: LIMITS.requestsPerRun, reservedDraftWrites: LIMITS.draftsPerRun,
    reservedAvailabilityWrites: LIMITS.availabilityWritesPerRun, approvals};
}
function reserveApproval(previous = {}, now) {
  if (!Number.isFinite(now)) throw new Error("sync_clock_invalid");
  const day = new Date(now).toISOString().slice(0, 10);
  const current = previous.day === day ? previous : {day, runs: 0, reservedRequests: 0,
    reservedDraftWrites: 0, reservedAvailabilityWrites: 0, approvals: 0};
  const count = current.approvals ?? 0;
  if (!Number.isSafeInteger(count) || count < 0 || count >= LIMITS.approvalsPerDay)
    throw new Error("sync_approval_daily_limit");
  // One provider recheck per approval attempt; failures consume a slot too.
  return {...current, approvals: count + 1};
}
function draftFromVideo(video, now) {
  if (!Number.isFinite(now)) throw new Error("sync_clock_invalid");
  const channel = CHANNELS.find(item => item.id === video?.snippet?.channelId);
  const published = Date.parse(video?.snippet?.publishedAt);
  if (!VIDEO_ID.test(video?.id || "") || !channel || video?.status?.privacyStatus !== "public" ||
      video?.status?.embeddable !== true || !Number.isFinite(published) || published > now) return null;
  const title = String(video.snippet.title || "").trim().slice(0, 180);
  if (!title) return null;
  const source = {videoId: video.id, channelId: channel.id, channelName: channel.name,
    title, publishedAtMillis: published, embeddable: true};
  return {id: `youtube-${video.id}`, status: "pending_review", source,
    sourceFingerprint: createHash("sha256").update(JSON.stringify(source)).digest("hex"),
    observedAtMillis: now};
}
function approvalPlan(draft, review, now) {
  if (draft?.status !== "pending_review" || !draft.sourceFingerprint ||
      review?.expectedSourceFingerprint !== draft.sourceFingerprint) throw new Error("sync_draft_conflict");
  if (!Number.isFinite(draft.source?.publishedAtMillis) || !Number.isFinite(now) ||
      draft.id !== `youtube-${draft.source?.videoId}`) throw new Error("sync_draft_invalid");
  const rebuilt = draftFromVideo({id: draft.source?.videoId, snippet: {channelId: draft.source?.channelId,
    title: draft.source?.title, publishedAt: new Date(draft.source?.publishedAtMillis).toISOString()},
  status: {privacyStatus: "public", embeddable: draft.source?.embeddable}}, now);
  if (!rebuilt || rebuilt.sourceFingerprint !== draft.sourceFingerprint ||
      !Number.isFinite(draft.observedAtMillis) || draft.observedAtMillis > now || now - draft.observedAtMillis > 86400000)
    throw new Error("sync_draft_recheck_required");
  const title = typeof review.title === "string" ? review.title.trim() : "";
  if (!title || title.length > 180 || /[\u0000-\u001f]/.test(title)) throw new Error("sync_title_invalid");
  if (!["music", "performance", "backstage", "film"].includes(review.category)) throw new Error("sync_category_required");
  if (!["videos", "shorts", "streams"].includes(review.format)) throw new Error("sync_format_required");
  if (!Array.isArray(review.artists) || review.artists.length > 20 || review.artists.some(name =>
    typeof name !== "string" || !name.trim() || name.trim().length > 100 || /[\u0000-\u001f]/.test(name)))
    throw new Error("sync_credits_invalid");
  const artists = [...new Set(review.artists.map(name => name.trim()))];
  if (["music", "performance"].includes(review.category) && !artists.length) throw new Error("sync_artist_required");
  if (review.replacesVideoId) throw new Error("sync_replacement_requires_separate_verified_workflow");
  // Return a proposal only. The writer must transactionally prevent duplicate sources,
  // recheck provider visibility and preserve existing hand-edited catalog records.
  return {draftId: draft.id, sourceFingerprint: draft.sourceFingerprint,
    sourceFileID: draft.source.videoId, sourceChannelID: draft.source.channelId,
    title, catalogCategory: review.category, sourceContentKind: review.format, catalogArtistNames: artists,
    externalURL: `https://www.youtube.com/watch?v=${draft.source.videoId}`,
    embedURL: `https://www.youtube.com/embed/${draft.source.videoId}`};
}
module.exports = {LIMITS, CHANNELS, VIDEO_ID, enabled, reserveDay, reserveApproval, draftFromVideo, approvalPlan};
