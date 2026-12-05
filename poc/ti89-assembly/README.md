# Neo-Fighters 68K proof of concept

A native Motorola 68000 sparring prototype for the TI-89, based on Michael Lee Brünner's [Neo-Fighters and Neo-Fighters II](../../README.md). It combines the original's two-life-bar and Neo-energy system with the sequel's four supers and four finishers. The opponent advances, backs away, and uses punches and kicks at close range.

## Generative AI disclosure

This experimental port was generated using generative AI (OpenAI ChatGPT) under Michael Lee Brünner’s direction. The generated material includes the prototype assembly code, build scripts, new graphics, animation preview, and instructions. The original TI-BASIC games were written by Brünner. The prototype bundles the separately credited GCC4TI grayscale driver.

[Download the TI-89 program](NEOFIGHT.89z) · [View the title screen](previews/NEOFIGHT-title.png)

![Animated preview of the eight super moves and finishers](previews/NEOFIGHT-moves.gif)

## Launch

Transfer [NEOFIGHT.89z](NEOFIGHT.89z) to the calculator with compatible TI link software or import it into a TI-89 emulator. Keep it in RAM for this prototype. From Home, enter `main\neofight()` and press Enter. Press Enter again at the title screen.

## Controls

| Input | Move | Neo cost |
| --- | --- | ---: |
| Left or Right | Walk | |
| Left, Left or Right, Right | Dash | |
| 2nd | Punch | |
| Diamond | Kick | |
| Down, Right + 2nd | Neo Fireball | 0 |
| Down, Down + Diamond | Anti-Neo | 3 |
| Left, Right + Diamond | Chain | 6 |
| Up, Down + 2nd | Zap | 6 |
| Left, Down, Right + 2nd | Hyper-Neo | 9 |
| Down, Right, Down, Right + 2nd | Hydra Blast | 0 |
| Down, Up, Down, Up + Diamond | Flare | 0 |
| Left, Right, Left, Right + 2nd | Death Beam | 0 |
| Left, Right, Left + Diamond | Blade | 0 |
| Enter | Pause or resume | |
| Esc | Exit to AMS | |
| F1 | Reset the fight | |
| F2 | Practice finishers | |

Tap each direction in order and hold the final direction with 2nd or Diamond. Release Down between the two taps for Anti-Neo. A dash covers four of the original two-pixel movement steps, limited by the arena edge or the opponent. Holding an arrow walks at three pixels per tick.

Punch and kick require close range. Landing a punch, kick, or fireball earns one Neo, up to nine. Anti-Neo empties the opponent's Neo meter and deals zero damage. Chain deals 15 damage, Zap deals 20, and Hyper-Neo deals 25.

Finishers require the opponent to be on their last life bar with 10 HP or less. F2 sets the opponent to 10 HP on their last bar, gives the player zero Neo, and pauses the opponent AI for practice. Press F2 again before trying another finisher. F1 starts a regular fight.

## Move animation update

- Anti-Neo drains the CPU meter between two rippling bars.
- Chain pulls the opponent into punch range. Damage lands on contact and the opponent recoils past its starting point before settling.
- Zap strikes with a branching lightning bolt.
- Hyper-Neo charges a bright orb, then fires a broad energy wave with a moving core.
- Hydra Blast sends three energy heads into a converging explosion.
- Flare rises from the ground and leaves an ash pile.
- Death Beam fills the arena's height and strips away the sprite two scanlines at a time.
- Blade slices through the torso. The two halves drift apart for about one second, flash twice, and disappear.

The title textures both grayscale planes so each retains the midtones. If the grayscale driver starts but never completes a plane update, the title uses its ordered-dither plane directly. Esc refreshes the AMS idle timer and gives the key time to release before returning to Home.

## Build

The game and input code are in [neofight.s](neofight.s). [moves.s](moves.s) handles animation and scanline rendering. [effects.py](effects.py) generates compact effect cels, and [art.py](art.py) generates the title planes, fighter poses, and font bitmap. The calculator program contains only native assembly and raster data.

On Debian or Ubuntu, install GNU Make, `binutils-m68k-linux-gnu`, Python 3 with Pillow, and the DejaVu core fonts. Run `make` from this directory. Set `CROSS` to use a differently named GNU m68k toolchain. Set `NEOFIGHT_FONT_DIR` if the DejaVu TTF files live outside the default Linux fonts directory.

The title uses the GCC4TI grayscale driver by Thomas Nussbaumer and contributors, with support derived from Julien Muchembled's UniversalOS implementation. The unmodified driver and its license are in `vendor/`. The arena uses monochrome pixel art. The linked code has no relocations, and `make_89z.py` writes the native AMS variable header and checksum. [GCC4TI driver source](https://github.com/debrouxl/gcc4ti/blob/4cb128b04a3776b5889ba700428957d87de80601/trunk/tigcc/archive/gray.s)

## Verification

The calculator file was loaded through the link interface in a full TI-89 AMS emulator. Both HW1 and emulated HW2 advanced the title's grayscale planes and returned to AMS on one Esc press from the title and the arena. Separate 68000 smoke tests exercised the individual move timelines and rendered their animation frames. Michael Lee Brünner also tested this build on his TI-89 running AMS 2.09.
