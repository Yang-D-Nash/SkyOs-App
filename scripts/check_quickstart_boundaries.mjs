import {readFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
const root = fileURLToPath(new URL('../',import.meta.url));
execFileSync(process.execPath,['scripts/generate_app_faq.mjs','--check'],{cwd:root,stdio:'pipe'});
for (const name of ['Skydown App/Views/Support/AppQuickStartView.swift','androidApp/src/main/java/com/nash/skyos/ui/help/AppQuickStart.kt']) {
  const code = readFileSync(root+name,'utf8');
  if (code.split('\n').length>160 || /^import (Firebase|com\.google\.firebase)/m.test(code) || /httpsCallable\s*\(|Analytics\.|requestAuthorization\s*\(/.test(code)) throw Error('Quick start boundary: '+name);
}
console.log('Quick start: native offline catalogs aligned; bounded SDK-free presentation. Not a visual/device test.');
