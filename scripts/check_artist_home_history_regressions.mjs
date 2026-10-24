// Targeted source regression checks only, no live reads or deletion.
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
for (const file of ['Skydown App/Views/Home/HomeUtilityRow.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/HomeScreen.kt']) {
  const source = read(file);
  if (source.includes('zweizweiPage') || !source.includes('https://www.instagram.com/zweizwei_music/'))
    throw new Error(`Brand social link depends on an artist page: ${file}`);
}
for (const file of ['Skydown App/ViewModels/Music/VideoHubPublicConfig.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/model/VideoHubPublicConfig.kt']) {
  const source = read(file);
  for (const token of ['belongsToMainRoster', '4sFriYUii2u4qQo6KWVnMj', '1i8NrvRczqOFEdQu9il9iO',
    'https://www.youtube.com/watch?v=TcnT2JK77OQ']) {
    if (!source.includes(token)) throw new Error(`Owner-confirmed artist placement/link missing: ${file}`);
  }
}
const swift = read('Skydown App/Services/AI/AIConversationSyncService.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/data/AiConversationSyncRepository.kt');
if (!swift.includes('.limit(to: 200)') || !swift.includes('guard drained else') ||
    !kotlin.includes('.limit(200).get(Source.SERVER)') || !kotlin.includes('check(drained)') ||
    !kotlin.includes('assertDeletionAccount(userId)')) throw new Error('Bounded, account-checked history deletion removed');
console.log('Artist placement, Home destination and history deletion source checks passed; live behavior not verified.');
