export async function instantiateEngine(bytes) {
  const { instance } = await WebAssembly.instantiate(bytes);
  const wasm = instance.exports;

  function write(text, second) {
    for (const character of text) {
      if (!wasm.append_codepoint(second, character.codePointAt(0))) {
        throw new TypeError('Use well-formed Unicode text.');
      }
    }
  }

  function invoke(operation, input, { second, option } = {}) {
    try {
      write(input, false);
      if (second !== undefined) write(second, true);
      const length = operation(option ?? false);
      const chunks = [];
      const chunk = new Uint16Array(Math.min(length, 8192));
      for (let start = 0; start < length; start += chunk.length) {
        const count = Math.min(length - start, chunk.length);
        for (let index = 0; index < count; index++) {
          chunk[index] = wasm.output_code_unit(start + index);
        }
        chunks.push(String.fromCharCode(...chunk.subarray(0, count)));
      }
      return chunks.join('');
    } finally {
      wasm.reset();
    }
  }

  return {
    spoof_compare: (a, b) => invoke(wasm.compare, a, { second: b }),
    spoof_analyze: input => invoke(wasm.analyze, input),
    spoof_validate_profile: (input, option) => invoke(wasm.validate_profile, input, { option }),
    spoof_batch_scan_with_options: (input, option) => invoke(wasm.batch_scan, input, { option }),
  };
}
