#!/usr/bin/env bash
# Regenerate iOS AppIcon, in-app brand marks, and Android launcher art from a square master.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="${1:?usage: apply_22kyos_logo_master.sh <square-master.png>}"
MASTER_DIR="$ROOT/docs/assets"
IOS_ICONSET="$ROOT/Skydown App/Assets.xcassets/AppIcon.appiconset"
IOS_ASSETS="$ROOT/Skydown App/Assets.xcassets"
ANDROID_NODPI="$ROOT/androidApp/src/main/res/drawable-nodpi"
ANDROID_MIPMAP="$ROOT/androidApp/src/main/res"

mkdir -p "$MASTER_DIR"
MASTER_PNG="$MASTER_DIR/22kyos-brand-logo-1024.png"
ANDROID_PADDED="$MASTER_DIR/22kyos-app-icon-1024-android-padded.png"

# Normalize to opaque PNG (App Store + launcher safe).
sips -s format png "$SOURCE" --out "$MASTER_PNG" >/dev/null
sips -s hasAlpha no "$MASTER_PNG" >/dev/null 2>&1 || true

python3 "$ROOT/scripts/pad_skyos_app_icon.py" "$MASTER_PNG" "$ANDROID_PADDED" --scale 0.78

resize() {
  local size="$1"
  local out="$2"
  sips -z "$size" "$size" "$MASTER_PNG" --out "$out" >/dev/null
}

# iOS AppIcon.appiconset (name:size)
IOS_ICON_SPECS="
icon-20@2x.png:40
icon-20@3x.png:60
icon-29@2x.png:58
icon-29@3x.png:87
icon-40@2x.png:80
icon-40@3x.png:120
icon-60@2x.png:120
icon-60@3x.png:180
icon-ipad-20.png:20
icon-ipad-20@2x.png:40
icon-ipad-29.png:29
icon-ipad-29@2x.png:58
icon-ipad-40.png:40
icon-ipad-40@2x.png:80
icon-ipad-76@2x.png:152
icon-ipad-83.5@2x.png:167
1024.png:1024
mac-16.png:16
mac-16@2x.png:32
mac-32.png:32
mac-32@2x.png:64
mac-128.png:128
mac-128@2x.png:256
mac-256.png:256
mac-256@2x.png:512
mac-512.png:512
mac-512@2x.png:1024
"

while IFS= read -r spec; do
  [[ -z "$spec" ]] && continue
  name="${spec%%:*}"
  size="${spec##*:}"
  resize "$size" "$IOS_ICONSET/$name"
done <<< "$IOS_ICON_SPECS"

# In-app 22kydwn marks (system + music accent share the new round mark).
cp "$MASTER_PNG" "$IOS_ASSETS/Sky22BrandLogo.imageset/22-logo.png"
cp "$MASTER_PNG" "$IOS_ASSETS/SkyOSBrandMark.imageset/skyos-mark.png"

# Android canonical brand + adaptive foreground source.
# skyos_brand_logo resolves to sky22_brand_logo via values/brand_resource_aliases.xml;
# do not recreate a same-name legacy bitmap alongside that resource alias.
cp "$MASTER_PNG" "$ANDROID_NODPI/sky22_brand_logo.png"
cp "$ANDROID_PADDED" "$ANDROID_NODPI/ic_launcher_foreground_src.png"

ANDROID_LAUNCHER_SPECS="
mipmap-mdpi:48
mipmap-hdpi:72
mipmap-xhdpi:96
mipmap-xxhdpi:144
mipmap-xxxhdpi:192
"

while IFS= read -r spec; do
  [[ -z "$spec" ]] && continue
  folder="${spec%%:*}"
  size="${spec##*:}"
  resize "$size" "$ANDROID_MIPMAP/$folder/ic_launcher.png"
done <<< "$ANDROID_LAUNCHER_SPECS"
# Round launcher artwork reuses the canonical icon through brand_resource_aliases.xml;
# mipmap-anydpi/ic_launcher_round.xml keeps the existing adaptive foreground/masks.

# Play listing icon (512) from padded Android master for safe crop.
mkdir -p "$MASTER_DIR/google-play"
sips -z 512 512 "$ANDROID_PADDED" --out "$MASTER_DIR/google-play/22kyos-play-icon-512.png" >/dev/null

# Site header mark
mkdir -p "$ROOT/site/assets"
sips -z 128 128 "$MASTER_PNG" --out "$ROOT/site/assets/22kyos-brand-mark.png" >/dev/null

# Legacy doc paths still referenced by release notes and audits.
cp "$MASTER_PNG" "$MASTER_DIR/skyos-app-icon-1024.png"
cp "$ANDROID_PADDED" "$MASTER_DIR/skyos-app-icon-1024-android-padded.png"
cp "$MASTER_DIR/google-play/22kyos-play-icon-512.png" "$MASTER_DIR/google-play/skyos-play-icon-512.png" 2>/dev/null || true
sips -z 640 640 "$MASTER_PNG" --out "$MASTER_DIR/skyos-logo-original.png" >/dev/null

echo "Applied 22kydwn logo master from: $SOURCE"
