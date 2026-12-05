"use strict";

const fields = ["artistName", "catalogArtistNames", "tagline", "bio", "spotifyURL", "youtubeURL", "instagramURL"];
const limits = {spotifyURL: ["open.spotify.com"], youtubeURL: ["youtube.com", "www.youtube.com", "music.youtube.com", "youtu.be"],
  instagramURL: ["instagram.com", "www.instagram.com"]};
const normalize = (value) => String(value || "").normalize("NFKC").toLowerCase()
    .replace(/[^\p{L}\p{N}]+/gu, " ").trim();
const clip = (value, max) => typeof value === "string" ? value.trim().slice(0, max) : "";
let cached;
let loading;

function officialLink(value, hosts) {
  try {
    const url = new URL(value);
    if (url.protocol !== "https:" || !hosts.includes(url.host) || url.username || url.password ||
        url.pathname === "/" || url.href.length > 500) return "";
    const videoID = url.pathname === "/watch" ? url.searchParams.get("v") : null;
    return url.origin + url.pathname + (videoID && /^[a-zA-Z0-9_-]{11}$/.test(videoID) ? `?v=${videoID}` : "");
  } catch {
    return "";
  }
}

async function loadPublicArtistProfiles(firestore) {
  if (cached?.expires > Date.now()) return cached.profiles;
  if (!loading) {
    loading = firestore.collection("artistPages").select(...fields).limit(64).get().then((snapshot) => {
      const profiles = snapshot.docs.map((doc) => doc.data());
      cached = {profiles, expires: Date.now() + 300_000};
      return profiles;
    }).finally(() => { loading = null; });
  }
  return loading;
}

async function publicArtistContext(firestore, request) {
  const query = normalize(request);
  if (!query) return "";
  const profiles = await loadPublicArtistProfiles(firestore);
  const matches = profiles.filter((profile) => {
    const aliases = Array.isArray(profile.catalogArtistNames) ? profile.catalogArtistNames : [];
    return [profile.artistName, ...aliases].some((name) => {
      const key = normalize(name);
      return key.length >= 2 && ` ${query} `.includes(` ${key} `);
    });
  });
  const result = matches.slice(0, 4).map((profile) => ({
    artist: clip(profile.artistName, 120),
    tagline: clip(profile.tagline, 160),
    bio: clip(profile.bio, 420),
    links: Object.fromEntries(Object.entries(limits).map(([field, hosts]) =>
      [field, officialLink(profile[field], hosts)]).filter(([, url]) => url)),
  }));
  return result.length ? JSON.stringify(result) : "";
}

module.exports = {publicArtistContext};
