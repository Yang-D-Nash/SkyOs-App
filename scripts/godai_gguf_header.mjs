// Inspect only pinned GGUF v3 files. Bounded metadata scan, never decode tensors.
import assert from 'node:assert/strict';

export async function inspectQwenHeader(file) {
  const block = Buffer.alloc(16 * 1024 * 1024);
  const {bytesRead} = await file.read(block, 0, block.length, 0);
  let offset = 0;
  function take(n) {
    assert(Number.isSafeInteger(n) && n >= 0 && offset + n <= bytesRead);
    offset += n;
    return block.subarray(offset - n, offset);
  }
  const u32 = () => take(4).readUInt32LE();
  const u64 = () => Number(take(8).readBigUInt64LE());
  const string = () => take(u64()).toString('utf8');
  assert.equal(take(4).toString(), 'GGUF');
  assert.equal(u32(), 3);
  const tensors = u64();
  assert(tensors > 0 && tensors < 10000);
  const count = u64();
  assert(count > 0 && count <= 1024);
  const fields = new Map();
  const controls = new Map([[151643, '<|endoftext|>'], [151644, '<|im_start|>'],
    [151645, '<|im_end|>'], [151667, '<think>'], [151668, '</think>']]);
  for (let i = 0; i < count; i++) {
    const key = string();
    const type = u32();
    assert(!fields.has(key));
    let value;
    if (type === 8) value = string();
    else if (type === 4) value = u32();
    else {
      const item = type === 9 ? u32() : type;
      const length = type === 9 ? u64() : 1;
      assert(length <= 1_000_000);
      if (item === 8) {
        for (let j = 0; j < length; j++) {
          const word = take(u64());
          if (key === 'tokenizer.ggml.tokens' && controls.has(j)) {
            assert.equal(word.toString('utf8'), controls.get(j));
            controls.delete(j);
          }
        }
      } else {
        const width = [1, 1, 2, 2, 4, 4, 4, 1, 0, 0, 8, 8, 8][item];
        assert(width);
        take(width * length);
      }
    }
    fields.set(key, value);
  }
  assert.equal(fields.get('general.architecture'), 'qwen3');
  assert.equal(fields.get('general.file_type'), 15, 'Expected Q4_K_M');
  assert.equal(controls.size, 0, 'Missing chat controls');
  return {tensors, layers: fields.get('qwen3.block_count'), width: fields.get('qwen3.embedding_length')};
}
