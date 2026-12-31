#!/bin/bash
# Existing local Gradle 9.3.1 and AGP cache only. Never invoke a parent project or wrapper.
set -euo pipefail
cd "$(dirname "$0")/.."
gradle=${1:?absolute Gradle executable}
work=${2:?new absolute directory}
[[ "$gradle" = /* && -x "$gradle" && "$work" = /* && ! -e "$work" ]] || exit 2
mkdir "$work"
cp -R android mobile include vendor src "$work/"
cd "$work"
cat > settings.gradle.kts <<'SETTINGS'
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }

}
dependencyResolutionManagement { repositories { google(); mavenCentral() } }
rootProject.name = "GodaiSDK"
include(":android")
SETTINGS
cat > build.gradle.kts <<'ROOT'
buildscript {
    repositories { google(); mavenCentral() }
    dependencies {
        classpath("com.android.tools.build:gradle:9.1.1")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:2.3.20")
    }
}
ROOT
cat > gradle.properties <<'PROPERTIES'
org.gradle.java.installations.auto-download=false
android.builder.sdkDownload=false
android.useAndroidX=true
org.gradle.jvmargs=-Xmx1536m -Dfile.encoding=UTF-8
kotlin.compiler.execution.strategy=in-process
PROPERTIES
"$gradle" --offline --no-daemon --no-build-cache --max-workers=2 :android:assembleRelease
