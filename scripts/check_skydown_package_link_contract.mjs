import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';

const read = path => readFile(new URL('../' + path, import.meta.url), 'utf8');
const json = async path => JSON.parse(await read(path));
const domains = ['skydown-a6add.web.app', 'www.skydown.de'];
const fixture = await json('docs/release/fixtures/skydown-package-apple-app-site-association.json');
assert.deepEqual(fixture.applinks, {
  apps: [],
  details: [{ appID: 'F3BNLG6L7P.com.skydown.ios', paths: ['/paket/*'] }],
});

const hosting = (await json('firebase.json')).hosting;
const route = hosting.redirects.find(item => item.destination === '/produktion?paket=:1');
assert.equal(route?.type, 302);
const routePattern = new RegExp(route.regex);
for (const path of ['/__/auth/action', '/legal/privacy', '/produktion', '/paket/', '/paket/a/b', '/paket/%2Fa']) {
  assert.equal(routePattern.test(path), false, path);
}

const data = await json('functions/src/requests/production-packages.json');
const ids = data.bereiche.flatMap(group => group.pakete.map(item => item.id)).sort();
const html = await read('site/produktion.html');
const links = [...html.matchAll(/href="\/paket\/([a-z0-9-]+)"/g)].map(match => match[1]).sort();
assert.deepEqual(links, ids);
for (const id of ids) {
  assert.equal(routePattern.exec('/paket/' + id)?.[1], id);
  assert(html.includes('id="paket-' + id + '"'));
}

const manifest = await read('androidApp/src/main/AndroidManifest.xml');
const verifiedFilters = [...manifest.matchAll(/<intent-filter android:autoVerify="true">([\s\S]*?)<\/intent-filter>/g)];
const packageFilters = verifiedFilters.filter(([, body]) => body.includes('android:pathPrefix="/paket/"'));
assert.equal(packageFilters.length, domains.length);
for (const domain of domains) {
  const filter = packageFilters.find(([, body]) => body.includes('android:host="' + domain + '"'));
  assert(filter, domain);
  assert.deepEqual([...filter[1].matchAll(/<data\b[^>]*\/>/g)].map(([tag]) => tag), [
    `<data android:scheme="https" android:host="${domain}" android:pathPrefix="/paket/" />`,
  ]);
}
const swiftLink = await read('Skydown App/Models/ProductionCalculator/ProductionPackageLink.swift');
const kotlinLink = await read('androidApp/src/main/java/com/nash/skyos/ui/model/ProductionPackageLink.kt');
for (const parser of [swiftLink, kotlinLink]) assert(parser.includes(domains.map(host => JSON.stringify(host)).join(', ')));
const entitlement = await read('Skydown App/SkydownApp.entitlements');
for (const domain of domains) {
  assert(!entitlement.includes('applinks:' + domain), 'iOS association premature against the current broad live AASA');
}
console.log(`Paketlink-Vertrag: ${ids.length} Paket-IDs, Web-Fallback, zwei selektive Android-Hosts und iOS-Vorlage geprüft.`);
