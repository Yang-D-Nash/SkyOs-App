// Developer-only prefetch. Never call this file from Gradle, CI checks or an app.
import {createHash} from 'node:crypto';
import {createWriteStream} from 'node:fs';
import {lstat, mkdtemp, readFile, realpath, rename, rmdir, unlink} from 'node:fs/promises';
import {get} from 'node:https';
import {basename, dirname, isAbsolute, join, resolve} from 'node:path';
import {pipeline} from 'node:stream/promises';

const revision = '79346d370dfae34801d26993fda9ae2372900fd0';
const modelURL = 'https://huggingface.co/onnx-community/Qwen3-0.6B-ONNX/resolve/' +
  revision + '/onnxruntime/cpu_and_mobile/cpu-int4-kld-block-128/';
const genaiURL = 'https://github.com/microsoft/onnxruntime-genai/releases/download/' +
  'v0.14.0/onnxruntime-genai-android-0.14.0.aar';
const runtimeURL = 'https://repo.maven.apache.org/maven2/com/microsoft/onnxruntime/' +
  'onnxruntime-android/1.26.0/onnxruntime-android-1.26.0.aar';

// A changed model requires explicit review of the upstream revision, size and digest.
const artifacts = [
  ['genai-0.14.0.aar', 40046770, genaiURL],
  ['runtime.aar', 43596581, runtimeURL],
  ['model.onnx', 524589133],
  ['tokenizer.json', 11422648],
  ['genai_config.json', 1520],
  ['tokenizer_config.json', 663],
  ['config.json', 8957],
  ['chat_template.jinja', 4168],
];
const redirects = {
  'github.com': ['github.com', 'release-assets.githubusercontent.com', 'objects.githubusercontent.com'],
  'repo.maven.apache.org': ['repo.maven.apache.org'],
  'huggingface.co': [
    'huggingface.co', 'cas-bridge.xethub.hf.co', 'us.aws.cdn.hf.co', 'eu.aws.cdn.hf.co',
    'cdn-lfs.huggingface.co', 'cdn-lfs.hf.co', 'cdn-lfs-us-1.hf.co', 'cdn-lfs-eu-1.hf.co',
  ],
};

class PreparationError extends Error {}

async function pins() {
  const raw = await readFile(new URL('../godai/model.sha256', import.meta.url), 'utf8');
  const hashes = new Map();
  for (const line of raw.replace(/\r?\n$/, '').split(/\r?\n/)) {
    const entry = /^([a-f0-9]{64})  ([a-z0-9_.-]+)$/.exec(line);
    if (!entry || hashes.has(entry[2])) throw new PreparationError('Invalid or duplicate checksum entry.');
    hashes.set(entry[2], entry[1]);
  }
  if (hashes.size !== artifacts.length || !artifacts.every(([name]) => hashes.has(name))) {
    throw new PreparationError('Checksum inventory differs from the approved artifacts.');
  }
  return hashes;
}

async function openArtifact(source) {
  let url = new URL(source);
  const hosts = redirects[url.hostname];
  const signal = AbortSignal.timeout(20 * 60 * 1000);
  for (let hop = 0; hop <= 5; hop++) {
    if (url.protocol !== 'https:' || url.port || url.username || url.password || !hosts.includes(url.hostname)) {
      throw new PreparationError('Unexpected download destination.');
    }
    const response = await new Promise((accept, reject) => {
      // No cookies, user credentials or forwarded headers, including on CDN redirects.
      const request = get(url, {agent: false, signal, rejectUnauthorized: true}, accept);
      request.on('error', reject);
      request.setTimeout(60_000, () => request.destroy(new Error('timeout')));
    });
    if (response.statusCode === 200) return response;
    const target = response.headers.location;
    response.destroy();
    if (![301, 302, 303, 307, 308].includes(response.statusCode) || !target) {
      throw new PreparationError('Upstream returned HTTP ' + response.statusCode + '.');
    }
    url = new URL(target, url);
  }
  throw new PreparationError('Too many redirects.');
}

async function download(stage, [name, size, source = modelURL + name], expected) {
  const hash = createHash('sha256');
  let bytes = 0;
  const response = await openArtifact(source);
  await pipeline(response, async function* (stream) {
    for await (const chunk of stream) {
      bytes += chunk.length;
      if (bytes > size) throw new PreparationError('Oversized artifact: ' + name);
      hash.update(chunk);
      yield chunk;
    }
  }, createWriteStream(join(stage, name), {flags: 'wx', mode: 0o600, flush: true}));
  if (bytes !== size || hash.digest('hex') !== expected) {
    throw new PreparationError('Size or SHA-256 mismatch: ' + name);
  }
  console.log('Verified: ' + name);
}

// lstat also refuses broken symlinks. Never clean, fill or update an existing destination.
async function requireUnused(destination) {
  try {
    await lstat(destination);
  } catch (error) {
    if (error.code === 'ENOENT') return;
    throw error;
  }
  throw new PreparationError('Destination already exists. Supply a new directory.');
}

async function prepare() {
  const argument = process.argv[2];
  if (process.argv.length !== 3 || !isAbsolute(argument) || !basename(resolve(argument))) {
    throw new PreparationError('Usage: node scripts/prepare_godai_android_model.mjs /absolute/new-directory');
  }
  const hashes = await pins();
  const parent = await realpath(dirname(resolve(argument)));
  const destination = join(parent, basename(resolve(argument)));
  await requireUnused(destination);
  const stage = await mkdtemp(join(parent, '.godai-download-'));
  try {
    for (const artifact of artifacts) await download(stage, artifact, hashes.get(artifact[0]));
    await requireUnused(destination);
    await rename(stage, destination); // One same-volume directory publication, never a partial asset set.
  } catch (error) {
    // Limit cleanup to known files within this invocation's private staging directory.
    for (const [name] of artifacts) await unlink(join(stage, name)).catch(() => {});
    await rmdir(stage).catch(() => console.error('Private staging directory needs manual review.'));
    throw error;
  }
  console.log('Prepared all eight Godai Android development artifacts.');
}

if (import.meta.main) {
  try {
    await prepare();
  } catch (error) {
    // Never log a filesystem path, redirect URL, CDN query string or a raw error stack.
    console.error(error instanceof PreparationError ? error.message : 'Preparation failed. Check connectivity and storage.');
    process.exitCode = 1;
  }
}
