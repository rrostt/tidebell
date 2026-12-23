# Tidebell · The Drowned Spire

[Play in your browser](https://imadethis.rrostt.workers.dev/ec5643f4d5f848ada2d2) · [Watch the trailer](media/Tidebell-Trailer.mp4) · [C64 program](Tidebell.prg) · [Disk image](Tidebell.d64) · [Offline player](Tidebell.html)

[![Tidebell title screen with a bell tower silhouetted against the moon](media/Tidebell-01-Title.png)](https://imadethis.rrostt.workers.dev/ec5643f4d5f848ada2d2)

The sea took the road. Play it back.

Tidebell is a seven-room adventure for the Commodore 64. Use your flute to raise bridges, fight your way through the reef and recover the two golden shards that open the bell tower.

## Play

On a C64, mount the disk image as drive 8. Enter `LOAD"TIDEBELL",8,1` and then `RUN` at the READY prompt. In an emulator you can also autostart the PRG.

For offline browser play, download [Tidebell.html](Tidebell.html) and open it locally. It contains the same PRG as the native build. A small interpreter runs the game's machine code and draws the bitmap and sprites. Web Audio approximates the SID sound. The player runs without external ROM files or a network connection.

| Action | Commodore 64 | Browser |
| --- | --- | --- |
| Walk or play a note | Port 2 joystick or WASD | Arrows, WASD or touch pad |
| Start or restart | Fire or Space | Fire, Space or Enter |
| Swing your sword | Hold Fire or Space | Hold Fire or Space |
| Cancel a melody | Fire or Space | Fire or Space |

Step onto a blue music stone and release the controls. Tap the directions shown along the bottom from left to right. Green arrows mark the notes you've played. A missed note restarts the phrase.

| Lantern Bay | Raised bridge |
| --- | --- |
| ![Flute puzzle](media/Tidebell-02-Flute.png) | ![Crossing the bridge](media/Tidebell-03-Bridge.png) |
| **Crab Reef** | **Echo Pool** |
| ![Fighting crabs](media/Tidebell-04-Crab-Reef.png) | ![Inside Echo Pool](media/Tidebell-05-Echo-Pool.png) |

Hearts restore one life point. Each shard restores all five. If you push the crate into a corner, leave the room and return to reset it. After a defeat you can retry the current room.

## Build from source

Use Python 3.10+ and Node.js 18+ for the game build. Run these commands from the repository root in a Python virtual environment.

```sh
cd source
npm install --prefix . --ignore-scripts --no-save dasm@6.0.1
python3 -m pip install py65==1.2.0 d64==1.10
python3 art.py
node build.cjs
python3 disk.py
python3 player.py
python3 test.py
```

The generated files stay in `source/`. The three ready-to-play builds at the repository root are the reference copies. The automated test drives the program through victory, replay, a wrong note and a retry after defeat.

### Inside the game

- [tidebell.asm](source/tidebell.asm) contains the BASIC entry line, 6510 code, SID music, input handling, room logic and encounters. The BASIC stub starts at `$0801` and calls `$080D`.
- [art.py](source/art.py) generates the graphics, type, collision maps and addresses in `assets.inc`. [build.cjs](source/build.cjs) assembles the program with DASM.
- The VIC-II uses bank 1, with the screen at `$4000`, sprites at `$4400` and a multicolour bitmap at `$6000`. The current map is in RAM at `$C000`.
- [disk.py](source/disk.py) packages the PRG and reads it back for verification. [player.py](source/player.py) combines the PRG with [the browser player](source/player.template).

### VICE playthrough tests

After building, run these additional checks from `source/` with Node.js 24. The test scripts contain puzzle solutions.

```sh
npm install --prefix . --ignore-scripts --no-save dasm@6.0.1 romdev-core-host@0.14.3 romdev-core-vice@0.12.4
node vice.mjs Tidebell.prg PAL
node vice.mjs Tidebell.prg NTSC
node vice.mjs Tidebell.d64 PAL
```

All three configurations reached the ending in the VICE x64 libretro core with MEGA65 Open ROMs. The game advances once per display frame, so NTSC runs about 19% faster than the intended PAL speed. Physical C64 hardware remains untested.

## Trailer

[The 39-second teaser](media/Tidebell-Trailer.mp4) combines gameplay captured in a C64 emulator with animated pixel art. Its stereo mix layers percussion, surf and bell sounds over the game's SID theme. The MP4 is 1920 × 1080 at 50 fps.
