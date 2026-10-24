// Targeted source contracts, not runtime, identity or visual acceptance.
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const ios = read('Skydown App/Views/Music/CollaborationPortfolio.swift');
const android = read('androidApp/src/main/java/com/nash/skyos/ui/component/CollaborationPortfolio.kt');
for (const [name, source] of [['iOS', ios], ['Android', android]]) {
  if (/Firebase|URLSession|addSnapshotListener/.test(source)) throw new Error(`${name}: portfolio owns IO`);
  if (source.split('\n').length > 130) throw new Error(`${name}: portfolio presentation budget exceeded`);
  if (!source.includes('limit = 4') || !source.includes('limit += 4')) throw new Error(`${name}: initial/reveal budget changed`);
}
if (!ios.includes('seen.insert(id).inserted') || !android.includes('.distinctBy')) throw new Error('Clip deduplication removed');
const sharing = read('androidApp/src/main/java/com/nash/skyos/data/PublicWorkSharing.kt');
const appleRow = read('Skydown App/Views/Music/PortfolioWorkRow.swift');
if (!sharing.includes('resolveYouTubeExternalUrl(rawUrl)') || !sharing.includes('Intent.createChooser') ||
    !appleRow.includes('skydownYouTubeWatchURL(from: work.urlString)') || !appleRow.includes('ShareLink(item: url'))
  throw new Error('Canonical public work sharing boundary removed');
if (/work\.(notes|subtitle)|userID|accessToken|orderId/.test(sharing + appleRow))
  throw new Error('Public work sharing must not include private context or notes');
if (!read('Skydown App/Views/Music/VideoHubView.swift').includes('video.isPublic && video.catalogMetadata.artists.contains') ||
    !android.includes('it.isPublic && resolveYouTubeVideoId')) throw new Error('Public portfolio boundary removed');
const swiftTokens = read('Skydown App/Utilities/Design/SkydownSpatialDepthTokens.swift');
const kotlinTokens = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownSpatialDepthTokens.kt');
for (const token of ['horizonBandFraction', 'darkHorizonAlpha', 'lightHorizonAlpha', 'darkForegroundAlpha', 'lightForegroundAlpha']) {
  const value = source => source.match(new RegExp(`${token}(?:: [A-Za-z]+)? = ([0-9.]+)`))?.[1];
  if (!value(swiftTokens) || value(swiftTokens) !== value(kotlinTokens)) throw new Error(`Spatial token mismatch: ${token}`);
}
console.log('Portfolio source boundaries and five spatial tokens aligned; not a complete catalog or visual acceptance.');
