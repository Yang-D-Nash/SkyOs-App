#!/usr/bin/env bash
# Local SSD entry point. Does not deploy, install, publish, or run tests by itself.
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
repo_dir="$(cd -- "$script_dir/.." && pwd -P)"
workspace_dir="$(cd -- "$repo_dir/.." && pwd -P)"
cache_dir="${SKYOS_GRADLE_USER_HOME:-$workspace_dir/BuildCache/SkyOSGradleHome}"

case "$repo_dir" in /Volumes/*) ;; *)
    echo 'This launcher requires the mounted SSD workspace.' >&2; exit 64 ;;
esac
case "$cache_dir" in /Volumes/*) ;; *)
    echo 'SKYOS_GRADLE_USER_HOME must point to an external volume.' >&2; exit 64 ;;
esac
for argument in "$@"; do
    case "$argument" in -g|--gradle-user-home|--gradle-user-home=*|-g?*|--project-cache-dir|--project-cache-dir=*)
        echo 'Use SKYOS_GRADLE_USER_HOME; cache overrides would bypass SSD isolation.' >&2; exit 64 ;;
    esac
done

# Reuse the installed vendor/version required by gradle-daemon-jvm.properties.
if [[ -z "${JAVA_HOME:-}" ]]; then
    for candidate in "$HOME"/.gradle/jdks/*/*/Contents/Home; do
        [[ -f "$candidate/release" && -x "$candidate/bin/java" ]] || continue
        if rg -q '^IMPLEMENTOR="JetBrains s.r.o."' "$candidate/release" &&
           rg -q '^JAVA_VERSION="21\.' "$candidate/release"; then
            export JAVA_HOME="$candidate"
            break
        fi
    done
fi
if [[ ! -x "${JAVA_HOME:-}/bin/java" ]]; then
    echo 'Mount the toolchain SSD or set JAVA_HOME to the installed JDK 21.' >&2; exit 69
fi
export ANDROID_HOME="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
if [[ ! -f "$ANDROID_HOME/platforms/android-37/android.jar" &&
      ! -f "$ANDROID_HOME/platforms/android-37.0/android.jar" ]]; then
    echo 'Mount the Android SDK SSD; Android API 37 must already be installed.' >&2; exit 69
fi

umask 077
mkdir -p -- "$cache_dir"
cache_dir="$(cd -- "$cache_dir" && pwd -P)"
case "$cache_dir" in /Volumes/*) ;; *)
    echo 'The resolved Gradle cache points off the SSD.' >&2; exit 64 ;;
esac
export GRADLE_USER_HOME="$cache_dir"
mkdir -p -- "$cache_dir/tmp"
export TMPDIR="$cache_dir/tmp/"
exec "$repo_dir/gradlew" --gradle-user-home "$cache_dir" --project-cache-dir "$cache_dir/project-cache" \
    -Dorg.gradle.java.installations.auto-download=false "$@"
