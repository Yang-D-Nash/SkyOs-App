// Targeted source fences only. Memory tests and native acceptance are separate evidence.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
for (const p of [ios + 'Models/CartItem/CartReviewSubmissionState.swift', android + 'model/CartReviewSubmissionState.kt']) {
  const source = read(p);
  assert(source.trimEnd().split('\n').length <= 80);
  assert(!/SwiftUI|UIKit|Firebase|httpsCallable|URLSession|Coroutine|StateFlow|createOrder|import androidx/.test(source));
  for (const value of ['contextID', 'attemptID', 'canConfirm', 'canDismiss', 'isSubmitting', 'requiresReview', 'invalidate']) assert(source.includes(value));
  assert(source.includes('self.contextID == contextID') || source.includes('this.contextID == contextID'));
}
const swiftRoot = read(ios + 'Views/Cart/CartView.swift');
const kotlinRoot = read(android + 'screen/CartScreen.kt');
const swiftAction = swiftRoot.split('guard reviewSubmission.start(attemptID: attempt) else { return }')[1]?.split('.id(reviewSubmission.contextID)')[0];
assert(swiftAction?.includes('Task {') && swiftAction.includes('guard isCurrentFormSession else { return }') &&
  swiftAction.indexOf('reviewSubmission.finish(contextID: context, attemptID: attempt, completed: didSubmit)') < swiftAction.indexOf('if didSubmit {'));
assert(swiftRoot.includes('.interactiveDismissDisabled(isSubmitting || reviewSubmission.isSubmitting)') &&
  swiftRoot.includes('guard reviewSubmission.canDismiss, !isSubmitting else { return }'));
assert(swiftRoot.includes('encoder.outputFormatting = .sortedKeys') &&
  swiftRoot.includes('encoder.encode(cartVM.items.map(CheckoutResumeLine.init))') && swiftRoot.includes('reviewSource = snapshot'));
assert(swiftAction.includes('reviewSource.matches(currentReviewSource)') &&
  swiftAction.indexOf('reviewSource.matches(currentReviewSource)') < swiftAction.indexOf('await submitOrderAsync()'));
const kotlinAction = kotlinRoot.split('onConfirm = confirm@ {')[1]?.split('\n    Scaffold(')[0];
assert(kotlinAction?.includes('submission = submission.start(attempt) ?: return@confirm') &&
  kotlinAction.indexOf('submission = submission.start(attempt)') < kotlinAction.indexOf('coroutineScope.launch'));
assert(kotlinAction.includes('if (isCurrentReviewSession() && pendingReview === review)') &&
  kotlinAction.includes('submission.finish(context, attempt, completed)') &&
  kotlinAction.includes('if (completed) pendingReview = null') && !kotlinAction.includes('delay('));
assert(kotlinAction.indexOf('pendingReview = null') > kotlinAction.indexOf('} finally {'), 'Review cannot close before the accepted attempt settles');
assert(kotlinAction.includes('throw cancelled') && kotlinRoot.includes('submission = submission.invalidate()'));
const swift = read(ios + 'Views/Cart/SubView/CartCheckoutConfirmSheet.swift');
const kotlin = read(android + 'component/CartCheckoutReviewDialog.kt');
assert(swift.includes('submittedDisplay = display\n                            onConfirm()') &&
  swift.includes('CartCheckoutReviewItems(items: display.items') && swift.includes('display.totalPrice.formatted'));
for (const [source, blocker] of [[swift, 'if !requiresReview {'], [kotlin, 'if (!requiresReview) BrandActionButton']]) {
  assert(source.includes(blocker) && source.includes('CartReviewSubmissionFeedback('));
  assert(source.includes(source === swift ? 'isLoading: isSubmitting' : 'isLoading = isSubmitting'));
}
for (const p of [ios + 'Views/Cart/SubView/CartReviewSubmissionFeedback.swift', android + 'component/CartReviewSubmissionFeedback.kt']) {
  const source = read(p);
  assert(source.includes('cart.checkout.review.status'));
  assert(source.includes('active: isSubmitting') || source.includes('active = isSubmitting'));
  assert(!/onConfirm|onRetry|createOrder|Firestore|httpsCallable|repeatForever|infiniteRepeatable/.test(source));
}
console.log('Review submission source fences: synchronous single admission, context/attempt completion, retained busy review, explicit unknown outcome and stable submitted display. Not server idempotency/payment proof.');
