#!/usr/bin/env bash
# Local CI-quality gate runner.
# Broad preflight, not a claim of identical runners/caches/credentials to GitHub CI.
# Default and scoped build modes run tests and/or npm ci; --static-only does neither.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

RUN_SHARED=true
RUN_ANDROID=true
RUN_FUNCTIONS=true
GRADLE_RUNNER="${SKYOS_GRADLE:-$ROOT_DIR/gradlew}"

if [[ $# -gt 1 ]]; then
  printf 'Use one mode only. See --help.\n' >&2
  exit 2
fi
case "${1:-}" in
  --help|-h)
    printf '%s\n' 'Usage: scripts/ci_local_gate.sh [--static-only|--shared-only|--android-only|--functions-only]' \
      '--static-only: source/syntax/resource checks only; no tests, dependency install or build.' \
      'Default: source checks plus shared tests, Android compilation/lint and npm ci/build/tests.' \
      'Scoped build modes retain their test/install behavior; use only with appropriate authorization.' \
      'Optional SKYOS_GRADLE selects an existing executable Gradle wrapper (e.g. the SSD wrapper).'
    exit 0 ;;
  --static-only) exec node "$ROOT_DIR/scripts/check_device_free_quality.mjs" ;;
  --shared-only) RUN_ANDROID=false; RUN_FUNCTIONS=false ;;
  --android-only) RUN_SHARED=false; RUN_FUNCTIONS=false ;;
  --functions-only) RUN_SHARED=false; RUN_ANDROID=false ;;
  '') ;;
  *) printf 'Unknown mode: %s. See --help.\n' "$1" >&2; exit 2 ;;
esac

echo "== SkyOS local CI gate =="
echo "Root: $ROOT_DIR"
echo
node "$ROOT_DIR/scripts/check_device_free_quality.mjs"

if [[ "$RUN_SHARED" == true ]]; then
  echo "[shared] Running :shared:allTests"
  "$GRADLE_RUNNER" :shared:allTests --no-daemon
  echo
fi

if [[ "$RUN_ANDROID" == true ]]; then
  echo "[android] Running Android lint, detekt and shared host/metadata compilation"
  "$GRADLE_RUNNER" :androidApp:lintDebug detektAll :androidApp:compileDebugKotlin :androidApp:compileDebugAndroidTestKotlin :shared:compileAndroidHostTest :shared:compileCommonMainKotlinMetadata --no-daemon
  echo
fi

if [[ "$RUN_FUNCTIONS" == true ]]; then
  echo "[functions] Running npm ci, build (syntax), and test"
  npm ci --prefix functions
  npm run build --prefix functions
  npm test --prefix functions
  echo
fi

echo "REQUESTED LOCAL PREFLIGHT PASSED (not remote CI or release acceptance)"
