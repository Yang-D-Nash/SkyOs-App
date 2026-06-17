#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REVIEW_DIR="$ROOT_DIR/build/review-10043"
BASE_DIR="$REVIEW_DIR/apple-review-5.2.3-evidence-pack-10043"
SIGNED_DIR="$REVIEW_DIR/signed-artist-documents"
WORK_DIR="$REVIEW_DIR/apple-review-5.2.3-evidence-pack-10043-SIGNED"
OUT_ZIP="$REVIEW_DIR/apple-review-5.2.3-evidence-pack-10043-SIGNED.zip"

if [[ ! -d "$BASE_DIR" ]]; then
  echo "Missing base evidence directory: $BASE_DIR" >&2
  exit 1
fi

if [[ ! -d "$SIGNED_DIR" ]]; then
  echo "Missing signed documents directory: $SIGNED_DIR" >&2
  exit 1
fi

SIGNED_COUNT="$(
  find "$SIGNED_DIR" -type f \
    \( -iname '*.pdf' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.docx' \) \
    ! -name 'README.txt' ! -name '._*' | wc -l | tr -d ' '
)"

if [[ "$SIGNED_COUNT" == "0" ]]; then
  echo "No signed artist documents found in: $SIGNED_DIR" >&2
  echo "Add signed PDFs/scans first, then run this script again." >&2
  exit 1
fi

rm -rf "$WORK_DIR" "$OUT_ZIP"
mkdir -p "$WORK_DIR/01-base-evidence" "$WORK_DIR/02-signed-artist-documents"

COPYFILE_DISABLE=1 rsync -a --exclude='._*' "$BASE_DIR"/ "$WORK_DIR/01-base-evidence"/
COPYFILE_DISABLE=1 rsync -a --exclude='README.txt' --exclude='._*' "$SIGNED_DIR"/ "$WORK_DIR/02-signed-artist-documents"/
find "$WORK_DIR" -name '._*' -delete

(
  cd "$REVIEW_DIR"
  COPYFILE_DISABLE=1 zip -r -X "$(basename "$OUT_ZIP")" "$(basename "$WORK_DIR")" >/dev/null
)

echo "$OUT_ZIP"
