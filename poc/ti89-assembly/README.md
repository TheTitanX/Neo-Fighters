# Neo-Fighters 68K proof of concept

A native Motorola 68000 sparring prototype for the TI-89, based on Michael Lee Brünner's [Neo-Fighters and Neo-Fighters II](../../README.md). It combines the original's two-life-bar and Neo-energy system with the sequel's four supers and four finishers. The dummy never attacks. Some moves pull or knock it out of position.

## Generative AI disclosure

This experimental port was generated using generative AI (OpenAI ChatGPT) under Michael Lee Brünner’s direction. The generated material includes the prototype assembly code, build scripts, new graphics, animation preview, and instructions. The original TI-BASIC games were written by Brünner. The prototype bundles the separately credited GCC4TI grayscale driver.

[Download the TI-89 program](NEOFIGHT.89z) · [View the title screen](previews/NEOFIGHT-title.png)

![Animated preview of the eight super moves and finishers](previews/NEOFIGHT-moves.gif)

## Launch

Transfer [NEOFIGHT.89z](NEOFIGHT.89z) to the calculator with compatible TI link software or import it into a TI-89 emulator. Keep it in RAM for this prototype. From Home, enter `main\neofight()` and press Enter. Press Enter again at the title screen.

## Controls

| Key | Move |
| --- | --- |
| Left / Right | Move |
| 2nd | Punch |
| Diamond | Kick |
| Down, then Right + 2nd | Neo fireball |
| Home | Anti-Neo (2 Neo energy) |
| Mode | Chain (2) |
| Catalog | Zap (3) |
| Backspace | Hyper-Neo (3) |
| X | Hydra Blast (3) |
| Y | Flares (4) |
| Z | Death Beam (4) |
| T | Blade (5) |
| Enter | Pause / resume |
| Esc | Exit to AMS |
| F1 | Reset the sparring session |
| F2 | Set up finisher practice |

Tap Down, then press and hold Right and 2nd together within roughly half a second. If you press 2nd slightly before Right, the game waits briefly to see whether you complete the chord. The letter keys use the TI-89's printed alpha legends directly, so you can press those physical keys without first pressing Alpha.

Punch and kick require close range. Landing a punch, a kick, or a fireball gains one Neo energy, up to nine. The four supers use the same keys as Neo-Fighters II. The four finishers also need the dummy to be on its last bar with ten or fewer HP. F2 gives the player nine Neo energy and puts the dummy at exactly ten HP on its last bar. Press F2 again before trying the next finisher.

## Move animation update

- Anti-Neo drains the CPU meter between two rippling bars.
- Chain pulls the dummy into punch range. Damage lands on contact and the dummy recoils past its starting point before settling.
- Zap strikes with a branching lightning bolt.
- Hyper-Neo charges a bright orb, then fires a broad energy wave with a moving core.
- Hydra Blast sends three energy heads into a converging explosion.
- Flares rise from the ground and leave an ash pile.
- Death Beam fills the arena's height and strips away the sprite two scanlines at a time.
- Blade slices through the torso. The two halves drift apart for about one second, flash twice, and disappear.

The title textures both grayscale planes so each retains the midtones. If the grayscale driver starts but never completes a plane update, the title uses its ordered-dither plane directly. Esc refreshes the AMS idle timer and gives the key time to release before returning to Home.

## Build

The game and input code are in [neofight.s](neofight.s). [moves.s](moves.s) handles animation and scanline rendering. [effects.py](effects.py) generates compact effect cels, and [art.py](art.py) generates the title planes, fighter poses, and font bitmap. The calculator program contains only native assembly and raster data.

On Debian or Ubuntu, install GNU Make, `binutils-m68k-linux-gnu`, Python 3 with Pillow, and the DejaVu core fonts. Run `make` from this directory. Set `CROSS` to use a differently named GNU m68k toolchain. Set `NEOFIGHT_FONT_DIR` if the DejaVu TTF files live outside the default Linux fonts directory.

The title uses the GCC4TI grayscale driver by Thomas Nussbaumer and contributors, with support derived from Julien Muchembled's UniversalOS implementation. The unmodified driver and its license are in `vendor/`. The arena uses monochrome pixel art. The linked code has no relocations, and `make_89z.py` writes the native AMS variable header and checksum. [GCC4TI driver source](https://github.com/debrouxl/gcc4ti/blob/4cb128b04a3776b5889ba700428957d87de80601/trunk/tigcc/archive/gray.s)

## Verification

The calculator file was loaded through the link interface in a full TI-89 AMS emulator. Both HW1 and emulated HW2 advanced the title's grayscale planes and returned to AMS on one Esc press from the title and the arena. Separate 68000 smoke tests exercised the individual move timelines and rendered their animation frames. Michael Lee Brünner also tested this build on his TI-89 running AMS 2.09.
