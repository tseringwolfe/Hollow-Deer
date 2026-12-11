# Hollow Deer #

## Summary ##
Hollow Deer is a 2D dungeon combat platformer inspired by Hollow Knight where you play as a deer traversing down a kleptomaniacal wolf’s dungeon in order to get revenge and retrieve your stolen antlers.

## Project Resources

[Web-playable version of your game.](https://tseringwolfe.itch.io/hollow-deer)   
[Proposal](https://docs.google.com/document/d/1q-i-ENYcR0PPbyV41pyZobtCOpHC2uwHk_ZpziRaCaI/edit?tab=t.0)  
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

Once you finish the opening cutscene, there is a tutorial level that shows you how to play the game. You move through the levels, fighting enemies and platforming, in order to reach the boss fight against a big bad wolf who stole your antlers. 

# External Code, Ideas, and Structure #
If your project contains code that 1) your team did not write, and 2) does not fit cleanly into a role, please document it in this section. Please include the author of the code, where to find the code, and note which scripts, folders, or other files comprise the external contribution. Additionally, include the license for the external code that permits you to use it. You do not need to include the license for code provided by the instruction team.

If you used tutorials or other intellectual guidance to create aspects of your project, include reference to that information as well.

# Team Member Contributions

Duran Suma
Tsering Wolfe
Nithya Sunku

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
**Relevant Game System(s): Game Devleopment, Level Design**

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
