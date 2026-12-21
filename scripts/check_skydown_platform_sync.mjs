#!/usr/bin/env node
import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';

const read = path => readFileSync(new URL('../' + path, import.meta.url));
const text = path => read(path).toString('utf8');
const list = path => readdirSync(new URL('../' + path, import.meta.url));
const ios = 'Skydown App/';
const android = 'androidApp/src/main/res/';
const swift = text(ios + 'Views/Home/HomePublicStudioLinks.swift');
const kotlin = text('androidApp/src/main/java/com/nash/skyos/ui/component/HomePublicStudioLinks.kt');
const catalog = JSON.parse(text('shared/contracts/skydown-editorial.json'));
const iosFilms = [...swift.matchAll(/\("([^"]+)", "([\w-]+)", "([\w-]+)"\)/g)]
  .map(([, title, asset, slug]) => ({ title, asset, slug }));
const androidFilms = [...kotlin.matchAll(/EditorialFilm\("([^"]+)", "([\w-]+)", R.drawable.editorial_([\w-]+)\)/g)]
  .map(([, title, slug, asset]) => ({ title, asset, slug }));
assert.deepEqual(iosFilms, catalog.films, 'iOS filmstrip does not match the editorial catalog');
assert.deepEqual(androidFilms, catalog.films, 'Android filmstrip does not match the editorial catalog');

for (const { title, asset, slug } of catalog.films) {
  assert(text(`site/filme/${slug}.html`).includes(title));
  assert.deepEqual(read(`${ios}Assets.xcassets/Editorial_${asset}.imageset/still.jpg`),
    read(`${android}drawable-nodpi/editorial_${asset}.jpg`));
}
const paths = [...catalog.routes.development, ...catalog.routes.film];
assert.deepEqual([...swift.matchAll(/path: "([#\w-]+)"/g)].map(([, value]) => value), paths);
assert.deepEqual([...kotlin.matchAll(/to "([#\w-]+)"/g)].map(([, value]) => value), paths);
for (const path of paths) {
  const [page, anchor] = path.split('#');
  const html = text(`site/${page || 'index'}.html`);
  if (anchor) assert(html.includes(`id="${anchor}"`), path);
}
assert(swift.includes(catalog.origin) && kotlin.includes(catalog.origin));
const font = read('site/assets/SKYDOWNBrush-Regular.ttf');
assert.deepEqual(font, read(ios + 'Resources/Fonts/skydown_brush_regular.ttf'));
assert.deepEqual(font, read(android + 'font/skydown_brush_regular.ttf'));

for (const locale of list(ios).filter(name => name.endsWith('.lproj'))) {
  const copy = text(`${ios}${locale}/Localizable.strings`);
  assert(!/Skydown\s*[x×]\s*22/i.test(copy), locale);
  assert.match(copy, /"brand\.product\.name"\s*=\s*"SKYDOWN";/, locale);
  assert.match(copy, /"brand\.music\.name"\s*=\s*"ZweiZwei";/, locale);
  for (const key of ['development', 'channels', 'backstage', 'grading', 'project_hint']) {
    assert(copy.includes(`"home.public.${key}" =`), `${locale}: ${key}`);
  }
}
for (const locale of list(android).filter(name => /^values(?:-[a-z]{2})?$/.test(name))) {
  const copy = text(`${android}${locale}/strings.xml`);
  assert(!/Skydown\s*[x×]\s*22/i.test(copy), locale);
  const launcher = copy.match(/<string name="app_name"[^>]*>([^<]*)<\/string>/)?.[1];
  if (locale === 'values' || launcher !== undefined) assert.equal(launcher, 'SKYDOWN', locale);
  assert(/<string name="brand_music_name">ZweiZwei<\/string>/.test(copy), locale);
  for (const key of ['development', 'channels', 'backstage', 'grading', 'project_hint']) {
    assert(copy.includes(`name="home_public_${key}"`), `${locale}: ${key}`);
  }
}
console.log(`SKYDOWN platform sync: native branding, ${catalog.films.length} films, assets, editorial routes and font copies match.`);
