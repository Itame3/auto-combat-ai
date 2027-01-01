# Changelog

## 1.15.0 (2027-01-01)
**New: the Lord of Change fires his Blue Fire**

- A Lord of Change (the Tzeentch monster unit) has a free, unlimited Blue Fire that the game's AI never uses: ready for whole battles, never fired once in my tests. The AI now fires it at lords, monsters and cavalry within range, for as long as he is not fighting in melee.
- Measured on 18 attacking field battles of Tzeentch troops with two Lords of Change, led by Nagash, against orcs, Skaven and monsters, same starts as 1.14.0: 18 won instead of 11, and 242 units of 252 kept instead of 91. Walled sieges: 3 won of 3 as before, 356 seconds instead of 431. Field defence against orcs of equal strength stays hard: 1 won of 3 instead of 0.
- By default he fires it only while the AI has your whole army. If you keep a unit, your lord for example, set the option "Army abilities" to "Always" (the "Fully autonomous" preset already does). It stops when you take their spells, or their damage spells, from the AI's units. Other armies fight as before.

**Fixed**

- "Follow my lord" in a defence: the army now keeps its line until your lord has walked 25 metres. Before, it gathered around a lord who had not moved, and lost: 0 of 3 test defences won, 1 of 3 now, exactly as without the order.
- A unit using an ability is no longer given another order in the middle of it.

## 1.14.0 (2027-01-01)
**New: tell the AI's army what to do**

- A new button before the AI button gives one order to all the units the AI has: Attack (every battle starts with it, as before), Follow my lord, Hold here. Click it to change.
- Follow my lord: the AI's units stay around the lord you kept, move with him and fight what comes near. Made for players who lead their lord themselves. It needs you to play him: with the lord standing still behind the line, my army lost 3 defences of 3 with this order against an army 1.3 times stronger (it won 1 of 3 without it).
- Hold here: they keep their place and fight what comes near. They do not go to the enemy, so this order alone does not end a battle. In a defence, the AI keeps the line it has chosen. When you attack in the field, waiting has a price: one of my test battles, won without the order, was lost after a minute of waiting.
- If your lord dies, or if you give him to the AI, the army attacks again.

**New: two hotkeys**

- One changes the army order, the other takes all their spells from the AI's units, or gives them back, for this battle (a blue bar on the star button shows it).
- Neither has a key by default: give one to "Save Camera 9" and "Save Camera 10" in the game's controls, or choose one in the mod's options.

**New option: start the battle automatically** (off by default)

- With your whole army with the AI, the battle starts by itself about 8 seconds after the deployment screen appears (40 seconds at most while your defences are being built), no click needed. A pause starts the wait again; a unit you take back stops it.

**Fixed**

