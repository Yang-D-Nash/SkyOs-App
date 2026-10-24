// Source consistency only; not verification of legal identity, live config or anonymity.
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const swift = read('Skydown App/Services/App/LegalContentStore.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/data/LegalContentRepository.kt');
const value = (source, field) => source.match(new RegExp(`${field} = "([^"\\n]+)"`))?.[1];
for (const field of ['defaultLegalBrandName', 'defaultLegalOperatorName', 'defaultLegalRightsHolderName']) {
  if (!value(swift, field) || value(swift, field) !== value(kotlin, field)) throw new Error(`Legal defaults diverge: ${field}`);
}
for (const file of ['Skydown App/Services/Commerce/CommerceSettingsStore.swift',
  'androidApp/src/main/java/com/nash/skyos/data/CommerceSettingsRepository.kt']) {
  if (value(read(file), 'defaultInvoiceCompanyName') !== value(swift, 'defaultLegalOperatorName'))
    throw new Error(`Invoice/legal default identity differs: ${file}`);
}
for (const file of ['Skydown App/Services/AI/AIPromptSettingsStore.swift',
  'androidApp/src/main/java/com/nash/skyos/data/AiPromptSettingsRepository.kt']) {
  const source = read(file);
  for (const instruction of ['Pseudonyme nicht mit Kontoinhabern', 'Produktion und Mix/Master sind getrennte Credits',
    'Betreiberangaben ausschliesslich dem aktuellen Impressum entnehmen']) {
    if (!source.includes(instruction)) throw new Error(`Missing source policy in ${file}`);
  }
  if (source.includes('- Betreiberhinweis:')) throw new Error(`Hardcoded operator fact returned: ${file}`);
}
console.log('Legal identity source defaults aligned; live identity, licensing and anonymity not verified.');
