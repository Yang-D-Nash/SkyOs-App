"use strict";
const {VIDEO_ID, LIMITS} = require("./youtube-sync-policy");

const CONFIRMATION_GAP_MS = 24 * 60 * 60 * 1000;
const AVAILABILITY_WRITES_PER_RUN = LIMITS.availabilityWritesPerRun;
const STATES = new Set(["metadata_available", "suspected_unavailable", "unavailable_review",
  "not_public_review", "embedding_restricted", "restored_review"]);

/** Only absence from a successful exact-ID metadata request is evidence of missing. */
function classifyAvailability(videoId, video, requestSucceeded) {
  if (!VIDEO_ID.test(videoId || "")) throw new Error("availability_id_invalid");
  if (requestSucceeded !== true) return "unknown";
  if (!video) return "missing";
  if (video.id !== videoId || !["public", "private", "unlisted"].includes(video.status?.privacyStatus)) return "unknown";
  if (video.status.privacyStatus !== "public") return "not_public";
  if (video.status.embeddable === false) return "embedding_restricted";
  return video.status.embeddable === true ? "metadata_available" : "unknown";
}

/** Pure proposal. Never changes visibility, source IDs, credits or owner decisions. */
function nextAvailability({videoId, previous = null, observation, now}) {
  if (!VIDEO_ID.test(videoId || "") || !Number.isFinite(now)) throw new Error("availability_input_invalid");
  if (previous && (previous.videoId !== videoId || !STATES.has(previous.status))) throw new Error("availability_state_invalid");
  if (observation === "unknown") return null; // Offline, quota, auth and malformed responses are not removal.
  const priorCount = previous?.missingConfirmations ?? 0;
  if (!Number.isSafeInteger(priorCount) || priorCount < 0 || priorCount > 2) throw new Error("availability_count_invalid");
  const first = previous?.firstMissingAtMillis;
  if (previous && (!Number.isFinite(previous.observedAtMillis) || previous.observedAtMillis > now ||
      priorCount > 0 && (!Number.isFinite(first) || first > now))) throw new Error("availability_timestamp_invalid");
  let status, missingConfirmations = 0, firstMissingAtMillis = null;
  if (observation === "missing") {
    firstMissingAtMillis = priorCount ? first : now;
    missingConfirmations = priorCount ? (now - first >= CONFIRMATION_GAP_MS ? 2 : priorCount) : 1;
    status = missingConfirmations >= 2 ? "unavailable_review" : "suspected_unavailable";
  } else if (observation === "metadata_available") {
    status = previous && previous.status !== "metadata_available" ? "restored_review" : "metadata_available";
  } else if (observation === "not_public") {
    status = "not_public_review";
  } else if (observation === "embedding_restricted") {
    status = "embedding_restricted";
  } else throw new Error("availability_observation_invalid");
  // Keep restored items in review until an explicit owner workflow resolves them.
  if (previous?.status === "restored_review" && observation === "metadata_available") status = "restored_review";
  if (previous?.status === status && priorCount === missingConfirmations &&
      (previous.firstMissingAtMillis ?? null) === firstMissingAtMillis) return null;
  return {videoId, status, missingConfirmations, firstMissingAtMillis, observedAtMillis: now,
    needsOwnerReview: status !== "metadata_available", visibilityChanged: false};
}
module.exports = {CONFIRMATION_GAP_MS, AVAILABILITY_WRITES_PER_RUN, classifyAvailability, nextAvailability};
