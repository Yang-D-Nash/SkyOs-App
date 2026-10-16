// Public metadata only. Never downloads video/audio, cookies or authenticated YouTube data.
export const approvedChannels = [
  {handle: 'Skydown-1337', id: 'UC_xjbhg6i1BGUf8KT81n0hw', name: 'Skydown'},
  {handle: 'ZweiZwei-j5g', id: 'UCZvmwF2LfoymceARTsyXSUw', name: 'ZweiZwei'},
];

async function publicResponse(url, options = {}) {
  const response = await fetch(url, {...options, signal: AbortSignal.timeout(20000)});
  if (!response.ok) throw new Error(`Public YouTube metadata unavailable: HTTP ${response.status}`);
  return response;
}

function extractItems(content, kind) {
  const items = new Map(), continuations = new Set();
  function walk(node) {
    if (!node || typeof node !== 'object') return;
    const lockup = node.lockupViewModel;
    const short = node.shortsLockupViewModel;
    const legacy = node.videoRenderer || node.gridVideoRenderer || node.reelItemRenderer;
    const id = lockup?.contentId || short?.onTap?.innertubeCommand?.reelWatchEndpoint?.videoId || legacy?.videoId;
    const title = lockup?.metadata?.lockupMetadataViewModel?.title?.content || short?.overlayMetadata?.primaryText?.content ||
      legacy?.title?.runs?.map(x => x.text).join('') || legacy?.headline?.simpleText;
    if (id && title && /^[A-Za-z0-9_-]{11}$/.test(id)) items.set(id, {id, title, kind});
    if (node.continuationCommand?.token) continuations.add(node.continuationCommand.token);
    for (const value of Object.values(node)) walk(value);
  }
  walk(content);
  return {items: [...items.values()], continuations: [...continuations]};
}

export async function discoverPublicChannel(channel) {
  const all = new Map(), tabs = [];
  for (const kind of ['videos', 'shorts', 'streams']) {
    const html = await (await publicResponse(`https://www.youtube.com/@${channel.handle}/${kind}`)).text();
    const initial = html.match(/var ytInitialData = (.*?);<\/script>/s);
    if (!initial) throw new Error(`Missing public channel data: ${channel.handle}/${kind}`);
    const data = JSON.parse(initial[1]);
    if (data.metadata?.channelMetadataRenderer?.externalId !== channel.id) throw new Error('Channel identity changed; stop.');
    const tab = data.contents?.twoColumnBrowseResultsRenderer?.tabs?.find(t => t.tabRenderer?.selected)?.tabRenderer;
    const tabURL = tab?.endpoint?.commandMetadata?.webCommandMetadata?.url || '';
    // YouTube redirects absent stream tabs back to videos. Do not import them again as livestreams.
    if (!tabURL.endsWith(`/${kind}`)) {
      if (kind !== 'streams') throw new Error(`Unexpected selected tab: ${channel.handle}/${kind}`);
      tabs.push({kind, present: false, count: 0});
      continue;
    }
    // Header chip commands change sorting; they are NOT pagination tokens.
    let content = tab.content?.richGridRenderer?.contents || tab.content;
    const seenTokens = new Set(), found = new Map();
    const clientVersion = html.match(/"INNERTUBE_CLIENT_VERSION":"([^"]+)"/)?.[1];
    for (let page = 0; page < 30; page++) {
      const extracted = extractItems(content, kind);
      for (const item of extracted.items) found.set(item.id, item);
      const tokens = extracted.continuations.filter(token => !seenTokens.has(token));
      if (!tokens.length) break;
      if (tokens.length !== 1 || !clientVersion || page === 29) throw new Error('Pagination incomplete; no import allowed.');
      const token = tokens[0]; seenTokens.add(token);
      const response = await publicResponse('https://www.youtube.com/youtubei/v1/browse?prettyPrint=false', {
        method: 'POST', headers: {'content-type': 'application/json'},
        body: JSON.stringify({context: {client: {clientName: 'WEB', clientVersion, hl: 'de', gl: 'DE'}}, continuation: token}),
      });
      const next = await response.json();
      content = (next.onResponseReceivedActions || next.onResponseReceivedEndpoints || [])
        .flatMap(action => action.appendContinuationItemsAction?.continuationItems || []);
      if (!content.length) throw new Error('Unrecognized continuation response; no partial import.');
    }
    tabs.push({kind, present: true, count: found.size});
    for (const item of found.values()) if (!all.has(item.id)) all.set(item.id, item);
  }
  const items = [];
  for (const item of all.values()) {
    const url = `https://www.youtube.com/watch?v=${item.id}`;
    const oembed = await (await publicResponse(`https://www.youtube.com/oembed?url=${encodeURIComponent(url)}&format=json`)).json();
    const author = new URL(oembed.author_url);
    if (!['www.youtube.com', 'youtube.com'].includes(author.hostname) ||
        ![`/@${channel.handle}`, `/channel/${channel.id}`].includes(decodeURIComponent(author.pathname))) {
      throw new Error(`Video owner mismatch: ${item.id}; stop.`);
    }
    if (oembed.type !== 'video' || !oembed.title) throw new Error(`Invalid public video: ${item.id}`);
    const watchHTML = await (await publicResponse(url)).text();
    const playerMatch = watchHTML.match(/var ytInitialPlayerResponse = (.*?);(?:var |<\/script>)/s);
    if (!playerMatch) throw new Error(`Public playback metadata missing: ${item.id}`);
    const player = JSON.parse(playerMatch[1]);
    if (player.videoDetails?.channelId !== channel.id || player.playabilityStatus?.status !== 'OK' ||
        player.videoDetails?.isLiveContent === true && player.microformat?.playerMicroformatRenderer?.liveBroadcastDetails?.isLiveNow === true) {
      throw new Error(`Playback/owner/live state requires review: ${item.id}; no partial import.`);
    }
    const published = player.microformat?.playerMicroformatRenderer?.publishDate;
    if (!Number.isFinite(Date.parse(published)) || Date.parse(published) > Date.now()) {
      throw new Error(`Unverified publication time: ${item.id}`);
    }
    items.push({...item, title: oembed.title, url, channelId: channel.id, channelName: channel.name,
      channelHandle: channel.handle, publishedAt: new Date(published).toISOString(),
      embeddingAllowed: player.playabilityStatus.playableInEmbed === true});
  }
  return {channel, tabs, items};
}
