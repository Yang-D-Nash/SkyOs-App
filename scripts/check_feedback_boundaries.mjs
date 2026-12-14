// Presentation/source inspection, not functional, security, delivery or payment acceptance.
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const focused = [
  'Skydown App/Utilities/Design/SkydownFeedbackTone.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/component/SkydownFeedbackTone.kt',
  'Skydown App/Views/AI/AIRequestStatusCard.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/component/AiRequestStatus.kt',
];
for (const path of focused) {
  const code = read(path);
  if (code.split('\n').length > 180 || /^import (Firebase\w*|com\.google\.firebase)/m.test(code) ||
      /URLSession|httpsCallable|invokeCallable|repeatForever|infiniteRepeatable/.test(code)) {
    throw Error(`Feedback presentation boundary: ${path}`);
  }
}
for (const [bubble, metadata, ownerOnly] of [
  ['Skydown App/Views/Chat/DirectChatMessageBubble.swift', 'Skydown App/Views/Chat/DirectChatBubbleMetadata.swift',
    (source, leaf) => source.includes('DirectChatBubbleMetadata(sentAt: message.sentAt, own: message.own') && leaf.includes('if own {')],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/DirectChatMessageBubble.kt',
    'androidApp/src/main/java/com/nash/skyos/ui/component/DirectChatBubbleMetadata.kt',
    source => source.includes('if (message.own) DirectChatSendConfirmation()')],
]) {
  const leaf = read(metadata);
  if (!ownerOnly(read(bubble), leaf) || !leaf.includes('Keine Zustell- oder Lesebestätigung.')) {
    throw Error(`Chat confirmation scope missing: ${bubble}`);
  }
}
for (const path of ['Skydown App/Views/Shop/ShopView.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/ShopScreen.kt']) {
  if (!read(path).includes('Das war noch keine Bestellung oder Zahlung.')) throw Error(`Cart confirmation scope missing: ${path}`);
}
const androidShop = read('androidApp/src/main/java/com/nash/skyos/ui/viewmodel/ShopViewModel.kt');
const nativeState = read('Skydown App/Utilities/Design/SkydownStatePanel.swift');
const nativeTone = read('Skydown App/Utilities/Design/SkydownFeedbackTone.swift');
const androidTone = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownFeedbackTone.kt');
const androidControls = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownPremiumControls.kt');
if (nativeState.includes('"Wird geladen"') || androidControls.includes('"Wird geladen"') ||
    !nativeState.includes('.accessibilityElement(children: .contain)') ||
    !androidControls.includes('stateDescription = stateLabel')) {
  throw Error('Status must be localized, with independently reachable actions');
}
for (const key of ['neutral', 'success', 'warning', 'error']) {
  if (!nativeTone.includes(`feedback.state.${key}`) || !androidTone.includes(`feedback_state_${key}`)) {
    throw Error(`Paired localized state missing: ${key}`);
  }
}
if (!androidTone.includes('Neutral -> Icons.Default.Info') || !androidControls.includes('SkydownFieldLabelTextStyle')) {
  throw Error('Neutral information and working labels must keep distinct presentation roles');
}
const iosShop = read('Skydown App/ViewModels/Merchandise/MerchandiseViewModel.swift');
if (!androidShop.includes('if (!transient) allItems = emptyList()') || !iosShop.includes('if !transient { self.allItems = [] }')) {
  throw Error('Retained catalog requires a bounded transient-error policy');
}
console.log('Feedback source boundaries: focused UI, scoped confirmations and catalog failure policy present. Not runtime/security acceptance.');
