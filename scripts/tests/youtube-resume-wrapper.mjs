import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import vm from 'node:vm';

const source = readFileSync(fileURLToPath(new URL('../../shared/media/youtube-resume.js', import.meta.url)), 'utf8');
let assertions = 0;
function check(value, message) { assert.ok(value, message); assertions += 1; }
function equal(actual, expected, message) { assert.deepEqual(actual, expected, message); assertions += 1; }

function sandbox(platform = 'ios', overrides = {}) {
  const config = {version: 1, videoID: 'AAAAAAAAAAA', token: 'native-load-token', startSeconds: 7,
    origin: 'https://com.skydown.test', ...overrides};
  const posts = [], scripts = [], players = [], timers = new Map(), documentEvents = new Map(), windowEvents = new Map();
  let timerID = 0;
  const nativePost = body => { check(typeof body === 'string', 'The native bridge receives one bounded JSON string'); posts.push(JSON.parse(body)); };
  const window = {addEventListener(name, callback) { windowEvents.set(name, callback); }};
  if (platform === 'ios') window.webkit = {messageHandlers: {skydownYouTube: {postMessage: nativePost}}};
  else window.skydownYouTube = {postMessage: nativePost};
  const document = {hidden: false,
    getElementById(id) { return id === 'skydown-youtube-config' ? {textContent: JSON.stringify(config)} : null; },
    createElement(type) { check(type === 'script', 'The wrapper only requests its API script'); return {}; },
    head: {appendChild(tag) { scripts.push(tag); }},
    addEventListener(name, callback) { documentEvents.set(name, callback); }};
  function Player(id, options) {
    this.id = id; this.options = options; this.state = -1; this.seconds = 0; this.duration = 120;
    this.url = 'https://www.youtube.com/watch?v=' + config.videoID;
    this.cues = []; this.pauseCount = 0; this.playCount = 0; this.seekCount = 0; this.destroyCount = 0;
    this.cueVideoById = request => { this.cues.push(request); this.state = 5; };
    this.pauseVideo = () => { this.pauseCount += 1; if (this.state === 1) this.state = 2; };
    this.playVideo = () => { this.playCount += 1; };
    this.seekTo = () => { this.seekCount += 1; };
    this.destroy = () => { this.destroyCount += 1; };
    this.getVideoUrl = () => this.url;
    this.getCurrentTime = () => this.seconds;
    this.getDuration = () => this.duration;
    this.getPlayerState = () => this.state;
    players.push(this);
  }
  const context = vm.createContext({window, document, YT: {Player}, URL,
    setInterval(callback, delay) { equal(delay, 1000, 'Progress is sampled once per second, not a busy loop'); timers.set(++timerID, callback); return timerID; },
    clearInterval(id) { timers.delete(id); }});
  vm.runInContext(source, context, {filename: 'shared/media/youtube-resume.js', timeout: 1000});
  function boot() {
    window.onYouTubeIframeAPIReady();
    const player = players.at(-1);
    player.options.events.onReady({target: player});
    return player;
  }
  function state(value, seconds = undefined) {
    const player = players.at(-1); player.state = value;
    if (seconds !== undefined) player.seconds = seconds;
    player.options.events.onStateChange({data: value, target: player});
  }
  function tick() { [...timers.values()].forEach(callback => callback()); }
  function capture(id) { const value = window.SkydownYouTube.captureAndPause(id); return value === null ? null : JSON.parse(value); }
  return {window, document, posts, scripts, players, timers, documentEvents, windowEvents, boot, state, tick, capture};
}

