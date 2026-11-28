import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { execute as run } from '../src/engine/operations.mjs';
import { instantiateEngine } from '../src/engine/wasm.mjs';
import * as js from '../src/generated/moonspoof.js';

const wasm = await instantiateEngine(await readFile(new URL('../src/generated/moonspoof.wasm', import.meta.url)));
const execute = (operation, args) => run(wasm, operation, args);

test('pair matching and batch grouping agree under both policies', () => {
  for (const [a, b] of [['I', 'l'], ['ALICE', 'alice'], ['Straße', 'STRASSE'], ['paypal', 'pаypal'], ['é', 'e\u0301']]) {
    const pair = execute('compare', { a, b });
    assert.equal(execute('batch', { input: `${a}\n${b}` }).group_count > 0, pair.are_confusable);
    assert.equal(execute('batch', { input: `${a}\n${b}`, ignoreCase: true }).group_count > 0, pair.are_confusable_ignore_case);
  }
});

test('all controls survive JSON ABI round trips including quotes and supplementary characters', () => {
  for (let cp = 0; cp < 32; cp++) {
    const input = `x${String.fromCodePoint(cp)}"\\𠀀`;
    const result = execute('inspect', { input });
    assert.equal(result.original, input);
    assert.equal(result.chars.map(char => char.char).join(''), input);
  }
});

test('input limits reject oversized scans and count individual codepoints', () => {
  assert.throws(() => execute('inspect', { input: 'a'.repeat(513) }), /512/);
  assert.throws(() => execute('batch', { input: Array(5001).fill('a').join('\n') }), /5,000/);
  assert.throws(() => execute('batch', { input: 'a'.repeat(200001) }), /200,000/);
  assert.equal(execute('inspect', { input: '𠀀'.repeat(512) }).chars.length, 512);
  assert.throws(() => execute('inspect', { input: null }), /text/);
  assert.throws(() => execute('invalid', {}), /Unknown/);
});

test('empty scans, CRLF, commas, and duplicate entries have stable results', () => {
  assert.equal(execute('batch', { input: ' \n,\r\n ' }).group_count, 0);
  const report = execute('batch', { input: 'paypal\r\nadmin, pаypal,admin' });
  assert.equal(report.total_names, 4);
  assert.deepEqual(report.groups.map(group => group.members), [['paypal', 'pаypal'], ['admin', 'admin']]);
  assert.throws(() => execute('batch', { input: '\u00a0'.repeat(513) }), /512/);
});

test('bidi and multilingual reports expose signals without treating equality as evidence of an attack', () => {
  const bidi = execute('inspect', { input: 'invoice\u202Eexe.pdf' });
  assert.equal(bidi.risk_level, 'Critical');
  assert.ok(bidi.rules_triggered.includes('RULE_BIDI_OVERRIDE_CHARACTER'));
  const japanese = execute('inspect', { input: 'a中あア', permissive: true });
  assert.equal(japanese.restriction_level, 'HighlyRestrictive');
  assert.equal(japanese.profile.valid, true);
  assert.notEqual(japanese.risk_level, 'High');
});

test('Wasm and standalone JS agree on full scripts, supplementary text and option flags', () => {
  for (const input of ['aअ', 'aօ', 'aー', '中文ㄅ', 'paypal', 'a\0', '𠀀'.repeat(512)]) {
    const args = { input, permissive: true };
    assert.deepEqual(execute('inspect', args), run(js, 'inspect', args));
  }
  const mixed = execute('inspect', { input: 'अa' });
  assert.equal(mixed.restriction_level, 'ModeratelyRestrictive');
  assert.equal(mixed.primary_script, 'Devanagari');
  assert.equal(mixed.chars[0].script, 'Devanagari');
  assert.equal(mixed.profile.valid, false);
  assert.equal(execute('inspect', { input: 'aօ' }).risk_level, 'High');
  assert.throws(() => execute('inspect', { input: 'x\ud800' }), /well-formed Unicode/);
  assert.equal(execute('inspect', { input: 'y' }).original, 'y');
});

test('the worker waits for its Wasm download before processing requests', async (t) => {
  const originalFetch = globalThis.fetch;
  const wasmUrl = new URL('../src/generated/moonspoof.wasm', import.meta.url);
  const bytes = await readFile(wasmUrl);
  const messages = [];
  const ready = Promise.withResolvers();
  const response = Promise.withResolvers();
  const worker = {
    postMessage(message) {
      messages.push(message);
      if (message.ready) ready.resolve();
      if (message.startupError) ready.reject(new Error(message.startupError));
    },
  };
  globalThis.self = worker;
  globalThis.fetch = url => {
    assert.equal(url.href, wasmUrl.href);
    return response.promise;
  };
  t.after(() => {
    globalThis.fetch = originalFetch;
    delete globalThis.self;
  });

  await import('../src/engine/worker.mjs');
  assert.deepEqual(messages, []);
  assert.equal(worker.onmessage, undefined);
  response.resolve(new Response(bytes));
  await ready.promise;
  worker.onmessage({ data: { id: 1, operation: 'inspect', args: { input: 'aー' } } });
  assert.equal(messages[1].id, 1);
  assert.equal(messages[1].result.restriction_level, 'HighlyRestrictive');
});
