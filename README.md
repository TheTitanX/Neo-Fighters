# Neo-Fighters

Neo-Fighters is a single-player TI-BASIC fighting game developed by Michael Brunner in high school and originally distributed under the Titan Entertainment name. Land attacks to build Neo energy, spend it on super moves, and finish the computer opponent with a fatality. This archive brings together Neo-Fighters and Neo-Fighters II for the TI-89 and TI-92.

## Downloads

| Game | Calculator | Version | Calculator group | Original ticalc.org ZIP |
| --- | --- | --- | --- | --- |
| Neo-Fighters | TI-89 | v89.1 | [fight.89g](groups/fight.89g) | [fight89.zip](ticalc.org/fight89.zip) |
| Neo-Fighters | TI-92 | v92.1 | [fight.92g](groups/fight.92g) | [fight92.zip](ticalc.org/fight92.zip) |
| Neo-Fighters II | TI-89 | v89.0 | [fight2.89g](groups/fight2.89g) | [fight289.zip](ticalc.org/fight289.zip) |
| Neo-Fighters II | TI-92 | v92.0 in-game, v92.1 on ticalc.org | [fight2.92g](groups/fight2.92g) | [fight292.zip](ticalc.org/fight292.zip) |

Download the group for your calculator and transfer it with compatible TI link software or import it into a compatible emulator. From the calculator's Home screen, run `fight\exe()` for Neo-Fighters or `fight2\exe()` for Neo-Fighters II. Each original ZIP includes a readme with controls for the corresponding calculator.

## Play guides and source

Each guide covers installation, controls, the contents of the calculator group, and a walkthrough linked to line ranges in every TI-BASIC program.

| Release | Play guide and code walkthrough | TI-BASIC and on-device readme |
| --- | --- | --- |
| Neo-Fighters v89.1 for TI-89 | [TI-89 guide](docs/fight-89.md) | [Source and readme](source/fight-89) |
| Neo-Fighters v92.1 for TI-92 | [TI-92 guide](docs/fight-92.md) | [Source and readme](source/fight-92) |
| Neo-Fighters II v89.0 for TI-89 | [TI-89 guide](docs/fight2-89.md) | [Source and readme](source/fight2-89) |
| Neo-Fighters II v92.0 for TI-92 | [TI-92 guide](docs/fight2-92.md) | [Source and readme](source/fight2-92) |

The source listings were decoded from the tokenized programs inside the original groups. They use UTF-8, one statement per line, and indentation and parentheses to show program structure. The source listings use Michael Brunner in the title-screen credits. Transfer the original group for play. It contains the native programs, picture variables, and the calculator’s text readme.

The decoding was cross-checked against the [GCC4TI expression and instruction tags](https://github.com/debrouxl/gcc4ti/blob/4cb128b04a3776b5889ba700428957d87de80601/trunk/tigcc/include/C/estack.h), [TIEdit’s detokenizer](https://github.com/Jeff-Birt/TIEdit/blob/474eca4bd65d7fffe63d5e9d723080e30ce4e0c6/detokenize.vb), and [libticonv’s TI-9x character table](https://github.com/debrouxl/tilibs/blob/6dba390e7390c4b98ae96287b39a3971c331fbef/libticonv/trunk/src/charset.cc).

## TI-89 assembly proof of concept

This experimental Motorola 68000 port was generated using generative AI (OpenAI ChatGPT) under Michael Brunner’s direction. It includes a grayscale title screen, a sparring arena, and eight animated super moves and finishers.

[Play and build instructions](poc/ti89-assembly/README.md) · [TI-89 program](poc/ti89-assembly/NEOFIGHT.89z) · [Assembly source and build files](poc/ti89-assembly) · [Move animation GIF](poc/ti89-assembly/previews/NEOFIGHT-moves.gif)

## Archive notes

The four groups in `groups/` are from the author's copies. Each is byte-for-byte identical to its counterpart inside the original ZIP from [the author's ticalc.org page](https://www.ticalc.org/archives/files/authors/30/3050.html). The historical ZIPs retain their original contents, including the readmes.

The original Neo-Fighters readmes mention earlier v89.0 and v92.0 versions. The author page lists only the four releases above. The TI-92 Neo-Fighters II ZIP contains a game and readme labeled v92.0, while [its ticalc.org listing](https://www.ticalc.org/archives/files/fileinfo/111/11192.html) says v92.1.

The original releases credit Titan Entertainment Inc., Largo, FL, © 1999 for Neo-Fighters and © 2000 for Neo-Fighters II.
