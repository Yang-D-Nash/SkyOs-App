"use strict";
// Only called inside the existing verified account-deletion operation.
function createNotificationPurger({firestore, HttpsError, now = Date.now}) {
  return async ({uid, operationId}) => {
    const barrier = firestore.doc(`accountCommerceLifecycle/${uid}`), deadline = now() + 45000;
    async function remove(refs) {
      await firestore.runTransaction(async tx => {
        const marker = (await tx.get(barrier)).data();
        if (!operationId || marker?.status !== "deleting" || marker.operationId !== operationId) throw new HttpsError("aborted", "Löschoperation geändert.");
        refs.forEach(ref => tx.delete(ref));
        tx.update(barrier, {leaseUntilMillis: now() + 300000});
      });
    }
    for (const query of [firestore.collection(`notificationInbox/${uid}/items`),
      ...["notificationDevices", "notificationInstallations", "notificationDispatch"].map(name => firestore.collection(name).where("uid", "==", uid))]) {
      while (true) {
        if (now() >= deadline) throw new HttpsError("deadline-exceeded", "Benachrichtigungsbereinigung bitte fortsetzen.");
        const rows = await query.limit(100).get();
        if (rows.empty) break;
        // Recheck ownership inside the deletion transaction: a device can change accounts.
        await firestore.runTransaction(async tx => {
          const marker = (await tx.get(barrier)).data();
          if (marker?.status !== "deleting" || marker.operationId !== operationId) throw new HttpsError("aborted", "Löschoperation geändert.");
          const current = await Promise.all(rows.docs.map(doc => tx.get(doc.ref)));
          for (const doc of current) if (doc.data()?.uid === uid || doc.ref.path.startsWith(`notificationInbox/${uid}/items/`)) tx.delete(doc.ref);
          tx.update(barrier, {leaseUntilMillis: now() + 300000});
        });
      }
    }
    await remove([firestore.doc(`notificationPreferences/${uid}`), firestore.doc(`notificationLimits/${uid}`), firestore.doc(`notificationCapacity/user_${uid}`)]);
  };
}
module.exports = {createNotificationPurger};
