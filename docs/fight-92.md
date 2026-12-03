# Neo-Fighters v92.1 for the TI-92

- [Calculator group](../groups/fight.92g)
- [Original ZIP](../ticalc.org/fight92.zip) · [ticalc.org listing](https://www.ticalc.org/archives/files/fileinfo/111/11139.html)
- [TI-BASIC source](../source/fight-92) · [On-device readme](../source/fight-92/readme.txt)

## Install and play

1. Download `fight.92g` and transfer the whole group to a TI-92 with compatible link software, or import it into an emulator configured for that model. Keep the imported variables in the `fight` folder.
2. From the Home screen, enter `fight\exe()` and press Enter. Dismiss the title dialog with Enter.
3. Use the arrow keys to close the gap for punches and kicks. Neo is a ranged attack. Successful basic attacks build Neo energy up to nine. Each fighter starts with two life bars of 17 points each. Finishers require the opponent’s final bar to be at exactly one health point.
4. Press Enter to pause and Enter again to resume. Press Esc during play to leave through the game’s cleanup routine.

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
| Recharge (1) | F1 |
| Chain (2) | F2 |
| Zap (3) | F3 |
| Flare (3) | F4 |
| Head Blast (3) | F5 |
| Torch (4) | F6 |
| Sink / Quake (4) | F7 |
| Munch (5) | F8 |

The original ZIP readme gives a different starting vitality. The launch code initializes each bar to 17.

## Group contents

The group holds 17 calculator variables in one folder. Picture dimensions are in pixels.

| Entry | Type | Role |
| --- | --- | --- |
| `fight` | Folder | Calculator folder containing the variables listed below. |
| `bot` | Picture | 239 × 21. Bottom HUD graphic framing both Neo-energy counters. |
| [`delay`](../source/fight-92/delay.tibasic) | Program | Fixed-length busy wait used on missed attacks and during animations. |
| [`exe`](../source/fight-92/exe.tibasic) | Program | Launch program. Owns the match loop, controls, attack handlers, and cleanup. |
| `fbl` | Picture | 16 × 16. Projectile or burst frame used for Neo shots and the Torch finisher. |
| `fc1` | Picture | 16 × 16. Player head sprite. |
| `fc2` | Picture | 16 × 16. CPU head sprite with a diagonal mark. |
| `fst` | Picture | 16 × 16. Horizontal fist or chain segment. The pixels are blank, although the program still recalls it. |
| `lg1` | Picture | 16 × 16. Standing legs in an inverted-V pose. |
| `lg2` | Picture | 16 × 16. Vertical leg frame used during kicks. |
| `lg3` | Picture | 16 × 16. Right-facing diagonal strike frame, used in player kicks and finishers. |
| `lg4` | Picture | 16 × 16. Left-facing diagonal strike frame, used in CPU kicks and its finisher. |
| `nil` | Picture | 16 × 16. Blank tile used with `RplcPic` to erase parts of the graph. |
| [`readme`](../source/fight-92/readme.txt) | Text | On-device instruction sheet with its original wording and key tables. |
| [`rumble`](../source/fight-92/rumble.tibasic) | Program | Five-cycle screen shake made by shifting a saved graph picture. |
| `top` | Picture | 239 × 21. Top HUD graphic with both vitality bars and the YOU and CPU labels. |
| `tr1` | Picture | 16 × 16. Standing torso sprite. The TI-89 picture has a crossbar and the TI-92 picture is a vertical line. |
| `vic` | Picture | 8 × 8. Heart icon marking a round already won. |

## Source walkthrough

The 92 build moves in 16-pixel steps and uses 16 × 16 fighter tiles. Melee range is two tiles apart. `a` and `b` hold the player and CPU positions. `c/d` hold health, `e/f` hold Neo energy, and `g/h` track remaining life bars. `i` holds the latest player key, `j` the CPU roll, and `r` the round number.

### `exe`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–41](../source/fight-92/exe.tibasic#L1-L41) | Startup | Declares local variables, switches to the game folder, configures the full-screen graph, turns off axes, plots, and functions, and clears the drawing. |
| [42–49](../source/fight-92/exe.tibasic#L42-L49) | Match setup | Gives each fighter two life bars, resets the round counter, and displays the title and credits. |
| [50–71](../source/fight-92/exe.tibasic#L50-L71) | Round setup (`θ`) | Increments the round, resets positions, health, and Neo energy, then draws the HUD, both fighters, and any round-win markers. |
| [72–89](../source/fight-92/exe.tibasic#L72-L89) | Player polling (`a`) | Redraws Neo-energy counters, checks both health totals for a knockout, and polls for Punch, Kick, Neo, Pause, or Quit. |
| [90–107](../source/fight-92/exe.tibasic#L90-L107) | Player movement | Erases the current sprite, changes its horizontal position within the arena and separation limits, and redraws it. |
| [108–128](../source/fight-92/exe.tibasic#L108-L128) | Player special moves | Recharge restores one point of health for one Neo energy. The remaining checks dispatch three supers and four finishers after checking the key and energy. Finishers require the CPU to have one point on its final life bar. |
| [129–148](../source/fight-92/exe.tibasic#L129-L148) | CPU movement (`b`) | Rolls `rand(9)`. Results 1 and 2 attempt to move the CPU left or right within the same spacing rules. |
| [149–166](../source/fight-92/exe.tibasic#L149-L166) | CPU decision | Rolls 3–5 select basic attacks, 6 can heal, 7 can use its super, and 8 can finish a nearly defeated player. Other outcomes return to player polling. |
| [167–181](../source/fight-92/exe.tibasic#L167-L181) | CPU punch (`a3`) | Shows the fist at the adjacent tile. A hit requires close range, shakes the graph, removes one health point, and adds one CPU Neo energy up to nine. A miss only delays. |
| [182–198](../source/fight-92/exe.tibasic#L182-L198) | CPU kick (`a4`) | Uses the kick pose and the same close-range hit rule, then restores the standing legs. |
| [199–215](../source/fight-92/exe.tibasic#L199-L215) | CPU Neo (`a5`) | Moves a projectile toward the player, deals one point of damage, and awards Neo energy. |
| [216–235](../source/fight-92/exe.tibasic#L216-L235) | CPU super (`a7`) | Draws and removes expanding circles around the player, restores the sprites, deals three damage for three Neo energy, and returns to the CPU decision label. |
| [236–249](../source/fight-92/exe.tibasic#L236-L249) | CPU finisher (`a8`) | Animates the player disappearing in stages, displays the CPU victory message, and jumps to cleanup. |
| [250–264](../source/fight-92/exe.tibasic#L250-L264) | Player punch (`a11`) | Animates a close-range fist strike, removing one CPU health and building one Neo energy on a hit. |
| [265–281](../source/fight-92/exe.tibasic#L265-L281) | Player kick (`a12`) | Swaps in kick frames, applies the same close-range damage and energy rules, then restores the stance. |
| [282–298](../source/fight-92/exe.tibasic#L282-L298) | Player Neo (`a15`) | Moves a projectile across the arena, removes one CPU health, builds Neo energy, and passes control to the CPU. |
| [299–307](../source/fight-92/exe.tibasic#L299-L307) | Head Blast (`a33`) | Flashes a burst over the CPU head, clears that tile, and ends the match with a player victory. |
| [308–336](../source/fight-92/exe.tibasic#L308-L336) | Chain (`a42`) | Draws chain segments, pulls the CPU closer, plays a short strike sequence, and trades two Neo energy for two damage. |
| [337–358](../source/fight-92/exe.tibasic#L337-L358) | Zap (`a43`) | Draws a chain and repeatedly hides and redraws the CPU. Clears the effect and trades three Neo energy for three damage. |
| [359–378](../source/fight-92/exe.tibasic#L359-L378) | Flare (`aa43`) | Expands and erases rings around the CPU, redraws the CPU, and trades three Neo energy for three damage. |
| [379–391](../source/fight-92/exe.tibasic#L379-L391) | Torch (`a44`) | Sweeps burst sprites across three heights, then displays the player victory message. |
| [392–405](../source/fight-92/exe.tibasic#L392-L405) | Sink / Quake (`aa44`) | Makes the CPU sink one body segment at a time and ends the match. The ZIP calls this Sink and the on-device readme calls it Quake. |
| [406–417](../source/fight-92/exe.tibasic#L406-L417) | Munch (`a45`) | Pulls the opponent’s head toward the player and clears it before declaring victory. |
| [418–430](../source/fight-92/exe.tibasic#L418-L430) | Knockouts (`x`, `y`) | Displays the knockout result. The defeated fighter loses a life bar. If that fighter has a spare, control returns to round setup. |
| [431–437](../source/fight-92/exe.tibasic#L431-L437) | Cleanup (`z`) | Clears the drawing, selects `main`, turns axes back on, applies standard zoom, and selects Home for Split 1 App. |

### `delay`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–5](../source/fight-92/delay.tibasic#L1-L5) | Setup | Declares the local counter `x`. |
| [6–8](../source/fight-92/delay.tibasic#L6-L8) | Busy wait | Runs an empty 25-iteration loop for attack and animation timing. |

### `rumble`

| Lines | Section | Behavior |
| --- | --- | --- |
| [1–8](../source/fight-92/rumble.tibasic#L1-L8) | Capture | Declares local counters and saves the graph as a local picture named `scr`. |
| [9–14](../source/fight-92/rumble.tibasic#L9-L14) | Shake | Runs five cycles, replacing the graph with the saved picture at rows 2 and 0 to shake the screen and then restore its alignment. |
