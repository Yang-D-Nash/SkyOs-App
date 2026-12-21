import assert from 'node:assert/strict';
import {dirname, join, relative, resolve} from 'node:path';
import {access} from 'node:fs/promises';

// Static local ES imports and stylesheet assets in the directly hosted site.
export function createModuleGraph(root) {
  const edges = new Map();
  const tokens = new Set();
  const uses = new Map();
  const pure = new Set(['inquiry/model.js', 'inquiry/view-model.js', 'showcase/timeline.js']);
  const owner = path => path.split('/')[0];

  async function dependency(local, spec) {
    const target = relative(root, resolve(root, dirname(local), spec));
    assert(!target.startsWith('..'), local + ' → ' + spec);
    await access(join(root, target));
    return target;
  }

  async function inspect(local, source) {
    if (local.endsWith('.html')) {
      const first = source.match(/<link rel="stylesheet" href="([^"]+)"/)?.[1];
      assert(first && resolve(root, dirname(local), first) === join(root, 'shared/tokens.css'),
        local + ' – Designwerte zuerst laden');
    }
    if (local.endsWith('.css')) {
      const foundation = local === 'shared/tokens.css';
      assert(foundation || !source.includes('@font-face'), local + ' – Schrift zentral registrieren');
      for (const [,name] of source.matchAll(/(--sd-[\w-]+)\s*:/g)) {
        assert(foundation && !tokens.has(name), local + ' – ' + name);
        tokens.add(name);
      }
      for (const [,name] of source.matchAll(/var\(\s*(--sd-[\w-]+)/g)) uses.set(name, local);

      for (const [,url] of source.matchAll(/url\(\s*["']?([^"')\s]+)["']?\s*\)/g)) {
        if (!/^(?:#|data:)/.test(url)) await dependency(local, url.split(/[?#]/)[0]);
      }
      return;
    }
    if (!local.endsWith('.js')) return;
    assert(local.includes('/'), 'Komponenten einem Bereich zuordnen – ' + local);
    if (pure.has(local)) {
      assert(!/\b(?:document|window|navigator|fetch|localStorage|sessionStorage)\b/.test(source), local);
    }
    const dependencies = [];
    edges.set(local, dependencies);
    for (const [,spec] of source.matchAll(/^\s*(?:import|export)\s+(?:[^'";]+?\bfrom\s*)?['"]([^'"]+)['"]/gm)) {
      assert(spec.startsWith('.') && spec.endsWith('.js'), spec);
      const target = await dependency(local, spec);
      assert(owner(target) === owner(local) || owner(target) === 'shared', local + ' → ' + target);
      assert(!pure.has(local) || pure.has(target), local + ' → ' + target);
      dependencies.push(target);
    }
  }

  function verify() {
    for (const [name, local] of uses) assert(tokens.has(name), local + ' – ' + name + ' fehlt');
    const done = new Set(), path = new Set();
    function visit(file) {
      if (done.has(file)) return;
      assert(!path.has(file), 'Importkreis – ' + [...path, file].join(' → '));
      path.add(file);
      for (const next of edges.get(file)) visit(next);
      path.delete(file);
      done.add(file);
    }
    for (const file of edges.keys()) visit(file);
    return done.size;
  }
  return {inspect, verify};
}
