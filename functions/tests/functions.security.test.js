"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const {createMerchCheckoutHandlers} = require("../src/payments/merch-checkout-handlers");
const {createManualFulfillmentHandler} = require("../src/payments/manual-fulfillment-handler");
const {createDirectChatModerationHandler} = require("../src/chat/direct-chat-moderation");
const {createChatOperationsHandler} = require("../src/chat/direct-chat-operations");
const {createDirectChatHandler} = require("../src/chat/direct-chat-handler");
const {createSupportRequestHandler} = require("../src/chat/support-request-handler");
const {REQUEST_PROTOCOL_VERSION} = require("../src/payments/merch-checkout-request-policy");

const indexSource = fs.readFileSync(path.join(__dirname, "..", "index.js"), "utf8");

function callableBlocks() {
  const exportPattern = /exports\.([A-Za-z0-9_]+)\s*=\s*onCall\s*\(/g;
  const matches = [...indexSource.matchAll(exportPattern)];
  return matches.map((match, index) => {
    const next = matches[index + 1];
    return {
      name: match[1],
      body: indexSource.slice(match.index, next ? next.index : indexSource.length),
    };
  });
}

const delegatedCallables = new Set([
  "startMerchCheckout", "startMerchCheckoutV2", "recoverMerchCheckoutRequest",
  "saveManualMerchFulfillment", "directChatModeration", "directChatOperations",
  "directChat", "supportRequests",
]);

class TestHttpsError extends Error {
  constructor(code, message, details) {
    super(message);
    this.code = code;
    this.details = details;
  }
}

test("index callables enforce App Check directly or through the actual delegated handler", async (t) => {
  const missing = callableBlocks()
      .filter(({name, body}) => !body.includes("assertCallableSecurity(request") && !delegatedCallables.has(name))
      .map(({name}) => name);
  assert.deepEqual(missing, []);

  for (const name of delegatedCallables) {
    await t.test(`${name} rejects unverified calls before data or provider IO`, async () => {
      const block = callableBlocks().find((entry) => entry.name === name);
      assert.ok(block, `delegated export ${name} must exist`);
      const unexpectedIO = () => { throw new Error("IO before App Check rejection"); };
      const firestore = {collection: () => ({}), doc: unexpectedIO, runTransaction: unexpectedIO};
      let sharedGuardCalls = 0;
      const dependencies = {
        firestore, HttpsError: TestHttpsError,
        assertCallableSecurity: async (request, operation) => {
          sharedGuardCalls += 1;
          assert.equal(operation, name === "startMerchCheckoutV2" ? "startMerchCheckout" : name);
          assert.equal(request.app, undefined);
          throw new TestHttpsError("failed-precondition", "Unverified test request");
        },
        assertOwner: async (auth) => {
          if (auth?.token?.role !== "owner") throw new TestHttpsError("permission-denied", "Owner required");
        },
        getRuntimeConfig: unexpectedIO, assertAccountWritesAllowed: unexpectedIO,
        readAccountWriteLifecycle: unexpectedIO, recordAccountWriteLifecycle: unexpectedIO,
        invalidateRuntimeConfigCache: unexpectedIO,
      };
      const captured = {};
      const context = {
        ...dependencies, exports: {}, admin: {firestore: () => firestore}, stripeSecretKey: {},
        createManualFulfillmentHandler, createDirectChatModerationHandler, createChatOperationsHandler,
        createDirectChatHandler, createSupportRequestHandler,
        merchCheckoutHandlers: createMerchCheckoutHandlers(dependencies),
        onCall: (options, handler) => {
          captured.options = options;
          return handler;
        },
      };
      // Execute only this export's composition, with real factories and no Firebase SDK.
      vm.runInNewContext(block.body, context);
      assert.equal(captured.options.enforceAppCheck, true);
      await assert.rejects(context.exports[name]({
        auth: {uid: "test-owner", token: {role: "owner"}},
        data: {checkoutRequestProtocolVersion: REQUEST_PROTOCOL_VERSION,
          checkoutRequestID: "11111111-1111-4111-8111-111111111111"},
      }), (error) => error.code === "failed-precondition");
      assert.equal(sharedGuardCalls, name.startsWith("startMerch") ||
        name === "recoverMerchCheckoutRequest" || name === "saveManualMerchFulfillment" ? 1 : 0);
    });
  }
});

test("validateManusApiKey requires an authenticated caller", () => {
  const block = callableBlocks().find(({name}) => name === "validateManusApiKey");

  assert.ok(block, "validateManusApiKey callable should exist");
  assert.match(block.body, /assertAuthenticatedUser\(\s*request\.auth/);
});

test("triggerWorkflowAutomation enforces owner for owner scope", () => {
  const block = callableBlocks().find(({name}) => name === "triggerWorkflowAutomation");

  assert.ok(block, "triggerWorkflowAutomation callable should exist");
  assert.match(
      block.body,
      /if\s*\(\s*automationScope\s*===\s*"owner"\s*\)\s*\{\s*await\s+assertOwner\(request\.auth\);/s,
  );
});

test("skydownAgent blocks non-owner global owner flow scope", () => {
  const block = callableBlocks().find(({name}) => name === "skydownAgent");

  assert.ok(block, "skydownAgent callable should exist");
  assert.match(block.body, /const globalOwnerFlowRequiresOwner = selectedAutomationScope === "owner"/);
  assert.match(block.body, /callerRole !== USER_ROLES\.owner/);
});

test("external workflow webhook URL is validated before fetch", () => {
  assert.match(indexSource, /function assertAutomationWebhookUrlAllowed\(/);
  assert.match(indexSource, /assertAutomationWebhookUrlAllowed\(webhookUrl,\s*runtimePolicy\)/);
  assert.match(indexSource, /parsedUrl\.protocol !== "https:"/);
  assert.match(indexSource, /triggerEpochMillis/);
  assert.match(indexSource, /triggerLocalTimeBerlin/);
  assert.match(indexSource, /socialWindowHours/);
  assert.match(indexSource, /socialPlatforms/);
});

test("skydownAgent enforces idempotency read/write guard for automation triggers", () => {
  const block = callableBlocks().find(({name}) => name === "skydownAgent");

  assert.ok(block, "skydownAgent callable should exist");
  assert.match(indexSource, /const AUTOMATION_IDEMPOTENCY_TTL_MS = 60 \* 60 \* 1000/);
  assert.match(block.body, /loadRecentAutomationIdempotencyRecord\(/);
  assert.match(block.body, /if\s*\(idempotencyKeyUsable\)/);
  assert.match(block.body, /if\s*\(idempotencyKeyUsable\s*&&\s*fresh\s*&&\s*fresh\.triggered === true\)/);
  assert.match(block.body, /saveAutomationIdempotencyRecord\(/);
});

test("agentRunStatusCallback supports requestId fallback correlation", () => {
  assert.match(indexSource, /exports\.agentRunStatusCallback\s*=\s*onRequest\(/);
  assert.match(indexSource, /if\s*\(\(!uid\s*\|\|\s*!runId\)\s*&&\s*!requestId\)/);
  assert.match(indexSource, /resolveAgentRunRef\(\{uid,\s*runId,\s*requestId\}\)/);
  assert.match(indexSource, /collectionGroup\("agentRuns"\)\s*\.where\("automationRequestId",\s*"==",\s*normalizedRequestId\)/);
});

test("FAQ prompts include published AI Studio owner knowledge", () => {
  assert.match(indexSource, /const AI_STUDIO_FAQ_KNOWLEDGE_DOCUMENT = "aiStudioFaqKnowledge"/);
  assert.match(indexSource, /const AI_STUDIO_OWNER_INSPIRATION_DOCUMENT = "aiStudioOwnerInspiration"/);
  assert.match(indexSource, /async function loadPublishedAiStudioFaqKnowledge\(\)/);
  assert.match(indexSource, /async function loadPublishedAiStudioOwnerInspiration\(\)/);
  assert.match(indexSource, /publishedOwnerFaqKnowledge/);
  assert.match(indexSource, /publishedOwnerInspiration/);
  assert.match(indexSource, /composeFaqKnowledge\(promptSettings,\s*publishedOwnerFaqKnowledge,\s*publishedOwnerInspiration\)/);
});

test("agent workspace context includes recent agent conversation memory", () => {
  assert.match(indexSource, /const AGENT_MEMORY_RETENTION_DAYS = 30/);
  assert.match(indexSource, /collection\("aiEntries"\)\s*\.where\("source",\s*"==",\s*"agent"\)/);
  assert.match(indexSource, /where\("createdAt",\s*">=",\s*memoryRetentionStart\)/);
  assert.match(indexSource, /Memory-Agent-Verlauf:/);
  assert.match(indexSource, /recentAgentHistory/);
});

test("agent social analytics restricts request context without wiping remembered handles", () => {
  assert.match(indexSource, /const promptSelectedPlatforms = SOCIAL_PLATFORM_ORDER/);
  assert.match(indexSource, /mergeSocialProfiles\(extractedFromPrompt,\s*structuredProfiles\)/);
  assert.match(indexSource, /const socialProfilesForMemory = \{\.\.\.socialProfiles\}/);
  assert.match(indexSource, /socialSelectedPlatforms\.length > 0 \|\| promptSelectedPlatforms\.length > 0/);
  assert.match(indexSource, /persistSocialProfilesToMemoryProfile\(uid,\s*socialProfilesForMemory\)/);
  assert.match(indexSource, /socialSelectedPlatforms:\s*requiredPlatforms/);
  assert.match(indexSource, /const AGENT_SOCIAL_LIVE_CACHE_COLLECTION = "agentSocialLiveCache"/);
  assert.match(indexSource, /SOCIAL_LIVE_CACHE_TTL_MINUTES/);
  assert.match(indexSource, /const META_OAUTH_TOKEN_DOCUMENT = "metaOAuth"/);
  assert.match(indexSource, /async function resolveInstagramCredentialsForAgent\(\)/);
  assert.match(indexSource, /async function resolveFacebookCredentialsForAgent\(\)/);
  assert.match(indexSource, /loadSocialLiveSummaryCache\(\{/);
  assert.match(indexSource, /saveSocialLiveSummaryCache\(\{/);
});

test("workflow task creation deduplicates open tasks by normalized title", () => {
  assert.match(indexSource, /function upsertOpenTaskWithDedup\(/);
  assert.match(indexSource, /where\("status",\s*"==",\s*"open"\)/);
  assert.match(indexSource, /normalizeTaskDedupKey\(/);
  assert.match(indexSource, /deduplicated:\s*taskResult\.deduplicated/);
});

test("Activepieces workflow endpoints bind the documented SkyOS secret", () => {
  assert.match(indexSource, /defineSecret\("SKYOS_WORKFLOW_SECRET"\)/);
  assert.match(indexSource, /request\.headers\["x-skyos-workflow-secret"\]/);
});

test("AI generation callables apply shared burst rate limits", () => {
  const text = callableBlocks().find(({name}) => name === "generateAiText");
  const visual = callableBlocks().find(({name}) => name === "generateAiVisual");
  const agent = callableBlocks().find(({name}) => name === "skydownAgent");

  assert.ok(text, "generateAiText callable should exist");
  assert.ok(visual, "generateAiVisual callable should exist");
  assert.ok(agent, "skydownAgent callable should exist");
  // The burst window is enforced inside authorizeAiUsage's quota transaction (audit 04.12.).
  assert.match(text.body, /burstCallable: "generateAiText"/);
  assert.match(visual.body, /burstCallable: "generateAiVisual"/);
  assert.match(agent.body, /burstCallable: "skydownAgent"/);
  assert.match(indexSource, /AI_BURST_RATE_LIMIT_BY_CALLABLE\[burstCallable\]/);
});

test("workflow automation HTTP ingest throttles per uid after auth", () => {
  assert.match(indexSource, /async function assertWorkflowHttpRequest\(/);
  assert.match(indexSource, /assertWorkflowUidBurstThrottle\(/);
});

test("agent-created productivity records use rule-compatible source values", () => {
  assert.doesNotMatch(indexSource, /source:\s*"agent_intent"/);
  assert.match(indexSource, /source:\s*"agent"/);
});

test("triggerWorkflowAutomation keeps personal scope owner-check free", () => {
  const block = callableBlocks().find(({name}) => name === "triggerWorkflowAutomation");

  assert.ok(block, "triggerWorkflowAutomation callable should exist");
  assert.match(block.body, /const automationScope = .*=== "personal" \? "personal" : "owner"/);
  assert.match(block.body, /if\s*\(automationScope === "owner"\)\s*\{\s*await assertOwner\(request\.auth\);\s*\}/s);
  assert.doesNotMatch(block.body, /if\s*\(automationScope === "personal"\)\s*\{\s*await assertOwner\(request\.auth\);\s*\}/s);
});

test("retired Shopify callables stay owner-gated and never resume provider synchronization", async (t) => {
  for (const name of ["syncShopifyMerch", "listShopifyCollections"]) {
    await t.test(name, async () => {
      const block = callableBlocks().find((entry) => entry.name === name);
      assert.ok(block);
      assert.doesNotMatch(block.body, /shopifyAdminAccessToken|fetch\s*\(|syncConfiguredShopify/);
      const calls = [];
      const context = {
        exports: {}, HttpsError: TestHttpsError,
        onCall: (options, handler) => {
          assert.equal(options.secrets, undefined);
          return handler;
        },
        assertCallableSecurity: async (request, operation) => {
          calls.push("app-check");
          assert.equal(operation, name);
          if (!request.app) throw new TestHttpsError("failed-precondition", "App Check required");
        },
        assertOwner: async (auth) => {
          calls.push("owner");
          if (auth?.token?.role !== "owner") throw new TestHttpsError("permission-denied", "Owner required");
        },
      };
      vm.runInNewContext(block.body, context);
      const handler = context.exports[name];
      await assert.rejects(handler({app: {}, auth: {token: {role: "owner"}}}),
          (error) => error.code === "failed-precondition" && error.details?.reason === "shopify_retired");
      assert.deepEqual(calls, ["app-check", "owner"]);
      calls.length = 0;
      await assert.rejects(handler({auth: {token: {role: "owner"}}}),
          (error) => error.code === "failed-precondition" && error.details === undefined);
      assert.deepEqual(calls, ["app-check"]);
      await assert.rejects(handler({app: {}, auth: {token: {role: "user"}}}),
          (error) => error.code === "permission-denied");
    });
  }
});
