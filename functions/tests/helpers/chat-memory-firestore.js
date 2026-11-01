"use strict";

// Deterministic local double, NOT a Firestore emulator or concurrency proof.
function memoryFirestore(initial = {}) {
  const data = new Map(Object.entries(structuredClone(initial)));
  const snapshot = path => ({id: path.split("/").at(-1), ref: reference(path), exists: data.has(path),
    data: () => structuredClone(data.get(path))});
  function reference(path) {
    return {path, id: path.split("/").at(-1), collection: name => query(`${path}/${name}`),
      get: async () => snapshot(path)};
  }
  function query(path, filters = [], orders = [], count = Infinity, cursor = null) {
    const q = {path, doc: id => reference(`${path}/${id}`),
      where: (key, op, value) => query(path, [...filters, [key, op, value]], orders, count, cursor),
      orderBy: (key, direction = "asc") => query(path, filters, [...orders, [key, direction]], count, cursor),
      limit: n => query(path, filters, orders, n, cursor),
      startAfter: (...values) => query(path, filters, orders, count, values),
      get: async () => {
        const value = (doc, key) => key === "__name__" ? doc.id : doc.data()[key];
        const compare = (left, right) => {
          for (const [key, direction] of orders) {
            const a = value(left, key), b = value(right, key);
            if (a !== b) return (a < b ? -1 : 1) * (direction === "desc" ? -1 : 1);
          }
          return 0;
        };
        let rows = [...data.keys()].filter(key => key.startsWith(path + "/") &&
          key.split("/").length === path.split("/").length + 1).map(snapshot);
        rows = rows.filter(doc => filters.every(([key, op, expected]) => {
          const actual = doc.data()[key];
          if (op === "==") return actual === expected;
          if (op === "array-contains") return Array.isArray(actual) && actual.includes(expected);
          throw new Error(`Unsupported local filter ${op}`);
        }));
        rows.sort(compare);
        if (cursor) {
          const pivot = {id: cursor[orders.findIndex(([key]) => key === "__name__")],
            data: () => Object.fromEntries(orders.map(([key], i) => [key, cursor[i]]))};
          rows = rows.filter(doc => compare(doc, pivot) > 0);
        }
        rows = rows.slice(0, count);
        return {docs: rows, size: rows.length, empty: rows.length === 0};
      }};
    return q;
  }
  return {data, collection: name => query(name),
    runTransaction: async action => {
      const writes = [];
      const tx = {
        get: async target => {
          if (writes.length) throw new Error("Transaction read after write");
          return target.get();
        },
        set: (ref, value, options) => writes.push(() => data.set(ref.path,
          options?.merge ? {...data.get(ref.path), ...value} : structuredClone(value))),
        create: (ref, value) => writes.push(() => {
          if (data.has(ref.path)) throw new Error("Create existing document");
          data.set(ref.path, structuredClone(value));
        }),
        update: (ref, value) => writes.push(() => {
          if (!data.has(ref.path)) throw new Error("Update missing document");
          data.set(ref.path, {...data.get(ref.path), ...structuredClone(value)});
        }),
        delete: ref => writes.push(() => data.delete(ref.path)),
      };
      const result = await action(tx);
      const backup = new Map(structuredClone([...data]));
      try { for (const write of writes) write(); }
      catch (error) { data.clear(); for (const entry of backup) data.set(...entry); throw error; }
      return result;
    }};
}

module.exports = {memoryFirestore};
