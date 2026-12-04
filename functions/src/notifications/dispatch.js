"use strict";
const {randomUUID} = require("node:crypto");
const p = require("./policy");
function createNotificationDispatch({firestore, messaging, access, now = Date.now}) {
  async function configuration() {
    const runtime = (await firestore.doc("system/runtimeConfig").get()).data() || {};
    return {runtime, config: runtime.notificationsV1 || {}};
  }
  return async event => {
    const ref = event.data?.ref;
    if (!ref) return;
    const {runtime, config} = await configuration();
    const enabled = process.env.NOTIFICATIONS_V1_ENABLED === "true" && config.enabled === true && !runtime.lockdown && runtime.userWritesEnabled !== false;
    if (!enabled) return; // No automatic replay worker when enabled later.
    const claim = randomUUID();
    const item = await firestore.runTransaction(async tx => {
      const row = (await tx.get(ref)).data();
      if (!row || row.status !== "queued") return null;
      const prefs = (await tx.get(firestore.doc(`notificationPreferences/${row.uid}`))).data();
      if (row.expiresAt <= now() || !p.preferences(prefs)[row.category] || config[row.category] !== true) {
        tx.update(ref, {status: row.expiresAt <= now() ? "expired" : "disabled"}); return null;
      }
      const global = firestore.doc("notificationCapacity/global"), user = firestore.doc(`notificationCapacity/user_${row.uid}`);
      const [g, u] = await Promise.all([tx.get(global), tx.get(user)]), day = Math.floor(now() / 86400000);
      const count = x => x.data()?.day === day ? x.data().count : 0;
      if (![config.globalDaily, config.userDaily].every(x => Number.isSafeInteger(x) && x >= 1 && x <= 500) ||
          ![count(g), count(u)].every(x => Number.isSafeInteger(x) && x >= 0) || count(g) >= config.globalDaily || count(u) >= config.userDaily) {
        tx.update(ref, {status: "capacity_paused"}); return null;
      }
      tx.set(global, {day, count: count(g) + 1}); tx.set(user, {day, count: count(u) + 1});
      tx.update(ref, {status: "sending", claim, attemptedAt: now()}); return row;
    });
    if (!item) return;
    let status = "delivery_unknown";
    let accepted = 0, attempted = 0;
    try {
      if (!await access.deliverable(item)) status = "target_unavailable";
      else {
        const devices = await firestore.collection("notificationDevices").where("uid", "==", item.uid).where("expiresAt", ">", now()).limit(3).get();
        for (const device of devices.docs) {
          const gate = await configuration(), current = (await device.ref.get()).data();
          const prefs = (await firestore.doc(`notificationPreferences/${item.uid}`).get()).data();
          if (gate.runtime.lockdown || gate.runtime.userWritesEnabled === false || gate.config.enabled !== true || gate.config[item.category] !== true ||
              !p.preferences(prefs)[item.category] || current?.uid !== item.uid || current.expiresAt <= now() || !await access.deliverable(item)) continue;
          attempted++;
          try {
            // Neutral lockscreen payload. Source data is fetched only after authenticated tap.
            await messaging.send({token: current.token,
              notification: {title: "Skydown", body: "Es gibt Neuigkeiten in deiner App."},
              data: {v: "1", uid: item.uid, eventId: item.id, type: "skyos_notification", category: item.category, group: p.hash(item.category, item.reference)},
              android: {priority: "high", ttl: Math.max(0, item.expiresAt - now()),
                notification: {channelId: `skyos_${item.category}`, tag: p.hash(item.category, item.reference)}},
              apns: {headers: {"apns-priority": "10", "apns-expiration": String(Math.floor(item.expiresAt / 1000)),
                "apns-collapse-id": p.hash(item.category, item.reference)},
              payload: {aps: {sound: "default", "thread-id": p.hash(item.category, item.reference)}}},
            }); accepted++;
          } catch (error) {
            if (["messaging/registration-token-not-registered", "messaging/invalid-registration-token"].includes(error.code)) {
              await firestore.runTransaction(async tx => {
                const latest = (await tx.get(device.ref)).data();
                if (latest?.uid === item.uid && latest.token === current.token) tx.delete(device.ref);
              });
            }
          }
        }
        status = accepted === attempted && attempted > 0 ? "provider_accepted" : attempted === 0 ? "no_devices" : "delivery_unknown";
      }
    } finally {
      // Never retry an uncertain transport automatically, even after a worker crash/timeout.
      await firestore.runTransaction(async tx => {
        if ((await tx.get(ref)).data()?.claim === claim) tx.update(ref, {status, deviceAttempts: attempted, providerAccepted: accepted, finishedAt: now()});
      });
    }
  };
}
module.exports = {createNotificationDispatch};
