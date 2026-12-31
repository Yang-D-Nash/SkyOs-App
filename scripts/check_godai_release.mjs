// Static inspection only: no SDK execution, extraction to disk, installation or network.
// Usage: node scripts/check_godai_release.mjs path/to/godai.aab [path/to/skydown.aab] [--skydown-apk file.apk]
import assert from 'node:assert/strict';
import {execFileSync, spawn} from 'node:child_process';
import {createHash} from 'node:crypto';
import {once} from 'node:events';
import {readFileSync, statSync} from 'node:fs';
import {basename, resolve} from 'node:path';
import {pipeline} from 'node:stream/promises';
import {fileURLToPath} from 'node:url';
import {createGunzip} from 'node:zlib';

const pack = 'godai_model';
const modelDir = pack + '/assets/godai-qwen/';
const dist = 'http://schemas.android.com/apk/distribution';
const standalone = 'de.skydown.godai';
const manifestBytes = readFileSync(new URL('../godai/model.sha256', import.meta.url));
const pins = new Map();
for (const line of manifestBytes.toString().trimEnd().split(/\r?\n/)) {
  const match = /^([a-f0-9]{64})  ([a-z0-9_.-]+)$/.exec(line);
  assert(match && !pins.has(match[2]), 'Invalid or duplicate Godai checksum');
  pins.set(match[2], match[1]);
}
const sizes = new Map([
  ['model.onnx', 524589133], ['tokenizer.json', 11422648], ['genai_config.json', 1520],
  ['tokenizer_config.json', 663], ['config.json', 8957], ['chat_template.jinja', 4168],
]);
const dataNames = [...sizes.keys()];
const gzipped = new Set(['model.onnx', 'tokenizer.json']);
const packedName = name => gzipped.has(name) ? name + '.gzip' : name;
const packLimit = 470 * 1024 * 1024;
assert.deepEqual([...pins.keys()].sort(), [...dataNames, 'runtime.aar', 'genai-0.14.0.aar'].sort());
const abis = new Map([['arm64-v8a', 183], ['x86_64', 62]]);
const libs = ['onnxruntime', 'onnxruntime4j_jni', 'onnxruntime-genai', 'onnxruntime-genai-jni'];
const env = {PATH: process.env.PATH, LC_ALL: 'C'};
const unzip = (...args) => execFileSync('unzip', args, {env, maxBuffer: 16 * 1024 * 1024});

export function inventory(bundle) {
  const files = new Map();
  const names = unzip('-Z1', bundle).toString().trimEnd().split(/\r?\n/);
  const rows = unzip('-lv', bundle).toString().split(/\r?\n/);
  for (const row of rows) {
    const item = /^\s*(\d+)\s+\S+\s+(\d+)\s+-?\d+%\s+\S+\s+\S+\s+[a-fA-F0-9]{8}\s{2}(.+)$/.exec(row);
    if (!item) continue;
    const [, bytes, compressed, name] = item;
    assert(!files.has(name) && !/(^\/|\\|[\x00-\x1f]|(?:^|\/)\.{1,2}(?:\/|$))/.test(name),
      'Duplicate or invalid ZIP entry');
    files.set(name, {bytes: Number(bytes), compressed: Number(compressed)});
  }
  assert([...files.keys()].every((key, i) => names[i] === key) && names.length === files.size,
    'Inconsistent ZIP directory');
  return files;
}

// Android AAPT2 Resources.XmlNode, XmlElement and XmlAttribute; BundleConfig uses
// the same protobuf wire format. Decode only the needed fields, not string fragments.
function fields(data) {
  assert(Buffer.isBuffer(data), 'Missing protobuf data');
  let offset = 0;
  const values = new Map();
  function varint() {
    let n = 0;
    for (let shift = 0; shift < 70; shift += 7) {
      assert(offset < data.length, 'Truncated varint');
      const byte = data[offset++];
      n += (byte & 127) * 2 ** shift;
      if (byte < 128) return n;
    }
    assert.fail('Invalid varint');
  }
  while (offset < data.length) {
    const tag = varint();
    const id = Math.floor(tag / 8);
    const wire = tag % 8;
    assert(id > 0 && id < 2 ** 29 && [0, 1, 2, 5].includes(wire), 'Invalid protobuf field');
    let value;
    if (wire === 0) value = varint();
    else {
      const length = wire === 2 ? varint() : wire === 1 ? 8 : 4;
      assert(length <= data.length - offset, 'Truncated protobuf field');
      value = data.subarray(offset, offset + length);
      offset += length;
    }
    if (!values.has(id)) values.set(id, []);
    values.get(id).push(value);
  }
  return {
    all: id => values.get(id) ?? [],
    one(id) {
      const list = values.get(id) ?? [];
      assert(list.length <= 1, 'Duplicate scalar protobuf field');
      return list[0];
    },
    text(id) { return this.one(id)?.toString() ?? ''; },
  };
}

