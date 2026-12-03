# Neo-Fighters II v92.0 for the TI-92

- [Calculator group](../groups/fight2.92g)
- [Original ZIP](../ticalc.org/fight292.zip) · [ticalc.org listing](https://www.ticalc.org/archives/files/fileinfo/111/11192.html)
- [TI-BASIC source](../source/fight2-92) · [On-device readme](../source/fight2-92/readme.txt)

## Install and play

1. Download `fight2.92g` and transfer the whole group to a TI-92 with compatible link software, or import it into an emulator configured for that model. Keep the imported variables in the `fight2` folder.
2. From the Home screen, enter `fight2\exe()` and press Enter. Dismiss the title dialog with Enter.
3. Use the arrow keys to close the gap for punches and kicks. Neo is a ranged attack. Successful basic attacks build Neo energy up to nine. Each fighter starts with two life bars of 100 points each. Finishers require the opponent’s final bar to be at ten or fewer health points.
4. Press Enter to pause and Enter again to resume. Press Esc during play to leave through the game’s cleanup routine.

The calculator title and original ZIP readme say v92.0. ticalc.org catalogs this same file as v92.1.

### Controls

Numbers in parentheses are Neo-energy requirements.

| Move | TI-92 key |
| --- | --- |
| Move left | Left arrow |
| Move right | Right arrow |
| Pause / resume | Enter |
| Quit | Esc |
| Punch | Q |
| Kick | W |
| Neo projectile | A |
| Anti-Neo (2) | F1 |
| Chain (2) | F2 |
| Zap (3) | F3 |
| Hyper-Neo (3) | F4 |
| Hydra Blast (3) | F5 |
| Flares (4) | F6 |
| Death Beam (4) | F7 |
| Blade (5) | F8 |

The on-device notes list Anti-Neo at one Neo energy. The program checks for two and deducts two.

## Group contents

The group holds 23 calculator variables in one folder. Picture dimensions are in pixels.

| Entry | Type | Role |
| --- | --- | --- |
| `fight2` | Folder | Calculator folder containing the variables listed below. |
| [`exe`](../source/fight2-92/exe.tibasic) | Program | Launch program. Owns the match loop, controls, attack handlers, and cleanup. |
| [`readme`](../source/fight2-92/readme.txt) | Text | On-device instruction sheet with its original wording and key tables. |
| `za1a` | Picture | 16 × 16. Player head sprite. Used in the standing pose. |
| `za1b` | Picture | 16 × 16. CPU head sprite. Also reused as the falling head in Blade. |
| `zb1` | Picture | 16 × 16. Standing center torso. The TI-89 version has a crossbar and the TI-92 version is a vertical line. |
| `zb2` | Picture | 16 × 16. Horizontal punch, charge, or chain segment. The pixels are blank, although the program still recalls it. |
| `zb3a` | Picture | 16 × 16. Right-facing curved arm frame. Used in the player stance, punches, and defeat effect. |
| `zb3b` | Picture | 16 × 16. Left-facing curved arm frame. Used in the CPU stance, punches, and defeat effect. |
| `zb4a` | Picture | 16 × 16. Right-facing diagonal strike frame used in player kicks and finisher windups. |
| `zb4b` | Picture | 16 × 16. Left-facing diagonal strike frame used in CPU kicks. |
| `zb5a` | Picture | 16 × 16. Right-facing projectile used in player Neo, Hyper-Neo, and finishers. |
| `zb5b` | Picture | 16 × 16. Left-facing projectile used in CPU Neo and Death Beam. |
| `zc1` | Picture | 16 × 16. Standing legs for both fighters. |
| `zc2` | Picture | 16 × 16. Vertical leg frame used during kicks. |
| [`zdelay`](../source/fight2-92/zdelay.tibasic) | Program | Variable-length busy wait for animation timing. |
| [`zdraw`](../source/fight2-92/zdraw.tibasic) | Program | Draws or erases a fighter using component sprites. |
| `zhl` | Picture | 31 × 41. Large Hydra Blast effect picture. Placed at the CPU position after its sprite is cleared. |
| `znl` | Picture | 16 × 16. Blank tile used to erase fighter pieces and projectiles. |
| [`zrumble`](../source/fight2-92/zrumble.tibasic) | Program | Configurable screen shake made by shifting a saved graph picture. |
| `zv` | Picture | 5 × 5. Heart icon marking a round already won. |
| [`zvital`](../source/fight2-92/zvital.tibasic) | Program | Updates one vitality bar using that fighter’s current health and incoming damage. |
| `zz1` | Picture | 239 × 15. Top HUD with both life bars and fighter labels. |
| `zz2` | Picture | 239 × 15. Bottom HUD surrounding both Neo-energy counters. |

## Source walkthrough

The 92 build moves in 16-pixel steps and uses 16 × 16 fighter tiles. Melee range is three tiles apart. `ax/bx` hold the fighter columns, `a1/b1` track remaining life bars, `a2/b2` hold vitality, and `a3/b3` hold Neo energy. `akey/bkey` hold the player key and CPU roll. `rd` holds the round number. `ax`, `bx`, `a2`, and `b2` live in the game folder so the helpers can read them.

### `exe`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–19](../source/fight2-92/exe.tibasic#L1-L19) | Startup | Switches to `fight2`, configures the graph, initializes two life bars per fighter, and displays the title and credits. |
| [20–42](../source/fight2-92/exe.tibasic#L20-L42) | Round setup | Resets positions, vitality, and Neo energy. Restores both HUD pictures, builds both fighters via `zdraw`, draws round-win markers, and animates the round and FIGHT notices. |
| [43–88](../source/fight2-92/exe.tibasic#L43-L88) | Player polling | Updates the two Neo-energy readouts and checks for knockouts. Routes basic attacks, pause, and quit. The arrow branches clear and redraw the fighter around a position update. Anti-Neo spends two Neo energy to zero the CPU counter. The other branches enforce energy and finisher requirements. |
| [89–111](../source/fight2-92/exe.tibasic#L89-L111) | CPU decision | Chooses one of seven outcomes with `rand(7)`. It can move, punch, kick, shoot Neo, or attempt Zap or Death Beam when eligible. If nothing runs it returns to player polling. |
| [112–136](../source/fight2-92/exe.tibasic#L112-L136) | Hydra Blast | Clears the CPU sprite, places the hydra graphic at that position, sends a projectile across the arena, then draws and clears expanding rings before announcing the win. |
| [137–157](../source/fight2-92/exe.tibasic#L137-L157) | Flares | Sweeps a right-facing projectile along the head, torso, and leg rows and plays an extended rumble before announcing the win. |
| [158–176](../source/fight2-92/exe.tibasic#L158-L176) | Player Death Beam | Draws the upper and lower beam edges, repeatedly fills and clears the interior with horizontal pixel lines, then clears the beam and ends the match. |
| [177–197](../source/fight2-92/exe.tibasic#L177-L197) | Blade | Stages the fighters at fixed positions. Captures picture strips, animates them down the screen, replaces part of the CPU sprite with its head, and ends the match. The TI-92 captures its blank strip from another region of the graph. |
| [198–212](../source/fight2-92/exe.tibasic#L198-L212) | Player kick | Shows the kick pose. A close-range hit deals ten damage and earns one Neo energy up to nine. A miss delays. Both paths restore the stance. |
| [213–229](../source/fight2-92/exe.tibasic#L213-L229) | Player Neo | Charges and animates a projectile, deals five damage, and increases player Neo energy up to nine. |
| [230–245](../source/fight2-92/exe.tibasic#L230-L245) | Player punch | Replaces the arm with a punch frame, checks close range, and deals ten damage and awards Neo energy on a hit. Clears the attack frame afterward. |
| [246–270](../source/fight2-92/exe.tibasic#L246-L270) | Chain | Shows a chain across the gap, pulls the CPU in for ten damage, and pushes it back out for five more. Costs two Neo energy. |
| [271–286](../source/fight2-92/exe.tibasic#L271-L286) | Player Zap | Draws a chain and flashes the CPU five times. Applies twenty damage and costs three Neo energy. |
| [287–306](../source/fight2-92/exe.tibasic#L287-L306) | Hyper-Neo | Repeatedly draws and clears a row of projectile tiles. Deals twenty damage, spends three Neo energy, and redraws both fighters. |
| [307–325](../source/fight2-92/exe.tibasic#L307-L325) | CPU Death Beam | Mirrors the beam toward the player. The final erase command names `b` as an endpoint even though the preceding erase commands use zero. It then displays the CPU victory message and branches to cleanup. |
| [326–340](../source/fight2-92/exe.tibasic#L326-L340) | CPU kick | Swaps in kick frames and checks close range. A hit deals ten damage and earns Neo energy. A miss delays. Restores the stance and passes control back. |
| [341–357](../source/fight2-92/exe.tibasic#L341-L357) | CPU Neo | Sends the left-facing projectile toward the player, deals five damage, and earns Neo energy. |
| [358–373](../source/fight2-92/exe.tibasic#L358-L373) | CPU punch | Animates a punch, applies ten damage and gains Neo energy on a close-range hit, then clears the punching frame and restores the stance. |
| [374–389](../source/fight2-92/exe.tibasic#L374-L389) | CPU Zap | Draws the chain toward the player and flashes the player sprite. Deals twenty damage and costs three CPU Neo energy. |
| [390–400](../source/fight2-92/exe.tibasic#L390-L400) | Player knockout | Clears sprite pieces in stages, displays the loss, removes one player life bar, and starts another round if the player still has a bar. |
| [401–410](../source/fight2-92/exe.tibasic#L401-L410) | CPU knockout | Mirrors the defeat effect for the CPU, displays the win, and starts another round if the CPU still has a bar. |
| [411–417](../source/fight2-92/exe.tibasic#L411-L417) | Cleanup | Clears the graph, deletes the four shared vitality and position variables, selects `main`, turns axes on, and selects Home for Split 1 App. |

### `zdelay`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–3](../source/fight2-92/zdelay.tibasic#L1-L3) | Input | Receives `y`, the requested loop count, and declares the local counter `x`. |
| [4–6](../source/fight2-92/zdelay.tibasic#L4-L6) | Busy wait | Runs an empty loop from 1 through `y`. The visible delay depends on calculator or emulator speed. |

### `zdraw`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–4](../source/fight2-92/zdraw.tibasic#L1-L4) | Inputs | `player` selects the fighter and `method` selects draw (1) or erase (0). |
| [5–17](../source/fight2-92/zdraw.tibasic#L5-L17) | Draw branches | Draws the head, torso, facing arm, and standing legs at `ax` or `bx`. The arm offset points toward the other fighter. |
| [18–32](../source/fight2-92/zdraw.tibasic#L18-L32) | Erase branches | Replaces those four tiles with `znl` before movement or defeat effects. |

### `zrumble`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–4](../source/fight2-92/zrumble.tibasic#L1-L4) | Capture | Receives the shake count `z` and saves the current graph as a local picture. |
| [5–10](../source/fight2-92/zrumble.tibasic#L5-L10) | Shake | Recalls the saved picture at rows 2 and 0 once per shake cycle, returning it to its original alignment. |

### `zvital`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–3](../source/fight2-92/zvital.tibasic#L1-L3) | Inputs | Receives a fighter number and damage amount, then declares a local drawing counter. |
| [4–10](../source/fight2-92/zvital.tibasic#L4-L10) | Player vitality | Moves from the current left bar endpoint toward the center and stops at its boundary. Draws vertical strokes spanning rows 3–5. |
| [11–18](../source/fight2-92/zvital.tibasic#L11-L18) | CPU vitality | Mirrors the operation, counting down from the right bar endpoint. The caller updates numeric health after this helper draws the damage. |
