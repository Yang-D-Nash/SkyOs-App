"use strict";
// Exclusive local Firestore only. No application, provider or billing endpoint is used.
const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const {initializeTestEnvironment, assertFails, assertSucceeds} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc, updateDoc, deleteDoc, deleteField, runTransaction, Timestamp} = require("firebase/firestore");
const projectId = "demo-skyos-artist-rename";
const time = Timestamp.fromMillis(1793790000000);
let environment, owner, editor, stranger;
const page = (extra = {}) => ({slug: "janno", brand: "zweizwei", artistName: "JANNO", editorUids: ["editor"],
  createdAt: time, updatedAt: time, ...extra});
async function seed(data = page()) {
  await environment.withSecurityRulesDisabled(async context => {
    await setDoc(doc(context.firestore(), "artistPages/zweizwei-janno"), data);
  });
}
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(127\.0\.0\.1|localhost):8199$/,
      "This suite must use only its exclusive local emulator port");
  environment = await initializeTestEnvironment({projectId, firestore: {host: "127.0.0.1", port: 8199,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  owner = environment.authenticatedContext("owner").firestore();
  editor = environment.authenticatedContext("editor").firestore();
  stranger = environment.authenticatedContext("stranger").firestore();
});
test.beforeEach(async () => {
  await environment.clearFirestore();
  await environment.withSecurityRulesDisabled(async context => {
    for (const [uid, role] of [["owner", "owner"], ["editor", "user"], ["stranger", "user"]]) {
      await setDoc(doc(context.firestore(), `users/${uid}`), {role, email: `${uid}@local.invalid`});
    }
  });
});
test.after(async () => { await environment?.cleanup(); });

test("owner rename changes the label at the same ID/slug and retains existing public links", async () => {
  await seed(page({spotifyURL: "https://open.spotify.com/artist/example", youtubeURL: "https://youtube.com/@janno"}));
  const media = ["videographyHub/legacy-clip", "videographyHub/collaboration-clip"];
  const beforeMedia = await environment.withSecurityRulesDisabled(async context => {
    const database = context.firestore();
    for (const [index, id] of media.entries()) await setDoc(doc(database, id), {
      title: `Existing clip ${index}`, catalogArtistNames: ["JANNO", "Adnan"], catalogSongID: `existing-song-${index}`,
      sourceChannelID: "unchanged-channel", isPublic: true, unknown: {keep: [1, "value"]}, createdAt: time,
    });
    return Promise.all(media.map(async id => JSON.stringify((await getDoc(doc(database, id))).data())));
  });
  const reference = doc(owner, "artistPages/zweizwei-janno");
  const baseline = JSON.stringify((await getDoc(reference)).data());
  await assertSucceeds(runTransaction(owner, async transaction => {
    const current = await transaction.get(reference); // Actual emulator SDK read occurs before staging.
    assert.equal(JSON.stringify(current.data()), baseline, "Reject a changed source baseline");
    transaction.update(reference, {artistName: "New Name", catalogArtistNames: ["JANNO", "New Name"],
      updatedAt: Timestamp.fromMillis(time.toMillis() + 1000)});
  }));
  const result = await getDoc(doc(owner, "artistPages/zweizwei-janno"));
  assert.equal(result.data().slug, "janno");
  assert.equal(result.data().artistName, "New Name");
  assert.equal(result.data().youtubeURL, "https://youtube.com/@janno");
  assert.equal(result.data().spotifyURL, "https://open.spotify.com/artist/example");
  assert.equal((await getDoc(doc(owner, "artistPages/zweizwei-new-name"))).exists(), false);
  const afterMedia = await environment.withSecurityRulesDisabled(context =>
    Promise.all(media.map(async id => JSON.stringify((await getDoc(doc(context.firestore(), id))).data()))));
  assert.deepEqual(afterMedia, beforeMedia, "Existing media snapshot bytes remain equivalent; no fan-out rewrites");
});
test("owner history is append-only, exact-prefix and bounded; ordinary save may omit it for legacy pages", async () => {
  await seed();
  await assertSucceeds(updateDoc(doc(owner, "artistPages/zweizwei-janno"), {bio: "Legacy edit"}));
  await assertSucceeds(updateDoc(doc(owner, "artistPages/zweizwei-janno"), {catalogArtistNames: ["JANNO", "New Name"]}));
  for (const value of [["New Name", "JANNO"], ["JANNO"], ["Other", "New Name"], deleteField()]) {
    await assertFails(updateDoc(doc(owner, "artistPages/zweizwei-janno"), {catalogArtistNames: value}));
  }
  await assertSucceeds(updateDoc(doc(owner, "artistPages/zweizwei-janno"), {catalogArtistNames: ["JANNO", "New Name", "Next Name"]}));
});
test("assigned editor cannot add, drop, replace or reorder history but can edit ordinary fields", async () => {
  await seed();
  await assertSucceeds(updateDoc(doc(editor, "artistPages/zweizwei-janno"), {bio: "Legacy editor works"}));
  await assertFails(updateDoc(doc(editor, "artistPages/zweizwei-janno"), {catalogArtistNames: ["JANNO"]}));
  await seed(page({catalogArtistNames: ["JANNO", "New Name"]}));
  await assertSucceeds(updateDoc(doc(editor, "artistPages/zweizwei-janno"), {bio: "Editor still works"}));
  for (const value of [deleteField(), ["JANNO"], ["New Name", "JANNO"], ["JANNO", "New Name", "Next"]]) {
    await assertFails(updateDoc(doc(editor, "artistPages/zweizwei-janno"), {catalogArtistNames: value}));
  }
});
test("history does not weaken existing editor identity, assignment, creation-time or delete restrictions", async () => {
  await seed(page({catalogArtistNames: ["JANNO"]}));
  for (const change of [{artistName: "Another"}, {brand: "nicma"}, {slug: "other"},
    {editorUids: ["editor", "stranger"]}, {createdAt: Timestamp.fromMillis(0)}]) {
    await assertFails(updateDoc(doc(editor, "artistPages/zweizwei-janno"), change));
  }
  await assertFails(updateDoc(doc(stranger, "artistPages/zweizwei-janno"), {bio: "Foreign"}));
  await assertFails(deleteDoc(doc(editor, "artistPages/zweizwei-janno")));
  await assertSucceeds(getDoc(doc(environment.unauthenticatedContext().firestore(), "artistPages/zweizwei-janno")));
});
test("owner creation rejects malformed history values without unsafe index access", async () => {
  const invalid = [[], [""], [" \t"], [null], [3], [{name: "JANNO"}], ["JANNO", "JANNO"], ["x".repeat(65)],
    Array.from({length: 13}, (_, index) => `Artist ${index}`), "JANNO", null];
  for (let index = 0; index < invalid.length; index++) {
    await assertFails(setDoc(doc(owner, `artistPages/zweizwei-invalid-${index}`), page({slug: `invalid-${index}`, catalogArtistNames: invalid[index]})));
  }
  await assertSucceeds(setDoc(doc(owner, "artistPages/zweizwei-maximum"), page({slug: "maximum",
    catalogArtistNames: Array.from({length: 12}, (_, index) => `Artist ${index}`)})));
  await assertSucceeds(updateDoc(doc(owner, "artistPages/zweizwei-maximum"), {bio: "Full history owner edit"}));
  await assertSucceeds(updateDoc(doc(editor, "artistPages/zweizwei-maximum"), {bio: "Full history assigned editor edit"}));
});
