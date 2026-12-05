"use strict";

// Öffentliche App-Inhalte für den KI-Chat (Owner-Ziel 05.12.2026): sichtbare Shop-Produkte und öffentliche Videos.
// Nur ausgewählte, ohnehin öffentlich lesbare Felder (Firestore-Regeln: merchandise read true, videographyHub nur
// isPublic). Nie E-Mails, Uploader, Speicherpfade, Kosten oder Lieferantenangaben. Je Instanz 5 Minuten zwischengespeichert.
const PRODUCT_FIELDS = ["name", "price", "currency", "description", "available", "isVisibleInApp", "isArchived",
  "categoryId", "source", "shopifyProductId"];
const VIDEO_FIELDS = ["title", "projectName", "externalURL", "catalogArtistNames", "catalogSongTitle",
  "sourcePublishedAt", "isPublic"];
const VIDEO_HOSTS = ["youtube.com", "www.youtube.com", "music.youtube.com", "youtu.be"];
const CACHE_MS = 300_000;
const SHOP_WORDS = ["shop", "merch", "merchandise", "produkt", "produkte", "preis", "preise", "kosten", "kostet",
  "kaufen", "bestellen", "shirt", "tshirt", "t shirt", "hoodie", "pullover", "cap", "mütze", "jacke", "kollektion",
  "pieces", "product", "products", "price", "buy"];
const VIDEO_WORDS = ["video", "videos", "musikvideo", "musikvideos", "clip", "clips", "film", "filme", "youtube",
  "music video", "watch"];

const normalize = (value) => String(value || "").normalize("NFKC").toLowerCase()
    .replace(/[^\p{L}\p{N}]+/gu, " ").trim();
const clip = (value, max) => typeof value === "string" ? value.trim().slice(0, max) : "";
const contains = (query, phrase) => {
  const key = normalize(phrase);
  return key.length >= 2 && ` ${query} `.includes(` ${key} `);
};
let cached;
let loading;

function videoLink(value) {
  try {
    const url = new URL(value);
    if (url.protocol !== "https:" || !VIDEO_HOSTS.includes(url.host) || url.username || url.password ||
        url.href.length > 500) return "";
    if (url.host === "youtu.be") return /^\/[a-zA-Z0-9_-]{11}$/.test(url.pathname) ? url.origin + url.pathname : "";
    const videoID = url.pathname === "/watch" ? url.searchParams.get("v") : null;
    return videoID && /^[a-zA-Z0-9_-]{11}$/.test(videoID) ? `${url.origin}/watch?v=${videoID}` : "";
  } catch {
    return "";
  }
}

function priceLabel(price, currency) {
  const amount = Number(price);
  if (!Number.isFinite(amount) || amount <= 0) return "";
  const code = /^[A-Z]{3}$/.test(currency || "") ? currency : "EUR";
  try {
    return new Intl.NumberFormat("de-DE", {style: "currency", currency: code}).format(amount);
  } catch {
    return `${amount.toFixed(2)} ${code}`;
  }
}

function publishedAt(value) {
  const date = typeof value?.toDate === "function" ? value.toDate() : typeof value === "string" ? new Date(value) : null;
  return date instanceof Date && Number.isFinite(date.getTime()) ? date : null;
}

async function loadPublicCatalog(firestore) {
  if (cached?.expires > Date.now()) return cached.catalog;
  if (!loading) {
    loading = Promise.all([
      firestore.collection("merchandise").select(...PRODUCT_FIELDS).limit(80).get(),
      firestore.collection("merchCategories").select("isVisibleInApp").limit(80).get(),
      firestore.collection("videographyHub").where("isPublic", "==", true).select(...VIDEO_FIELDS).limit(150).get(),
    ]).then(([products, categories, videos]) => {
      // Gleiche Sichtbarkeit wie der Shop (MerchandiseViewModel): sichtbar, nicht archiviert, Kategorie nicht ausgeblendet.
      // Varianten werden bewusst nicht gelesen (sie können interne Felder tragen); Shopify-Altimporte erkennt die Quelle.
      const visibleCategories = new Set(categories.docs.filter((doc) => doc.get("isVisibleInApp") !== false).map((doc) => doc.id));
      const categoryVisible = (id) => typeof id !== "string" || !id.trim() || visibleCategories.has(id);
      const legacyImport = (item) => String(item.source || "").trim().toLowerCase() === "shopify" ||
        Boolean(String(item.shopifyProductId || "").trim());
      const catalog = {
        products: products.docs.map((doc) => doc.data())
            .filter((item) => item.isVisibleInApp !== false && item.isArchived !== true &&
              categoryVisible(item.categoryId) && !legacyImport(item) && typeof item.name === "string" && item.name.trim()),
        videos: videos.docs.map((doc) => doc.data())
            .filter((item) => item.isPublic === true && typeof item.title === "string" && item.title.trim()),
      };
      cached = {catalog, expires: Date.now() + CACHE_MS};
      return catalog;
    }).finally(() => { loading = null; });
  }
  return loading;
}

function selectProducts(products, query) {
  const named = products.filter((item) => contains(query, item.name));
  const asksShop = SHOP_WORDS.some((word) => contains(query, word));
  if (!named.length && !asksShop) return [];
  const pool = named.length ? named : products;
  return pool.slice(0, 8).map((item) => ({
    name: clip(item.name, 120),
    price: priceLabel(item.price, item.currency),
    available: item.available !== false,
    description: clip(item.description, 220),
  }));
}

function selectVideos(videos, query) {
  const matches = videos.filter((item) => {
    const artists = Array.isArray(item.catalogArtistNames) ? item.catalogArtistNames : [];
    return [item.title, item.catalogSongTitle, item.projectName, ...artists].some((name) => contains(query, name));
  });
  const asksVideo = VIDEO_WORDS.some((word) => contains(query, word));
  if (!matches.length && !asksVideo) return [];
  const pool = (matches.length ? matches : videos).slice()
      .sort((a, b) => (publishedAt(b.sourcePublishedAt)?.getTime() || 0) - (publishedAt(a.sourcePublishedAt)?.getTime() || 0));
  return pool.slice(0, 6).map((item) => {
    const date = publishedAt(item.sourcePublishedAt);
    return {
      title: clip(item.title, 140),
      song: clip(item.catalogSongTitle, 120),
      artists: (Array.isArray(item.catalogArtistNames) ? item.catalogArtistNames : [])
          .filter((name) => typeof name === "string").slice(0, 4).map((name) => clip(name, 80)),
      published: date ? date.toISOString().slice(0, 10) : "",
      link: videoLink(item.externalURL),
    };
  });
}

/** JSON-Text mit passenden Produkten und Videos, oder "" wenn die Anfrage nichts davon betrifft. */
async function publicCatalogContext(firestore, request) {
  const query = normalize(request);
  if (!query) return "";
  const catalog = await loadPublicCatalog(firestore);
  const products = selectProducts(catalog.products, query);
  const videos = selectVideos(catalog.videos, query);
  if (!products.length && !videos.length) return "";
  return JSON.stringify({...(products.length ? {products} : {}), ...(videos.length ? {videos} : {})});
}

module.exports = {publicCatalogContext, selectProducts, selectVideos, videoLink, priceLabel};