function element(node, depth = 0) {
  assert(depth < 48, 'Excessive manifest nesting');
  const xml = fields(node);
  const content = xml.one(1);
  if (!content && xml.one(2)) return null;
  const item = fields(content);
  const attributes = new Map();
  for (const encoded of item.all(4)) {
    const attr = fields(encoded);
    const key = attr.text(1) + ':' + attr.text(2);
    assert(!attributes.has(key), 'Duplicate manifest attribute');
    attributes.set(key, attr.text(3));
  }
  return {
    name: item.text(3), namespace: item.text(2), attributes,
    children: item.all(5).map(child => element(child, depth + 1)).filter(Boolean),
  };
}

function distribution(parent, name) {
  const values = parent.children.filter(tag => tag.namespace === dist && tag.name === name);
  assert.equal(values.length, 1, 'Expected one dist:' + name);
  return values[0];
}

function verifyManifest(bundle) {
  const parse = module => element(unzip('-p', bundle, module + '/manifest/AndroidManifest.xml'));
  const base = parse('base');
  const model = parse(pack);
  assert(base.name === 'manifest' && model.name === 'manifest');
  const id = base.attributes.get(':package');
  assert([standalone, 'com.nash.skyos'].includes(id), 'Unexpected app ID');
  assert.equal(model.attributes.get(':split'), pack, 'Unexpected model split');
  if (model.attributes.has(':package')) assert.equal(model.attributes.get(':package'), id);
  const module = distribution(model, 'module');
  assert.equal(module.attributes.get(dist + ':type'), 'ai-pack', 'Expected AI pack, not a feature');
  const delivery = distribution(module, 'delivery');
  assert.equal(delivery.children.length, 1, 'Ambiguous delivery');
  assert.equal(distribution(delivery, 'install-time').children.length, 0, 'Conditional AI pack');
  for (const root of [model, ...(id === standalone ? [base] : [])]) {
    const visit = tag => {
      assert(!tag.name.startsWith('uses-permission'), 'Permission in ' + id + ': ' +
        tag.attributes.get('http://schemas.android.com/apk/res/android:name'));
      tag.children.forEach(visit);
    };
    visit(root);
  }
  const optimization = fields(fields(unzip('-p', bundle, 'BundleConfig.pb')).one(2));
  const native = fields(optimization.one(2));
  assert(native.one(1) === 1 && [2, 3].includes(native.one(2)),
    'Expected uncompressed native libraries and 16 KiB or 64 KiB alignment in BundleConfig');
  return id;
}

async function stream(bundle, name, size, consume, unpack) {
  assert(!/[*?\[\]]/.test(name), 'Unsafe ZIP selector');
  const child = spawn('unzip', ['-p', bundle, name], {env, stdio: ['ignore', 'pipe', 'ignore']});
  const result = once(child, 'close');
  let length = 0;
  try {
    await pipeline(child.stdout, async function* (source) {
      for await (const chunk of source) {
        length += chunk.length;
        assert(length <= size, 'Invalid ZIP payload length: ' + name);
        unpack?.compressed.update(chunk);
        yield chunk;
      }
    }, ...(unpack ? [createGunzip({chunkSize: 128 * 1024})] : []), async source => {
      for await (const chunk of source) consume(chunk);
    });
    assert.equal((await result)[0], 0, 'Cannot read ' + name);
    assert.equal(length, size, 'Truncated ZIP entry: ' + name);
  } finally {
    if (child.exitCode === null) child.kill();
    await result;
  }
}

