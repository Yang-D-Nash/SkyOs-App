"use strict";
const p = require("./policy");
const {FieldPath} = require("firebase-admin/firestore");
function createNotificationAPI({firestore, HttpsError, readAccountWriteLifecycle, recordAccountWriteLifecycle, access, now = Date.now}) {
  const fail = (code, text) => { throw new HttpsError(code, text); };
  const deviceRef = token => firestore.doc(`notificationDevices/${p.hash(token)}`);
  return async request => {
    // Device-scoped revocation must still work just after Auth sign-out. The unguessable
    // registration token + installation ID is the capability; no account data is returned.
    if (request.app && request.data?.action === "revoke") {
      const data = request.data;
      if (typeof data.token !== "string" || data.token.length < 20 || data.token.length > 4096 || !p.validID(data.installation) ||
          !p.validID(data.uid) || !Number.isSafeInteger(data.generation) || data.generation < 1) fail("invalid-argument", "Ungültiges Gerät.");
      const accountActive = await access.allowed(data.uid);
      await firestore.runTransaction(async tx => {
        const ref = deviceRef(data.token), install = firestore.doc(`notificationInstallations/${data.installation}`);
        const [device, row, lifecycle] = await Promise.all([tx.get(ref), tx.get(install), tx.get(firestore.doc(`accountCommerceLifecycle/${data.uid}`))]);
        if ((row.data()?.generation || 0) > data.generation) return;
        if (device.data()?.installation === data.installation && device.data()?.uid === data.uid) {
          tx.set(ref, {uid: data.uid, installation: data.installation, revoked: true, expiresAt: 0, updatedAt: now()});
        }
        if (accountActive && (!lifecycle.exists || lifecycle.data().status === "active") &&
            (!row.exists || row.data()?.uid === data.uid || row.data()?.revoked === true)) {
          tx.set(install, {uid: data.uid, tokenHash: ref.id, generation: data.generation, revoked: true, updatedAt: now()});
        }
      });
      return {registered: false};
    }
    const uid = request.auth?.uid;
    if (!uid || request.auth.token?.firebase?.sign_in_provider === "anonymous") fail("unauthenticated", "Bitte anmelden.");
    if (!request.app) fail("failed-precondition", "App-Verifizierung fehlt.");
    if (!await access.allowed(uid)) fail("permission-denied", "Konto nicht verfügbar.");
    const data = request.data || {};
    if (data.uid !== uid) fail("permission-denied", "Kontokontext geändert. Bitte erneut öffnen.");
    if (!["load", "save", "register", "revoke", "read", "resolve"].includes(data.action)) fail("invalid-argument", "Unbekannte Aktion.");
    const runtime = (await firestore.doc("system/runtimeConfig").get()).data() || {};
    if (["save", "register"].includes(data.action) && (runtime.lockdown || runtime.userWritesEnabled === false)) fail("unavailable", "Änderungen sind pausiert.");
    // Counts reads too. Rejected traffic still has infrastructure costs.
    await firestore.runTransaction(async tx => {
      const barrier = await readAccountWriteLifecycle(tx, firestore, uid);
      const ref = firestore.doc(`notificationLimits/${uid}`);
      const row = (await tx.get(ref)).data() || {};
      const minute = Math.floor(now() / 60000), day = Math.floor(now() / 86400000);
      const minuteCount = (row.minute === minute ? row.minuteCount || 0 : 0) + 1;
      const dayCount = (row.day === day ? row.dayCount || 0 : 0) + 1;
      if (minuteCount > 30 || dayCount > 300) fail("resource-exhausted", "Bitte später erneut versuchen.");
      recordAccountWriteLifecycle(tx, barrier);
      tx.set(ref, {minute, day, minuteCount, dayCount});
    });
    const settings = firestore.doc(`notificationPreferences/${uid}`);
    const inbox = firestore.collection(`notificationInbox/${uid}/items`);
    if (data.action === "load") {
      if (data.before != null && !/^\d{1,16}_[a-f0-9]{64}$/.test(data.before)) fail("invalid-argument", "Ungültige Seite.");
      let query = inbox.orderBy("createdAt", "desc").orderBy(FieldPath.documentId(), "desc").limit(31);
      if (data.before) { const [time, id] = data.before.split("_"); query = query.startAfter(Number(time), id); }
      const [prefs, rows] = await Promise.all([settings.get(), query.get()]);
      const items = rows.docs.slice(0, 30).map(doc => ({id: doc.id, ...doc.data()}));
      return {preferences: p.preferences(prefs.data()), revision: prefs.data()?.revision || 0,
        enabled: process.env.NOTIFICATIONS_V1_ENABLED === "true" && runtime.notificationsV1?.enabled === true,
        items, before: rows.size > 30 ? `${items.at(-1).createdAt}_${items.at(-1).id}` : null};
    }
    if (data.action === "save") {
      if (!data.preferences || p.categories.some(key => typeof data.preferences[key] !== "boolean") ||
          Object.keys(data.preferences).some(key => !p.categories.includes(key))) fail("invalid-argument", "Ungültige Kategorien.");
      return firestore.runTransaction(async tx => {
        const barrier = await readAccountWriteLifecycle(tx, firestore, uid);
        const row = await tx.get(settings), revision = row.data()?.revision || 0;
        if (data.revision !== revision) fail("aborted", "Einstellungen wurden geändert. Bitte neu laden.");
        recordAccountWriteLifecycle(tx, barrier);
        tx.set(settings, {...p.preferences(data.preferences), revision: revision + 1, updatedAt: now()});
        return {revision: revision + 1};
      });
    }
    if (["register", "revoke"].includes(data.action)) {
      if (typeof data.token !== "string" || data.token.length < 20 || data.token.length > 4096 ||
          !["ios", "android"].includes(data.platform) || !p.validID(data.installation) ||
          !Number.isSafeInteger(data.generation) || data.generation < 1) fail("invalid-argument", "Ungültige Geräteregistrierung.");
      return firestore.runTransaction(async tx => {
        const barrier = await readAccountWriteLifecycle(tx, firestore, uid);
        const ref = deviceRef(data.token), install = firestore.doc(`notificationInstallations/${data.installation}`);
        const [device, previous, devices] = await Promise.all([tx.get(ref), tx.get(install),
          tx.get(firestore.collection("notificationDevices").where("uid", "==", uid).where("expiresAt", ">", now()).limit(4))]);
        const previousRef = previous.data()?.tokenHash ? firestore.doc(`notificationDevices/${previous.data().tokenHash}`) : null;
        const old = previousRef ? await tx.get(previousRef) : null;
        if ((previous.data()?.generation || 0) > data.generation ||
            (previous.data()?.generation === data.generation && (previous.data()?.revoked || previous.data()?.uid !== uid))) {
          fail("aborted", "Veraltete Geräteregistrierung. Bitte App erneut öffnen.");
        }
        if (data.action === "revoke") {
          if (device.data()?.uid === uid && device.data()?.installation === data.installation) tx.delete(ref);
          if (previous.data()?.uid === uid) tx.delete(install);
        } else {
          const active = devices.docs.filter(doc => doc.id !== ref.id && doc.data().expiresAt > now() && doc.data().installation !== data.installation);
          if (active.length >= 3) fail("resource-exhausted", "Maximal drei aktive Benachrichtigungsgeräte. Ein älteres Gerät muss zuerst abgemeldet werden.");
          if (old?.data()?.installation === data.installation && previousRef.id !== ref.id) {
            tx.set(previousRef, {uid: old.data().uid, installation: data.installation, revoked: true, expiresAt: 0, updatedAt: now()});
          }
          tx.set(ref, {uid, token: data.token, installation: data.installation, platform: data.platform, updatedAt: now(), expiresAt: now() + 7 * 86400000});
          tx.set(install, {uid, tokenHash: ref.id, generation: data.generation, revoked: false, updatedAt: now()});
        }
        recordAccountWriteLifecycle(tx, barrier);
        return {registered: data.action === "register"};
      });
    }
    if (!p.validEventID(data.eventId)) fail("invalid-argument", "Ungültige Benachrichtigung.");
    const ref = inbox.doc(data.eventId), item = (await ref.get()).data();
    if (!item || item.uid !== uid) fail("not-found", "Benachrichtigung nicht verfügbar.");
    if (data.action === "read") { if (item.read !== true) await ref.update({read: true}); return {read: true}; }
    const target = await access.resolve(item);
    if (!target) fail("not-found", "Dieses Ziel ist nicht mehr verfügbar.");
    return {target};
  };
}
module.exports = {createNotificationAPI};
