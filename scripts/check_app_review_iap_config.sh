#!/usr/bin/env bash
# Read-only preflight for the public remote iOS IAP product mapping; not a StoreKit purchase test.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_FIREBASE_PLIST="$ROOT_DIR/Skydown App/GoogleService-Info.plist"

PROJECT_ID="$(/usr/libexec/PlistBuddy -c 'Print :PROJECT_ID' "$IOS_FIREBASE_PLIST")"
API_KEY="$(/usr/libexec/PlistBuddy -c 'Print :API_KEY' "$IOS_FIREBASE_PLIST")"
DOCUMENT_URL="https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/appConfig/paymentMethods?key=${API_KEY}"
DOCUMENT_JSON="$(curl -fsS --connect-timeout 10 --max-time 30 "$DOCUMENT_URL")"

DOCUMENT_JSON="$DOCUMENT_JSON" node <<'NODE'
{
  const raw = process.env.DOCUMENT_JSON || "{}";
  const doc = JSON.parse(raw);
  const fields = doc.fields || {};

  function value(entry) {
    if (!entry) return undefined;
    if ("stringValue" in entry) return entry.stringValue;
    if ("booleanValue" in entry) return entry.booleanValue;
    if ("integerValue" in entry) return Number(entry.integerValue);
    if ("arrayValue" in entry) return (entry.arrayValue.values || []).map(value);
    if ("mapValue" in entry) {
      const output = {};
      for (const [key, child] of Object.entries(entry.mapValue.fields || {})) {
        output[key] = value(child);
      }
      return output;
    }
    return undefined;
  }

  const aiSubscriptions = value(fields.aiSubscriptions) || {};
  const expected = {
    enabled: true,
    iosCreatorProductId: "com.skydown.ai.creator",
    iosStudioProductId: "com.skydown.ai.studio",
    iosAppAppleId: "6761268946",
  };

  const failures = Object.entries(expected)
    .filter(([key, expectedValue]) => aiSubscriptions[key] !== expectedValue)
    .map(([key, expectedValue]) => {
      const actualValue = aiSubscriptions[key] === undefined ? "<missing>" : JSON.stringify(aiSubscriptions[key]);
      return `${key}: ${actualValue} expected ${JSON.stringify(expectedValue)}`;
    });

  console.log(`Firestore paymentMethods updateTime: ${doc.updateTime || "<unknown>"}`);
  if (failures.length > 0) {
    console.error("IAP remote config check FAILED:");
    for (const failure of failures) {
      console.error(`- ${failure}`);
    }
    process.exit(1);
  }

  console.log("IAP remote config check PASSED");
}
NODE
