import { execute } from './operations.mjs';
import { instantiateEngine } from './wasm.mjs';

async function startEngine() {
  let abi;
  try {
    const response = await fetch(new URL('../generated/moonspoof.wasm', import.meta.url));
    if (!response.ok) throw new Error(`Wasm download failed (HTTP ${response.status}).`);
    abi = await instantiateEngine(await response.arrayBuffer());
  } catch (error) {
    console.error('MoonSpoof Wasm initialization failed', error);
    self.postMessage({ startupError: 'The WebAssembly engine failed to load.' });
    return;
  }

  self.onmessage = ({ data }) => {
    const { id, operation, args } = data;
    const start = performance.now();
    try {
      self.postMessage({ id, result: execute(abi, operation, args), milliseconds: performance.now() - start });
    } catch (error) {
      self.postMessage({ id, error: error.message || 'The engine could not process this input.' });
    }
  };
  self.postMessage({ ready: true });
}

void startEngine();
