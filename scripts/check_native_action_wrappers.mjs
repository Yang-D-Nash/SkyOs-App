// Focused text inspection, not a Swift AST, gesture test or runtime accessibility proof.
import assert from 'node:assert/strict';
import {readdirSync, readFileSync} from 'node:fs';
import {dirname, join, resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

function stringHeader(source, start) {
    let quote = start;
    while (source[quote] === '#') quote++;
    const size = source.startsWith('"""', quote) ? 3 : source[quote] === '"' ? 1 : 0;
    return size ? {hashes: '#'.repeat(quote - start), size, content: quote + size} : null;
}

function skipComment(source, start) {
    if (source.startsWith('//', start)) return source.indexOf('\n', start) < 0 ? source.length : source.indexOf('\n', start);
    if (!source.startsWith('/*', start)) return start;
    let depth = 1, cursor = start + 2;
    while (cursor < source.length && depth > 0) {
        if (source.startsWith('/*', cursor)) { depth++; cursor += 2; }
        else if (source.startsWith('*/', cursor)) { depth--; cursor += 2; }
        else cursor++;
    }
    assert.equal(depth, 0, 'Unclosed Swift block comment');
    return cursor;
}

function skipInterpolation(source, start) {
    let depth = 1, cursor = start + 1;
    while (cursor < source.length && depth > 0) {
        const commentEnd = skipComment(source, cursor);
        if (commentEnd !== cursor) { cursor = commentEnd; continue; }
        const header = stringHeader(source, cursor);
        if (header) { cursor = skipString(source, header); continue; }
        if (source[cursor] === '(') depth++;
        else if (source[cursor] === ')') depth--;
        cursor++;
    }
    assert.equal(depth, 0, 'Unclosed Swift string interpolation');
    return cursor;
}

function skipString(source, header) {
    const closing = '"'.repeat(header.size) + header.hashes;
    const escape = '\\' + header.hashes;
    let cursor = header.content;
    while (cursor < source.length) {
        if (source.startsWith(closing, cursor)) return cursor + closing.length;
        if (source.startsWith(escape + '(', cursor)) cursor = skipInterpolation(source, cursor + escape.length);
        else if (source.startsWith(escape, cursor)) cursor += escape.length + 1;
        else cursor++;
    }
    throw new Error('Unclosed Swift string');
}

function tokens(source) {
    const result = [];
    let cursor = 0;
    while (cursor < source.length) {
        if (/\s/.test(source[cursor])) { cursor++; continue; }
        const commentEnd = skipComment(source, cursor);
        if (commentEnd !== cursor) { cursor = commentEnd; continue; }
        const header = stringHeader(source, cursor);
        if (header) { cursor = skipString(source, header); continue; }
        const identifier = source.slice(cursor).match(/^[A-Za-z_][A-Za-z0-9_]*/)?.[0];
        const value = identifier ?? source[cursor];
        result.push({value, start: cursor});
        cursor += value.length;
    }
    return result;
}

function closingToken(items, start) {
    const opening = items[start]?.value;
    const closing = {'(': ')', '{': '}'}[opening];
    assert(closing, 'Expected a call or closure');
    let depth = 0;
    for (let index = start; index < items.length; index++) {
        if (items[index].value === opening) depth++;
        else if (items[index].value === closing && --depth === 0) return index;
    }
    throw new Error('Unclosed action call or modifier closure');
}

function afterClosures(items, start) {
    let cursor = start;
    while (cursor < items.length) {
        if (items[cursor]?.value === '{') cursor = closingToken(items, cursor) + 1;
        else if (/^[A-Za-z_]/.test(items[cursor]?.value ?? '') && items[cursor + 1]?.value === ':' && items[cursor + 2]?.value === '{') {
            cursor = closingToken(items, cursor + 2) + 1;
        } else break;
    }
    return cursor;
}

export function findLegacyActionFeedback(source) {
    const items = tokens(source), found = [];
    for (let index = 0; index < items.length; index++) {
        if (items[index].value !== 'SkydownBrandActionButton' || items[index + 1]?.value !== '(') continue;
        let cursor = afterClosures(items, closingToken(items, index + 1) + 1);
        while (items[cursor]?.value === '.') {
            const modifier = items[cursor + 1]?.value;
            const argument = items[cursor + 2]?.value;
            if (argument !== '(' && argument !== '{') break;
            if (modifier === 'skydownInteractiveFeedback') {
                found.push(source.slice(0, items[cursor].start).split('\n').length);
            }
            cursor = afterClosures(items, closingToken(items, cursor + 2) + 1);
        }
    }
    return found;
}

function swiftFiles(directory) {
    return readdirSync(directory, {withFileTypes: true}).flatMap(entry => {
        const path = join(directory, entry.name);
        return entry.isDirectory() ? swiftFiles(path) : entry.isFile() && entry.name.endsWith('.swift') ? [path] : [];
    });
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
    const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
    const problems = swiftFiles(join(root, 'Skydown App')).flatMap(file => {
        const source = readFileSync(file, 'utf8');
        if (!source.includes('SkydownBrandActionButton')) return [];
        return findLegacyActionFeedback(source).map(line => `${file}:${line}`);
    });
    assert.equal(problems.length, 0, `CTA owns native press feedback; remove redundant legacy gesture wrappers:\n${problems.join('\n')}`);
    console.log('Native action wrappers OK (targeted text check, not Swift AST or native interaction acceptance).');
}
