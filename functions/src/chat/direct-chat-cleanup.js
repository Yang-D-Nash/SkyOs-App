"use strict";

/** Called only inside the existing server-owned deletion operation, never from a client UID.
 * Shared conversations and report excerpts are removed, not transferred to the peer.
 * Root chat is deleted last, so an interrupted page remains discoverable on retry.
 */
function createDirectChatPurger({firestore, HttpsError, now = Date.now}) {
  return async ({uid, operationId}) => {
    if (!uid || !operationId) throw new HttpsError("failed-precondition", "Löschoperation fehlt.");
    const deadline = now() + 60000;
    const barrierRef = firestore.collection("accountCommerceLifecycle").doc(uid);
    let messages = 0;
    let chats = 0;
    let records = 0;

    async function barrier(tx) {
      if (now() >= deadline) throw new HttpsError("deadline-exceeded", "Chatbereinigung muss fortgesetzt werden.");
      const marker = await tx.get(barrierRef);
      if (marker.data()?.status !== "deleting" || marker.data()?.operationId !== operationId) {
        throw new HttpsError("aborted", "Löschoperation wurde ersetzt. Keine weitere Bereinigung.");
      }
    }
    function renew(tx) {
      // Renew the same operation lease; never restore active status.
      tx.update(barrierRef, {leaseUntilMillis: now() + 5 * 60000});
    }
    async function eraseQuery(query) {
      while (true) {
        const count = await firestore.runTransaction(async (tx) => {
          await barrier(tx);
          const page = await tx.get(query.limit(100));
          renew(tx);
          for (const doc of page.docs) tx.delete(doc.ref);
          return page.size;
        });
        records += count;
        if (count < 100) return;
      }
    }

    while (true) {
      const page = await firestore.collection("directChats").where("members", "array-contains", uid).limit(10).get();
      if (page.empty) break;
      for (const chatDoc of page.docs) {
        let completed = false;
        while (!completed) {
          const result = await firestore.runTransaction(async (tx) => {
            await barrier(tx);
            const chat = await tx.get(chatDoc.ref);
            if (!chat.exists) { renew(tx); return {completed: true, count: 0}; }
            const members = chat.data().members;
            if (!Array.isArray(members) || members.length !== 2 || !members.includes(uid) ||
                members.some((member) => typeof member !== "string" || !member || member.includes("/"))) {
              throw new HttpsError("failed-precondition", "Chatzuordnung benötigt Supportprüfung.");
            }
            const batch = await tx.get(chatDoc.ref.collection("messages").limit(100));
            renew(tx);
            for (const message of batch.docs) tx.delete(message.ref);
            if (batch.size < 100) {
              for (const member of members) {
                tx.delete(firestore.collection("directChatInboxes").doc(member).collection("items").doc(chat.id));
              }
              tx.delete(chatDoc.ref);
            }
            return {completed: batch.size < 100, count: batch.size};
          });
          messages += result.count;
          completed = result.completed;
        }
        chats += 1;
      }
    }
    // Account write barriers in request/send/report/moderation prevent new references.
    for (const field of ["reporter", "reported", "reviewedBy"]) {
      await eraseQuery(firestore.collection("directChatReports").where(field, "==", uid));
    }
    await eraseQuery(firestore.collection("directChatHandles").where("uid", "==", uid));
    await eraseQuery(firestore.collection("directChatInboxes").doc(uid).collection("items"));
    // Support is separate from private user conversations. Delete own requests;
    // release assigned work when a support account is removed.
    while (true) {
      const requests = await firestore.collection("supportRequests").where("requester", "==", uid).limit(10).get();
      if (requests.empty) break;
      for (const request of requests.docs) {
        let finished = false;
        while (!finished) {
          finished = await firestore.runTransaction(async tx => {
            await barrier(tx);
            const ticket = await tx.get(request.ref);
            if (!ticket.exists) { renew(tx); return true; }
            if (ticket.data().requester !== uid) throw new HttpsError("aborted", "Supportzuordnung geändert.");
            const messages = await tx.get(request.ref.collection("messages").limit(100));
            renew(tx);
            for (const message of messages.docs) tx.delete(message.ref);
            if (messages.size < 100) tx.delete(request.ref);
            return messages.size < 100;
          });
        }
      }
    }
    while (true) {
      const count = await firestore.runTransaction(async tx => {
        await barrier(tx);
        const assigned = await tx.get(firestore.collection("supportRequests").where("assignedTo", "==", uid).limit(100));
        renew(tx);
        for (const item of assigned.docs) {
          const data = item.data();
          tx.update(item.ref, {assignedTo: null, status: data.status === "closed" ? "closed" : "requested",
            revision: (data.revision || 0) + 1});
        }
        return assigned.size;
      });
      if (count < 100) break;
    }
    await firestore.runTransaction(async (tx) => {
      await barrier(tx);
      renew(tx);
      for (const collection of ["directChatAccounts", "directChatLimits", "directChatInboxes", "supportRequestLimits"]) {
        tx.delete(firestore.collection(collection).doc(uid));
      }
    });
    return {chats, messages, records};
  };
}

module.exports = {createDirectChatPurger};
