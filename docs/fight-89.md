# Neo-Fighters v89.1 for the TI-89

- [Calculator group](../groups/fight.89g)
- [Original ZIP](../ticalc.org/fight89.zip) · [ticalc.org listing](https://www.ticalc.org/archives/files/fileinfo/107/10741.html)
- [TI-BASIC source](../source/fight-89) · [On-device readme](../source/fight-89/readme.txt)

## Install and play

1. Download `fight.89g` and transfer the whole group to a TI-89 with compatible link software, or import it into an emulator configured for that model. Keep the imported variables in the `fight` folder.
2. From the Home screen, enter `fight\exe()` and press Enter. Dismiss the title dialog with Enter.
3. Use the arrow keys to close the gap for punches and kicks. Neo is a ranged attack. Successful basic attacks build Neo energy up to nine. Each fighter starts with two life bars of 14 points each. Finishers require the opponent’s final bar to be at exactly one health point.
4. Press Enter to pause and Enter again to resume. Press Esc during play to leave through the game’s cleanup routine.

### Controls

Numbers in parentheses are Neo-energy requirements.

| Move | TI-89 key |
| --- | --- |
| Move left | Left arrow |
| Move right | Right arrow |
| Pause / resume | Enter |
| Quit | Esc |
| Punch | F1 |
| Kick | F2 |
| Neo projectile | F5 |
| Recharge (1) | Home |
| Chain (2) | Mode |
| Zap (3) | Catalog |
| Flare (3) | Backspace |
| Head Blast (3) | X |
| Torch (4) | Y |
| Sink / Quake (4) | Z |
| Munch (5) | T |

The original ZIP lists Clear for Sink. The shipped TI-89 program checks key code 122, the character `z`, also listed as Z in the on-device notes.

## Group contents

The group holds 17 calculator variables in one folder. Picture dimensions are in pixels.

| Entry | Type | Role |
| --- | --- | --- |
| `fight` | Folder | Calculator folder containing the variables listed below. |
| `bot` | Picture | 159 × 20. Bottom HUD graphic framing both Neo-energy counters. |
| [`delay`](../source/fight-89/delay.tibasic) | Program | Fixed-length busy wait used on missed attacks and during animations. |
| [`exe`](../source/fight-89/exe.tibasic) | Program | Launch program. Owns the match loop, controls, attack handlers, and cleanup. |
| `fbl` | Picture | 12 × 12. Projectile or burst frame used for Neo shots and the Torch finisher. |
| `fc1` | Picture | 12 × 12. Player head sprite. |
| `fc2` | Picture | 12 × 12. CPU head sprite with a diagonal mark. |
| `fst` | Picture | 12 × 12. Horizontal fist or chain segment. |
| `lg1` | Picture | 12 × 12. Standing legs in an inverted-V pose. |
| `lg2` | Picture | 12 × 12. Vertical leg frame used during kicks. |
| `lg3` | Picture | 12 × 12. Right-facing diagonal strike frame, used in player kicks and finishers. |
| `lg4` | Picture | 12 × 12. Left-facing diagonal strike frame, used in CPU kicks and its finisher. |
| `nil` | Picture | 12 × 12. Blank tile used with `RplcPic` to erase parts of the graph. |
| [`readme`](../source/fight-89/readme.txt) | Text | On-device instruction sheet with its original wording and key tables. |
| [`rumble`](../source/fight-89/rumble.tibasic) | Program | Five-cycle screen shake made by shifting a saved graph picture. |
| `top` | Picture | 159 × 17. Top HUD graphic with both vitality bars and the YOU and CPU labels. |
| `tr1` | Picture | 12 × 12. Standing torso sprite. The TI-89 picture has a crossbar and the TI-92 picture is a vertical line. |
| `vic` | Picture | 6 × 6. Heart icon marking a round already won. |

## Source walkthrough

The 89 build moves in 12-pixel steps and uses 12 × 12 fighter tiles. Melee range is two tiles apart. `a` and `b` hold the player and CPU positions. `c/d` hold health, `e/f` hold Neo energy, and `g/h` track remaining life bars. `i` holds the latest player key, `j` the CPU roll, and `r` the round number.

### `exe`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–41](../source/fight-89/exe.tibasic#L1-L41) | Startup | Declares local variables, switches to the game folder, configures the full-screen graph, turns off axes, plots, and functions, and clears the drawing. |
| [42–49](../source/fight-89/exe.tibasic#L42-L49) | Match setup | Gives each fighter two life bars, resets the round counter, and displays the title and credits. |
| [50–71](../source/fight-89/exe.tibasic#L50-L71) | Round setup (`θ`) | Increments the round, resets positions, health, and Neo energy, then draws the HUD, both fighters, and any round-win markers. |
| [72–89](../source/fight-89/exe.tibasic#L72-L89) | Player polling (`a`) | Redraws Neo-energy counters, checks both health totals for a knockout, and polls for Punch, Kick, Neo, Pause, or Quit. |
| [90–107](../source/fight-89/exe.tibasic#L90-L107) | Player movement | Erases the current sprite, changes its horizontal position within the arena and separation limits, and redraws it. |
| [108–128](../source/fight-89/exe.tibasic#L108-L128) | Player special moves | Recharge restores one point of health for one Neo energy. The remaining checks dispatch three supers and four finishers after checking the key and energy. Finishers require the CPU to have one point on its final life bar. |
| [129–148](../source/fight-89/exe.tibasic#L129-L148) | CPU movement (`b`) | Rolls `rand(9)`. Results 1 and 2 attempt to move the CPU left or right within the same spacing rules. |
| [149–166](../source/fight-89/exe.tibasic#L149-L166) | CPU decision | Rolls 3–5 select basic attacks, 6 can heal, 7 can use its super, and 8 can finish a nearly defeated player. Other outcomes return to player polling. |
| [167–181](../source/fight-89/exe.tibasic#L167-L181) | CPU punch (`a3`) | Shows the fist at the adjacent tile. A hit requires close range, shakes the graph, removes one health point, and adds one CPU Neo energy up to nine. A miss only delays. |
| [182–198](../source/fight-89/exe.tibasic#L182-L198) | CPU kick (`a4`) | Uses the kick pose and the same close-range hit rule, then restores the standing legs. |
| [199–215](../source/fight-89/exe.tibasic#L199-L215) | CPU Neo (`a5`) | Moves a projectile toward the player, deals one point of damage, and awards Neo energy. |
| [216–235](../source/fight-89/exe.tibasic#L216-L235) | CPU super (`a7`) | Draws and removes expanding circles around the player, restores the sprites, deals three damage for three Neo energy, and returns to the CPU decision label. |
| [236–249](../source/fight-89/exe.tibasic#L236-L249) | CPU finisher (`a8`) | Animates the player disappearing in stages, displays the CPU victory message, and jumps to cleanup. |
| [250–264](../source/fight-89/exe.tibasic#L250-L264) | Player punch (`a11`) | Animates a close-range fist strike, removing one CPU health and building one Neo energy on a hit. |
| [265–281](../source/fight-89/exe.tibasic#L265-L281) | Player kick (`a12`) | Swaps in kick frames, applies the same close-range damage and energy rules, then restores the stance. |
| [282–298](../source/fight-89/exe.tibasic#L282-L298) | Player Neo (`a15`) | Moves a projectile across the arena, removes one CPU health, builds Neo energy, and passes control to the CPU. |
| [299–307](../source/fight-89/exe.tibasic#L299-L307) | Head Blast (`a33`) | Flashes a burst over the CPU head, clears that tile, and ends the match with a player victory. |
| [308–336](../source/fight-89/exe.tibasic#L308-L336) | Chain (`a42`) | Draws chain segments, pulls the CPU closer, plays a short strike sequence, and trades two Neo energy for two damage. |
| [337–358](../source/fight-89/exe.tibasic#L337-L358) | Zap (`a43`) | Draws a chain and repeatedly hides and redraws the CPU. Clears the effect and trades three Neo energy for three damage. |
| [359–378](../source/fight-89/exe.tibasic#L359-L378) | Flare (`aa43`) | Expands and erases rings around the CPU, redraws the CPU, and trades three Neo energy for three damage. |
| [379–391](../source/fight-89/exe.tibasic#L379-L391) | Torch (`a44`) | Sweeps burst sprites across three heights, then displays the player victory message. |
| [392–405](../source/fight-89/exe.tibasic#L392-L405) | Sink / Quake (`aa44`) | Makes the CPU sink one body segment at a time and ends the match. The ZIP calls this Sink and the on-device readme calls it Quake. |
| [406–417](../source/fight-89/exe.tibasic#L406-L417) | Munch (`a45`) | Pulls the opponent’s head toward the player and clears it before declaring victory. |
| [418–430](../source/fight-89/exe.tibasic#L418-L430) | Knockouts (`x`, `y`) | Displays the knockout result. The defeated fighter loses a life bar. If that fighter has a spare, control returns to round setup. |
| [431–437](../source/fight-89/exe.tibasic#L431-L437) | Cleanup (`z`) | Clears the drawing, selects `main`, turns axes back on, applies standard zoom, and selects Home for Split 1 App. |

### `delay`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–5](../source/fight-89/delay.tibasic#L1-L5) | Setup | Declares the local counter `x`. |
| [6–8](../source/fight-89/delay.tibasic#L6-L8) | Busy wait | Runs an empty 25-iteration loop for attack and animation timing. |

### `rumble`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–8](../source/fight-89/rumble.tibasic#L1-L8) | Capture | Declares local counters and saves the graph as a local picture named `scr`. |
| [9–14](../source/fight-89/rumble.tibasic#L9-L14) | Shake | Runs five cycles, replacing the graph with the saved picture at rows 2 and 0 to shake the screen and then restore its alignment. |
