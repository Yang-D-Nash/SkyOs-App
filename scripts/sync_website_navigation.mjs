import { readFile, readdir, writeFile } from 'node:fs/promises';
import { join, relative, posix } from 'node:path';
import { fileURLToPath } from 'node:url';
import assert from 'node:assert/strict';

const root = fileURLToPath(new URL('../site/', import.meta.url));
const home = await readFile(join(root,'index.html'), 'utf8');
const parts = [
  ['header', /<header class="sd-head">[\s\S]*?<\/header>/g],
  ['footer', /<footer class="studio-footer studio-shell">[\s\S]*?<\/footer>/g],
  ['directory', /<nav class="sd-directory"[^>]*>[\s\S]*?<\/nav>/g]
];
const templates = await Promise.all(parts.map(([name]) =>
  readFile(new URL('./website/' + name + '.html', import.meta.url), 'utf8')));

function render(template, page) {
  const film = page.match(/^filme\/([a-z-]+)\.html$/)?.[1];
  // Skip redundant routes in the closing navigation only.
  if (!template.startsWith('<header')) {
    template = template.replace(/<a href="([^"]+)"[^>]*>[^<]*<\/a>/g, (link, href) =>
      href === page ? '' : link);
  }
  return template.trim().replace(/^ +$/gm, '').replace(/(href|src)="([^"]+)"/g, (original, key, path) => {
    if (/^(?:[a-z]+:|#|\/)/i.test(path)) return original;
    if (key === 'href' && path === 'anfrage.html') {
      return film ? 'href="../index.html#anfrage-' + film + '"' : 'href="/anfrage"';
    }
    const [file, fragment] = path.split('#');
    let anchor = fragment;
    if (film && file === 'index.html') {
      if (fragment === 'kontakt') anchor = 'anfrage-' + film;
      if (fragment === 'musik' && home.includes('id="track-' + film + '"')) anchor = 'track-' + film;
    }
    const target = file === page && anchor ? '' : posix.relative(posix.dirname(page), file);
    const current = file === page && !anchor && file !== 'index.html' ? ' aria-current="page"' : '';
    return key + '="' + target + (anchor ? '#' + anchor : '') + '"' + current;
  });
}

const edits = [];
let pages = 0;
for (const entry of await readdir(root,{recursive:true,withFileTypes:true})) {
  if (!entry.isFile() || !entry.name.endsWith('.html')) continue;
  const path = join(entry.parentPath, entry.name);
  const page = relative(root,path).replaceAll('\\','/');
  if (page === 'anfrage.html') continue; // The guided form has its own language navigation.
  const original = await readFile(path, 'utf8');
  let output = original;
  for (const [i,[name,pattern]] of parts.entries()) {
    if (name === 'footer' && output.includes('<footer class="footer">')) continue;
    assert.equal(output.match(pattern)?.length, 1, page + ' – ' + name);
    output = output.replace(pattern, () => render(templates[i], page));
  }
  pages++;
  if (output !== original) edits.push({page,path,output});
}
if (process.argv.includes('--write')) {
  for (const {path,output} of edits) await writeFile(path,output);
} else {
  assert.deepEqual(edits.map(e=>e.page), [], 'Navigation abweichend. Vorlagen prüfen und bei Bedarf mit --write synchronisieren.');
}
console.log('Navigation:',pages,'Seiten,',edits.length,'Änderungen');
