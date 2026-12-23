// Run from source/ after building the game. Uses the VICE libretro core with Open ROMs.
import assert from 'node:assert/strict';
import { LibretroHost } from 'romdev-core-host';
import { core } from 'romdev-core-vice';

const media = process.argv[2] ?? 'Tidebell.prg';
const model = process.argv[3] ?? 'PAL';
assert.ok(['PAL', 'NTSC'].includes(model));
const host = new LibretroHost();
await host.loadCore(core.jsPath, core.wasmPath);
await host.loadMedia({ platform: 'c64', path: media, coreOptions: { vice_c64_model: 'C64 ' + model } });

function key(buttons, frames) {
  host.setInput({ ports: [buttons, {}] });
  host.stepFrames(frames);
}
const ram = () => host.readMemory('system_ram', 0, 96);
const step = { U: 'up', D: 'down', L: 'left', R: 'right', F: 'b' };
const route = [
  'R5 U !LURD R11 D R18 R6 F150 D2 R5 U2 F140 R4 U L4 D3 L5 U2 L7 L9 D4',
  'R2 D !ULDLR L2 D2 L8 D2 R18 R4 U R3 D R U2 D R6 U3 D3 L10 D L5',
  'L17 U2 R8 U4 U4 U4 U3 F240 U5 U4 F600 U3 !DLURUD',
].join(' ');

key({}, media.endsWith('.d64') ? 3700 : 400);
key({ b: true }, 4);
key({}, 45);
assert.equal(ram()[16], 103, 'Failed to enter Lantern Bay');
let room = ram()[17];
const seen = new Set([room]);
for (const token of route.split(' ')) {
  const cmd = token[0];
  if (cmd === '!') {
    for (const note of token.slice(1)) {
      key({ [step[note]]: true }, 3);
      key({}, 4);
    }
    key({}, 25);
  } else {
    const n = Number(token.slice(1) || 1);
    key({ [step[cmd]]: true, b: true }, cmd === 'F' ? n : 8 * n);
    key({}, 5);
    if (ram()[17] !== room) {
      room = ram()[17];
      seen.add(room);
      key({}, 25);
    }
  }
  assert.notEqual(ram()[44], 1, 'Defeat during ' + token);
}
key({}, 10);
assert.equal(seen.size, 7);
assert.equal(ram()[19], 255, 'Missing quest flags');
assert.equal(ram()[44], 2, 'Victory screen not reached');
console.log(model, media, 'passed all seven rooms and reached victory');
host.dispose();
