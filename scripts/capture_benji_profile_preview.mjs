// Owner-confirmed exact public account. Downloads only its published preview for local review.
import {readFile, writeFile} from 'node:fs/promises';
import {createHash} from 'node:crypto';
const html = await readFile('/tmp/skyos-benji-profile.html', 'utf8');
if (!html.includes('content="https://www.instagram.com/benji_4w/"')) throw new Error('Wrong account.');
const raw = html.match(/<meta property="og:image" content="([^"]+)"/)?.[1];
if (!raw) throw new Error('No public image.');
const url = new URL(raw.replaceAll('&amp;', '&'));
if (url.protocol !== 'https:' || !url.hostname.endsWith('.cdninstagram.com')) throw new Error('Unexpected image host.');
const response = await fetch(url, {signal: AbortSignal.timeout(20000)});
if (!response.ok || !response.headers.get('content-type')?.startsWith('image/')) throw new Error('Image unavailable.');
const data = Buffer.from(await response.arrayBuffer());
if (data.length > 1000000 || data[0] !== 255 || data[1] !== 216) throw new Error('Unexpected image.');
const output = '/Users/yangd.nashblank/.cache/skyos-benji-profile-preview.jpg';
await writeFile(output, data, {flag: 'wx'});
console.log(JSON.stringify({source: 'https://www.instagram.com/benji_4w/', output, bytes: data.length,
  sha256: createHash('sha256').update(data).digest('hex'), published: false}));
