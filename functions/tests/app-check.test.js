"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const {assertAppCheck} = require("../src/security/app-check");
const {APP_CHECK_MODES, DEFAULT_RUNTIME_CONFIG} = require("../src/security/constants");

test("default runtime config soft-fails authenticated AI callables when App Check is missing", () => {
  assert.equal(DEFAULT_RUNTIME_CONFIG.appCheckMode, APP_CHECK_MODES.enforce);
  assert.equal(DEFAULT_RUNTIME_CONFIG.appCheckAiSoftFailEnabled, true);

  const state = assertAppCheck(
      {auth: {uid: "user-1"}},
      DEFAULT_RUNTIME_CONFIG,
      "generateAiText",
  );

  assert.deepEqual(state, {
    appId: null,
    mode: APP_CHECK_MODES.enforce,
    missing: true,
    softFailed: true,
  });
});

test("default runtime config still enforces App Check for non-soft-fail callables", () => {
  assert.throws(
      () => assertAppCheck({auth: {uid: "user-1"}}, DEFAULT_RUNTIME_CONFIG, "deleteCurrentUserAccount"),
      (error) => error.code === "failed-precondition",
  );
});

test("explicit monitor mode keeps missing App Check observable but non-blocking", () => {
  const state = assertAppCheck(
      {auth: {uid: "user-1"}},
      {...DEFAULT_RUNTIME_CONFIG, appCheckMode: APP_CHECK_MODES.monitor},
      "generateAiText",
  );

  assert.deepEqual(state, {
    appId: null,
    mode: APP_CHECK_MODES.monitor,
    missing: true,
  });
});

test("AI soft-fail can be explicitly disabled", () => {
  assert.throws(
      () => assertAppCheck(
          {auth: {uid: "user-1"}},
          {
            ...DEFAULT_RUNTIME_CONFIG,
            appCheckMode: APP_CHECK_MODES.enforce,
            appCheckAiSoftFailEnabled: false,
          },
          "generateAiText",
      ),
      (error) => error.code === "failed-precondition",
  );
});

test("AI soft-fail applies when explicitly enabled", () => {
  const state = assertAppCheck(
      {auth: {uid: "user-1"}},
      {
        ...DEFAULT_RUNTIME_CONFIG,
        appCheckMode: APP_CHECK_MODES.enforce,
        appCheckAiSoftFailEnabled: true,
      },
      "generateAiText",
  );

  assert.deepEqual(state, {
    appId: null,
    mode: APP_CHECK_MODES.enforce,
    missing: true,
    softFailed: true,
  });
});

test("valid App Check app id is accepted in enforce mode", () => {
  const state = assertAppCheck(
      {
        app: {appId: "1:123:web:abc"},
        auth: {uid: "user-1"},
      },
      DEFAULT_RUNTIME_CONFIG,
      "generateAiText",
  );

  assert.deepEqual(state, {
    appId: "1:123:web:abc",
    mode: APP_CHECK_MODES.enforce,
    missing: false,
  });
});
