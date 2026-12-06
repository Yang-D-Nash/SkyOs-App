"use strict";

// Referenzblatt: mehrere freigegebene Fotos derselben Person als EIN Eingabebild. Der kostenlose
// Bearbeitungsweg nimmt nur ein Quellbild an; so sieht das Modell trotzdem alle Winkel.
// Reine Bildverarbeitung (sharp), kein Firebase- oder Anbieter-Zugriff.
const sharp = require("sharp");

const TILE_WIDTH = 640;
const TILE_HEIGHT = 800;
const GAP = 16;
const MAX_COLUMNS = 3;
const BACKGROUND = {r: 236, g: 236, b: 236, alpha: 1};

/**
 * Setzt die Fotos (Buffer, Reihenfolge wie übergeben: frontal zuerst) in ein Raster. Jedes Foto bleibt
 * vollständig sichtbar (kein Zuschnitt), damit kein Gesichtsteil abgeschnitten wird.
 */
async function composeReferenceSheet(buffers) {
  if (!Array.isArray(buffers) || buffers.length === 0) throw new Error("persona_sheet_empty");
  const columns = Math.min(MAX_COLUMNS, buffers.length);
  const rows = Math.ceil(buffers.length / columns);
  const width = columns * TILE_WIDTH + (columns + 1) * GAP;
  const height = rows * TILE_HEIGHT + (rows + 1) * GAP;
  const tiles = await Promise.all(buffers.map(buffer => sharp(buffer).rotate()
      .resize({width: TILE_WIDTH, height: TILE_HEIGHT, fit: "contain", background: BACKGROUND})
      .jpeg({quality: 90}).toBuffer()));
  const composite = tiles.map((input, index) => ({
    input,
    left: GAP + (index % columns) * (TILE_WIDTH + GAP),
    top: GAP + Math.floor(index / columns) * (TILE_HEIGHT + GAP),
  }));
  const output = await sharp({create: {width, height, channels: 3, background: BACKGROUND}})
      .composite(composite).jpeg({quality: 88}).toBuffer();
  return {buffer: output, mimeType: "image/jpeg"};
}

module.exports = {composeReferenceSheet};
