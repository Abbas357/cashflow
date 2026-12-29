// Turns the places of a crash report from the web back into the code's own lines, and a kind of
// error such as "minified:a63" back into its name.
//
//   node tool/read_crash.mjs <folder of maps> < the report's error and stack, a line each
//
// The maps are kept for 90 days with the run on GitHub that published the build: Actions, the
// run whose commit is the report's "build", Artifacts, source-maps-<build>. A report from
// Android needs none of this.
import { readFileSync, existsSync } from 'node:fs';
import { SourceMap } from 'node:module';
import { join } from 'node:path';

const folder = process.argv[2];
if (!folder) {
  console.error('Usage: node tool/read_crash.mjs <folder of maps> < stack');
  process.exit(64);
}

const read = (file) => {
  const path = join(folder, `${file}.map`);
  return existsSync(path) ? JSON.parse(readFileSync(path, 'utf8')) : null;
};
const maps = new Map();
const mapOf = (file) => {
  if (!maps.has(file)) {
    const map = read(file);
    maps.set(file, map && new SourceMap(map));
  }
  return maps.get(file);
};

// The browser names a part of the app in WebAssembly by its number and a hash, not by its file.
const part = /^M(\d+)-[0-9a-f]+(?=:wasm-function)/;
const lines = readFileSync(0, 'utf8').split('\n').map((l) => l.trim().replace(part, 'main.dart_module$1.wasm'));

for (const line of lines.filter(Boolean)) {
  const short = /^minified:(\w+)$/.exec(line)?.[1];
  if (short) {
    // dart2js lists them as pairs: the short name, then the number of the long one.
    const map = read('main.dart.js');
    const pairs = map?.x_org_dartlang_dart2js?.minified_names?.global.split(',') ?? [];
    const at = pairs.findIndex((name, i) => i % 2 === 0 && name === short);
    console.log(at < 0 ? `${line}  (no name for it)` : map.names[pairs[at + 1]]);
    continue;
  }
  // A place in WebAssembly is a byte of the file, which its map counts as a column of the first line.
  const script = /^([\w.-]+\.m?js):(\d+):(\d+)$/.exec(line);
  const wasm = /^([\w.-]+\.wasm):wasm-function\[\d+\]:0x([0-9a-f]+)$/.exec(line);
  const at = script ? [script[1], script[2] - 1, script[3] - 1] : wasm ? [wasm[1], 0, parseInt(wasm[2], 16)] : null;
  const found = at && mapOf(at[0])?.findEntry(at[1], at[2]);
  if (!found?.originalSource) {
    console.log(`${line}  (no map for it)`);
    continue;
  }
  const source = found.originalSource.replace(/^(\.\.\/)+|^file:.*?\/(?=lib\/)/, '').replace(/^org-dartlang-sdk:\/+/, 'dart: ');
  console.log(`${source}:${found.originalLine + 1}:${found.originalColumn + 1}  ${found.name ?? ''}`.trimEnd());
}
