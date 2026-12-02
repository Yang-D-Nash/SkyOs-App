"use strict";
const {createGooglePlayRtdnWorker} = require("./google-play-rtdn-worker");
// No export/trigger/topic is created by default, including on an unrelated future full deploy.
function createGooglePlayRtdnExports({onMessagePublished, deps, env = process.env}) {
  if (env.SKYOS_ENABLE_PLAY_RTDN !== "true") return {};
  const projectID = env.SKYOS_PLAY_RTDN_PROJECT, topic = env.SKYOS_PLAY_RTDN_TOPIC, serviceAccount = env.SKYOS_PLAY_RTDN_SERVICE_ACCOUNT;
  const dailyApiLimit = Number(env.SKYOS_PLAY_RTDN_DAILY_API_LIMIT);
  if (!/^[a-z][a-z0-9-]{4,28}[a-z0-9]$/.test(projectID || "") || !/^[A-Za-z][A-Za-z0-9._~-]{2,100}$/.test(topic || "") ||
    !new RegExp(`^[a-z][a-z0-9-]{5,29}@${projectID.replaceAll("-", "\\-") }\\.iam\\.gserviceaccount\\.com$`).test(serviceAccount || "") ||
    !Number.isSafeInteger(dailyApiLimit) || dailyApiLimit < 4 || dailyApiLimit > 300) throw new Error("Explicit Play RTDN project/topic/service-account/API allowance required before opt-in.");
  return {reconcileGooglePlayRtdn: onMessagePublished({topic: `projects/${projectID}/topics/${topic}`, region: "us-central1",
    serviceAccount, minInstances: 0, maxInstances: 1, concurrency: 1, timeoutSeconds: 90, memory: "256MiB", retry: true},
  createGooglePlayRtdnWorker({...deps, now: deps.now || Date.now}, {projectID, topic, dailyApiLimit}))};
}
module.exports = {createGooglePlayRtdnExports};
