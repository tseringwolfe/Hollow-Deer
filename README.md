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

- This repository used [CodeRabbit](https://coderabbit.ai) to perform automated AI-powered code reviews on pull requests.

# Team Member Contributions

Duran Suma
Gabriel Venezia
Nithya Sunku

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

## Credits and licenses
Outside assets are listed in [`hollow-deer/assets/CREDITS.md`](hollow-deer/assets/CREDITS.md).