- When an AI ally leads the battle and your army comes as a reinforcement, the tactics now use your army, not the ally's.
- AI button: with only a routing unit selected, it no longer takes the whole army back. Your whole army taken back now includes the routing units.
- Units you cannot command (reinforcements left to the game's AI) no longer stop the attack plan and the army abilities.
- Quest battles: no order during a cutscene.

## 1.13.0 (2026-12-31)
**Changed: after victory, the AI hunts down more of the routing enemies**

- The default pursuit ("current") now uses AI General 3's newer script, until now only behind the "beta" choice, with corrections. It shares the routing enemies out between your units.
- Measured on 8 battles played twice from the same start (Nagash, Empire and Dwarf armies against Skaven, Empire and Orcs): 912 routing enemies killed in the 110 seconds after victory instead of 554, and more in each of the 8.
- To keep the older pursuit, choose "original" in the options.

**Corrected in that script**

- Your melee units no longer stop once your shooters have taken all the targets, and shooters keep their target.
- A unit you take back during the pursuit obeys you at once, gets its fire at will setting back and leaves the melee mode.
- With a "without firing" pursuit, artillery stays quiet and obeys you.

**About SFO**

- Letting the artillery fire before the assault of a walled city was tried with SFO: 3 victories out of 7, against 1 out of 7 without it. That is below the level I had set beforehand, so it is not in this version. With SFO, lead walled siege attacks yourself.

## 1.12.1 (2026-12-31)
**Changed: the artillery rule of 1.12.0 now works only against an army with a giant monster**

- Since 1.12.0, artillery with the AI shot the biggest enemy infantry unit until the first melee. This rule had been measured against an army of undead monsters. Against living armies it cost units.
- Measured against Skaven, Empire and Orc armies, 30 battles with and 30 without: 26 victories without it instead of 24, and 316 units kept instead of 271. In these battles the game's AI chooses its targets again.
- Against an army with a giant monster (a unit of 4 or fewer, like a Necrosphinx), nothing changes: 2 battles played again, same results.

**About our figures**

- The figures under "Measured, not promised" come from battles on normal difficulty, against undead armies weaker than ours. Against living armies of 0.7 to 1.05 times our strength, with the mod attacking: 27 victories out of 36. When the enemy is nearly as strong as you, expect to lose some battles.

## 1.12.0 (2026-12-30)
**New: the artillery with the AI shoots the enemy infantry first**

- In field battles, attack and defence, until the first melee of your side: each artillery unit shoots the biggest enemy infantry unit it can see and reach. The game's AI often preferred a single giant monster, which its shots hardly hurt. After the first melee, the AI chooses its targets as before. Sieges and ambushes do not change.
- Measured with a Nagash army attacking an army of monsters, 12 battles played with and without it: 12 victories instead of 10, and 84 units kept out of 192 instead of 52. When that army is attacked by the monsters, 6 battles: 5 victories instead of 4.
- Not every battle goes better: in some of them fewer units are left than without it.

**Fixed**

- Options changed in the MCT panel during a battle (tactics, army abilities, spells) now count at once, not at the next battle.
- Semi-automatic mode: with nothing selected, the AI button takes your troops back. It used to give the AI the heroes you had kept.
- When the mod compares the two armies, it now counts your reinforcements still to come, as it already did for the enemy's.

**Removed**

- The experimental option that let badly hurt cavalry and monsters rest behind the army. It was off by default: a resting unit can cost a close battle.

## 1.11.0 (2026-12-29)
**New: a small army of short-range shooters no longer waits to be overrun**

- When such an army is attacked in the field, it now attacks as one instead of waiting for the enemy. This happens with at most 12 units, a third of them shooters and most of those reaching 100 m or less, at most half of the enemy's melee infantry units, an enemy somewhat weaker overall, and three quarters of the army with the AI.
- Measured on the Changeling's army of 9 units against 11: 11 victories out of 15, instead of 0 out of 15. For two other small armies the result hardly changes: Cathay's Iron Hail Gunners won 4 battles out of 12 instead of 2, and the Chaos Dwarf Blunderbusses won with or without it. Against cavalry or monsters, the Changeling's army still loses.
- Any other army defends as before, and so does one that starts with reinforcements still to come.

**Battle log**

- auto_combat_ai_log.txt (next to Warhammer3.exe) is now written at the end of each battle, without any option to turn on. The next battle replaces it: if something odd happens, copy it and attach it to your report. The option is now called "Detailed battle log" and adds a line per unit.

## 1.10.1 (2026-12-28)
**Fixed**

- The volume of the unit voices comes back after a battle in which you muted them with the hotkey.
- The texts of two options, "cavalry cycle charge" and "protect lords and heroes", say what really happens: the unit is ordered back, but it often does not get away from a melee.

**Option "Fewer losses to friendly fire": more tests.** Against armies made mostly of monsters it won 8 battles out of 12, instead of 11 without it. It stays off by default, and its text now says so.

**No AI button?** Shift+F10 with nothing selected gives your whole army to the AI. With units selected, they are yours and the AI gets all the others. (Default keys of the game, shared with the camera bookmarks.)

## 1.10.0 (2026-12-28)
**New option: "Fewer losses to friendly fire"** (Mod Configuration Tool, tactics section, off by default)

- In field battles, artillery and shooters aimed at an enemy your units are fighting take another target. Without one, artillery holds its fire, other shooters only if they kill as many of yours as of theirs. Not in sieges. Thank you Lazy Eye and Dank for the reports.
- Measured on 30 battles, same starts with and without it: 29 victories both times, 810 men killed by their own side instead of 1,561, 366 units kept of 492 instead of 380. The units are lost against cavalry armies, so the choice is yours.
- Without MCT: `tactics_spare_own_men` in the config file.

**Fixed**

- Walled sieges: when you take back the infantry that leads the assault, the other units no longer wait for it (up to 4 minutes before).

**Compatibility**

- Ars Tactica 2 enabled too: Auto Combat AI stays off in that battle and the advisor says why, since both would command the same units.
- Two mods that command the enemy, Ultimate Battle Scripts (12 battles) and Adaptive Battle AI (6 field battles), work together with this one without an error. With the first, expect a harder enemy when your settlement is attacked.

## 1.9.2 (2026-12-27)
**Fixed**

- The game prepares one army ability at a time: a second one, cast during the preparation of the first, cancelled it, and two of them could go on cancelling each other until the end of the battle. The AI now waits its turn, for the abilities you cast yourself too.
- Army abilities: one refused by one of your units is now tried on another; strikes no longer aim at flying units; Ships of the Line and War Supplies go to the unit with the fewest shots left, Inevitable Fate to a lord or hero in the fight; Blood God's Shackles is now left to you.
- A unit you give to the AI again while it already has it keeps your own fire at will and skirmish settings for when you take it back.

**Tested**

- Twelve field battles against cavalry with extra army abilities (Tzeentch's and a Doomrocket, then Khorne's), same starts as 1.9.1: 12 victories out of 12 for both versions, 145 of 192 units kept (146 before), 368 seconds on average (374 before).
- Without them, a field battle and a walled siege go as in 1.9.1, to the second. 220 automated tests pass in the game.
- Checked by our tests only, not yet in a battle: flying units, Ships of the Line, War Supplies and Inevitable Fate.

## 1.9.1 (2026-12-26)
**Fixed: army abilities**

- Strikes that also hurt your own troops (Doomrocket, Storm of Fire, cannon volleys, tornadoes...) went at the enemy surrounded by most of your units. They now go at enemies with none of your units, nor your allies', around them; with no such place, they wait. Those that run on are sent away from your line.
- 25 abilities that go on one of your units (Gluttony, Protection of Quetzl, Relentless Rage...) were spent for nothing. They now work: heals on your most wounded unit in the fight, the others on your unit nearest the fight. Nothing is cast while you are choosing a target yourself.
- Left to you: Warpbomb and Touched by the Moon, which hurt the unit they are put on; nine curses that only go on an enemy unit and Arcane Surge, which did nothing when the mod cast them.

**Tested**

- Nine battles with a Doomrocket and Tzeentch's abilities given to the army, same starts as 1.9.0: 9 victories out of 9 for both versions. Against cavalry, 41 of 48 units kept instead of 22 (298 seconds on average instead of 358). Against a mixed army and in walled sieges, the same within a few seconds (90 of 96 units kept, 91 before).
- Four battles without them: two field battles and a walled siege go as in 1.9.0, to the second; a siege with an Empire army is won in 508 seconds with 17 units of 17 (517 seconds and 16 in 1.9.0).
- Gluttony, field battles: the healed unit goes up to 68 % of its hit points instead of down to 47 %.

## 1.9.0 (2026-12-25)
**New**

- Spectator camera (off by default): with your army in the hands of the AI, the camera goes from fight to fight by itself. Move it and it is yours again; the next view comes once you have left it alone for 15 seconds. Turn it on in the options, or in any battle with its hotkey ("Save Camera 8 / Toggle Spectator Camera" in the game's controls).
- "Spells cast by the AI" has a new choice, "No Winds of Magic": the AI only uses the abilities and spells that cost none, and all the winds stay yours. Thanks to 恭弥弥弥 for the idea.
- Players without MCT: both are added at the end of mod_config/auto_combat_ai_config.txt; your settings are kept.

**Fixed**

- The Dread Maw stays with the AI when it dives and comes back up. So does Malus when he turns into Tz'arkan in custom and multiplayer battles.
- Walled sieges: a unit with nothing left to do on a wall could stay there for up to two and a half minutes.
- Chase after the victory, with an option other than the default one: some units were left out, and the beta chase knows 13 more units.
- With a mod that changes the unit cards, the AI icons could stop updating.
- A unit that could no longer be controlled made the AI forget another one.

**Tested**

- Six walled sieges, same army and same starts as 1.8.0: 6 victories, 536 seconds on average, 78 of 96 units kept (1.8.0: 6 victories, 511 seconds, 80 of 96). Six more with an Empire army: 6 victories, 538 seconds, 100 of 102 kept (1.8.0: 6 victories, 536 seconds, 100 of 102).
- Open field, field defence and town defence: five battles, the same five victories as before, to the second.
- One field battle with SFO and one with Radious: two victories (10 units of 16 and 16 of 16 kept).
- The spectator camera was watched and measured in real battles, which go the same with or without it.
- Checked by our tests only, not yet in a battle: the Dread Maw, Malus and the chase.

## 1.8.0 (2026-12-23)
**Walled sieges you attack: three new rules, on by default**

- Your melee infantry leads. Shooters, cavalry, monsters and fast infantry follow once half of it is at the walls and the ladders are up.
- Cavalry, monsters, lords and artillery that have no way in break the nearest gate.
- A unit that comes no closer to the enemy for 30 seconds is sent in, until it fights.

**AI button**

- One click with nothing selected gives your whole army to the AI; the next click takes it back. With units selected, only those, as before.
- Your army given with one click: the units that arrive later go to the AI too.

**Options**

- "Start with units given to Auto Combat AI?" has a new choice, "Same as last battle": the units you kept stay with you in the next battle, by type and number, and the AI takes the rest.
- "Spells cast by the AI" also limits bound spells (from items and lords, no winds of magic).
- Players without MCT get every tactics option in mod_config/auto_combat_ai_config.txt.
- MCT shows the version of the mod and how to start. Many texts corrected in 12 languages (not reviewed by native speakers).
- At the battle after your first victory with the AI, the advisor asks for a thumbs-up. It appears once, never again.

**Fixed**

- An error in another mod's timer could stop every timer of the battle, ours included.
- "All but the lord" with an army arriving as a reinforcement: your lord stays with you.
- Unit cards stay fully visible when the army arrives after the start; the hotkey for rallied units works from the start; fewer wrong targets in the beta chase.
- With Better Battle AI enabled too, its two buttons covered ours: ours now stand beside them. With no room left in the bottom bar (another HUD mod), our buttons no longer stay at an old position.

**Tested**

- Walled sieges, 20 battles with 6 different armies: 20 won, 307 of 334 units kept. Compared on the same 12 sieges with two of them, before and after the new rules: 12 won each time, 145 units kept of 198 before, 180 after.
- Field battles and field defence: same results as the previous version. 202 automated tests pass.
- With Better Battle AI enabled too: 4 battles won out of 4 (field and walled siege). It improves the enemy's AI and gave no order to our units. Do not give the same units to both.
- Still hard: walled sieges with SFO (0 of 3 won in our tests), and armies made mostly of monsters.
- Thanks to perforin, raolong, FreddieM and Xherdos for the reports.

## 1.7.0 (2026-12-22)
**New**

- New option "Spells cast by the AI" in the Mod Configuration Tool, for the lords and heroes you give to the AI:
  - All (default): nothing changes, the game's AI casts what it wants.
  - No damage spells: only buffs, debuffs, healing and summons.
  - None: your casters fight, but cast no spell.
- Take a caster back with the AI button to cast the spells yourself: they return within about 2 seconds.
- Spells added by other mods are not limited. Thanks to San-Kyu, perforin and 捍卫 for the idea.

**Removed**

- Eight experimental settings that were always off and never helped.

**Tested**

- With "None", the AI spent no winds of magic in 3 field battles (39 to 49 without the limit). All 3 were won, but more slowly and with 37 of 48 units kept instead of 42: that is why the default stays on "All".
- With "No damage spells", all of Nagash's damage spells were off and he kept casting the others.
- With the default, 5 battles (field, field defence, siege) are identical to the previous version. 168 automated tests pass.

## 1.6.5 (2026-12-18)
**Changed**

- The AI button and the army abilities button moved away from the withdraw button: they now sit at the right end of the battle orders row, against the small round button, instead of right next to withdraw. On a 1600x900 screen the gap to withdraw grows from 10 to 105 pixels. Thanks to ratonmaicol281 and perforin for the report.

**Tested**

- Button positions read in game at the deployment and during the battle. 3 field battles: same results as 1.6.4. 174 automated tests pass.

## 1.6.4 (2026-12-17)
**Changed**

- A lord or hero given to the AI who drinks a potion or casts a boost is handed back to the AI 0.4 s after the cast instead of 1.5 s, so a lord who drank a speed potion keeps running into the fight instead of stopping short.

**Fixed**

- No more "ERROR!" from the Mod Configuration Tool in the game log at every load (no effect in game).
- A rare error in the unit selection no longer stops the game's own selection handling.

**Tested**

- 3 field battles where the lord drinks a speed potion, with and without the change: 3 wins each, 980 s in all instead of 1015 s, 47 of 48 units kept instead of 44. No lost victory in 9 more battles (3 sieges, 3 field defences, 3 field attacks). 174 automated tests pass.

## 1.6.3 (2026-12-17)
**Changed**

- When your army is caught in an ambush, it now counter-attacks with the whole army instead of letting the game's AI stand on the defensive. 1.6.2 did this for the army that sets the ambush; 1.6.3 does it for the ambushed army too.

**Tested**

- 3 test ambushes where an army of 27 units catches our 16 (lost either way, a very uneven fight): 2, 1 and 10 enemy units left standing at the end, against 13, 14 and 12 without the change; two of the three battles held until the time limit. 174 automatic checks inside the game. Battles other than ambushes do not change.

## 1.6.2 (2026-12-17)
**Changed**

- Ambush battles: the whole army now marches on the enemy army even when the enemy is much weaker. Before, against a weak enemy the march was left out (it only cost units in easy field wins), so in an ambush part of the army stood idle or chased at an angle. Thanks to perforin for the report.

**Fixed**

- Four small leftovers from AI General 3 found by new code checks (variables created by mistake); no change in battles.

**Tested**

- 12 ambush battles against mixed, cavalry and monster armies, with and without the change: all won. Against the weaker mixed army: 273 s on average instead of 280 s, all units kept, idle unit time down from 538 to 23 unit-seconds. Against cavalry and monsters (not weaker) nothing changes. 3 ordinary field battles identical to the second to 1.6.0, 173 automatic checks inside the game.

## 1.6.1 (2026-12-15)
**Removed**

- The 1.6.0 option "Winds of magic kept from the AI". A check battle showed the game does not lower the army's winds this way: the AI ended up with more winds, not fewer (it spent 52 against 39 without the option). Sorry for the noise. The 1.6.0 fix for lords and heroes stuck after an ability cast stays.

**Tested**

- Same code as 1.5.6 for battles plus the 1.6.0 cast fix: 6 battles identical to the second to 1.5.6 (measured for 1.6.0 with the option off), 171 automatic checks inside the game.

## 1.6.0 (2026-12-15)
**New option**

- "Winds of magic kept from the AI" (Mod Configuration Tool, slider 0 to 200, off by default): the game's AI may only spend the winds of magic above this reserve. The reserve is put aside during the battle and given back at the end. The game has no script call to stop the AI's spells, so the army's winds are lowered instead: your own spells cannot use that share either. Above your army's maximum, the AI casts no spell.

**Fixes**

- If the check after a lord's or hero's ability cast failed, the unit stayed marked as busy for the whole battle (no more casts, and a hurt lord was not sent back to the army). The error is now written to the battle log and the unit released.

**Tested**

- 6 battles identical to the second to 1.5.6 with the option off (mixed army and cavalry), no error in the logs; one battle with a reserve of 100: winds put aside and given back, victory; 174 automatic checks inside the game.

## 1.5.6 (2026-12-15)
**Fixes**

- With 1.5.5, a player's battle still stopped right after his army arrived as a reinforcement, with no error from the mod's own timers. Every battle timer (the game's, other mods', ours) now runs through a guard: one that fails stops alone, the rest of the battle goes on, and the battle log gets a line starting with TIMER_ERROR that names where it came from.
- A hurt lord kept by the mod to cast an ability is no longer sent back to the army in the middle of the cast.
- The battle log's FORCES line also gives the strength of your own army alone (army=).

**Tested**

- 6 battles identical to the second to 1.5.5 (mixed army and cavalry), no error in the logs; taking the lord back from the AI and giving him again, in a field battle and in a settlement siege: the battle goes on; 170 automatic checks inside the game.

## 1.5.5 (2026-12-15)
**Fixes**

- A player whose army joined a battle as a reinforcement saw our battle log stop and the AI button stop answering after taking a unit back. Every timer of the mod (AI button, hotkeys, reinforcement check, rally, chase) is now protected: an error there is written to the battle log (`CALLBACK_ERROR`) and no longer stops the others.
- With no unit of yours on the field yet, the attack plan now waits for your army to arrive; each start step is protected on its own.

**Tested**

- 6 battles identical to the second to 1.5.4 (mixed army and cavalry), no error in the logs; 168 automatic checks inside the game.

## 1.5.4 (2026-12-15)
**Fixes**

- When your army joins a battle as a reinforcement (arriving after the start), the battle log stopped at its first line. The start of our tactics is now protected: an error there is written to the log and no longer stops them, the first lines are written at once, and a line shows when your army enters.

**Tested**

- 5 battles identical to the second to 1.5.3 (mixed army, settlement attacks); settlement defence 3 victories out of 3; 163 automatic checks inside the game.

## 1.5.3 (2026-12-10)
**Fixes**

- A lord or hero that is shooting is no longer sent into a nearby melee: the order, repeated every 15 s, kept breaking off its fire.
- Two option tooltips that share their English text were left untranslated in some languages: they are translated now. The option texts on the campaign map were checked with the game in Chinese.

**Tested**

- 26 battles, no victory lost: 20 field battles (mixed, cavalry and monster armies) identical to the second to 1.5.2, 6 settlement attacks won as with 1.5.1; 157 automatic checks inside the game.

## 1.5.2 (2026-12-10)
**AI**

- A lord or hero standing out of a melee that at least 2 of your units fight within 60 m joins it after 15 s (field battles, above half its hit points). In our tests: no victory lost in 12 field battles against mixed and cavalry armies, 7 victories out of 8 against a monster army instead of 5, and more units kept against cavalry (78 out of 96 instead of 71).

**Fixes**

- The option texts (Mod Configuration Tool) showed in English on the campaign map while they were translated in the main menu and in battle: they now follow the game language there too. Checked in a French campaign.

**Tested**

- 26 battles against 1.5.1 behaviour (mixed, cavalry and monster armies), 154 automatic checks inside the game.

## 1.5.1 (2026-12-09)
**AI**

- Artillery commanded by Auto Combat AI no longer picks a single lord or hero as its target (most shots miss one entity): it aims at regiments instead. In our dwarf siege tests our artillery orders on lords and heroes went from 7 out of 71 to none, with 3 victories out of 3 both ways. Shots the game's own AI chooses are unchanged.

**Fixes**

- A lord who drinks a potion while the battle is being won keeps chasing the enemy instead of standing still for a few seconds.
- If the game refuses to schedule the end of a lord's potion or boost, the lord is given back to the AI at once instead of staying unused.
- An error in the defence-building part (siege defence) is written to the log instead of being passed to the game.

**Tested**

- Against 1.5.0, 6 seeds: field battles identical, settlement attacks 6 victories out of 6 for both versions. Nagash with the potion of speed: drunk about 55 m before contact, 3 victories out of 3. 151 automatic checks inside the game, on patch 9.0.6.

## 1.5.0 (2026-12-04)
**AI**

- Your lords and heroes now use their own charge and speed boosts when the AI commands them: the potion of speed and abilities such as Deadly Onslaught (not yet seen in our test battles) are used about 60 m before contact. Healing potions and fight boosts are left to the game's own AI, which already uses them.

**Stability**

- An error inside Auto Combat AI's battle script is now written to its log instead of being passed to the game: before, it could stop the battle's other timed scripts, other mods' included.

**Performance**

- The army abilities part reads each unit's position once per update instead of once per pair of units.

**Tested**

- Nagash carrying a potion of speed, 6 seeds against mixed and monster armies: 12 victories out of 12 with the new behaviour, 10 out of 12 without; monster battles about 100 seconds shorter on average, as many units kept.
- No change elsewhere: 13 scenarios (4 player armies against a mixed army, cavalry, monsters, settlement attack) replayed with 1.4.0's results (one settlement battle on a second run). 149 automatic checks inside the game.

## 1.4.0 (2026-12-03)
**Settlement defence**

- Towers and barricades are now also bought during the battle, not only during the deployment: when your supplies grow, and to rebuild what the enemy destroys (spots checked every 20 seconds).

**Performance**

- Big battles: each unit is read once per update instead of once per enemy (about three times less work with 80 units a side in our test).

**Compatibility**

- AI Generalissimus enabled together with Auto Combat AI is now detected like AI General 3 and AI Army Control: Auto Combat AI stays off in that battle and the advisor tells you why (both mods would give orders to the same units). The message names the three mods, in the 13 languages.

**Fixed**

- Settlement defence: the build log of one battle could end up in the next one, and the last tower bought just before the battle started was not counted in the log.

**Options**

- The presets now also switch "Build defences" on.

**Tested**

- Siege defence (a garrison of 14 against 10, 3 seeds): with building during the battle, 3 victories out of 3 (33 of 42 units kept) where 1.3.0 had 2 victories and one hold until the time limit (14 of 42 kept).
- Field battles (mixed, cavalry and monster armies) and settlement attack, 10 battles: 9 victories. The 6 of them also run the same day with 1.3.0 plus the new performance work gave exactly the same results (including one monster battle lost by both). 139 automatic checks inside the game.

## 1.3.0 (2026-12-03)
**New: the AI builds your defences**

- Defending a settlement with your army given to the AI: during the deployment, your supplies now buy towers and barricades. Spots that can take a tower come first, then the spots nearest the enemy; on each one the AI picks the best option your supplies still pay for. Thanks perforin for the idea!
- New option in the Mod Configuration Tool: "Build defences" (on by default). Turn it off to place them yourself. Your supplies are only spent when the AI commands at least three quarters of your army.

**AI**

- A wavering unit is no longer sent back into a fight while its morale is about to break; the AI keeps it until it steadies.

**Tested**

- Siege defence (a garrison of 14 against 10, 3 seeds): with the towers, 2 outright victories where the garrison could only hold until the time limit before (7 and 3 units kept instead of 6 and 1).
- Field battles (mixed, cavalry, monster and ranged armies) and sieges, 2 seeds each: 11 victories out of 11, same results as 1.2.2. 125 automatic checks inside the game.

## 1.2.2 (2026-12-02)
**Fixed**

- With Single Combat! installed, armies run by the AI no longer flee after a few seconds. Single Combat! adds its morale effects to your army as hidden army abilities, and Auto Combat AI was casting them all, one every 2 seconds. It now casts only the abilities shown on your army abilities bar. Thanks krishkrush for the report!
- Single Combat! duels: while a duel is on, the AI no longer gives orders to the units that Single Combat! has stopped, your duelling lord included.
- Defending a settlement: your units given to the AI now hold their position until the enemy is close, then join the fight (before, the mod's tactics stayed off in settlement battles you defend).

**Interface**

- The AI button now has a tooltip, which also says that the star next to it only switches the army abilities. Thanks perforin!

**Tested**

- With Single Combat! and a forced duel against a mixed army: lost 0/16 before the fix, won 16/16 after.
- Siege defence (a garrison of 14 against 10): held until the time limit with 4 units left instead of 3.
- Field battles and sieges as in 1.2.1, and 119 automatic checks inside the game.

## 1.2.1 (2026-12-02)
**Interface**

- The AI and army abilities buttons no longer disappear under the unit's own buttons (fire at will, skirmish) when you select a unit: they now keep a fixed place after them.

**AI**

- First contact: units that pick a target at the same moment now spread over the nearby enemies instead of all running at the nearest one (the "a few units per enemy" rule now applies from the first second).
- Javelins, throwing axes and other hybrid units keep their melee mode when the AI sends them at a target; only archers, missile cavalry and artillery are switched to missile mode.

**Fixed**

- After the victory, the chase releases your units normally again (an internal protection stayed on).

**Page**

- The Workshop page is now available in 16 languages.

**Tested**

- 30 automated battles against 1.2.0 (field battles against mixed, cavalry, monster and ranged armies, and sieges; 3 seeds each): every one won, sieges about 17 s faster on average.
- New defence tests: field defence against a mixed army, 3 of 3 won (same as 1.2.0); siege defence, a garrison of 14 alone against 10 attackers: the settlement holds until the time limit on every seed, while AI General 3 alone loses it.

## 1.2.0 (2026-12-02)
**AI**

- Field battles: against a much weaker enemy army, your army no longer marches on it as one block; your units take their own fights and win with fewer losses (same 6 test battles: same victories, 67 units kept instead of 61).
- Battles stay fully automatic: badly hurt cavalry and monsters are no longer pulled out and handed back to you by default. The option is still in MCT (experimental, off); when on, the unit now rests behind the army under the AI's control and fights again when an enemy comes close.
- Ogres, minotaurs, trolls and other monstrous infantry are now treated as large units in target choice.

**Interface**

- Army abilities button less flashy: a flat star, gold when on and grey when off, with no bright frame. Thanks Green Raven!

**Fixed**

- With "Write a battle log" on, the game could freeze up to 0.8 s at times while the log was saved.
- Army abilities button: switching it off and on again no longer changes when abilities are cast.

**Tested**

- New test bench: besides my Vampire Counts army, armies made of Empire, Dwarf, Khorne, Bretonnian and Lizardmen units, in field battles and sieges. Final build: 10 battles, 10 victories (field: 82 of 85 units kept; sieges: 71 of 85). The Empire siege, lost on time before the fixes of this version, is now won; AI General 3 alone did not win it either.
- 121 automated battles since 1.1.4, and 109 automatic checks inside the game.

## 1.1.4 (2026-12-01)
**AI**

- Badly hurt cavalry, chariots and monsters are now pulled out of the fight in sieges too. Same siege, 6 runs each: 10.7 of 16 units kept on average instead of 8.7, about 25 s faster.

**Corrected**

- The 1.1.3 numbers came from 3 battles only. Measured again over 21 field battles (and a test bench that now replays a battle exactly): 13.3 of 16 units kept on average with the withdrawal, 12.3 without, same duration. Still a gain, smaller than announced.

## 1.1.3 (2026-12-01)
**AI**

- Badly hurt cavalry, chariots and monsters (under 30% of their hit points, in melee) are pulled out of the fight in field battles: they are handed back to you and walk behind the army, so they are not lost. Same field battle, 3 runs: 14.3 of 16 units kept on average instead of 13.0 (one run with no loss at all), about 20 s longer. Option in MCT: *Pull badly hurt cavalry and monsters out*.

**Fixed**

- The AI and army abilities buttons follow the row of battle orders if it moves during the battle.

## 1.1.2 (2026-12-01)
**Fixed**

- With a large army, the AI button and the army abilities button were partly or fully hidden under the winds of magic dial (bottom right), so the army abilities button could not be clicked. Both buttons are now in the row of battle orders, right after the withdraw button. If another interface mod takes that place, they stay where they were.
- The army abilities button is now there from the deployment on (it only appeared once the battle had started).
- Monstrous infantry with "mon" in its unit key (morghasts, crypt horrors) now counts as a large unit for target choice: it is no longer sent head-on into spears.

## 1.1.1 (2026-12-01)
**Fixed**

- Cavalry cycle charges stayed off for players who updated from 1.0.0 with MCT: MCT had kept 1.0.0's setting (off). They are now on for everyone, as intended in 1.1.0. If you switched them off yourself in 1.1.0, switch them off again in MCT (section *Auto Combat AI Tactics*).

## 1.1.0 (2026-12-01)
**AI**

- Cavalry cycle charges, on by default in field battles: cavalry stuck in melee for 12 seconds pulls back 70 m, then charges again. Same field battle, 3 runs: victory in 320 to 326 s with 13 of 16 units left each time (1.0.0: 290 to 642 s, 7 to 15 units left).

**Fixed**

- Sieges: shooters avoided enemies already fighting your units, which on the walls means nearly all of them, so they stopped supporting the assault. Same siege, 3 runs: victory in 497 to 588 s with 10 to 13 units left (1.0.0: 430 to 749 s, 6 to 14 units left).

**Saves**: safe to update during a campaign. (Players who had 1.0.0 with MCT kept cycle charges off: fixed in 1.1.1.)

## 1.0.0 (2026-11-30)
First public version of Auto Combat AI, based on AI General 3 by paperpancake.

**Added**

- Tactics for the units you give to the AI: when you attack, the AI army is ordered to attack,
  and a unit that stands idle gets one order towards a useful target (enemies already fighting
  your units first, good matchups, one to three units per enemy), then goes back to the AI.
- Field battles: with (nearly) the whole army given to the AI, it marches on the enemy army
  with the game's own planner, and is ordered again when the lines meet.
- Army abilities: cast automatically once the melee starts, where most of your units fight,
  with an on/off button on the bottom bar.
- A badly wounded lord or hero fighting away from the army falls back to it.
- Presets in the options (MCT): Fully autonomous, Semi-automatic, Assistant only, Custom.

**AI**

- Measured on the same siege: AI General 3 alone did not win after 15 minutes; Auto Combat AI
  won in about 7 minutes (430 s) with 14 of 16 units left.

**Performance**

- About 1 ms of script time every 2 seconds in battle (3 ms at most, measured).

**Compatibility**

- If AI General 3 or AI Army Control is enabled too, Auto Combat AI stays off in battle and the
  advisor says why (both would control the same units).
- Multiplayer: only AI General 3's control; our tactics are not tested there yet.

**Localization**

- Options in the 13 languages of the game; English and French reviewed, corrections welcome.

**Known issues**

- Field defence is not validated yet (the experimental defence plan is off).
- Only one campaign save measured so far (Nagash); feedback on other factions is welcome.

**Saves and install**

- Subscribe and enable it in the launcher. Safe to add to or remove from an existing campaign
  (no campaign script; the options apply to every campaign).
