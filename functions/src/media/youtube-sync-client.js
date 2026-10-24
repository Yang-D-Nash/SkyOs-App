"use strict";
const {LIMITS, VIDEO_ID} = require("./youtube-sync-policy");

/** Official read-only API, per-run request budget, no search, cookies or retries. */
function createYouTubeSyncClient({apiKey, fetchImpl = fetch}) {
  if (typeof apiKey !== "string" || !apiKey.trim()) throw new Error("sync_api_key_missing");
  let requests = 0;
  async function get(resource, parameters) {
    if (++requests > LIMITS.requestsPerRun) throw new Error("sync_request_limit");
    const url = new URL(`https://www.googleapis.com/youtube/v3/${resource}`);
    for (const [key, value] of Object.entries(parameters)) url.searchParams.set(key, value);
    // Credentials are never included in returned metadata or error messages.
    const response = await fetchImpl(url, {headers: {"X-Goog-Api-Key": apiKey.trim()},
      signal: AbortSignal.timeout(8000), redirect: "error"});
    if (!response.ok) throw new Error(`sync_provider_http_${response.status}`);
    if (!response.body) throw new Error("sync_response_empty");
    const reader = response.body.getReader(), chunks = [];
    let bytes = 0;
    while (true) {
      const {done, value} = await reader.read();
      if (done) break;
      bytes += value.byteLength;
      if (bytes > LIMITS.responseBytes) { await reader.cancel(); throw new Error("sync_response_limit"); }
      chunks.push(Buffer.from(value));
    }
    const result = JSON.parse(Buffer.concat(chunks).toString("utf8"));
    if (!Array.isArray(result.items)) throw new Error("sync_response_invalid");
    return result;
  }
  return {
    get requests() { return requests; },
    channels: ids => get("channels", {part: "contentDetails", id: ids.join(","),
      fields: "items(id,contentDetails/relatedPlaylists/uploads)"}),
    recent: playlistId => {
      if (!/^UU[A-Za-z0-9_-]{22}$/.test(playlistId)) throw new Error("sync_playlist_invalid");
      return get("playlistItems", {part: "contentDetails", playlistId, maxResults: String(LIMITS.recentPerChannel),
        fields: "nextPageToken,items(contentDetails/videoId)"});
    },
    videos: ids => {
      if (!ids.length || ids.length > 50 || ids.some(id => !VIDEO_ID.test(id))) throw new Error("sync_video_ids_invalid");
      return get("videos", {part: "snippet,status", id: ids.join(","),
        fields: "items(id,snippet(title,channelId,publishedAt),status(privacyStatus,embeddable))"});
    },
  };
}
module.exports = {createYouTubeSyncClient};
