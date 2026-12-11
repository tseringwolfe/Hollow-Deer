# Hollow Deer #

## Summary ##
Hollow Deer is a 2D dungeon combat platformer inspired by Hollow Knight where you play as a deer traversing down a kleptomaniacal wolf’s dungeon in order to get revenge and retrieve your stolen antlers.

## Project Resources

[Web-playable version of your game.](https://tseringwolfe.itch.io/hollow-deer)   
[Proposal](https://docs.google.com/document/d/1q-i-ENYcR0PPbyV41pyZobtCOpHC2uwHk_ZpziRaCaI/edit?tab=t.0)  
[Press kit](https://duran-suma.github.io/hollow-deer-press-kit/)  
[Trailer](https://github.com/tseringwolfe/Hollow-Deer/releases/download/trailer/Hollow_Deer_Trailer.mp4)  

## Graded release
The graded release is the commit on `main` titled "Graded release".

## Godot version
4.7

## Gameplay Explanation ##

### Controls
  | Action | Keys |
  |---|---|
  | Move | A / D or ← / → |
  | Jump / wall jump | Space |
  | Dash | Shift (one air dash until you land) |
  | Slash | Left-click (aims at the mouse) |
  | Shoot | Right-click |
  | Look up / down | Hold W / S while standing still |
  | Skip tutorial | Hold E |
  | Pause / skip cutscene | Esc |

Once you finish the opening cutscene, there is a tutorial level that shows you how to play the game. You move through the levels, fighting enemies and platforming, in order to reach the boss fight against a big bad wolf who stole your antlers. After completing a level, you stand a trapdoor which transports you to the next level.

In combat, prioritize using your melee and gun to fight. A gun will drop in level 1 at a 25% chance when killing enemies, then ammo drops from enemies as well. 

After defeating the boss, walk over the fallen antlers to begin ending cutscene. After cutscene, game loads you back into title screen.

# External Code, Ideas, and Structure #
- Some ChatGPT and Claude usage was used according to some team members and should be disclosed in each PR (and competency claim) that involved AI usage.
- This repository used [CodeRabbit](https://coderabbit.ai) to perform automated AI-powered code reviews on pull requests.
- Inspiration was taken from Celeste and Hollow Knight for game design and level design ideas but no code was looked up or copied.

# Team Member Contributions

## Nithya Sunku
### Main Role: Level and World Designer
I built the levels and the systems that move the player through them: transitions, encounter rooms, the Wolf arena and the secret burrow.
- [#13](https://github.com/tseringwolfe/Hollow-Deer/pull/13): `SceneManager` autoload plus reusable `LevelTransition` and `EncounterTrigger` components
- [#19](https://github.com/tseringwolfe/Hollow-Deer/pull/19): vertical Level 1 layout and encounters
- [#20](https://github.com/tseringwolfe/Hollow-Deer/pull/20): Level 2 approach and Wolf arena
- [#26](https://github.com/tseringwolfe/Hollow-Deer/pull/26): shaft and plank fixes so both levels can be completed
- [#27](https://github.com/tseringwolfe/Hollow-Deer/pull/27): trap door drop from Level 1 to Level 2
- [#37](https://github.com/tseringwolfe/Hollow-Deer/pull/37): secret burrow maze in Level 1
- [#60](https://github.com/tseringwolfe/Hollow-Deer/pull/60): health potions in each level and the burrow
- [#63](https://github.com/tseringwolfe/Hollow-Deer/pull/63): rising dirt walls replace the red encounter barriers, and each spike pit is labeled
- [#68](https://github.com/tseringwolfe/Hollow-Deer/pull/68): Level 1 parkour pass
- [#79](https://github.com/tseringwolfe/Hollow-Deer/pull/79): Level 2 parkour pass

### Sub-Role: Narrative Design
I storyboarded the opening and ending (N01) and built how cutscenes play in the game.
- [#25](https://github.com/tseringwolfe/Hollow-Deer/pull/25): cutscene player with opening and ending scenes
- [#21](https://github.com/tseringwolfe/Hollow-Deer/pull/21): Wolf defeat antler drop cutscene and pickup
- [#37](https://github.com/tseringwolfe/Hollow-Deer/pull/37): lore signs and the "A secret tunnel...?" thought bubble in the burrow, and Start now plays the opening cutscene
- [#79](https://github.com/tseringwolfe/Hollow-Deer/pull/79): deer text bubbles

### Contributions Outside of Roles
- [#69](https://github.com/tseringwolfe/Hollow-Deer/pull/69), [#80](https://github.com/tseringwolfe/Hollow-Deer/pull/80): tutorial damage no longer carries into Level 1 ([issue #62](https://github.com/tseringwolfe/Hollow-Deer/issues/62))

### Competency Claim: Game Design Reasoning - Mastered

**GitHub Username: nsunku**  
**Relevant Game System(s): Level 1, secret burrow**

#### Claim
I designed Level 1 as a vertical descent with an optional secret maze, and sized every jump from the player's real movement numbers instead of guessing.

#### Technical Approach
Level 1 drops top to bottom in a snake. The deer is going down into the Wolf's lair, so the layout tells the story, and the trap door at the bottom ([#27](https://github.com/tseringwolfe/Hollow-Deer/pull/27)) continues that fall into Level 2. The tutorial already teaches each move, so Level 1 starts at "test" difficulty instead of re-teaching. I took dash-gap widths and wall-jump shaft heights from the constants in `player.gd`, so every gap is possible but tight.

The burrow is optional. Its entrance is a cracked, sparkling wall: visible enough to find but easy to miss. Inside are spike gaps, a dash-only gap, wall-jump shafts, dead-end branches with lore signs, and a shrine with a health potion. It exits one way onto the tile just before the trap door, so finding it is a reward and never a detour backward. Camera zones keep Level 1 off screen while you're inside, so the maze stays disorienting. I rejected a fully hidden entrance, because nobody would find it, and an exit back at the entrance, because that's pure backtracking.

#### Development and Iteration
My first Level 1 ran left to right. The team wanted a vertical drop, so I rebuilt it in [#19](https://github.com/tseringwolfe/Hollow-Deer/pull/19). The first wall-jump shaft had footholds sticking out of the walls, and testing showed the deer bonking its head on them, so I switched to recessed notches and then to one-way wooden step platforms. [#68](https://github.com/tseringwolfe/Hollow-Deer/pull/68) made the level more of a platformer: smaller floating platforms, spike trenches and a dash-required gap. I held back the burrow's reward until the potion system existed, then added it in [#60](https://github.com/tseringwolfe/Hollow-Deer/pull/60).

#### Testing and Evaluation
A test bot that presses real input actions ran through every jump in Level 1 to prove each one can be made, and checked that each spike pit sends the deer back to its respawn point. Limit: the burrow is meant to be found by curious players, and I haven't measured how many players actually find it.

#### Your Contribution
I made the layout decisions, designed the burrow and chose its reward. Claude Code helped build the tilemaps and scripts. I playtested and adjusted.

#### Supporting Evidence
- [#19](https://github.com/tseringwolfe/Hollow-Deer/pull/19), [#68](https://github.com/tseringwolfe/Hollow-Deer/pull/68): Level 1 layout and parkour pass
- [#37](https://github.com/tseringwolfe/Hollow-Deer/pull/37): secret burrow
- [#60](https://github.com/tseringwolfe/Hollow-Deer/pull/60): burrow reward
- [#27](https://github.com/tseringwolfe/Hollow-Deer/pull/27): trap door into Level 2

### Competency Claim: Engine Usage - Mastered

**GitHub Username: nsunku**  
**Relevant Game System(s): SceneManager, level transitions, encounter triggers, camera zones**

#### Claim
I built the scene and level infrastructure the rest of the team builds on, using Godot's autoloads, signals and Area2D components.

#### Technical Approach
`SceneManager` is an autoload, so every scene change goes through one place with one transition. `LevelTransition` and `EncounterTrigger` are reusable Area2D scenes with exported settings, so adding a door or an encounter room means placing a node, not writing code. I rejected calling `get_tree().change_scene` directly in each level, because then nothing else could react to a scene change. Duran's `CheckpointManager` clears the saved checkpoint by listening to `SceneManager`, which only works because every transition goes through it. In the burrow, camera zones keep the camera inside the current maze section, so Level 1 never shows from inside the maze.

#### Development and Iteration
CodeRabbit found two bugs in [#13](https://github.com/tseringwolfe/Hollow-Deer/pull/13): `SceneManager` didn't recover cleanly when a scene change failed, and `LevelTransition` had a race condition. I fixed both. In [#63](https://github.com/tseringwolfe/Hollow-Deer/pull/63), I replaced the red encounter barriers with dirt walls that tween up from the floor when an encounter starts and sink when the room is cleared.

#### Testing and Evaluation
I built test rooms for transitions and encounters, and level tests check the encounter walls and exits. A test bot that presses real input actions ran through both levels to check that each transition fires.

#### Your Contribution
I designed the components and how levels use them. Claude Code helped write them. I tested them in the editor and fixed the review findings.

#### Supporting Evidence
- [#13](https://github.com/tseringwolfe/Hollow-Deer/pull/13): `SceneManager`, `LevelTransition`, `EncounterTrigger`
- [#63](https://github.com/tseringwolfe/Hollow-Deer/pull/63): dirt walls
- [#37](https://github.com/tseringwolfe/Hollow-Deer/pull/37): camera zones
- Duran's [reply on #43](https://github.com/tseringwolfe/Hollow-Deer/pull/43#discussion_r4883378664) citing `SceneManager.change_scene()`

### Competency Claim: Code Standards and Review - Developed

**GitHub Username: nsunku**  
**Relevant Game System(s): level transitions, secret burrow, cutscenes, spike pits**

#### Claim
I used code review to find and fix real bugs in my systems, followed the team's ownership rules when a fix touched someone else's code, and flagged problems that weren't mine to the person who owned them.

#### Technical Approach
Every PR I opened went through CodeRabbit and a teammate's approval, using the team template (Summary, Testing and Dependencies, Outside resources). The Outside resources section is where I disclosed AI help. I followed the conventions doc's rule not to edit scenes or scripts I don't own. When the tutorial was carrying damage into Level 1, the cause was in `player.gd`, which Tsering owns. I fixed it in the tutorial's own script instead ([#69](https://github.com/tseringwolfe/Hollow-Deer/pull/69)), so `player.gd`'s HP behavior stayed the same everywhere else.

#### Development and Iteration
Review findings I fixed:
- [#13](https://github.com/tseringwolfe/Hollow-Deer/pull/13): `SceneManager` error recovery and a `LevelTransition` race condition
- [#25](https://github.com/tseringwolfe/Hollow-Deer/pull/25): the cutscene player handled input in the wrong order
- [#37](https://github.com/tseringwolfe/Hollow-Deer/pull/37): seven findings, including canceling a dash and ending an attack before a burrow transition, the maze camera locking after exit, and the exit firing without a real burrow visit
- [#63](https://github.com/tseringwolfe/Hollow-Deer/pull/63): two adjacent spike pits could set the respawn point at the same time

On [#13](https://github.com/tseringwolfe/Hollow-Deer/pull/13), CodeRabbit flagged the Wolf's bolt aim and the Slime's ledge check. My branch had been built on Gabe's unmerged commits, so that code was his. I sent the two bugs to Gabe instead of changing his scripts in my PR.

#### Testing and Evaluation
After each fix, I re-ran the level tests and the input-driven test bot before pushing. Most of my evidence is about responding to review, not giving it, which is why I'm claiming Developed.

#### Your Contribution
CodeRabbit found the bugs. I decided how to fix each one and where the fix belonged. Claude Code helped write the fixes. I tested and pushed them.

#### Supporting Evidence
- [#13](https://github.com/tseringwolfe/Hollow-Deer/pull/13), [#25](https://github.com/tseringwolfe/Hollow-Deer/pull/25), [#37](https://github.com/tseringwolfe/Hollow-Deer/pull/37), [#63](https://github.com/tseringwolfe/Hollow-Deer/pull/63): review findings fixed
- [#69](https://github.com/tseringwolfe/Hollow-Deer/pull/69): fixing a bug without editing a file I don't own
- [#13](https://github.com/tseringwolfe/Hollow-Deer/pull/13) review: flagging Gabe's bugs to him

### Competency Claim: Versioning and Team Development - Developed

**GitHub Username: nsunku**  
**Relevant Game System(s): Level 1, Level 2, cutscenes, team Git workflow**

#### Claim
I kept my work in small feature branches and PRs so it could merge cleanly alongside five other people working in the same levels.

#### Technical Approach
I opened and merged 14 PRs. Each feature had its own branch named after its task (`nithya/l01`, `l03`, `l04`, `q07`, `n02` and so on), and later each one started fresh from `main`. On Dec 7, I split my level work into separate PRs ([#60](https://github.com/tseringwolfe/Hollow-Deer/pull/60) potions, [#63](https://github.com/tseringwolfe/Hollow-Deer/pull/63) dirt walls, [#68](https://github.com/tseringwolfe/Hollow-Deer/pull/68) Level 1 difficulty, [#69](https://github.com/tseringwolfe/Hollow-Deer/pull/69) tutorial health) instead of one big one, so each could be reviewed and merged on its own. I kept my local Godot MCP tooling files out of every commit, so they never reached the shared repo.

#### Development and Iteration
My first PR ([#13](https://github.com/tseringwolfe/Hollow-Deer/pull/13)) was built on Gabe's unmerged branch, so its diff and review mixed his code with mine. After that, I always branched from `main`.

While [#37](https://github.com/tseringwolfe/Hollow-Deer/pull/37) was open, `main` moved three times as teammates merged the tutorial, title screen, spike pits and mouse-aimed attacks. Each time, I merged `main` into my branch and resolved the conflicts there, not on `main`. Level 1's tilemap is stored as one long data line, so a normal merge would have thrown away one side's tiles. I merged it cell by cell to keep both my burrow and my teammates' spike pits.

When I ([#68](https://github.com/tseringwolfe/Hollow-Deer/pull/68)), Vivian ([#72](https://github.com/tseringwolfe/Hollow-Deer/pull/72), [#77](https://github.com/tseringwolfe/Hollow-Deer/pull/77)) and Tsering ([#73](https://github.com/tseringwolfe/Hollow-Deer/pull/73)) were all changing levels on the same day, we agreed that only one person would work on a level at a time.

#### Testing and Evaluation
Before each push, I re-ran the level tests and compared the results with `main`, so a test that was already failing wasn't blamed on my branch. Weak point: one branch (`l04`) was accidentally started from my unmerged `l03` branch, so the two depended on each other. That's part of why I'm claiming Developed.

#### Your Contribution
I managed my own branches and PRs and coordinated level work with the team. Claude Code helped resolve the [#37](https://github.com/tseringwolfe/Hollow-Deer/pull/37) merge conflicts. I reviewed the results and pushed them through GitHub Desktop.

#### Supporting Evidence
- [#37](https://github.com/tseringwolfe/Hollow-Deer/pull/37): three merges from `main`, with the tilemap merged by hand
- [#60](https://github.com/tseringwolfe/Hollow-Deer/pull/60), [#63](https://github.com/tseringwolfe/Hollow-Deer/pull/63), [#68](https://github.com/tseringwolfe/Hollow-Deer/pull/68), [#69](https://github.com/tseringwolfe/Hollow-Deer/pull/69): small separate PRs
- [#13](https://github.com/tseringwolfe/Hollow-Deer/pull/13): the stacked-branch lesson


## Duran Suma
### Main Role: Technical Producer
My job was keeping the project in one piece and releasable. I set up the folder layout, ownership rules and conventions before most of the game existed, then built debug and release tools for the team and CI that checks every pull request.
- [#7](https://github.com/tseringwolfe/Hollow-Deer/pull/7): repo scaffold with mirrored `scenes/` and `scripts/` folders, per-folder [`.github/CODEOWNERS`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/.github/CODEOWNERS), [`docs/conventions.md`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/docs/conventions.md), the [`assets/CREDITS.md`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/assets/CREDITS.md) template, `build/` in `.gitignore`, and Godot's `untyped_declaration` warning
- [#35](https://github.com/tseringwolfe/Hollow-Deer/pull/35): dev tools. An F1 debug menu ([`debug_menu.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/0cf038c/hollow-deer/scripts/autoload/debug_menu.gd)) with god mode, teleport to any checkpoint, warp to any scene and Wolf phase skip, left out of release exports. Also [`tools/validate.sh`](https://github.com/tseringwolfe/Hollow-Deer/blob/0cf038c/tools/validate.sh) (headless import plus dependency, script and naming checks), [`tools/export.sh`](https://github.com/tseringwolfe/Hollow-Deer/blob/0cf038c/tools/export.sh) (Web and Windows builds) and [`docs/tools.md`](https://github.com/tseringwolfe/Hollow-Deer/blob/0cf038c/docs/tools.md)
- [#85](https://github.com/tseringwolfe/Hollow-Deer/pull/85): GitHub Actions CI ([`ci.yml`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/.github/workflows/ci.yml)) on every PR and every push to `main`. It runs an import check that loads every scene and script, the gdUnit4 tests with one Godot process per suite, and a Web export uploaded as a downloadable build. The first two runs on `main` after it merged passed all three jobs ([48846476175](https://github.com/tseringwolfe/Hollow-Deer/actions/runs/48846476175), [48846898012](https://github.com/tseringwolfe/Hollow-Deer/actions/runs/48846898012))
- [#86](https://github.com/tseringwolfe/Hollow-Deer/pull/86): a throwaway PR that adds a scene pointing at a missing script, to prove CI catches it. Closed without merging

### Sub-Role: Performance Optimization
The game already ran well. I built a live performance overlay and a repeatable stress test to measure it, and the results showed no optimization was needed. I switched from Analytics and Instrumentation to Performance Optimization because our game didn't need a dedicated analytics system, and a repeatable performance benchmark was more useful to the team.
- [#82](https://github.com/tseringwolfe/Hollow-Deer/pull/82): F3 performance overlay ([`perf_overlay.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/scripts/debug/perf_overlay.gd)) showing FPS, average and worst frame time over a rolling 1 s window, physics time, draw calls, and node and object counts. The worst-frame line turns yellow above 16.7 ms and red above 33.3 ms
- [#83](https://github.com/tseringwolfe/Hollow-Deer/pull/83): F4 stress test ([`stress_test.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/scripts/debug/stress_test.gd), `scenes/debug/stress_test.tscn`). It runs five 10 s stages with the real player, slime, rat and Wolf scenes and writes one CSV row per stage. [4080784](https://github.com/tseringwolfe/Hollow-Deer/commit/4080784) added the vsync mode to every row

Results from a clean checkout of `main` (1489d36) on my Windows laptop with the Godot 4.7.2 debug build and default settings (8 slimes and 8 rats, 20 VFX bursts per second, first 2 s of each stage not recorded). 

| Stage | vsync on: avg FPS | vsync on: p95 / p99 / worst | vsync off: avg / p95 / p99 / worst | Draw calls (on / off) |
|---|---|---|---|---|
| baseline | 60.0 | 17.92 / 18.70 / 19.88 | 0.85 / 1.52 / 2.08 / 10.74 | 7.0 / 7.0 |
| enemies | 60.0 | 19.43 / 22.22 / 29.64 | 0.85 / 1.68 / 2.31 / 5.90 | 23.2 / 23.2 |
| wolf_p3 | 60.0 | 18.03 / 18.61 / 19.66 | 1.01 / 1.91 / 2.55 / 7.04 | 12.9 / 9.5 |
| vfx | 60.0 | 17.84 / 18.47 / 19.89 | 0.93 / 1.63 / 2.25 / 7.57 | 21.7 / 21.2 |
| combined | 60.0 | 18.42 / 19.52 / 23.95 | 0.91 / 1.72 / 2.46 / 5.02 | 43.0 / 43.7 |

### Contributions Outside of Roles
- [#14](https://github.com/tseringwolfe/Hollow-Deer/pull/14): wall slide and wall jump in `player.gd`
- [#43](https://github.com/tseringwolfe/Hollow-Deer/pull/43): checkpoints and respawn. A `Checkpoint` component ([`checkpoint.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/scripts/components/checkpoint.gd)), a `CheckpointManager` autoload ([`checkpoint_manager.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/scripts/autoload/checkpoint_manager.gd)), and a Respawn at Checkpoint button on Bhavya's death menu
- Made the game's trailer
- Made the [press kit](https://duran-suma.github.io/hollow-deer-press-kit/) ([source](https://github.com/duran-suma/hollow-deer-press-kit)), with AI helping with the format and layout

### Competency Claim: Versioning and Team Development - Mastered

**GitHub Username: duran-suma**  
**Relevant Game System(s): repository layout, ownership rules, pull request workflow, CI**

#### Claim
I set up the team's Git process at the start so six people could work on separate parts of the game in parallel, and I backed it with CI. I also checked how well the process held up using the repo's own history.

#### Technical Approach
In my [initial plan](https://docs.google.com/document/d/1q-i-ENYcR0PPbyV41pyZobtCOpHC2uwHk_ZpziRaCaI/edit?tab=t.0) I wrote that six people working in shared scenes would mean merge conflicts, especially in the player and level scenes. In [#7](https://github.com/tseringwolfe/Hollow-Deer/pull/7) I gave every scene and script folder one owner in [`CODEOWNERS`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/.github/CODEOWNERS): player and components to Tsering, enemies and bosses to Gabe, levels to Nithya, UI to Bhavya, assets to Vivian, and tools and docs to me. Then I wrote [`docs/conventions.md`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/docs/conventions.md). We had rules to make sure people's work didn't interfere with each other.

The engineering choice was to assign owners by folder and not by file. `scenes/` and `scripts/` mirror each other, so whoever owns a scene also owns its script, and new files get an owner automatically.

[#85](https://github.com/tseringwolfe/Hollow-Deer/pull/85) adds CI so a broken reference or a failing test shows up on the pull request before anyone pulls it. Godot's `--import` never opens scenes or scripts, so a scene pointing at a missing script imports with exit code 0. The import check therefore also loads every file once ([`load_all_resources.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/ffd759e/tools/ci/load_all_resources.gd)) and fails on errors in the log ([`check_godot_log.sh`](https://github.com/tseringwolfe/Hollow-Deer/blob/ffd759e/tools/ci/check_godot_log.sh)).

#### Development and Iteration
- My own features went through feature branches and PRs, and each PR names the shared files it touches. #82 and #83 both say "Shared file touched: `project.godot`" (the autoload and input actions only). When `main` moved under #35, I merged it in and resolved the `export_presets.cfg` conflict by keeping main's Web preset from #75 unchanged and adding the Windows preset after it ([a5a7ed7](https://github.com/tseringwolfe/Hollow-Deer/commit/a5a7ed7)).
- To prove CI catches real breakage, I opened [#86](https://github.com/tseringwolfe/Hollow-Deer/pull/86) with a scene whose script doesn't exist. [CI run 48735982029](https://github.com/tseringwolfe/Hollow-Deer/actions/runs/48735982029) failed in Import check with `res://scenes/ci_demo_broken_ref.tscn:6 - Parse Error: [ext_resource] referenced non-existent resource at: res://scripts/ci_demo_missing.gd.`, and Unit tests and Web export were skipped.
- Tests that already failed on `main` would have made CI red for everyone. I bisected each one to the commit that broke it and listed them in [`known_failing_tests.txt`](https://github.com/tseringwolfe/Hollow-Deer/blob/ffd759e/tools/ci/known_failing_tests.txt), one line per test, to be deleted in the PR that fixes it. CI shows a warning for them on every run.
- #85 moved the Web export path into the repo's ignored `build/web/` folder. Tsering uploads the itch.io build, so the PR description tells Tsering where the files are now and how to download them from any CI run.

#### Testing and Evaluation


- 75 of the 81 PR descriptions use the template's `## Summary` heading.
- Three commits on `main` mention resolving merge conflicts. None of them touched a `.tscn`, which is what the scene ownership rules were for. The conflicts were in shared scripts (`player.gd`, `title_screen.gd`, `cutscene_player.gd`, `tutorial_test.gd`) and, twice, in `CREDITS.md`.
- CI has run on `main` since #85 merged. Its first two runs there passed Import check, Unit tests and Web export ([48846476175](https://github.com/tseringwolfe/Hollow-Deer/actions/runs/48846476175), [48846898012](https://github.com/tseringwolfe/Hollow-Deer/actions/runs/48846898012)).

Shared scripts and the single credits table still conflicted, so next time I'd split credits into one file per owner. The weak point was human review, it took a lot of time manually reviewing Pr's. It slowed down the process a lot, especially when people's schedules didn't line up, so at times we'd have to wait for a review.

#### Your Contribution
I wrote #7 (the ownership map, conventions and folder scaffold), #85 and #86. Claude Code helped with debugging and with making sure CI runs cleanly on GitHub. I checked each run's results and ran the full test suite on `main` myself to find the tests that already failed.

#### Supporting Evidence
- [#7](https://github.com/tseringwolfe/Hollow-Deer/pull/7), [`CODEOWNERS`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/.github/CODEOWNERS), [`docs/conventions.md`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/docs/conventions.md): the ownership and workflow rules
- [#85](https://github.com/tseringwolfe/Hollow-Deer/pull/85) and its passing [CI run 48735947356](https://github.com/tseringwolfe/Hollow-Deer/actions/runs/48735947356): the CI itself
- [#86](https://github.com/tseringwolfe/Hollow-Deer/pull/86) and its failing [CI run 48735982029](https://github.com/tseringwolfe/Hollow-Deer/actions/runs/48735982029): proof that CI catches a broken reference
- [a5a7ed7](https://github.com/tseringwolfe/Hollow-Deer/commit/a5a7ed7): a merge conflict I resolved

### Competency Claim: Debugging and Testing - Mastered

**GitHub Username: duran-suma**  
**Relevant Game System(s): performance overlay, stress test**

#### Claim
I built a repeatable benchmark that measures the game's heaviest situations under the same conditions every run. I used it to show that Hollow Deer doesn't need optimization, and I documented where its limits are.

#### Technical Approach
I built a benchmark because a one-off profiler session measures whatever happened to be on screen during that session, so its numbers can't be compared with the next session's. The stress test fixes the load: the same arena, the same spawn seed (reseeded every stage), the player reset to the same spot, the first 2 s of each stage dropped, and the same five stages in the same order (baseline, enemies, the Wolf in phase 3, VFX, and all of them combined). Every run writes a CSV, so two runs can be compared row by row. 

One engineering choice is where frame time comes from. [`perf_overlay.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/scripts/debug/perf_overlay.gd) `_process()` uses `Time.get_ticks_usec()`, not `delta`. Gabe's hit stop sets `Engine.time_scale` to 0.05, which scales `delta`, so a slow frame during a hit would read 20× faster than it really was. The stress test's stage clock uses the same real frame time.

[`stress_test.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/scripts/debug/stress_test.gd) reports p95, p99 and worst frame (`_percentile()`, nearest rank) along with the average, because a 60 FPS average can hide hitches. It also guards against invalid runs. `_physics_process()` keeps the player alive with Bhavya's public `heal()` and drives Gabe's Wolf to phase 3 through `take_damage()`. A Wolf stage's clock starts only once the Wolf is in phase 3. A row is marked not valid if the Wolf never gets there or the player dies.

#### Development and Iteration
- The Wolf's fight music kept playing into later stages and skewed their numbers, so `_clear_stage()` now stops the music between stages.
- My first runs mixed vsync on and off in the same folder of CSVs, with nothing in the file to tell them apart. With vsync on, the average frame is 16.67 ms in every stage because the game mostly waits for the display, so those rows say little about the game's own cost. [4080784](https://github.com/tseringwolfe/Hollow-Deer/commit/4080784) adds a `vsync` column to every row and to the on-screen "Done" line.

#### Testing and Evaluation
- [`test/perf_overlay_test.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/test/perf_overlay_test.gd) (5 tests) checks that the overlay loads on layer 100, keeps running while paused, toggles with F3, returns numbers from `get_stats()` while hidden, and turns a 50 ms frame red. [`test/stress_test_test.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/test/stress_test_test.gd) runs all five stages at 0.5 s each and checks the CSV header, five rows in order, numeric stats, the Wolf in phase 3, the player alive at the end, and the F4 binding.
- In the results table under Sub-Role, every stage holds 60 FPS with vsync on. The worst single frame was 29.64 ms in the enemies stage, under the 33.3 ms red line, and p99 stayed at or below 22.22 ms. With vsync off, the heaviest stage was `wolf_p3` at 1.01 ms average and 2.55 ms p99, about 6× under the 16.7 ms budget for 60 FPS. The combined stage has about 6× the draw calls of baseline (43.7 vs 7.0) and 5× the nodes (242 vs 48) but costs only 0.06 ms more per frame on average, so I left the code as it was.
- The vsync-off run reported in #83 measured 0.35 ms baseline and 0.54 ms combined on the same laptop. The run in the table gave 0.85 and 0.91. Absolute times moved by more than 2× between sessions, so I only compare stages within one run.
- Limits: I only ran the default load and didn't raise `enemy_count` or `vfx_per_second` to find where frame time crosses 16.7 ms. All numbers are from a Windows debug build, not the web export.

#### Your Contribution
I designed the overlay and the stress test: the stages, what each row records, and the validity checks. Claude Code helped with debugging and making sure the tests didn't create merge conflicts. I ran the tests and the stress test myself and read the results.

#### Supporting Evidence
- [#82](https://github.com/tseringwolfe/Hollow-Deer/pull/82), [`perf_overlay.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/scripts/debug/perf_overlay.gd): real-clock frame timing and warning thresholds
- [#83](https://github.com/tseringwolfe/Hollow-Deer/pull/83), [`stress_test.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/scripts/debug/stress_test.gd): fixed stages, percentiles, validity checks
- [4080784](https://github.com/tseringwolfe/Hollow-Deer/commit/4080784): the fix for mixed vsync runs
- [`perf_overlay_test.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/test/perf_overlay_test.gd), [`stress_test_test.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/test/stress_test_test.gd): automated tests
- The results table under Sub-Role: the measurements

### Competency Claim: Code Standards and Review - Developed

**GitHub Username: duran-suma**  
**Relevant Game System(s): checkpoints, team conventions**

#### Claim
I wrote the team's script standards. I also used specific review feedback to fix two real bugs in my checkpoint system, and I pushed back with evidence when a finding was already handled.

#### Technical Approach
The script rules in [`docs/conventions.md`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/docs/conventions.md) (from #7) are: one controller script per scene, on the root node; a fixed member order (signals, enums, constants, `@export` vars, public vars, private vars, `@onready` vars, `_ready`, then the other methods); `%UniqueName` node references with `assert` on required exports in `_ready`; and snake_case file names, with PascalCase only for `class_name`. #7 also turned on Godot's `untyped_declaration` warning in `project.godot`, so untyped variables show up in the editor.

CodeRabbit's review of [#43](https://github.com/tseringwolfe/Hollow-Deer/pull/43) found two bugs in `checkpoint.gd`:
1. [Major](https://github.com/tseringwolfe/Hollow-Deer/pull/43#discussion_r4815372187): touching checkpoint A, then B, then A again left the save at B, because a set-once `_activated` flag ignored the second entry into A.
2. [Minor](https://github.com/tseringwolfe/Hollow-Deer/pull/43#discussion_r4815372194): after touching A and then B, both kept the active tint, so the tint couldn't show the player where they'd respawn.

[d3b4446](https://github.com/tseringwolfe/Hollow-Deer/commit/d3b4446) fixes both. `_on_body_entered()` now registers the checkpoint on every entry, and `CheckpointManager.set_checkpoint()` returns early if the save is unchanged. Each checkpoint listens to `CheckpointManager.checkpoint_set` (`_on_checkpoint_set()`) and restores its original colors when another checkpoint becomes active. The engineering choice was to drive the tint from the manager's signal instead of each checkpoint's own flag, so the manager's saved scene and name are the only source of truth. That also follows the "signals go up" rule.

#### Development and Iteration
A [third CodeRabbit comment](https://github.com/tseringwolfe/Hollow-Deer/pull/43#discussion_r4819856112) said the saved checkpoint would survive going back to the main menu and starting a new game. I checked, and [replied](https://github.com/tseringwolfe/Hollow-Deer/pull/43#discussion_r4883378664) that `CheckpointManager._on_scene_changed()` already clears it, because every scene change goes through Nithya's `SceneManager.change_scene()`. CodeRabbit agreed. On [#35](https://github.com/tseringwolfe/Hollow-Deer/pull/35), CodeRabbit requested changes four times, and I addressed them in [446f68d](https://github.com/tseringwolfe/Hollow-Deer/commit/446f68d), [797e2e7](https://github.com/tseringwolfe/Hollow-Deer/commit/797e2e7), [bcf5ec5](https://github.com/tseringwolfe/Hollow-Deer/commit/bcf5ec5) and [cbd0937](https://github.com/tseringwolfe/Hollow-Deer/commit/cbd0937).

#### Testing and Evaluation
I tested #43 by hand: the touched checkpoint turns green and stays green, dying in a pit fades back to the saved checkpoint, and walking past an earlier checkpoint without touching it still respawns at the last one touched. The A, then B, then A case from the review isn't on that list, and there's no automated checkpoint test, so that fix was only checked by hand. Most of my evidence here is about using review, not giving it: my reviews of #2, #3 and #6 were short approvals. That's why I'm claiming Developed.

#### Your Contribution
I wrote `checkpoint.gd`, `checkpoint_manager.gd` and the conventions. CodeRabbit found the two bugs and I wrote the fixes.

#### Supporting Evidence
- [d3b4446](https://github.com/tseringwolfe/Hollow-Deer/commit/d3b4446), [`checkpoint.gd`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/scripts/components/checkpoint.gd): the review fixes
- [My reply on #43](https://github.com/tseringwolfe/Hollow-Deer/pull/43#discussion_r4883378664): pushing back on a finding with evidence
- [`docs/conventions.md`](https://github.com/tseringwolfe/Hollow-Deer/blob/main/docs/conventions.md): the script standards

## Tsering Wolfe
### Main Role: Gameplay Systems Programmer
I implemented and refined player gameplay systems, including jump, movement, and mouse aimed melee attacks and their interactions with hit detection, animation timing, bouncing, and dash restoration. I also improved combat feedback and item pickup prompts.
### Sub-Role: Gameplay Testing
I wrote automated tests for player movement and combat, investigated bugs, and added regression tests to prevent recurring failures. I also playtested combat, traversal, and tutorial sequences and used player feedback to guide improvements. I got 7 different people to playtest, and then replaytest after iterating on the game as well.
### Contributions outside of roles.
Beyond gameplay programming and testing, I contributed to team workflow by setting up the github repository, coderabbit ai pr reviewer, and a pull request template. I also worked on level design by simplifying the tutorial’s bounce sequence and adjusting Level 2’s difficulty, adding some platforming inspired by Celeste with wall jumping and avoiding spikes. Additional contributions included creating the title screen, integrating the game logo and opening cutscene music, adding music credits, and configuring the web export.

### Joint Contributions
- The cutscene was a joint effort between Nithya, Vivian, and I. I mostly adjusted positioning of the cutscenes in the game with the flow from title screen into the levels and added royalty free music found online (and credited). 
- Levels were developed jointly with almost all team members, as we tweaked level design when necessary.

### Competency Claim: Debugging and Testing - Mastered

**GitHub Username: tseringwolfe** 

**Relevant Game System(s): Player Movement, mouse-aimed attacks, tutorial interactions**  

#### Claim

I am claiming Mastered in Debugging and Testing for introducing gdunit test plugin, developing automated tests for player movement and combat, investigating failures in both gameplay and the testing setup, and adding regression tests for the problems I addressed.

My work included checking interactions between aiming, hit detection, animation timing, and aerial movement. A significant part of this work was identifying when the test setup no longer represented the actual player scene, which could make its results misleading.

#### Technical Approach

I integrated GdUnit4 and added initial player movement tests. These simulate input and check observable behavior such as movement, jumping, wall clinging, sliding, and wall jumping.
- [movement tests commit](https://github.com/tseringwolfe/Hollow-Deer/commit/59d0601)

For mouse aimed combat, I needed repeatable control over cursor position while retaining the actual movement and collision behavior. Headless testing does not provide a movable operating system cursor, so I used a test player subclass that overrides the mouse position source while inheriting the production player’s gameplay logic.
- [mouse_player.gd](https://github.com/tseringwolfe/Hollow-Deer/blob/2f6d204/hollow-deer/test/support/mouse_player.gd)

The mouse attack tests use controlled target bodies and real physics queries. This lets the tests check whether attacks actually reach valid targets, rather than only checking internal direction variables. For example, they verify that targets outside melee range and bodies on the terrain collision layer do not receive damage.
- [mouse_attack_test.gd](https://github.com/tseringwolfe/Hollow-Deer/blob/2f6d204/hollow-deer/test/mouse_attack_test.gd)

#### Development and Iteration
My initial tests established basic movement behavior. Gabe left some comments on my PR which led me to then strengthening the wall slide test by checking the change in velocity against the expected acceleration over elapsed physics frames. I also positioned the player relative to the wall instead of relying on a fixed world coordinate.
- [address player test feedback](https://github.com/tseringwolfe/Hollow-Deer/commit/ebaf900)
- [PR #17](https://github.com/tseringwolfe/Hollow-Deer/pull/17)

When I introduced mouse aimed attacks, I added coverage for arbitrary aiming angles, immediate direction changes, and interactions with bounce and dash restoration. I also updated existing tests to supply mouse aim explicitly.
- [PR #59](https://github.com/tseringwolfe/Hollow-Deer/pull/59)

Coderabbit AI reviewer found that replacing the player script reset serialized script properties to their defaults. This meant a test could exercise different settings from those configured in the shipped player scene, including whether attacks used animation controlled damage windows.

I changed the helper to preserve and restore those properties and added a regression test covering animation mode, attack damage, attack distance, dash speed, and maximum health. I also adjusted affected tests to account for the scene’s animation windup. In the bounce test, I replaced a fixed delay with a bounded wait for damage to occur before checking the resulting movement.
- [commit for adding regression test](https://github.com/tseringwolfe/Hollow-Deer/commit/2f6d204)

#### Testing and Evaluation
The automated coverage checks several important boundaries:
- Hitbox direction and distance across multiple angles and cursor distances.
- A cursor directly at the attack origin preserving the previous direction.
- Aiming after changing the player’s position and scale.
- A short attack still hitting after an immediate aim change.
- An active swing being unable to damage an additional target after its first hit.
- Downward diagonal hits restoring the air dash only within the qualifying cone.
- Grounded downward attacks dealing damage without triggering a bounce.
- The test helper preserving the player scene’s configured properties.

[player_test.gd](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/test/player_test.gd)

These tests provide repeatable evidence about combat rules and their interaction with physics. They do not establish whether aiming feels intuitive or whether a platforming section has appropriate difficulty; those questions required playtesting. Some tests also control animation windows manually to isolate collision behavior, so they complement tests that exercise the configured player animation.

### Your Contribution

Be clear about what work was yours, particularly when working
on a system with other members of your team.

Identify any significant use of existing code, engine
functionality, third-party libraries, tutorials, or generative
AI. What did you make use of and what did you have to figure
out or implement yourself?

#### Supporting Evidence
I integrated GdUnit4, added the initial player movement tests, implemented the mouse aiming test helper and attack tests, and made the test setup and timing corrections described above.

GdUnit4 is a third-party framework; I used its assertions and scene runner alongside Godot’s physics and scene functionality. Teammates contributed player features and additional test suites. My claim concerns the specific testing and debugging contributions linked here.

Generative AI assistance: I used ChatGPT in order to help me set up the unit testing within the repository, specifically how to properly get the plugin set up. I also referred to previous exercises for more context.

- [Player attack implementation and tests](https://github.com/tseringwolfe/Hollow-Deer/commit/3e33699): Extends testing from movement into melee behavior.
- [Mouse aiming test helper](https://github.com/tseringwolfe/Hollow-Deer/blob/2f6d204/hollow-deer/test/support/mouse_aim.gd): Supplies controlled aim while preserving scene configuration.
- [Mouse attack regression suite](https://github.com/tseringwolfe/Hollow-Deer/blob/2f6d204/hollow-deer/test/mouse_attack_test.gd): Documents expected behavior and edge cases as executable assertions.

### Competency Claim: Versioning and Team Development - Developed

**GitHub Username: tseringwolfe** 

**Relevant Game System(s): Repository workflow, pull requests, and integration of gameplay, scenes, and assets.**  

#### Claim
I am claiming Developed in Versioning and Team Development for establishing parts of our team’s repository workflow and integrating changes developed concurrently by multiple teammates.

My contributions included setting up pull request documentation and code ownership, developing features on branches, and resolving conflicts while preserving work from both my branch and the shared main branch.

#### Technical Approach
Our team worked on interconnected scenes and scripts, so separate features could affect the same files. For example, level geometry and background art could change simultaneously, while title screen changes depended on the evolving tutorial and scene transition flow.

I added a pull request template and set up main branch protections in the repository:
- [pr-template.md](https://github.com/tseringwolfe/Hollow-Deer/blob/main/.github/pull_request_template.md)

I used feature branches and pull requests to keep related changes together and provide a record of their integration. When branches overlapped, the goal was to preserve the intended behavior of both contributions, including their scene resources and dependencies.

I also added in Coderabbit AI Reviewer to try and speed up our process, but still make sure the code pushed from our developers wasn't buggy.

#### Development and Iteration
One integration problem occurred while I was changing the title screen to launch the opening cutscene. Meanwhile, main had received audio and tutorial changes. I resolved conflicts while integrating those changes, allowing my scene flow changes to coexist with the updated project.
- [merge conflicts tutorial commit](https://github.com/tseringwolfe/Hollow-Deer/commit/2d7b8d8)

Another example involved my Level 2 platforming adjustments and a teammate’s parallax backgrounds. I merged main into my platforming branch while preserving the backgrounds on my local device then pushed that merge into github. These changes affected shared scene files, so keeping only one version would have discarded part of the team’s work.
- [merge conflicts background commit](https://github.com/tseringwolfe/Hollow-Deer/commit/2676c6e)

These integrations required considering what each branch contributed and how the combined scene should behave.

#### Testing and Evaluation
The merge history records how work from separate branches was brought together. The Level 2 integration pull request provides a concrete example of combining gameplay adjustments with a teammate’s visual changes.

Integration verification: After those merges, I always pulled from main and playtested in those specific scenes that were effected, making sure the behavior stayed as intended for our game. As far as I am aware from other playtesting and people's input, there have been no big issues or odd behaviors due to bad merge conflicts being resolved incorrectly. 

#### Your Contribution
I introduced the PR template, made the linked CODEOWNERS updates, developed my features on branches, and performed the integrations described above. My teammates created the audio, tutorial, and background contributions being integrated; I am claiming credit for coordinating their integration with my changes.

I used Git and GitHub’s existing branching, pull request, and ownership features.

#### Supporting Evidence
- [Title screen and cutscene pull request](https://github.com/tseringwolfe/Hollow-Deer/pull/52): Records the feature branch and its integration into the evolving project.
- [Level 2 platforming pull request](https://github.com/tseringwolfe/Hollow-Deer/pull/73): Shows a gameplay change incorporating concurrent background work.
- [Parallax preservation merge](https://github.com/tseringwolfe/Hollow-Deer/commit/2676c6e): Demonstrates preserving contributions from both branches.

### Competency Claim: Systems Interrelations - Developed

**GitHub Username: tseringwolfe** 

**Relevant Game System(s): Player aiming, melee hit detection, animation, visual effects, aerial movement, and tutorial interactions.**  

#### Claim
I am claiming Developed in System Interrelations for adapting mouse aimed melee combat to work with the game’s existing animation, collision, movement, and tutorial systems.

The change required more than rotating an attack toward the cursor. I needed to account for how arbitrary attack directions affected damage detection, visual feedback, downward bouncing, recoil, and air dash restoration.

#### Technical Approach
Our combat and traversal systems share behavior where a successful downward attack can bounce the player and restore an air dash. Changing attacks from discrete directions to continuous mouse aiming therefore affected how players move through the game.

In my mouse aimed attack implementation, I coordinated several related behaviors:
- Aiming and collision: The hitbox’s position and rotation follow the attack direction. Shape queries use its current global transform and collision mask.
- Collision and attack lifecycle: The hitbox checks for damage only during the active window and prevents additional hits after the swing has already connected.
- Combat and movement: Airborne hits qualify for a bounce when the normalized attack direction has a downward component greater than 0.7. Grounded attacks do not trigger that bounce. Sideways recoil also uses the continuous aim direction.
- Visual feedback and collision: The slash effect is parented to the hitbox so its position and rotation follow the attack.

[mouse aiming attacks PR#59](https://github.com/tseringwolfe/Hollow-Deer/pull/59)

These changes preserve the relationship between where the player aims, what the attack hits, and the movement response produced by a successful hit.

#### Development and Iteration
In my initial melee implementation, I connected the player’s attack to a dedicated hitbox and removed temporary proximity based attack handling from the level scripts. This moved normal melee behavior into the player and its component instead of maintaining separate attack logic in each level.
- [implementing attack through command pattern](https://github.com/tseringwolfe/Hollow-Deer/commit/3e33699)

When I later introduced mouse aiming, the existing downward bounce condition relied on an exact downward direction. Continuous aiming required adapting that condition to accept a downward cone. I also updated the slash effect to follow the moving hitbox and changed hit detection to query its current transformed shape.
<img width="924" height="378" alt="Screenshot 2026-12-11 at 11 32 05 AM" src="https://github.com/user-attachments/assets/bfab63f8-c838-4b6c-9344-e5160abee572" />

- [player.gd](https://github.com/tseringwolfe/Hollow-Deer/blob/main/hollow-deer/scripts/player.gd)

The change affected existing movement and tutorial tests as well. I updated their aiming setup so they continued exercising the intended attacks under the new input system.

#### Testing and Evaluation
The [mouse attacks suite](https://github.com/tseringwolfe/Hollow-Deer/blob/2f6d204/hollow-deer/test/mouse_attack_test.gd) checks the boundaries between these systems:
- Hitbox direction remains correct after changing the player’s position and scale.
- The slash effect follows the hitbox’s position and rotation.
- Changing aim during a swing does not grant another hit after the first target.
- Qualifying downward diagonal hits bounce the airborne player and restore the air dash.
- Grounded downward hits deal damage without bouncing.
- Keyboard look actions do not override mouse aiming.

Playtesting found that although some players are used to aiming with the mouse and hitting, others don't find the mouse aiming as intuitive, so this would probably need more iteration in the future to see what most players prefer for attacking. 

#### Your Contribution
I implemented the initial melee integration and the linked mouse aiming changes, including the transformed hit detection, slash attachment, directional bounce and recoil adaptations, and associated test updates.

I built on movement, animation, effects, and tutorial systems developed with teammates. 

I used Godot’s existing scene hierarchy, coordinate transforms, physics queries, and signals.

#### Supporting Evidence
- [Initial player attack integration](https://github.com/tseringwolfe/Hollow-Deer/commit/3e33699): Connects player combat to the hitbox and removes temporary level attack handling.
- [Mouse aiming integration](https://github.com/tseringwolfe/Hollow-Deer/commit/afe607a): Shows coordinated changes across collision, effects, movement responses, and tests.
- [Mouse aimed attacks pull request](https://github.com/tseringwolfe/Hollow-Deer/pull/59): Collects the feature’s development and integration history.

### Competency Claim: Evaluation and Iteration - Mastered

**GitHub Username: tseringwolfe** 

**Relevant Game System(s): Tutorial, enemy and boss combat, and health/ammo pickup feedback.**  

#### Claim
I am claiming Mastered in Evaluation and Iteration for using repeated playtesting to identify problems with learning, combat readability, and item feedback, then revising those systems and evaluating the changes.

I used both my own observations and feedback from friends and other playtesters. My revisions addressed situations where functioning mechanics were still difficult to understand or use.

#### Technical Approach
I evaluated whether players understood what the game was communicating, rather than only checking whether its mechanics executed correctly. The problems included players struggling with the tutorial’s crystal bounce sequence, unclear enemy attack feedback, and pickups appearing unresponsive when the player’s health or ammo was full.

I used targeted revisions to address these different causes:
- Simplifying the tutorial geometry when a sequence demanded too much precision.
- Aligning the wolf’s swipe animation and effects with its damage window.
- Adjusting enemy color feedback and melee hitbox dimensions.
- Adding messages explaining why a pickup could not be collected.

The team’s [playtesting notes](https://github.com/tseringwolfe/Hollow-Deer/blob/main/docs/player_feedback.md) provide additional context, including confusion about enemy colors, boss hitboxes, and the bounce mechanic. 

#### Development and Iteration
In the original bounce tutorial, players had to cross and bounce on three crystals. Friends reported that this was too difficult for someone learning the game. I also observed all of my friends struggle to get past that level. As a result, I replaced the outer crystals with platforms and raised the remaining crystal, giving players places to recover between attempts. I got this idea from watching the game juice videos on Celeste and how important having spaces for "safety" are for the player to slightly recover. Afterward, my friend reported that the revised version was better.
- [revise tutorial bounce pr](https://github.com/tseringwolfe/Hollow-Deer/pull/64)

Later feedback showed that bouncing remained confusing for some players. This indicates that simplifying the physical challenge did not fully resolve the instructional problem. More work could be done here.

I also observed players trying to collect health and ammunition while already full. They asked what the objects were because the failed collection gave them little explanation. I added “Health is full” and “Ammo is full” prompts. On another playtest, users found the interaction a bit more intuitive.
- [health ammo full](https://github.com/tseringwolfe/Hollow-Deer/pull/90)

For combat, I revised the wolf and regular enemies in response to playtester feedback. I synchronized the wolf’s swipe animation and slash effect with its active attack, narrowed its melee hitbox, removed the slime and rat windup tint, and made their damage response flash red. I also adjusted terrain clearance for slime movement and collision behavior so bullets could pass through one-way platforms while retaining wall collisions. These were all in response to players feedback after playtesting.
- [improve enemy combat PR](https://github.com/tseringwolfe/Hollow-Deer/pull/91)

#### Testing and Evaluation
The clearest documented follow-up results were:
- A friend (Saavi) preferred the revised bounce tutorial.
- Users (Kate) found the pickup behavior more intuitive after the explanatory prompts.
- I playtested the combat revisions and verified that the Level 2 spike pit removed health after correcting its damage setting.

Although some players found the combat with enemies like slimes and boss a bit easier to read, there are still some complaints / issues. In some cases it is still unclear if the wolf is interacting with you physically on the screen but you still take damage. An updated animation might be able to fix this later on. The slimes and rats also should turn red when damaged, but this doesn't always occur for some reason, confusing some players.

These were qualitative playtests, not a controlled study. Positive comments support the changes, but do not establish that every player’s experience improved. The continuing bounce confusion also showed why repeated evaluation mattered.

#### Your Contribution
I implemented the tutorial geometry revision, pickup prompts, combat readability adjustments, and spike damage correction described above. I conducted the playtesting documented in my PRs and used feedback gathered by teammates.

Gabe developed the original enemy and boss systems, and other teammates contributed animations, tutorial content, and feedback documentation. My claim concerns evaluating and revising those existing systems.

#### Supporting Evidence
- [PR #64: Bounce tutorial revision](https://github.com/tseringwolfe/Hollow-Deer/pull/64): Records the initial feedback, adjustment, and follow-up response.
- [PR #90: Pickup feedback](https://github.com/tseringwolfe/Hollow-Deer/pull/90): Documents observed confusion and improved understanding after revision.
- [PR #91: Combat readability](https://github.com/tseringwolfe/Hollow-Deer/pull/91): Connects playtester feedback to changes across combat presentation and collision.

### Competency Claim: Game Design Reasoning - Mastered

**GitHub Username: tseringwolfe** 

**Relevant Game System(s): Tutorial progression, Level 2 platforming and encounter placement, and combat feedback.**  

#### Claim
I am claiming Mastered in Game Design Reasoning for making and evaluating decisions about how Hollow Deer teaches movement, introduces challenge, and communicates combat.

My work balanced opportunities to learn and recover against the difficulty of executing movement and responding to enemies. I adjusted tutorial geometry, Level 2 hazards and enemy placement, and combat presentation to support those goals.

#### Technical Approach
The tutorial and later levels serve different purposes. The tutorial needs to let players learn a mechanic, while later sections can ask them to apply it under pressure.

In the bounce tutorial revision, I retained the bounce mechanic but replaced two crystals with platforms. This reduced the need to perform several unfamiliar actions consecutively and provided safe places to regain composure. The tradeoff was a less demanding sequence, while preserving an opportunity to practice bouncing.
- [bounce tutorial PR](https://github.com/tseringwolfe/Hollow-Deer/pull/64)

For Level 2, I introduced wall jumping and a spike pit to give the approach more platforming challenge. I also moved the starting slime farther from the spawn point to provide initial safety and added another health potion before the boss. This again came from watching the game juice videos about Celeste from class for participation. The Celeste developer discussed the idea of safety from rock climbing and how that can transfer over to this platformer. It should feel challenging or frustrating while still providing areas of relief or break for the player.

I wanted the challenge to come from navigating obstacles and encounters after players had a chance to orient themselves. The potion provided an opportunity to recover before the boss, although it could also reduce the consequences of earlier mistakes.

- before this section had no spikes and the player just jumped down and then back up again, not providing any sort of interesting interaction
- afterward i drew the section to look more like this:
<img width="358" height="438" alt="Screenshot 2026-12-11 at 11 54 46 AM" src="https://github.com/user-attachments/assets/80d08ba0-9906-4438-98cc-e243a874bd6c" />

#### Development and Iteration
Playtesting showed that the original tutorial bounce sequence was too demanding for new players. Instead of removing bouncing, I changed the surrounding geometry so the mechanic could be practiced with more recovery space. This still needs more work as many players still find it quite difficult.

Level 2 involved a different decision. I added a wall jump and spike section to make traversal more involved. Moving the slime away from spawn supported this by separating the player’s arrival from immediate enemy pressure. I later corrected the spike pit’s damage setting, so falling into the hazard had the intended health consequence, because originally I forgot to add the damage and players could fall over and over without any consequence. 
- [adjusting level 2 platforming PR](https://github.com/tseringwolfe/Hollow-Deer/pull/73)
- [spike damage PR](https://github.com/tseringwolfe/Hollow-Deer/pull/92)

I also addressed combat readability. In the wolf revision, I held the swipe’s preparation pose during windup and played the strike animation and slash effect during the active interval. I narrowed the melee hitbox and moved it closer to the wolf.

These changes were intended to make the visible attack a more useful guide to danger. A narrower hitbox also changes difficulty, so the decision involved balancing clearer apparent reach against the boss’s ability to threaten the player.
- [wolf revision PR](https://github.com/tseringwolfe/Hollow-Deer/pull/91)

The adjusted wolf change still needs more playtesting and iteration.

#### Testing and Evaluation
My friend preferred the simplified bounce section, and I playtested the Level 2 adjustments. I also verified that falling into its spike pit caused damage.

Design evaluation: My personal thoughts after adding the spike and wall jumping section were that it added the intended challenge for the player and a more exciting game interaction. There are two ways I think the player would be able to pass this level, either through wall jumping or by dropping toward the pit then dashing and clinging to the other side. As I watched players playtest I enjoyed seeing people find their two ways around it and that there was no other way to "break" through or cheat the path. 

#### Your Contribution
I designed and implemented the linked tutorial geometry changes, Level 2 difficulty adjustments, spawn slime repositioning, additional potion placement, and combat readability revisions.

I built on teammates’ movement mechanics, level layouts, enemy behavior, and artwork. Later Level 2 parkour additions and Vivian’s tutorial wording revisions were separate contributions.

#### Supporting Evidence
- [PR #73: Level 2 difficulty adjustments](https://github.com/tseringwolfe/Hollow-Deer/pull/73): Documents platforming, spawn safety, and recovery placement.
- [PR #64: Tutorial difficulty adjustment](https://github.com/tseringwolfe/Hollow-Deer/pull/64): Shows a decision to preserve a mechanic while reducing consecutive execution demands.
- [Combat revision commit](https://github.com/tseringwolfe/Hollow-Deer/commit/bfd2378): Shows the animation timing and hitbox changes behind the combat readability decision.


## Vivian Truong
### Main Role: Technical Artist  
As a technical artist, my role was to bridge the gap between the code of the game and its visuals. While other members of my team set up core aspects of the game through code, I worked mostly on the visual aspect of the game, including: 
- Finding free assets, creating assets, and animating
  - [#15](https://github.com/tseringwolfe/Hollow-Deer/pull/15): Uploaded tileset
  - [#58](https://github.com/tseringwolfe/Hollow-Deer/pull/58): Created player spritesheet and added animations
  - [#15](https://github.com/tseringwolfe/Hollow-Deer/pull/15), [#23](https://github.com/tseringwolfe/Hollow-Deer/pull/23): Created slime spritesheet and connected slime animations
  - [#53](https://github.com/tseringwolfe/Hollow-Deer/pull/53):Created rat spritesheet and connected rat animations
  - [#56](https://github.com/tseringwolfe/Hollow-Deer/pull/56): Created wolf spritesheet and connected wolf animations
  - [#61](https://github.com/tseringwolfe/Hollow-Deer/pull/61): Illustrated cutscene art
- Setting up tilesets and re-tiling levels
  - [#72](https://github.com/tseringwolfe/Hollow-Deer/pull/72): Configured parallax background
  - [#77](https://github.com/tseringwolfe/Hollow-Deer/pull/77): Set up tilemap with collisions and completely re-tiled all levels, including the tutorial
- Creating and organizing VFX effects
  - [#18](https://github.com/tseringwolfe/Hollow-Deer/pull/18): Set up VFXManager for organization of VFX effects
  - [#18](https://github.com/tseringwolfe/Hollow-Deer/pull/18), [#24](https://github.com/tseringwolfe/Hollow-Deer/pull/24): Created dash smoke animation
  - [#42](https://github.com/tseringwolfe/Hollow-Deer/pull/42): Created particle effects for landing, wall jump, death
 
### Sub-Role: Player Onboarding and Tutorial Design
As part of this role, I sought to understand which parts of the game were most confusing for new players in order to adjust the tutorial to their needs.
- [#78](https://github.com/tseringwolfe/Hollow-Deer/pull/78): Gathered player feedback, including major points of confusion in the game
- [#88](https://github.com/tseringwolfe/Hollow-Deer/pull/88): Adjusted tutorial instructions based on feedback; Added additional tutorial instructions and tutorial area for "panning screen" feature, which was not previously introduced.

### Contributions Outside of Roles
- [#87](https://github.com/tseringwolfe/Hollow-Deer/pull/87): Adjusted level design by preventing bypassing encounter-based barriers

### Joint Contributions
Since my role affected all parts of the game, many of my contributions were developed alongside or were dependent on other roles. Some examples are listed below:
- The cutscene was a joint effort between Nithya, Tsering, and I. Nithya set up the cutscene in the Scene and Filesystem, Tsering adjusted its position in the game and added music, and I created the illustrations for it.
- All enemies were developed jointly with Gabe, as he created the scripts for their actions and used placeholders while I developed their assets. Furthermore, we had to be communicative about which animations were needed so that he could code them in, and I could illustrate or find assets for them.
- Levels were developed jointly with almost all team members, as we tweaked level design when necessary. Furthermore, I used the existing level designs of other members as a general guide for re-tiling the levels.

### Competency Claim: Versioning and Team Development - Developed

**GitHub Username: vivtruon**  
**Relevant Game System(s): Game Development, Level Design**

#### Claim

I am claiming to have developed the Versioning and Team Development competency. Throughout this project, I was able to effectively use Git to work alongside my team to develop this game and prevent merge conflicts on my end. I was also communicative about my work throughout this process.

#### Technical Approach

I used Git extensively throughout the development process, having made 18 pull requests, with 16 of them merged into `main`. I also opened one [issue](https://github.com/tseringwolfe/Hollow-Deer/issues/76), though it was ultimately not resolved. However, it is still valuable for keeping track of the issue for possible future updates of the game.

Merging required review from a teammate, but we also used CodeRabbit's AI to help us review PRs. I always carefully reviewed any requested changes to make sure they made sense in context with my code or design, and responded promptly to these requests.

#### Development and Iteration

An example of using communication and Git to prevent merge conflicts can be seen in PRs:
- [#68](https://github.com/tseringwolfe/Hollow-Deer/pull/68): Adding difficulty to Level 1, by Nithya
- [#72](https://github.com/tseringwolfe/Hollow-Deer/pull/72): Adding a parallax background, by me
- [#73](https://github.com/tseringwolfe/Hollow-Deer/pull/73): Adjusting the difficulty of level 2, by Tsering
- [#77](https://github.com/tseringwolfe/Hollow-Deer/pull/77): Adjusting the tilemap of all levels, by me

The first three were all added in one day, and we were all planning to work on the same parts of the code, namely, the levels. To prevent merge conflicts, we communicated about which parts we were working on so that only one person was working on a level at a time. Since my edits (the parallax background and tilemap editing) affected all levels in the game, including the tutorial, I had to be extra careful about not causing merge conflicts and checking in with other team members that it was safe to work on the code.

We successfully implemented our changes without major complications, which speaks to our ability to use Git versioning and develop as a team.

### Competency Claim: Code Standards and Review - Developed

**GitHub Username: vivtruon**  
**Relevant Game System(s): Visual Effects**

#### Claim

I am claiming to have developed the Code Standards and Review competency. I was able to utilize my teammate Gabe's comments to improve my code to a significant extent. The improved code was more accessible throughout the program and made the code cleaner to view and debug.

#### Technical Approach

I wanted to add visual effects to my game. I considered adding each VFX needed to the player script, but something I realized was that the same visual effects might be reused in many different scripts. For example, both the player and enemy scripts might want to use the explosion visual effect upon death. This meant that I had to figure out how to reuse code to prevent redundancy.

Ultimately, I decided to create a VFX Manager to set up a central point of access for using all visual effects. This is a combination of the Singleton and Facade design patterns. Using the Facade design pattern was exactly what I needed for reusing code throughout the program. It allowed scripts to access the rest of the VFX through a simple interface, and the scripts only had to call one line of code. Furthermore, the Singleton design pattern ensured that there would only ever be one VFX Manager, which ensured that the correct VFX Manager was always being called. 

The VFX Manager is used in the `player.gd` script and all of the enemy scripts.

#### Development and Iteration

I started by adding the dash VFX to the game. Originally, I added all of its logic to `player.gd`, which can be seen in [this commit](https://github.com/tseringwolfe/Hollow-Deer/pull/18/changes/28ba1faa9b6982a97497fade2ce85f8402df8aa4). the pull request originally mentioned the idea of later implementing a VFX Manager, but I did not deem it necessary at that point.

Then, Gabe commented, "Looks good! Just two small fixes: remove the duplicate images, and let the smoke delete itself. Also, should the smoke show up on air dashes too?" The first fix was easy. However, the second fix was more difficult: how would I let the smoke delete itself? I would have to give the smoke its own script. Then, I realized that if I did that, I would have to create a separate script for every single VFX effect I added.

In response to my teammate's code review, I added the VFX Manager during the following update, which solved several problems that existed in the first commit. I also added the `vfx.gd` script that was attached to all VFX effects, allowing them to manage themselves.

#### Testing and Evaluation

The implementation works because it allowed different scripts to call it without clogging up their respective code, it made VFX effects manage themselves, and it made debugging simpler with the cleaner code. The implementation was also easy to revise for different kinds of effects later, as seen in [#42](https://github.com/tseringwolfe/Hollow-Deer/pull/42), where I adapted the code to also allow use of `GPUParticles2D` as well.

#### Your Contribution

The original logic seen in [this commit](https://github.com/tseringwolfe/Hollow-Deer/pull/18/changes/28ba1faa9b6982a97497fade2ce85f8402df8aa4) was written by me, but I later used Claude in [this commit](https://github.com/tseringwolfe/Hollow-Deer/pull/18/changes/5f994f278d629dee158b7594bbf2b352a89ce210) to make the logic compatible with a VFX Manager. I also used Claude to set up the VFX Manager and understand the code. I later tweaked the code myself to match my needs, such as by adding parameters to the function calls.

#### Supporting Evidence
- [#18](https://github.com/tseringwolfe/Hollow-Deer/pull/18): Initial addition of VFX Manager, demonstrating ability to utilize teammate's code review effectively
- [#24](https://github.com/tseringwolfe/Hollow-Deer/pull/24): Use of VFX Manager to replace some VFX with ease
- [#42](https://github.com/tseringwolfe/Hollow-Deer/pull/42): Later iterations of the VFX Manager, demonstrating the ease of modifying and debuggin the code

### Competency Claim: Evaluation and Iteration - Mastered

**GitHub Username: vivtruon**  
**Relevant Game System(s): Level design, Player onboarding, Playtesting**

#### Claim

I am claiming to have mastered the Evaluation and Iteration competency. I observed players' actions under different contexts, and took notes on problems that arose during gameplay, particularly in how they digested instructions and progressed through levels. I revised some design aspects of the levels andtutorial to provide a more intuitive experience. Based on this experience, I claim to be able to make independent decisions about solving interaction problems through game design revisions.

#### Development and Iteration

Initially, the tutorial was developed by Gabe ([#49](https://github.com/tseringwolfe/Hollow-Deer/pull/49)), with instructions on how to perform the commands jump, dash, wall jump, attack, up-slash, and bounce. However, many players reported being stuck parts of the tutorial or not understanding the instructions. These problems were especially prevalent with the wall jump and bounce commands.

To fix this, Tsering adapted the bounce section to be slightly easier in the tutorial ([#64](https://github.com/tseringwolfe/Hollow-Deer/pull/64)) by substituting two of the crystals with platforms. However, during the festival and playtesting, I observed that players were still confused by the instructions on the screen about bouncing. This resulted in players just dashing past this section when they got stuck, instead of taking the time to learn the mechanism. 

I also noticed during playtesting that many players struggled with the wall jumping mechanism and were completely unaware of the panning mechanism. They were either confused about the purpose of the mechanism or confused about how it worked. Player feedback was recorded in [#78](https://github.com/tseringwolfe/Hollow-Deer/pull/78), in which many people stated that the instructions were too wordy or confusingly phrased.

To combat both of these concerns about the tutorial, I tweaked the wording of the instructions to emphasize the name of the action, followed by how to perform it, which is much more intuitive when reading. I also applied these changes to other instructions in the tutorial to maintain consistency. I also added a section of the tutorial that taught players how to pan the screen. These are recorded in [#88](https://github.com/tseringwolfe/Hollow-Deer/pull/88).

Another concern was that players were intially completely bypassing the first level by jumping through a hole in the wall that was created during development for easy access to level 2. They also bypassed the barriers for enemy encounters, defeating the point of combat. I patched this in [#87](https://github.com/tseringwolfe/Hollow-Deer/pull/87) by completely covering the hole and closing the area above barriers, forcing players to progress through the level as intended.

#### Testing and Evaluation

The tutorial adjustments, led to different playtesters picking the mechanisms up more quickly than the previous playtesters. While they were still stuck on the bouncing mechanism for a longer time than other parts of the tutorial, it was more a matter of a lack of skill rather than a lack of understanding. The confusion about wall jumping was also diminished, as players expressed less confusion about how to perform the action.

Players also now physically cannot bypass Level 1's enemy encounter barriers, since the level design prevents it. This increased the amount of time spent in Level 1 before Level 2, which makes more sense in terms of overall game progression. Furthermore, since more enemies were defeated in Level 1, they had a higher chance of obtaining the gun.

Playtesting on a larger scale is needed to truly assess effectiveness of all the changes. Furthermore, this change does not prevent bypassing the bounce part of the tutorial, it merely encourages players to learn the mechanism. Players are still able to bypass that part of the tutorial.

#### Your Contribution

The tutorial layout and systems were already created by Gabe; I simply tweaked some parts, including the labels on the tutorial "Zones" that contained the instructions for commands. I adjusted the existing level designs in the tutorial and Level 1 to create the panning instructions, as well as make barriers more effective.

I did not use generative AI for any part of the discussed revisions. I relied heavily on the engine's tools such as the Tiles node and the TutorialZone nodes to edit the tutorial and Level 1.

## Bhavya Paleru
### Main Role: User Interface and Input
I set up the controls, player health and damage, the HUD and the death/restart flow.
- [#8](https://github.com/tseringwolfe/Hollow-Deer/pull/8) input actions
- [#30](https://github.com/tseringwolfe/Hollow-Deer/pull/30) 5 HP, damage, invincibility frames, death signal, first HUD
- [#36](https://github.com/tseringwolfe/Hollow-Deer/pull/36) death screen with Restart and Main Menu
- [#51](https://github.com/tseringwolfe/Hollow-Deer/pull/51) heart HUD, health carries between levels
- [#40](https://github.com/tseringwolfe/Hollow-Deer/pull/40) health potion and `heal()`

### Sub-Role: Game Feel
I add/tune game elements such as cameras and hit reactions to make the game more enjoyable.  
- [#16](https://github.com/tseringwolfe/Hollow-Deer/pull/16) dash and air dash
- [#41](https://github.com/tseringwolfe/Hollow-Deer/pull/41), [#44](https://github.com/tseringwolfe/Hollow-Deer/pull/44) look up/down camera with smoothing and zoom
- [#57](https://github.com/tseringwolfe/Hollow-Deer/pull/57) knockback and clearer enemy attack wind-ups

### Contributions Outside of Roles
- [#66](https://github.com/tseringwolfe/Hollow-Deer/pull/66) potion art and pickup sound

### Competency Claim: Game Design Reasoning — Mastered

**GitHub Username:** bpaleru / usrnme20  

**Relevant Game System(s):** player damage, enemy attack wind-ups, knockback

#### Claim
I noticed when I was playing I got confused as to what the slime's changing color meant. I decided to have 3 friends playtest and asked them what they thought about the slimes’ actions, colors, and movement, and they also mentioned being confused about what the “blink” and color change meant, and they said they thought it meant the slime was getting hurt or the deer was receiving damage. They also couldn’t clearly tell when they’d been hit. 

I used their feedback and my understanding of UI/UX and game feel to figure out why combat felt confusing, then designed a fix and picked numbers that work with the game's existing systems.

#### Technical Approach
The slimes wind up for 0.4s (the rats wind up for 0.35s) and hit a small hit box in front of them. The players who playtested would walk at the enemies and couldn’t understand what the existing wind-up mechanisms meant (it would flash brown), so the game was more confusing than it was challenging.

So I fixed both sides of the attack: before the enemies land a hit they flash and squash during the wind-up. I kept the wind-up at 0.4s, so it's easier to read but isn’t easier to dodge (wanted to make sure the game still felt challenging). 

When the enemies land a hit the deer gets knocked back a small amount and can’t move for 0.2 seconds. I chose 0.2s because it's shorter than the 0.5s of invincibility after an attack (so an enemy can’t land multiple hits in a row), so players have enough time to register the hit but they can still regain control while they’re still invincible. The knockback also builds on Gabe’s screen shake, making the player understand that they got hit in multiple feedback modes.

The knockback also pushes the deer out about 32 px, moving it outside of the enemy's reach (about 17 px), unless a wall is in the way. So they can’t immediately get hit by that enemy again after invincibility ends. I also considered implementing contact damage, but then standing inside an enemy would drain all 5 hearts in seconds since each enemy hit would have 0.1 seconds of hit stop and 0.5 seconds of invincibility before the player's next hit can land.

#### Development and Iteration
My first version used one timer for both the push and the stun. CodeRabbit found three edge cases with dashing, wall jumping, and attack recoil: dashing out of the knockback (https://github.com/tseringwolfe/Hollow-Deer/commit/da8c4b2), a wall jump being overwritten (https://github.com/tseringwolfe/Hollow-Deer/commit/7cd4ba9), and a wall jump plus dash or recoil getting around the stun (https://github.com/tseringwolfe/Hollow-Deer/commit/1fea311). I realized “being pushed” and “being stunned” should be treated as 2 separate ideas, so I had to split them into two timers to fix the last edge case.

#### Testing and Evaluation
After the changes, I had the same 3 people playtest again. They started backing away when enemies squashed, saying it looked like it was charging up for an attack, which showed the wind-up did help communicate the enemies’ intentions. I also tested getting hit while dashing, next to walls, and during invincibility.

A limitation of this implementation, however, is that the wolf, spikes and pits don't knock you back yet.

#### Your Contribution
I did the design, reasoning, and playtested the changes to make sure the changes had real impact. I used AI to write most of the code changes, because I wasn't sure where to put them without causing merge conflicts with my teammates' work. I made sure I understood every line, and I playtested and reviewed everything. Gabe made the original tint, shake, hit stop and attack turn-taking.

#### Supporting Evidence
- [#57](https://github.com/tseringwolfe/Hollow-Deer/pull/57) PR with the problem, and changes
- [#30](https://github.com/tseringwolfe/Hollow-Deer/pull/30) where the 0.5 s invincibility came from
- 'docs/player_feedback.md' has the playtesting notes/feedback which inspired me to make this change


### Competency Claim: Evaluation and Iteration — Developed

**GitHub Username:** bpaleru / usrnme20  

**Relevant Game System(s):** player camera

#### Claim
I built a Hollow Knight-style camera, where you press W to look-up and S to look-down, then kept testing it, found problems, and revised it.

#### Technical Approach
Holding W or S while standing still makes the camera peek up or down. I move the camera's position instead of its offset to make sure the camera doesn’t look outside the level limits.

#### Development and Iteration
1. I originally wanted to use W/S to zoom in and out, but I realized this didn’t provide any real benefits to the game, and zooming out past 2× could actually show the screen outside the level, so I switched to making them look-up/look-down as Hollow Knight does.
2. In my first version ([#41](https://github.com/tseringwolfe/Hollow-Deer/pull/41)), looking up/down didn't visibly move the camera much. I first tried 2× zoom when building it, but the view was 324 px tall, and Level 2 is only 352 px tall, so there was really no reason to move. I then tried changing the zoom to 3x and it still didn’t give the hollow-knight platformer feel I wanted, so then I changed it to 4× ([#51](https://github.com/tseringwolfe/Hollow-Deer/pull/51)).
3. I also added smoothing in the script so it doesn't depend on each level's settings.
4. CodeRabbit found that switching from W to S skipped the delay, so I reset the timer when the direction changes.
5. I attached the camera to the levels in a separate PR ([#44](https://github.com/tseringwolfe/Hollow-Deer/pull/44)) to avoid merge conflicts with Nithya's level work.

#### Testing and Evaluation
Watching people play at the festival, I noticed two problems:
- Players didn't realize W and S look up and down. A fix would be to mention it in the tutorial (a previous iteration of the tutorial did this, but we removed it since the tutorial got too hard), or to simply replace W as jump and remove S (remove the look-up/down feature since it isn’t that useful for the game at the current stage) 
- From playtesting I realized 4x zoom felt too zoomed in for the final wolf fight. Players didn't have a lot of room to see the wolf or run away from it.

#### Your Contribution
I did the design, reasoning, and playtested the changes to make sure the changes had real impact. Nithya made the level cameras and Gabe added screen shake. I used AI to write most of the code changes, because I wasn't sure where to put them without causing merge conflicts with my teammates' work. I made sure I understood every line, and I playtested and reviewed everything.

#### Supporting Evidence
- [#41](https://github.com/tseringwolfe/Hollow-Deer/pull/41), [#44](https://github.com/tseringwolfe/Hollow-Deer/pull/44) look up/down camera with smoothing and zoom
- [#51](https://github.com/tseringwolfe/Hollow-Deer/pull/51) heart HUD, health carries between levels
- 'docs/player_feedback.md'

### Competency Claim: Versioning and Team Development — Developed

  **GitHub Username:** bpaleru / usrnme20  
  
  **Relevant Game System(s):** team Git workflow, pull requests, coordinating shared files

  #### Claim
  I followed our team's Git workflow for all of my work: a branch for each task, a PR to main, review (either from a teammate or CodeRabbit) before merging. I kept my changes small and specific to the task, and coordinated with teammates on shared files/when working on the same thing so we didn't break each other's work.

  #### Technical Approach 
  Our team agreed on a process (in `docs/conventions.md` and Discord):
  - Branch as `name/feature` from  main
  - Open a PR to main, then merge with a merge commit and delete the branch
  - CODEOWNERS shows who owns which folders (I owned `scenes/ui` and `scripts/ui`)
  - CodeRabbit reviews every PR and at least one approval is required to merge

  I made 10+ PRs this way: [#8](https://github.com/tseringwolfe/Hollow-Deer/pull/8), [#16](https://github.com/tseringwolfe/Hollow-Deer/pull/16), [#30](https://github.com/tseringwolfe/Hollow-Deer/pull/30), [#36](https://github.com/tseringwolfe/Hollow-Deer/pull/36), [#40](https://github.com/tseringwolfe/Hollow-Deer/pull/40), [#41](https://github.com/tseringwolfe/Hollow-Deer/pull/41), [#44](https://github.com/tseringwolfe/Hollow-Deer/pull/44), [#51](https://github.com/tseringwolfe/Hollow-Deer/pull/51), [#57](https://github.com/tseringwolfe/Hollow-Deer/pull/57), [#66](https://github.com/tseringwolfe/Hollow-Deer/pull/66)

  Ways I worked to avoid conflicts:
  - **Splitting PRs:** I made the camera script in [#41](https://github.com/tseringwolfe/Hollow-Deer/pull/41) but attached it to the levels in a separate PR ([#44](https://github.com/tseringwolfe/Hollow-Deer/pull/44)) to avoid merge conflicts, because Nithya's PR [#37](https://github.com/tseringwolfe/Hollow-Deer/pull/37) was rewriting the same level files.
  - **Staying out of teammates' files:** I made the potion art change ([#66](https://github.com/tseringwolfe/Hollow-Deer/pull/66)) only in the potion scene, so it wouldn't conflict with Nithya's potion placement ([#60](https://github.com/tseringwolfe/Hollow-Deer/pull/60)). Her potions picked up the new art automatically.
  - **Keeping test edits out of commits:** when I dragged things into levels to test, I made sure not to commit my test edits.
  - **Merge order:** my README/playtesting branch was built on Vivian's [#78](https://github.com/tseringwolfe/Hollow-Deer/pull/78), so I noted in the PR that hers had to merge first.

  #### Development and Iteration
  - **Merge conflicts I resolved:**
    - `player.gd`, `title_screen.gd` and `CREDITS.md` in [#51](https://github.com/tseringwolfe/Hollow-Deer/pull/51), after Gabe's tutorial and sound PRs landed: [c464ab6](https://github.com/tseringwolfe/Hollow-Deer/commit/c464ab6). I kept both sides each time

  - **Responding to review:** I fixed CodeRabbit's comments before merging:
    - [#30](https://github.com/tseringwolfe/Hollow-Deer/pull/30): HUD missed the starting health ([ddd50f8](https://github.com/tseringwolfe/Hollow-Deer/commit/ddd50f8))
    - [#40](https://github.com/tseringwolfe/Hollow-Deer/pull/40): negative heal amounts
    - [#41](https://github.com/tseringwolfe/Hollow-Deer/pull/41): look timer ([e0ed1a7](https://github.com/tseringwolfe/Hollow-Deer/commit/e0ed1a7))
    - [#51](https://github.com/tseringwolfe/Hollow-Deer/pull/51): health carrying into a new game
    - [#57](https://github.com/tseringwolfe/Hollow-Deer/pull/57): three knockback edge cases ([da8c4b2](https://github.com/tseringwolfe/Hollow-Deer/commit/da8c4b2), [7cd4ba9](https://github.com/tseringwolfe/Hollow-Deer/commit/7cd4ba9), [1fea311](https://github.com/tseringwolfe/Hollow-Deer/commit/1fea311))
  - **Coordinating with the team:** I asked Nithya before touching her level files (HUD in levels, potion placement), and coordinated with Nithya, Vivian and Tsering when adding potion art.

  #### Testing and Evaluation
  - Before merging, I tested in Godot and kept each PR to only the files it needed.
  - When a test failed (Level 2's route test), I checked it on a clean copy of main, confirmed it wasn't caused by my change, and added that to the PR.

  #### Your Contribution
  The branches, PRs, conflict resolutions and coordination listed above were mine. The workflow itself was agreed by the whole team. I used AI to help explain merge conflicts, and sometimes used it to clarify where/how to write code that coordinates with the others' existing systems to help reduce merge conflicts.

  #### Supporting Evidence
  - [My PRs](https://github.com/tseringwolfe/Hollow-Deer/pulls?q=author%3Abpaleru): every PR with its review and fixes
  - [docs/conventions.md](docs/conventions.md): our team's agreed workflow

## Gabriel Venezia
### Main Role: Enemy AI and Combat
I built the enemies, the Wolf boss and the systems that connect them to the rest of the game.
- [#11](https://github.com/tseringwolfe/Hollow-Deer/pull/11) EnemyBase, Slime and the three-phase Wolf boss with its health bar
- [#22](https://github.com/tseringwolfe/Hollow-Deer/pull/22) enemy fixes from review
- [#28](https://github.com/tseringwolfe/Hollow-Deer/pull/28) tests for enemies, the Wolf and the boss health bar
- [#29](https://github.com/tseringwolfe/Hollow-Deer/pull/29) Wolf reset on player death and a playtest logger
- [#31](https://github.com/tseringwolfe/Hollow-Deer/pull/31) the Rat
- [#32](https://github.com/tseringwolfe/Hollow-Deer/pull/32) shared attack limit so enemies take turns
- [#54](https://github.com/tseringwolfe/Hollow-Deer/pull/54) real Rats in the levels

### Sub-Role: Player Movement and Game Feel
- [#46](https://github.com/tseringwolfe/Hollow-Deer/pull/46) Hollow Knight-style movement and melee: variable jump, up/down slashes, bounce, hit stop, screen shake
- [#49](https://github.com/tseringwolfe/Hollow-Deer/pull/49) tutorial level
- [#50](https://github.com/tseringwolfe/Hollow-Deer/pull/50) spikes in Level 1's dash gap

### Contributions Outside of Roles
- [#47](https://github.com/tseringwolfe/Hollow-Deer/pull/47) sound effects, music and credits screen
- [#48](https://github.com/tseringwolfe/Hollow-Deer/pull/48) Glock and ammo drops
- [#55](https://github.com/tseringwolfe/Hollow-Deer/pull/55) ammo icon and low health glow
- Reviewed [#12](https://github.com/tseringwolfe/Hollow-Deer/pull/12), [#17](https://github.com/tseringwolfe/Hollow-Deer/pull/17), [#18](https://github.com/tseringwolfe/Hollow-Deer/pull/18) and [#53](https://github.com/tseringwolfe/Hollow-Deer/pull/53)

### Competency Claim: System Interrelations — Mastered

**GitHub Username:** gabe-ven

**Relevant Game System(s):** enemy attacks, shared attack limit, Wolf boss reset, player death

#### Claim
Fights have 2 or 3 enemies, and they could all hit the player at the same moment. Each enemy already had its own cooldown, but a cooldown only knows about one enemy, so it couldn't fix a problem with the group. I also found that the Wolf fight didn't reset when the player died. I fixed both by deciding which system should own each part.

#### Technical Approach
EnemyBase keeps one shared list of who's attacking, and only 2 enemies can be on it at once. An enemy in range without a free spot stands still facing the player until one opens. Because it's in EnemyBase, the Slime and Rat get it automatically. The Wolf is left out since it fights alone.

I picked 2 because with 1 the enemies looked like they were waiting in line, and with 3 the limit wouldn't change anything since most fights have 3 or fewer. I thought about having waiting enemies back up or circle, but that needs more ledge and wall checks, and more movement makes it harder to see who's about to attack. The downside is they can look a little passive.

For the Wolf, it used to reset only when the player was deleted. Level 1 respawns the player by moving them, so the player is never deleted and the Wolf kept fighting with spikes out. I thought about making the Wolf watch for player death itself, but then it would need to know how every level handles dying. The level already knows, so now the level calls `reset_fight()` and the Wolf only handles what resetting means (health, phase, bolts, spikes).

#### Development and Iteration
The biggest risk with the attack limit was an enemy taking a spot and never giving it back, which would stop everyone else from attacking. So a spot is freed when the attack ends, when the enemy gets hit, when it dies, and when it leaves the scene, so reloading a level can't leave one stuck. CodeRabbit pointed out that my death test would still pass even if only leaving the scene freed the spot, so it wasn't really testing death. I changed it so it fails in that case ([7d0c099](https://github.com/tseringwolfe/Hollow-Deer/commit/7d0c099)).

For the Wolf, I kept the old "player deleted" check as a backup, and calling reset before the fight or after the Wolf is dead does nothing. While working on this I found that the Level 2 arena gate only opens when you win, but the checkpoint is outside it, so a player who died would be locked out. I flagged it for Nithya and suggested opening the gate when the fight resets.

#### Testing and Evaluation
Attack limit tests: 3 enemies around the player with at most 2 attacking and the third still getting a turn, a waiting enemy staying still, and an enemy dying mid-attack freeing its spot. I also added a Rat and a group of three to the enemy sandbox to watch the turn-taking in play. Wolf reset tests: reset after the player is moved instead of deleted, and reset before the fight and after the Wolf dies. Bhavya later built her knockback and wind-up changes ([#57](https://github.com/tseringwolfe/Hollow-Deer/pull/57)) on top of the turn-taking without changing it.

A limitation is that waiting enemies don't reposition, so they can look passive.

#### Your Contribution
I found both problems and made the design decisions above. Claude Code helped write the code and tests. I reviewed and ran them.

#### Supporting Evidence
- [#32](https://github.com/tseringwolfe/Hollow-Deer/pull/32) shared attack limit and tests
- [#29](https://github.com/tseringwolfe/Hollow-Deer/pull/29) Wolf reset and tests
- [7d0c099](https://github.com/tseringwolfe/Hollow-Deer/commit/7d0c099) death test fix

### Competency Claim: Game Systems — Mastered

**GitHub Username:** gabe-ven

**Relevant Game System(s):** enemy AI, Slime, Rat, Wolf boss

#### Claim
I built the enemy roster so each enemy is a different problem for the player, and so the rules change how fights play out when they work together.

#### Technical Approach
All regular enemies share one state machine in EnemyBase: idle, chase, attack, hurt and dead. They patrol around where they spawn, chase you when you're close, and keep chasing for a moment after you leave instead of giving up instantly. Before attacking they flash a color so you can react, and hitting them during the windup cancels the attack. They stop at ledges and walls instead of walking off or into them.

The Slime and Rat both have 2 health, so I made them different through movement instead of toughness. The Slime hops at you with pauses in between and has to be right next to you, so it's about spacing. The Rat is faster than the basic grunt (65 speed vs 40). When you're within 40 pixels it crouches for 0.35 seconds, then dashes at you and bites once. It ignores you if you're on a ledge above it. I made it lock its direction when it crouches, so the counter is to jump over it or get behind it.

The Wolf has three phases, and each adds an attack: swipe and thrust, then magic bolts, then antler spikes from the floor. Attacks get faster each phase, and it can't be hurt while roaring between phases, which gives the player a breather and marks the change.

#### Development and Iteration
Once enemies fought together, the rules started affecting each other:
- Dodging one enemy can put you next to another, like jumping a Rat and landing by a Slime.
- With the attack limit, you deal with overlapping attacks but not the whole group.
- Hitting an enemy cancels its windup and frees its attack spot, so a waiting enemy can step in. Who you hit first matters.
- Knockback pushed enemies off ledges and into walls, and enemies froze when their way home was blocked. I fixed both in [#22](https://github.com/tseringwolfe/Hollow-Deer/pull/22).

#### Testing and Evaluation
I tested the enemies in sandbox scenes and with tests ([#28](https://github.com/tseringwolfe/Hollow-Deer/pull/28), [#31](https://github.com/tseringwolfe/Hollow-Deer/pull/31)). To see if the Wolf was fair, I logged 20 of my own runs ([#29](https://github.com/tseringwolfe/Hollow-Deer/pull/29)). Thrust caused the most hits (35 of 59) but only landed about 28% of the time, because the Wolf uses it so much, while magic bolt landed half the time. So thrust is a problem because of how often it's used, not because it's hard to dodge. That's what I'd tune next. I haven't changed the balance yet.

#### Your Contribution
I designed how each enemy acts and how they work together. Claude Code helped write the code. I reviewed and tested it.

#### Supporting Evidence
- [#11](https://github.com/tseringwolfe/Hollow-Deer/pull/11) EnemyBase, Slime and Wolf
- [#22](https://github.com/tseringwolfe/Hollow-Deer/pull/22) enemy fixes
- [#31](https://github.com/tseringwolfe/Hollow-Deer/pull/31) Rat
- [#32](https://github.com/tseringwolfe/Hollow-Deer/pull/32) attack limit
- [#29](https://github.com/tseringwolfe/Hollow-Deer/pull/29) fight logger

### Competency Claim: Debugging and Testing — Mastered

**GitHub Username:** gabe-ven

**Relevant Game System(s):** enemies, Wolf boss, player movement, tutorial, gun

#### Claim
I set up testing for my parts of the game as a whole, chose how to test each part based on what could go wrong, and built a logger for things tests can't show.

#### Technical Approach
For the player, my tests press the actual input buttons instead of calling functions like `jump()` directly. Calling the function only proves the function works and could pass even if the button did nothing. Pressing the button goes through the same code the player uses, so it also tests holding vs tapping jump. The gun test presses the shoot action and separately checks that right click is mapped to it. The tutorial tests play through rooms with real input and check that you can't cross each pit without the move it teaches.

For the enemies and the Wolf I did the opposite and used a fake player, because there I'm testing the AI and want every test to start the same way.

#### Development and Iteration
I tested failure cases, not just the normal ones. For the attack limit I tested an enemy dying mid-attack. When CodeRabbit pointed out that test would pass even if only leaving the scene freed the spot, I changed it so it fails in that case ([7d0c099](https://github.com/tseringwolfe/Hollow-Deer/commit/7d0c099)). For the Rat I tested it missing a player who got behind it and stopping at a ledge. For the Wolf reset I tested the player being moved instead of deleted, and reset before the fight and after the Wolf dies.

#### Testing and Evaluation
By the tutorial PR the full test run was 121 tests. The only failure was a Level 2 test that already failed on main, and I noted that in the PR so nobody thought I broke it.

Tests could tell me the Wolf worked, but not if the fight was fair. So I built a logger ([#29](https://github.com/tseringwolfe/Hollow-Deer/pull/29)) that saves one row per fight: won, reset or quit, time and hits per phase, and how often each attack was used and landed. In 20 of my own runs, thrust caused the most hits but only landed about 28% of the time, while magic bolt landed half the time. No pass/fail test would show that.

#### Your Contribution
I decided what to test and how. Claude Code helped write the tests and the logger. I reviewed and ran them.

#### Supporting Evidence
- [#28](https://github.com/tseringwolfe/Hollow-Deer/pull/28) enemy, Wolf and health bar tests
- [#29](https://github.com/tseringwolfe/Hollow-Deer/pull/29) logger and reset tests
- [#31](https://github.com/tseringwolfe/Hollow-Deer/pull/31) Rat tests
- [#32](https://github.com/tseringwolfe/Hollow-Deer/pull/32) attack limit tests
- [#46](https://github.com/tseringwolfe/Hollow-Deer/pull/46) movement tests
- [#48](https://github.com/tseringwolfe/Hollow-Deer/pull/48) gun tests
- [#49](https://github.com/tseringwolfe/Hollow-Deer/pull/49) tutorial tests

### Competency Claim: Interaction Loops — Mastered

**GitHub Username:** gabe-ven

**Relevant Game System(s):** Wolf boss fight, boss health bar, down slash bounce

#### Claim
I wanted the Wolf fight to be something the player has to read and respond to, not just survive. Each phase changes what the player is watching for, and the game gives feedback so they can tell what's coming next.

#### Technical Approach
The Wolf has three phases, and each one adds an attack: swipe and thrust, then magic bolts, then antler spikes from the floor. Attacks speed up each phase, so the player can't keep the same rhythm the whole fight.

The game tells the player what's happening at each step:
- Before an attack, the Wolf winds up with a color tint, so the player can see it coming and dodge.
- Between phases the Wolf roars and can't be hurt. That marks the change and gives the player a moment to get ready for the new attack.
- The boss health bar ([#11](https://github.com/tseringwolfe/Hollow-Deer/pull/11)) fades in when the fight starts, shows a trail behind each hit, has ticks marking where the next phase starts, and changes color each phase. So the player can see how close they are to the next phase and plan for it.

The player's loop also changes with the movement I added in [#46](https://github.com/tseringwolfe/Hollow-Deer/pull/46). Down slashing an enemy bounces you up and gives back your air dash, so attacking from above becomes a way to stay out of reach.

#### Development and Iteration
I made the fight reset fully if the player dies ([#29](https://github.com/tseringwolfe/Hollow-Deer/pull/29)), so each attempt starts from phase 1 with no leftover spikes or bolts. Otherwise a retry wouldn't be a fair second try at reading the fight. When I added the down slash bounce, I noted that bouncing on the Wolf's head might make the fight too easy and flagged it to check in playtesting.

#### Testing and Evaluation
To see how the loop actually played, I built a logger ([#29](https://github.com/tseringwolfe/Hollow-Deer/pull/29)) that records each attempt. In 20 of my own runs, 11 never got past phase 1, so the first phase is where the fight is hardest to learn. Thrust caused the most hits (35 of 59) but only landed about 28% of the time, while magic bolt landed half the time. That tells me thrust hurts because the Wolf uses it so often, not because it's hard to read. To make phase 1 easier to learn, I'd have the Wolf use thrust less often instead of making it weaker. I haven't made that change yet.

#### Your Contribution
I designed the Wolf's phases, its telegraphs and the health bar, and analyzed the logged runs. Claude Code helped write the code. I reviewed and tested it.

#### Supporting Evidence
- [#11](https://github.com/tseringwolfe/Hollow-Deer/pull/11) Wolf phases and boss health bar
- [#29](https://github.com/tseringwolfe/Hollow-Deer/pull/29) fight reset and logger
- [#46](https://github.com/tseringwolfe/Hollow-Deer/pull/46) down slash bounce

### Competency Claim: Design Context — Developed

**GitHub Username:** gabe-ven

**Relevant Game System(s):** player movement, melee, tutorial

#### Claim
Our game is a dungeon platformer inspired by Hollow Knight, but our movement felt basic compared to it. I changed the movement and combat to play more like Hollow Knight, then changed the levels to fit.

#### Technical Approach
You can tap for a small hop or hold for a full jump, and you get a little extra time to jump after walking off a ledge or just before landing. You can slash up and down, and down slashing an enemy bounces you up and gives your air dash back, so attacking also helps you move around. Hit stop and screen shake make hits feel stronger.

#### Development and Iteration
Since the moves changed how levels play, I made a tutorial ([#49](https://github.com/tseringwolfe/Hollow-Deer/pull/49)) with one room per move, and added spikes to a gap in Level 1 ([#50](https://github.com/tseringwolfe/Hollow-Deer/pull/50)) because the higher jump let you skip the dash.

I thought about keeping the simple version (one jump height, sideways attacks only), but it didn't feel like the game we were going for, and without the bounce there's no reason to attack while moving.

#### Testing and Evaluation
I wrote 10 movement tests (jump height, late and early jumps, fall speed, slashes and the bounce) and tried it in Level 1. I also noted in the PR that bouncing on the Wolf's head might make the fight easier.

#### Your Contribution
I decided what to change and why. Claude Code helped write the code and tests.

#### Supporting Evidence
- [#46](https://github.com/tseringwolfe/Hollow-Deer/pull/46) movement and melee
- [#49](https://github.com/tseringwolfe/Hollow-Deer/pull/49) tutorial
- [#50](https://github.com/tseringwolfe/Hollow-Deer/pull/50) Level 1 spikes

### Competency Claim: Code Standards and Review — Developed

**GitHub Username:** gabe-ven

**Relevant Game System(s):** team code review

#### Claim
I gave reviews that led to changes, fixed problems reviewers found in my code, and followed our team's conventions.

#### Technical Approach
I reviewed Tsering's player tests in [#17](https://github.com/tseringwolfe/Hollow-Deer/pull/17) and asked for changes, like a hard-coded wall position that would break if the level changed. Tsering fixed them ([ebaf900](https://github.com/tseringwolfe/Hollow-Deer/commit/ebaf900)) and I approved it after. I also reviewed #12, #18 and #53.

#### Development and Iteration
On [#11](https://github.com/tseringwolfe/Hollow-Deer/pull/11), Tsering's review caught that the Wolf's spikes weren't cleared when it died and slimes could stick to walls. I fixed both ([bada430](https://github.com/tseringwolfe/Hollow-Deer/commit/bada430)). In [#22](https://github.com/tseringwolfe/Hollow-Deer/pull/22) I fixed two bugs CodeRabbit found in my enemy code and explained what caused each one.

#### Testing and Evaluation
My code follows our [conventions.md](https://github.com/tseringwolfe/Hollow-Deer/blob/main/docs/conventions.md), like one level of inheritance (EnemyBase → Slime) and signals going up to the parent. In my PRs I listed whose files I touched and warned about likely merge conflicts.

#### Your Contribution
I wrote the review comments and made the fixes. CodeRabbit (an AI review bot) found the #22 bugs, and Claude helped me pick things to point out on #17.

#### Supporting Evidence
- [#17](https://github.com/tseringwolfe/Hollow-Deer/pull/17) review I gave
- [#11](https://github.com/tseringwolfe/Hollow-Deer/pull/11) and [#22](https://github.com/tseringwolfe/Hollow-Deer/pull/22) reviews I addressed

### Competency Claim: Versioning and Team Development — Developed

**GitHub Username:** gabe-ven

**Relevant Game System(s):** team Git workflow

#### Claim
With six people working in the same Godot project, the main risks were merge conflicts in shared scripts and features landing in the wrong order. I organized my work so teammates could review and merge it safely.

#### Technical Approach
Every change was on its own feature branch (for example `gabe/enemy-ai`, `gabe/attack-token`, `gabe/movement`, `gabe/tutorial`) and went in through a pull request. When one feature depended on another, I stacked the PRs and said what to merge first: #29 was stacked on #28, #31 on #29, and #32 on #31. #49 (tutorial) was stacked on #46 (movement) because it teaches the new moves. After each earlier PR merged, I changed the next PR's base to `main`.

#### Development and Iteration
Before opening PRs that touched other people's files, I listed whose files changed and what to check. In #46 I told Tsering, Bhavya, Vivian and Nithya exactly what changed in their scripts, and warned that #35 and #37 also edit `player.gd`. In #49 I warned Nithya that her #37 changes the same Start button. I merged `main` into my branches to keep them current and resolved the conflicts there instead of on `main`. When my work needed changes in scenes I didn't own, I left instructions instead of editing them, following our rule to not edit scenes you don't own (for example, the Rat follow-up in #31 and the Level 2 steps in #29). For Vivian's rat sprite (#53), I merged `main` into her branch, merged it, then swapped the placeholder rats for the real ones in #54.

#### Testing and Evaluation
I ran the full test suite before merging and listed the results in each PR, including tests that were already failing on `main`, so nobody thought my change broke them.

#### Your Contribution
I managed my branches, PRs and merges myself and wrote the PR descriptions and warnings to teammates.

#### Supporting Evidence
- [#28](https://github.com/tseringwolfe/Hollow-Deer/pull/28), [#29](https://github.com/tseringwolfe/Hollow-Deer/pull/29), [#31](https://github.com/tseringwolfe/Hollow-Deer/pull/31), [#32](https://github.com/tseringwolfe/Hollow-Deer/pull/32) stacked PRs
- [#46](https://github.com/tseringwolfe/Hollow-Deer/pull/46) and [#49](https://github.com/tseringwolfe/Hollow-Deer/pull/49) conflict warnings to teammates
- [#53](https://github.com/tseringwolfe/Hollow-Deer/pull/53) and [#54](https://github.com/tseringwolfe/Hollow-Deer/pull/54) merging Vivian's sprite and using it

## Credits and licenses
Outside assets are listed in [`hollow-deer/assets/CREDITS.md`](hollow-deer/assets/CREDITS.md).