// Both the embedded APK and the install-time pack carry the same seven files.
// The 470 MiB budget applies to their device-side bytes, not ZIP transfer size.
export async function verifyModelAssets(bundle, files, prefix = modelDir) {
  const assets = [...dataNames, 'model.sha256'].map(name => prefix + packedName(name));
  const split = prefix === modelDir;
  const allowed = new Set(assets);
  if (split) {
    allowed.add(pack + '/assets.pb');
    allowed.add(pack + '/manifest/AndroidManifest.xml');
  }
  let raw = 0;
  for (const [name, info] of files) {
    if (name.endsWith('/')) continue;
    if (name.startsWith(split ? pack + '/' : prefix)) {
      assert(allowed.has(name), 'Unexpected AI pack entry ' + name);
      raw += info.bytes;
    } else {
      assert(!/(?:^|\/)godai-qwen\/|\.onnx(?:\.gzip)?$|(?:^|\/)(?:tokenizer\.json(?:\.gzip)?|model\.sha256)$/i.test(name),
        'Model data outside the AI pack: ' + name);
    }
    assert(!name.endsWith('/manifest/AndroidManifest.xml') ||
      [pack, 'base'].includes(name.split('/')[0]), 'Unexpected additional AAB module');
  }
  assert(raw < packLimit, 'Godai pack must be smaller than 470 MiB before ZIP compression');
  assert(assets.every(name => files.has(name)), 'Incomplete Godai AI pack');
  assert(unzip('-p', bundle, prefix + 'model.sha256').equals(manifestBytes), 'Wrong model pin list');
  const hashes = new Map();
  function record(length, hash) {
    if (!hashes.has(length)) hashes.set(length, new Set());
    hashes.get(length).add(hash);
  }
  for (const [filename, expectedBytes] of sizes) {
    const name = prefix + packedName(filename);
    const inputBytes = files.get(name).bytes;
    const hash = createHash('sha256');
    const unpack = gzipped.has(filename) ? {compressed: createHash('sha256')} : null;
    let decoded = 0;
    await stream(bundle, name, inputBytes, chunk => {
      decoded += chunk.length;
      assert(decoded <= expectedBytes, 'Oversized decompressed asset: ' + name);
      hash.update(chunk);
    }, unpack);
    assert.equal(decoded, expectedBytes, 'Wrong decompressed size: ' + name);
    assert.equal(hash.digest('hex'), pins.get(filename), name);
    record(decoded, pins.get(filename));
    if (unpack) record(inputBytes, unpack.compressed.digest('hex'));
  }
  // Also catch verbatim or decompressed copies renamed to unrelated paths.
  for (const [name, info] of files) {
    if (allowed.has(name) || !hashes.has(info.bytes)) continue;
    const hash = createHash('sha256');
    await stream(bundle, name, info.bytes, chunk => hash.update(chunk));
    assert(!hashes.get(info.bytes).has(hash.digest('hex')), 'Duplicated model data: ' + name);
  }
  return assets;
}

// ELF64 PT_LOAD headers, not ZIP offsets: actual split APKs must still be inspected separately.
function verifyELF(header, machine, name) {
  assert(header.subarray(0, 6).equals(Buffer.from([0x7f, 69, 76, 70, 2, 1])), 'Not ELF64: ' + name);
  assert.equal(header.readUInt16LE(18), machine, 'Wrong ABI: ' + name);
  const start = Number(header.readBigUInt64LE(32));
  const stride = header.readUInt16LE(54);
  const count = header.readUInt16LE(56);
  assert(stride >= 56 && start + stride * count <= header.length, 'Unexpected ELF header: ' + name);
  let loads = 0;
  for (let i = 0; i < count; i++) {
    const index = start + i * stride;
    if (header.readUInt32LE(index) !== 1) continue;
    const offset = header.readBigUInt64LE(index + 8);
    const virtual = header.readBigUInt64LE(index + 16);
    const alignment = header.readBigUInt64LE(index + 48);
    assert(alignment >= 16384n && (alignment & (alignment - 1n)) === 0n && offset % alignment === virtual % alignment,
      'Native library not 16 KiB aligned: ' + name);
    loads++;
  }
  assert(loads, 'No loadable ELF segments: ' + name);
}

