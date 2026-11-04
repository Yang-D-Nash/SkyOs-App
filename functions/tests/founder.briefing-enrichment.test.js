const assert = require("node:assert/strict");
const test = require("node:test");

const {
  artistNamesMatch,
  loadFounderBriefingEnrichment,
} = require("../src/founder/briefing-enrichment");

function fakeCollectionSnapshot(docs) {
  return {
    empty: docs.length === 0,
    docs: docs.map((doc) => ({
      id: doc.id,
      data: () => doc.data || {},
      get: (field) => doc.data?.[field],
    })),
  };
}

function fakeFirestore({appConfig = null, artistPages = [], users = []} = {}) {
  return {
    collection(name) {
      if (name === "appConfig") {
        return {
          doc() {
            return {
              async get() {
                return {
                  exists: Boolean(appConfig),
                  data: () => appConfig || {},
                };
              },
            };
          },
        };
      }
      if (name === "artistPages") {
        return {
          limit() {
            return {
              async get() {
                return fakeCollectionSnapshot(artistPages);
              },
            };
          },
        };
      }
      if (name === "merchandise") {
        return {
          limit() {
            return {
              async get() {
                return fakeCollectionSnapshot([]);
              },
            };
          },
        };
      }
      if (name === "users") {
        return {
          limit() {
            return {
              async get() {
                return fakeCollectionSnapshot(users);
              },
            };
          },
        };
      }
      if (name === "system") {
        return {
          doc() {
            return {
              async get() {
                return {
                  exists: false,
                  data: () => ({}),
                };
              },
            };
          },
        };
      }
      if (name === "orders") {
        return {
          orderBy() {
            return {
              limit() {
                return {
                  async get() {
                    return fakeCollectionSnapshot([]);
                  },
                };
              },
            };
          },
        };
      }
      throw new Error(`Unexpected collection ${name}`);
    },
  };
}

test("founder briefing accepts exact artist matches only", () => {
  assert.equal(artistNamesMatch("Yang D. Nash", "Yang D Nash"), true);
  assert.equal(artistNamesMatch("TANGAJOE007", "TANGAJOE007"), true);
  assert.equal(artistNamesMatch("JANNO", "Janno Gibbs"), false);
  assert.equal(artistNamesMatch("MAVE", "Mave & Random Artist"), false);
  assert.equal(artistNamesMatch("ActivePieces", "ActivePieces Records"), false);
});

test("founder briefing keeps external catalog lookup disabled by default", async (t) => {
  const originalFetch = global.fetch;
  let fetchCount = 0;
  t.after(() => {
    global.fetch = originalFetch;
  });

  global.fetch = async () => {
    fetchCount += 1;
    throw new Error("external lookup should not run by default");
  };

  const enrichment = await loadFounderBriefingEnrichment(fakeFirestore({
    artistPages: [
      {id: "zweizwei-activepieces", data: {brand: "zweizwei", artistName: "ActivePieces"}},
    ],
  }), {
    uid: "owner-1",
    businessDate: "2026-05-04",
  });

  assert.deepEqual(enrichment.musicArtists, ["ActivePieces"]);
  assert.equal(enrichment.musicArtistSource, "artistPages");
  assert.equal(enrichment.musicLookupStatus, "disabled_name_collision_guard");
  assert.equal(enrichment.music.length, 0);
  assert.equal(fetchCount, 0);
});

test("legacy external lookup opt-in cannot bypass artist identity protection", async (t) => {
  const originalFetch = global.fetch;
  const fetchQueries = [];
  t.after(() => {
    global.fetch = originalFetch;
  });

  global.fetch = async (url) => {
    fetchQueries.push(new URL(url).searchParams.get("term"));
    throw new Error("Legacy opt-in must not trigger external catalog IO");
  };

  const enrichment = await loadFounderBriefingEnrichment(fakeFirestore({
    appConfig: {enableExternalMusicLookup: true},
    artistPages: [
      {id: "zweizwei-janno", data: {brand: "zweizwei", artistName: "JANNO"}},
      {id: "zweizwei-yang-d-nash", data: {brand: "zweizwei", artistName: "Yang D. Nash"}},
      {id: "zweizwei-janno-copy", data: {brand: "zweizwei", artistName: "JANNO"}},
    ],
  }), {
    uid: "owner-1",
    businessDate: "2026-05-04",
  });

  assert.deepEqual(enrichment.musicArtists, ["JANNO", "Yang D. Nash"]);
  assert.equal(enrichment.musicArtistSource, "artistPages");
  assert.equal(enrichment.musicLookupStatus, "disabled_name_collision_guard");
  assert.deepEqual(fetchQueries, []);
  assert.deepEqual(enrichment.music, []);
});

test("stable artist document IDs report renamed labels but retain the original lookup name", async (t) => {
  const originalFetch = global.fetch;
  t.after(() => { global.fetch = originalFetch; });
  global.fetch = async () => { throw new Error("No provider lookup may be enabled by a rename"); };
  const enrichment = await loadFounderBriefingEnrichment(fakeFirestore({artistPages: [
    {id: "zweizwei-janno", data: {brand: "zweizwei", artistName: "New Name", catalogArtistNames: ["JANNO", "New Name"]}},
    {id: "nicma-nicma-music", data: {brand: "nicma", artistName: "Renamed NICMA", catalogArtistNames: ["NICMA MUSIC", "Renamed NICMA"]}},
  ]}), {uid: "owner-1", businessDate: "2026-11-04"});
  assert.deepEqual(enrichment.musicArtists, ["New Name", "Renamed NICMA"]);
  assert.deepEqual(enrichment.musicArtistLookupNames, ["JANNO", "NICMA MUSIC"]);
  assert.equal(enrichment.musicLookupStatus, "disabled_name_collision_guard");
  assert.deepEqual(enrichment.music, []);
});
