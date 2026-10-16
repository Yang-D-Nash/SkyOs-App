import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { resolve } from 'node:path';

const root = fileURLToPath(new URL('../', import.meta.url));
const budgets = new Map([
  ['Skydown App/Views/Home/HomeView.swift', 650],
  ['Skydown App/Views/Home/HomeProductivityManagementSheets.swift', 320],
  ['Skydown App/Views/Home/HomeProductivityComposerSheets.swift', 280],
  ['Skydown App/Views/Home/HomeProductivityOverviewSection.swift', 280],
  ['Skydown App/Views/Home/HomeProductivityRows.swift', 200],
  ['Skydown App/Views/Home/HomeProductivityControls.swift', 220],
  ['Skydown App/Views/Home/HomeOwnerWorkflowSection.swift', 100],
  ['Skydown App/Views/Home/HomeMediaSections.swift', 100],
  ['Skydown App/Views/Home/HomeFullscreenVideoViewer.swift', 160],
  ['Skydown App/Views/Home/HomeProductivityMutationFeedback.swift', 80],
  ['Skydown App/ViewModels/Home/HomeProductivityMutationStore.swift', 80],
  ['Skydown App/Views/LaunchScreenView.swift', 300],
  ['Skydown App/Views/IntroVideoSurface.swift', 100],
  ['Skydown App/Views/SkydownLaunchArrivalView.swift', 200],
  ['Skydown App/Views/Home/HomeFounderBriefingPresentation.swift', 100],
  ['Skydown App/Views/Home/HomeFounderBriefingResultSheet.swift', 350],
  ['Skydown App/Models/Home/FounderBriefingServing.swift', 80],
  ['Skydown App/Models/Home/FounderBriefingResponseParser.swift', 260],
  ['Skydown App/ViewModels/Home/HomeFounderBriefingStore.swift', 200],
]);
const errors = [];
for (const [path, maxLines] of budgets) {
  const source = readFileSync(resolve(root, path), 'utf8');
  if (source.split('\n').length > maxLines) errors.push(`${path}: exceeds focused-module budget ${maxLines}`);
  if (/^import (Firebase\w*|WebKit)\b/m.test(source)) errors.push(`${path}: presentation module imports infrastructure SDK`);
  if (/\b(URLSession|Firestore|Functions)\s*\./.test(source)) errors.push(`${path}: direct transport/database access`);
  if (/\b(struct|class)\s+LaunchLanding(View|Button|ActionButton)\b/.test(source)) errors.push(`${path}: retired landing implementation returned`);
  if ((path.includes('/Models/Home/') || path.includes('/ViewModels/Home/') || path.endsWith('HomeFounderBriefingPresentation.swift')) && /^import (SwiftUI|UIKit|AVFoundation)\b/m.test(source)) {
    errors.push(`${path}: presentation value model depends on UI/platform framework`);
  }
}
for (const file of ['HomeProductivityComposerSheets.swift', 'HomeProductivityManagementSheets.swift']) {
  const source = readFileSync(resolve(root, 'Skydown App/Views/Home', file), 'utf8');
  if (/try\?/.test(source)) errors.push(`${file}: persistence failures must not be swallowed`);
}
const home = readFileSync(resolve(root, 'Skydown App/Views/Home/HomeView.swift'), 'utf8');
if (/^import FirebaseFunctions\b/m.test(home) || /\b(invokeCallable|JSONSerialization|shouldRefreshClaims|refreshClaims)\b/.test(home) || /briefingService\.request\s*\(/.test(home)) {
  errors.push('HomeView: workflow transport/parsing must remain outside the view');
}
const adapter = readFileSync(resolve(root, 'Skydown App/Services/App/FirebaseFounderBriefingService.swift'), 'utf8');
if (adapter.split('\n').length > 100 || /^import (SwiftUI|UIKit)\b/m.test(adapter)) {
  errors.push('FirebaseFounderBriefingService: keep adapter focused and presentation independent');
}
if (errors.length) {
  process.stderr.write(`${errors.join('\n')}\n`);
  process.exitCode = 1;
} else {
  process.stdout.write('Launch/briefing static boundaries OK. Not a build, behavior or security test.\n');
}
