// Static IO/lifetime boundaries; not a real WebView/renderer or device acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const root = 'androidApp/src/main/java/com/nash/skyos/';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const retirement = read(root + 'ui/model/WebViewRetirement.kt');
assert(retirement.includes('WeakReference<Any>') && retirement.includes('it.get() === view'));
assert(!/android\.|androidx\.|Firebase/.test(retirement));
const managed = read(root + 'ui/component/ManagedAndroidWebView.kt');
for (const token of ['if (!retiredWebViews.retire(this)) return', 'if (view.isSkydownDisposed()) return@AndroidView',
  '(parent as? ViewGroup)?.removeView(this)', 'if (!rendererGone)', 'runCatching { destroy() }']) assert(managed.includes(token));
assert(!managed.includes('pauseTimers(') && !managed.includes('resumeTimers('));
const controller = read(root + 'ui/component/YouTubeResumeController.kt');
assert(controller.includes('if (!WebViewFeature.isFeatureSupported(WebViewFeature.WEB_MESSAGE_LISTENER)) return null'));
assert(controller.includes('!rendererGone && WebViewFeature.isFeatureSupported(WebViewFeature.WEB_MESSAGE_LISTENER)'));
assert(controller.includes('if (!rendererGone) runCatching { source.evaluateJavascript('));
assert(controller.includes('if (source !== view) { source.disposeSkydownWebView(rendererGone); return }'));
for (const file of ['MediaWebViewSecurity', 'ExternalVideoWebPlayer', 'OriginalVideoViewerDialog', 'YouTubeResumeWebPlayer', 'YouTubeExternalWindow']) {
  const source = read(root + `ui/component/${file}.kt`);
  assert(source.includes('override fun onRenderProcessGone('), `${file}: renderer termination handled`);
  assert(!source.includes('chrome://crash'), 'no real crash trigger');
}
assert(read(root + 'ui/component/YouTubeExternalWindow.kt').includes('if (pending === view) pending = null'));
assert(read(root + 'ui/component/ExternalVideoWebPlayer.kt').split('if (view?.isSkydownDisposed() != false) return').length === 5,
  'All late page/error callbacks reject a retired renderer instead of replacing failure with loading/ready');
for (const path of ['config/detekt.yml', 'androidApp/build.gradle.kts']) {
  const source = read(path); assert(!/ignoreFailures\s*=\s*true/.test(source));
}
console.log('WebView retirement: exact-instance weak fence, one cleanup, renderer-aware disposal, per-call bridge feature checks and no automatic replay. Static evidence only.');