export async function verifyLibraries(bundle, files, prefix = 'base/') {
  const expected = new Set();
  for (const abi of abis.keys()) {
    for (const lib of libs) {
      const path = prefix + 'lib/' + abi + '/lib' + lib + '.so';
      assert(files.has(path), 'Missing ' + path);
      expected.add(path);
    }
  }
  for (const [name, info] of files) {
    assert(!/(?:^|\/)libmat\.so$/i.test(name), 'Microsoft telemetry library: ' + name);
    if (/(?:^|\/)libonnxruntime[^/]*\.so$/i.test(name)) {
      assert(expected.has(name), 'Unused inference library: ' + name);
    }
    if (!name.startsWith(prefix)) continue;
    const abi = /^lib\/(arm64-v8a|x86_64)\/[^/]+\.so$/.exec(name.slice(prefix.length))?.[1];
    if (!abi) continue;
    const header = Buffer.alloc(Math.min(info.bytes, 64 * 1024));
    let copied = 0;
    await stream(bundle, name, info.bytes, chunk => {
      if (copied < header.length) copied += chunk.copy(header, copied);
    });
    verifyELF(header, abis.get(abi), name);
  }
}

async function verifyDex(bundle, files, id) {
  const forbid = ['com/microsoft/applications/events/', 'ai/onnxruntime/genai/TelemetryInitializer',
    'com.microsoft.applications.events.', 'ai.onnxruntime.genai.TelemetryInitializer'];
  if (id === standalone) forbid.push('com/google/firebase/', 'com/google/android/gms/',
    'com/google/mlkit/', 'com/android/billingclient/');
  // JNI calls depend on the original class descriptors even after R8. Only DEX
  // counts as evidence: a mention in an obfuscation map is not executable code.
  const required = new Set(['OrtEnvironment', 'genai/Config', 'genai/Model', 'genai/Generator',
    'genai/GeneratorParams', 'genai/Tokenizer'].map(type => 'Lai/onnxruntime/' + type + ';'));
  const overlap = Math.max(...[...forbid, ...required].map(s => s.length));
  let dexCount = 0;
  for (const [name, info] of files) {
    const mapping = name === 'BUNDLE-METADATA/com.android.tools.build.obfuscation/proguard.map';
    if (!mapping && !name.endsWith('.dex')) continue;
    if (!mapping) dexCount++;
    let previous = Buffer.alloc(0);
    await stream(bundle, name, info.bytes, chunk => {
      const current = Buffer.concat([previous, chunk]);
      for (const needle of forbid) assert(!current.includes(needle), name + ' references ' + needle);
      if (!mapping) for (const type of required) if (current.includes(type)) required.delete(type);
      previous = current.subarray(-overlap);
    });
  }
  assert(dexCount > 0, 'No DEX program found');
  assert.equal(required.size, 0, 'Missing JNI descriptors: ' + [...required].join(', '));
}

if (import.meta.main ?? (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url))) {
  const args = process.argv.slice(2);
  const apk = args.at(-2) === '--skydown-apk' ? args.splice(-2)[1] : undefined;
  assert(apk === undefined || apk.endsWith('.apk'), 'Expected a SKYDOWN QA APK');
  assert(args.length >= 1 && args.length <= 2 && args.every(a => a.endsWith('.aab')),
    'Usage: node scripts/check_godai_release.mjs file.aab [other.aab] [--skydown-apk file.apk]');
  const checked = new Set();
  const mib = bytes => (bytes / (1024 * 1024)).toFixed(2) + ' MiB';
  for (const path of args) {
    const bundle = resolve(path);
    const files = inventory(bundle);
    const id = verifyManifest(bundle);
    assert(!checked.has(id), 'Two bundles of the same app');
    checked.add(id);
    await verifyModelAssets(bundle, files);
    await verifyLibraries(bundle, files);
    await verifyDex(bundle, files, id);
    console.log(id + ' · ' + basename(bundle) + ' · ' + mib(statSync(bundle).size) + ' (AAB)');
    for (const module of ['base', pack]) {
      const entries = [...files].filter(([entry]) => entry.startsWith(module + '/'));
      const sum = key => entries.reduce((acc, [, info]) => acc + info[key], 0);
      console.log(module + ': ' + mib(sum('compressed')) + ' compressed ZIP payload, ' + mib(sum('bytes')) + ' raw');
    }
  }
  if (apk) {
    assert(checked.has('com.nash.skyos'), 'QA APK requires the SKYDOWN release bundle');
    const file = resolve(apk);
    const files = inventory(file);
    assert(files.has('AndroidManifest.xml'), 'Missing APK manifest');
    await verifyModelAssets(file, files, 'assets/godai-qwen/');
    await verifyLibraries(file, files, '');
    await verifyDex(file, files, 'com.nash.skyos');
    console.log(basename(file) + ' · embedded model verified against the same pins');
  }
  console.log('Godai static checks passed. Not Play download sizes, APK alignment or runtime validation.');
}