for (const platform of ['ios', 'android']) {
  {
    const test = sandbox(platform), player = test.boot();
    equal(test.scripts.map(script => script.src), ['https://www.youtube.com/iframe_api'], 'Only the official API script is requested; no request is executed by the fixture');
    equal(JSON.parse(JSON.stringify(player.cues)), [{videoId: 'AAAAAAAAAAA', startSeconds: 7}], 'Saved position is cued, not sought or played');
    equal([player.playCount, player.seekCount, test.timers.size], [0, 0, 0], 'Restoration has no autoplay, seek or periodic timer');
    const result = test.capture('close-before-play');
    equal([result.state, result.seconds, result.requestID], ['ready', null, 'close-before-play'], 'Unstarted native time zero is not reported as a watched position');
  }
  {
    const test = sandbox(platform), player = test.boot();
    test.state(1, 7); test.state(1, 8);
    equal(test.timers.size, 1, 'Repeated playing notifications cannot create duplicate timers');
    player.seconds = 9; test.tick();
    equal([test.posts.at(-1).state, test.posts.at(-1).seconds], ['playing', 9], 'A timer captures the actual current clip time');
    test.state(2, 9);
    equal(test.timers.size, 0, 'Pause stops periodic work');
    const result = test.capture('close-1');
    equal([result.seconds, result.requestID], [9, 'close-1'], 'Explicit close request receives its own correlated snapshot');
    test.state(1, 0);
    equal(test.posts.at(-1).seconds, 0, 'A real playing time zero remains a legitimate rewind');
    const sequences = test.posts.map(item => item.sequence);
    check(sequences.every((value, index) => Number.isInteger(value) && value >= 1 && (index === 0 || value > sequences[index - 1])), 'Every emitted envelope has a strictly increasing integer sequence');
    equal([player.playCount, player.seekCount], [0, 0], 'The wrapper never synthesizes user play or seek actions');
  }
  {
    const test = sandbox(platform); test.boot(); test.state(1, 7); test.state(0, 120);
    equal([test.posts.at(-1).state, test.posts.at(-1).seconds, test.timers.size], ['ended', 0, 0], 'Confirmed completion checkpoints zero and stops polling');
    const close = test.capture('close-ended');
    check(close.seconds === 0 || close.seconds === null, 'Close after completion must not overwrite replay zero with the ended duration');
  }
  {
    const test = sandbox(platform), player = test.boot(); test.state(1, 7);
    player.options.events.onError({data: 150});
    equal([test.posts.at(-1).state, test.posts.at(-1).seconds, test.timers.size], ['error', null, 0], 'Player failure is terminal for this load and does not invent a position');
    const count = test.posts.length; test.state(1, 99); test.tick();
    equal(test.posts.length, count, 'Late playing events cannot recover a failed load silently');
    const close = test.capture('close-error');
    equal([close.state, close.seconds], ['error', null], 'Close preserves an error checkpoint instead of claiming zero');
  }
  {
    const test = sandbox(platform), player = test.boot(); test.state(1, 7);
    test.window.SkydownYouTube.setVisible(false);
    equal([test.timers.size, player.playCount, test.posts.at(-1).seconds], [0, 0, 7], 'Hiding samples and pauses without replacing current time');
    test.window.SkydownYouTube.setVisible(true);
    equal([test.timers.size, player.playCount], [0, 0], 'Becoming visible cannot resume');
    test.document.hidden = true; test.state(1, 8);
    equal([test.timers.size, player.playCount], [0, 0], 'A background playing callback cannot restart polling or playback');
    test.document.hidden = false; test.documentEvents.get('visibilitychange')();
    equal(player.playCount, 0, 'Foreground notification is not a play request');
  }
  {
    const test = sandbox(platform), player = test.boot();
    player.seconds = NaN; player.duration = Infinity; test.state(1);
    equal([test.posts.at(-1).seconds, test.posts.at(-1).duration], [null, null], 'Unknown nonfinite SDK values remain unknown, not zero');
    player.seconds = -1; player.duration = 86401; test.tick();
    equal([test.posts.at(-1).seconds, test.posts.at(-1).duration], [null, null], 'Negative/oversized values never enter a position envelope');
    const pauses = player.pauseCount;
    player.url = 'https://www.youtube.com/watch?v=BBBBBBBBBBB'; test.tick();
    equal([test.posts.at(-1).state, test.posts.at(-1).tracked, test.posts.at(-1).seconds, test.posts.at(-1).duration],
      ['playing', false, null, null], 'A provider-selected different clip emits coordination-only data, not an error or position for the configured clip');
    equal(player.pauseCount, pauses, 'Changing clips through YouTube controls does not force a native pause');
    test.state(0, 120);
    equal([test.posts.at(-1).tracked, test.posts.at(-1).seconds], [false, null], 'A foreign clip ending cannot mark the configured clip completed at zero');
    const close = test.capture('foreign-close');
    equal([close.tracked, close.seconds, close.requestID], [false, null, 'foreign-close'], 'Closing a foreign clip cannot overwrite the configured clip checkpoint');
    player.url = 'https://www.youtube.com/watch?v=AAAAAAAAAAA'; player.duration = 120;
    test.state(1, 8);
    equal([test.posts.at(-1).tracked, test.posts.at(-1).seconds], [true, 8], 'Provider selection can return to the configured clip without a synthetic terminal error');
  }
  {
    const test = sandbox(platform), player = test.boot();
    const pauses = player.pauseCount;
    player.url = 'https://www.youtube.com/watch?v=BBBBBBBBBBB'; test.state(1, 16);
    equal([test.posts.at(-1).state, test.posts.at(-1).tracked, test.posts.at(-1).seconds], ['playing', false, null],
      'A foreign clip selected before the configured clip first plays is still coordination-only');
    equal(player.pauseCount, pauses, 'Initial foreign playback is not suppressed by the resume wrapper');
    const close = test.capture('early-foreign-close');
    equal([close.tracked, close.seconds], [false, null], 'Early foreign close never manufactures a configured-content zero');
  }
  for (const foreignObservation of ['state', 'timer', 'capture']) {
    const test = sandbox(platform), player = test.boot(); test.state(1, 27);
    player.url = 'https://www.youtube.com/watch?v=BBBBBBBBBBB'; player.seconds = 10;
    if (foreignObservation === 'state') test.state(1);
    else if (foreignObservation === 'timer') test.tick();
    else test.capture('foreign-interruption');
    equal([test.posts.at(-1).tracked, test.posts.at(-1).seconds, test.timers.size], [false, null, 0],
      `A foreign clip observed by ${foreignObservation} retires configured-source play evidence and sampling`);
    player.url = 'https://www.youtube.com/watch?v=AAAAAAAAAAA'; test.state(5, 0);
    const cued = test.capture('return-before-play');
    equal([cued.state, cued.seconds, cued.tracked], ['ready', null, true],
      'Returning to the configured clip without a new Play cannot replace its saved position with startup zero');
    test.state(0, 120);
    equal([test.posts.at(-1).state, test.posts.at(-1).seconds], ['ready', null],
      'An unplayed returned clip cannot inherit old completion evidence');
    test.state(1, 8); const resumed = test.capture('return-after-play');
    equal([resumed.state, resumed.seconds, resumed.tracked], ['paused', 8, true],
      'Actual configured-source playback explicitly rearms position recording after the provider handoff');
  }
  {
    const test = sandbox(platform), player = test.boot(); test.state(1, 35);
    const before = [player.cues.length, player.pauseCount, test.posts.length, test.timers.size];
    player.options.events.onReady({target: player});
    equal([player.cues.length, player.pauseCount, test.posts.length, test.timers.size], before,
      'Duplicate provider Ready cannot recue an older start position, pause active playback or restart initialization');
    const result = test.capture('close-after-duplicate-ready');
    equal([result.seconds, result.state], [35, 'paused'], 'Duplicate Ready preserves the current actual position');
  }
  {
    const test = sandbox(platform), player = test.boot(); test.state(1, 17);
    const retiredTimer = [...test.timers.values()][0];
    player.pauseVideo = () => { player.pauseCount += 1; }; // Provider pause settles asynchronously.
    const captured = test.capture('pause-intent');
    equal([captured.state, captured.seconds, captured.requestID, test.timers.size], ['paused', 17, 'pause-intent', 0],
      'Capture acknowledges the position and immediately retires polling, independently of provider pause latency');
    const count = test.posts.length, pauses = player.pauseCount;
    test.state(1, 18); test.state(3, 18); retiredTimer();
    equal([test.posts.length, test.timers.size], [count, 0],
      'Queued Playing/Buffering and an already queued sampler cannot reclaim playback after a capture acknowledgement');
    equal(player.pauseCount, pauses + 2, 'Unsettled provider activity receives another bounded pause request');
    test.state(2, 18); test.state(1, 19);
    equal([test.posts.at(-1).state, test.posts.at(-1).seconds, test.timers.size], ['playing', 19, 1],
      'A real provider Pause releases the intent fence so subsequent user Play can run normally');
  }
  {
    const test = sandbox(platform), player = test.boot(); test.state(1, 21);
    player.pauseVideo = () => {
      player.pauseCount += 1;
      player.options.events.onStateChange({data: 1, target: player});
    };
    const before = player.pauseCount;
    test.capture('synchronous-playing-during-pause');
    equal([player.pauseCount - before, test.timers.size], [1, 0],
      'A synchronous provider Playing callback during pause cannot recurse into an unbounded pause loop');
    const count = test.posts.length;
    player.getPlayerState = () => { throw new Error('provider temporarily unavailable'); };
    test.capture('unknown-provider-state');
    equal(test.timers.size, 0, 'Unknown actual provider state keeps sampling disarmed');
    check(test.posts.length === count + 1, 'An unknown-state capture stays correlated without publishing Playing');
    player.getPlayerState = () => player.state;
    test.state(1, 22);
    check(test.posts.at(-1).state !== 'playing' && test.timers.size === 0,
      'Unknown provider state cannot silently clear an unsettled pause intent');
    test.state(5, 22); test.state(1, 23);
    equal([test.posts.at(-1).state, test.posts.at(-1).seconds], ['playing', 23],
      'An actual Cued state can settle the old pause intent before a later explicit Play');
  }
  {
    const test = sandbox(platform), player = test.boot(); test.state(1, 7);
    const retiredTimer = [...test.timers.values()][0];
    test.window.SkydownYouTube.dispose();
    const count = test.posts.length;
    retiredTimer(); test.state(1, 99); test.scripts[0].onerror(); test.window.onYouTubeIframeAPIReady();
    equal([test.posts.length, test.players.length, test.timers.size], [count, 1, 0], 'Disposed callbacks cannot emit, construct a new player or create timers');
    check(player.destroyCount >= 1, 'Dispose destroys the held iframe player');
  }
  {
    const test = sandbox(platform);
    test.window.SkydownYouTube.dispose(); test.window.onYouTubeIframeAPIReady();
    equal(test.players.length, 0, 'A late API-ready signal cannot create a player after early disposal');
  }
  console.log(`PASS actual shared YouTube wrapper: ${platform} bridge, cue/no-autoplay, samples, close/end/error, visibility, identity and disposal`);
}

for (const invalid of [{version: true}, {videoID: 'AAAAAAAAAA'}, {videoID: 'AAAAAAAAAAÄ'}, {token: ''},
  {token: 'x'.repeat(129)}, {startSeconds: -1}, {startSeconds: NaN}, {startSeconds: 86401},
  {origin: 'http://com.skydown.test'}, {origin: 'https://attacker@com.skydown.test'},
  {origin: 'https://com.skydown.test:8443'}, {origin: 'https://com.skydown.test/path'}, {origin: 'null'}]) {
  const test = sandbox('ios', invalid);
  check(test.window.SkydownYouTube === undefined && test.scripts.length === 0, 'Invalid bootstrap configuration does not expose a player contract or request scripts');
}
console.log(`YouTube wrapper VM: ${assertions} assertions passed against actual bundled JS; fake YT/DOM/native bridge and manual interval clock only. No browser, SDK player, timer wait, stream, network, provider or live change.`);
