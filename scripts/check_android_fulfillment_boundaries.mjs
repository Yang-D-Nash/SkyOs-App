#!/usr/bin/env node
// Targeted source architecture checks only. No app, network or test execution.
import {readFileSync} from "node:fs";
const root = "androidApp/src/main/java/com/nash/skyos/";
const read = (file) => readFileSync(new URL(`../${root}${file}`, import.meta.url), "utf8");
const violations = [];
for (const [file, max] of [
  ["data/ManualFulfillmentModels.kt", 150],
  ["data/ManualFulfillmentRepository.kt", 250],
  ["ui/viewmodel/ManualFulfillmentViewModel.kt", 250],
  ["ui/screen/ManualFulfillmentDialog.kt", 250],
  ["ui/component/ManualFulfillmentPickers.kt", 150],
  ["ui/component/ManualFulfillmentAuxiliarySections.kt", 100],
  ["data/ManualFulfillmentAccess.kt", 40],
  ["data/FirebaseManualFulfillmentAccess.kt", 60],
]) {
  const source = read(file);
  if (source.trimEnd().split(/\r?\n/).length > max) violations.push(`${file}: exceeds ${max}-line module budget.`);
  if (file.includes("Models") && /import (com.google.firebase|androidx.compose)/.test(source)) {
    violations.push(`${file}: records/contracts must remain independent of Firebase and UI SDKs.`);
  }
  if ((file.includes("screen/") || file.includes("component/")) && /import com.google.firebase|httpsCallable|FirebaseFirestore/.test(source)) {
    violations.push(`${file}: presentation must delegate IO to feature state.`);
  }
  if (file.includes("viewmodel/") && /FirebaseFirestore|FirebaseFunctions|httpsCallable/.test(source)) {
    violations.push(`${file}: feature state must use its injected repository.`);
  }
}
if (violations.length) { console.error(violations.join("\n")); process.exitCode = 1; }
else console.log("Android fulfillment boundaries OK (static only, not functional/security verification).");
