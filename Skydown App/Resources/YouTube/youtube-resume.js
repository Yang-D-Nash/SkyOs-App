"use strict";
(function () {
  const element = document.getElementById("skydown-youtube-config");
  let config;
  try { config = JSON.parse(element.textContent); } catch (_) { return; }
  const validID = value => typeof value === "string" && /^[A-Za-z0-9_-]{11}$/.test(value);
  const validTime = value => typeof value === "number" && Number.isFinite(value) && value >= 0 && value <= 86400;
  let origin;
  try { origin = new URL(config.origin); } catch (_) { return; }
  if (config.version !== 1 || !validID(config.videoID) ||
      typeof config.token !== "string" || !/^[\x21-\x7e]{1,128}$/.test(config.token) ||
      !validTime(config.startSeconds) || origin.protocol !== "https:" || origin.username || origin.password ||
      origin.port || origin.pathname !== "/" || origin.search || origin.hash) return;
  let player = null, ready = false, disposed = false, failed = false, visible = true;
  let hasPlayed = false, timer = null, sequence = 0, pausePending = false, issuingPause = false;
  function stopTimer() { if (timer !== null) { clearInterval(timer); timer = null; } }
  const settledPause = state => [-1, 0, 2, 5].indexOf(state) >= 0;
  function requestPause() {
    if (issuingPause || !ready || !player) return;
    issuingPause = true;
    try {
      player.pauseVideo();
      if (settledPause(player.getPlayerState())) pausePending = false;
    } catch (_) {}
    finally { issuingPause = false; }
  }
  function loadedID() {
    try {
      const url = new URL(player.getVideoUrl());
      if (url.protocol !== "https:" || url.username || url.password || url.port) return null;
      if (["www.youtube.com", "youtube.com", "m.youtube.com", "www.youtube-nocookie.com"].indexOf(url.hostname) < 0) return null;
      const id = url.searchParams.get("v");
      return validID(id) ? id : null;
    } catch (_) { return null; }
  }
  function post(state, seconds, duration, requestID, tracked) {
    if (disposed || sequence >= 2147483647) return null;
    const body = JSON.stringify({ version: 1, token: config.token, videoID: config.videoID,
      sequence: ++sequence, state: state, seconds: seconds, duration: duration,
      requestID: typeof requestID === "string" ? requestID : null, tracked: tracked !== false });
    try {
      if (window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.skydownYouTube) {
        window.webkit.messageHandlers.skydownYouTube.postMessage(body);
      } else if (window.skydownYouTube && typeof window.skydownYouTube.postMessage === "function") {
        window.skydownYouTube.postMessage(body);
      }
    } catch (_) { /* Capture can still return a sample to an already verified native document. */ }
    return body;
  }
  function snapshot(state, requestID) {
    if (disposed) return null;
    if (failed) return post("error", null, null, requestID);
    if (!ready) return post("ready", null, null, requestID);
    if (loadedID() !== config.videoID) {
      hasPlayed = false;
      stopTimer();
      return post(state, null, null, requestID, false);
    }
    if (!hasPlayed) return post("ready", null, null, requestID);
    let seconds = null, duration = null;
    try { const value = player.getCurrentTime(); if (validTime(value)) seconds = value; } catch (_) {}
    try { const value = player.getDuration(); if (validTime(value)) duration = value; } catch (_) {}
    return post(state, state === "ended" ? 0 : seconds, duration, requestID);
  }
  function captureAndPause(requestID) {
    let actual = null;
    try { if (player) actual = player.getPlayerState(); } catch (_) {}
    pausePending = !settledPause(actual);
    stopTimer();
    let state = hasPlayed ? "paused" : "ready";
    if (hasPlayed && actual === 0) state = "ended";
    const result = snapshot(state, requestID);
    if (pausePending) requestPause();
    return result;
  }
  function setVisible(value) {
    if (disposed || typeof value !== "boolean") return null;
    visible = value;
    return value ? null : captureAndPause(null);
  }
  function dispose() {
    if (disposed) return;
    captureAndPause(null);
    disposed = true; stopTimer();
    try { if (player) player.destroy(); } catch (_) {}
    player = null;
  }
  function onStateChange(event) {
    if (disposed || failed || !ready || !player) return;
    let actual;
    try { actual = player.getPlayerState(); } catch (_) { return; }
    if (actual !== event.data) return;
    if (settledPause(actual)) pausePending = false;
    if (pausePending && [1, 3].indexOf(actual) >= 0) { stopTimer(); requestPause(); return; }
    if (!visible || document.hidden) { captureAndPause(null); return; }
    if (loadedID() !== config.videoID) {
      hasPlayed = false;
      stopTimer();
      post(({ 0: "ended", 1: "playing", 2: "paused" })[actual] || "ready", null, null, null, false);
      return; // Keep YouTube endcards/controls usable without assigning another clip's time to this one.
    }
    if (actual === 1) {
      hasPlayed = true;
      snapshot("playing", null);
      if (timer === null) timer = setInterval(function () {
        if (disposed || failed || pausePending || !visible || document.hidden || !ready) { stopTimer(); return; }
        try { if (player.getPlayerState() !== 1) { stopTimer(); return; } } catch (_) { stopTimer(); return; }
        snapshot("playing", null);
      }, 1000);
    } else {
      stopTimer();
      if (actual === 0 && hasPlayed) snapshot("ended", null);
      else if (actual === 2 && hasPlayed) snapshot("paused", null);
      else post("ready", null, null, null);
    }
  }
  window.SkydownYouTube = Object.freeze({ captureAndPause: captureAndPause, setVisible: setVisible, dispose: dispose });
  document.addEventListener("visibilitychange", function () {
    if (document.hidden && !disposed) captureAndPause(null);
  });
  window.addEventListener("pagehide", function () { if (!disposed) captureAndPause(null); });
  window.onYouTubeIframeAPIReady = function () {
    if (disposed || player) return;
    try {
      player = new YT.Player("skydown-youtube-player", {
        width: "100%", height: "100%", videoId: config.videoID, host: "https://www.youtube.com",
        playerVars: { autoplay: 0, controls: 1, playsinline: 1, enablejsapi: 1, origin: origin.origin },
        events: {
          onReady: function (event) {
            if (disposed || failed) { try { event.target.destroy(); } catch (_) {} return; }
            if (ready) return;
            ready = true;
            try {
              event.target.cueVideoById({ videoId: config.videoID, startSeconds: config.startSeconds });
              event.target.pauseVideo();
              post("ready", null, null, null);
            } catch (_) { failed = true; post("error", null, null, null); }
          },
          onStateChange: onStateChange,
          onError: function () {
            if (disposed || failed) return;
            failed = true; stopTimer();
            try { if (player) player.pauseVideo(); } catch (_) {}
            post("error", null, null, null);
          }
        }
      });
    } catch (_) { failed = true; post("error", null, null, null); }
  };
  const tag = document.createElement("script");
  tag.src = "https://www.youtube.com/iframe_api";
  tag.onerror = function () {
    if (!disposed && !failed) { failed = true; stopTimer(); post("error", null, null, null); }
  };
  document.head.appendChild(tag);
}());
