// Source inspection only; does not exercise accounts, stores, purchases or admin actions.
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
for (const file of ['androidApp/src/main/java/com/nash/skyos/ui/component/AiMembershipFeedback.kt',
  'androidApp/src/main/java/com/nash/skyos/ui/component/SupportOperationFeedback.kt']) {
  const code = read(file);
  if (code.split('\n').length > 120 || /import com\.google\.firebase|invokeCallable|launchBillingFlow|repeatForever|infiniteRepeatable/.test(code)) {
    throw Error(`Operational feedback must be a bounded presentation leaf: ${file}`);
  }
}
for (const name of ['AiScreen.kt', 'AgentScreen.kt']) {
  const code = read(`androidApp/src/main/java/com/nash/skyos/ui/screen/${name}`);
  if (!code.includes('import com.nash.skyos.ui.component.AiMembershipSheet') ||
      code.includes('private fun AiMembershipSheet(')) throw Error(`Membership must delegate to shared period/price presentation: ${name}`);
}
const membership = read('androidApp/src/main/java/com/nash/skyos/ui/component/AiMembershipSheet.kt');
if (!membership.includes('if (state.selectedAnnual) it.yearly else it.monthly') || !membership.includes('membershipOffer(state.selectedAnnual)') ||
    !membership.includes('AiMembershipFeedback(state)')) throw Error('Membership must display the exact selected period/offer and retain operational feedback');
const orders = read('androidApp/src/main/java/com/nash/skyos/ui/screen/OrderScreen.kt');
if (orders.includes('LaunchedEffect(uiState.errorMessage, uiState.successMessage)') ||
    !orders.includes('viewModel.uiState.value.errorMessage == null')) throw Error('Order errors must not auto-expire into an empty result');
const fulfillment = read('Skydown App/Views/Shop/ManualMerchFulfillmentEditor.swift');
if (!fulfillment.includes('Gespeicherter Status noch nicht geladen') ||
    !fulfillment.includes('store.feedbackKind == .success && store.hasUnsavedChanges')) throw Error('Fulfillment draft/server distinctions missing');
const swiftAgentDelete = read('Skydown App/ViewModels/AI/AgentChatViewModel.swift').split('private func deleteSessionFromRemote')[1]?.split('private func pruneRemoteHistoryIfNeeded')[0] ?? '';
const androidAgentDelete = read('androidApp/src/main/java/com/nash/skyos/ui/viewmodel/AgentViewModel.kt').split('private fun deleteSessionFromRemote')[1]?.split('private fun pruneRemoteHistoryIfNeeded')[0] ?? '';
if (!read('androidApp/src/main/java/com/nash/skyos/ui/screen/AgentScreen.kt').includes('message = uiState.errorMessage ?: localFeedbackMessage ?: uiState.successMessage')) {
  throw Error('Agent failures must not be hidden behind a previous success or copy notification');
}
if (!swiftAgentDelete.includes('"ai.history.delete_error"') || !swiftAgentDelete.includes('self.titleEpoch == epoch') ||
    !androidAgentDelete.includes('R.string.ai_history_delete_error') || !androidAgentDelete.includes('accountGeneration != generation') ||
    !androidAgentDelete.includes('if (error is CancellationException) throw error')) {
  throw Error('Agent history deletion failure must be visible and isolated to the originating account session');
}
console.log('Admin feedback: bounded UI leaves and targeted draft/purchase/order source contracts present. Not runtime/security acceptance.');
