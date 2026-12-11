# Hollow Deer #

## Summary ##
[![CI](https://github.com/tseringwolfe/Hollow-Deer/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/tseringwolfe/Hollow-Deer/actions/workflows/ci.yml?query=branch%3Amain)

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
Gabriel Venezia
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

## Credits and licenses
Outside assets are listed in [`hollow-deer/assets/CREDITS.md`](hollow-deer/assets/CREDITS.md).
