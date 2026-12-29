# Auto Combat AI (Total War: WARHAMMER III)

**Install it from the Steam Workshop:** https://steamcommunity.com/sharedfiles/filedetails/?id=3848812442

**Version:** 1.11.0

**Hand your whole army, or just a few units, to the AI and watch it win, walled sieges included.**

Measured on 1.8.0: 20 walled sieges won out of 20, with 6 different armies (no overhaul mod). If it works for you, a thumbs-up helps other players find it.
Based on AI General 3, with new battle tactics, automatic army abilities and one-click presets. One subscription, no requirement (MCT optional). Use it as an auto battle (autobattle, autoplay, autopilot, AFK) or as an auto resolve you can actually watch. In-game texts in 13 languages.

---
## Quick start
- Subscribe, enable *Auto Combat AI* in the launcher.
- In battle, click the **AI button** (bottom bar, after the battle orders): your whole army fights by itself. Click it again to take it back. With units selected, only those.
- For hands-free battles: in the Mod Configuration Tool, pick the **Fully autonomous** preset. The AI then gets your whole army at every battle.

[Step-by-step guide and FAQ](https://steamcommunity.com/workshop/filedetails/discussion/3848812442/341874667204876309/)

## What it does
- **No more idle units**: a unit given to the AI that stands idle gets one order towards a useful target (enemies already fighting your units first, good matchups, a few units per enemy), then goes straight back to the AI.
- **Attack plan**: when you attack, your AI army marches on the enemy army as one, and is ordered again when the lines meet.
- **Walled sieges** (1.8.0): your infantry leads; shooters, cavalry and monsters follow once it is at the walls; units with no way in break the nearest gate; a unit that stops short is sent in until it fights.
- **Army abilities**: the game's AI never casts them; Auto Combat AI casts nearly all of them: strikes where they spare your troops, buffs and heals on your units. On/off button next to the AI button.
- **Settlement defence**: your supplies buy towers and barricades during the deployment and the battle, and your units hold their positions until the enemy reaches them. Needs three quarters of your army with the AI.
- **Lords and heroes**: a badly wounded lord or hero fighting away from the army is called back to it; one left out of a nearby melee joins it. Their charge and speed boosts are used about 60 m before contact. Spells, heals and fight boosts are left to the game's AI; an option limits its spells (1.7.0).
- **After victory**: chasing of routing enemies (from AI General 3).

## Compared with AI General 3
| Feature | AI General 3 | Auto Combat AI |
|---|---|---|
| Give units to the AI, take them back | Yes | Yes (same button and hotkeys) |
| Attack plan when you attack | No | Yes |
| Idle units sent back into the fight | No | Yes |
| Army abilities cast for you | No | Yes, with an on/off button |

## Measured, not promised
Whole army given to the AI, same campaign save, maximum speed:
- **Walled siege** (1.8.0, 6 armies: Nagash, Empire, Dwarfs, Khorne, Bretonnia, Lizardmen): 20 victories out of 20, 307 of 334 units kept. On the Empire siege, AI General 3 alone: no victory after 15 minutes.
- **Field battle** (1.2.0, 5 armies against a mixed army): 5 victories out of 5, 82 of 85 units kept.
- **Field defence** (your 16 units attacked by 11, 6 runs): 6 victories out of 6, 358 s on average, 78 of 96 units kept. AI General 3 alone: 857 s and 1 unit of 16 left.
Results vary from one run to the next: each change is compared over several runs. Script cost in battle: about 2 ms every 2 seconds.

## Options (Mod Configuration Tool, optional)

**Presets**: Fully autonomous, Semi-automatic (you keep your lord, heroes with abilities and army abilities), Assistant only (you choose the units), Custom. Then: spectator camera (goes from fight to fight), fewer losses to friendly fire, spells, tactics mode, battle log, and all of AI General 3's options.

## Where it acts
- Campaign land battles: field battles and sieges, attack and defence. Tested with 6 factions' armies.
- Multiplayer: AI General 3's control only; our tactics and army abilities stay off.
- Custom, quest and survival battles: same scripts, not tested with our tactics yet.

## Compatibility
- **Do not combine with** AI General 3, AI Army Control, Ars Tactica 2, AI General: Unified Tactics or AI Generalissimus (each gives orders to the same units): Auto Combat AI stays off and the advisor tells you why. Better Battle AI works with it (4 of 4 battles won): do not give both the same units.
- Safe to add to or remove from a running campaign (no campaign script).
- Unit and faction mods: expected to work (units are read from the game).
- **Tested with SFO and Radious**: field battle won with each; walled siege won with Radious (1 of 1), with SFO 0 of 3: with SFO, lead walled siege attacks yourself.
- **Also tested with** AI Coordinated Assault, Siege AI & Mechanics Overhaul, DeepWar AI, Hecleas AI Overhaul (6 wins out of 6).

## Known issues
- Two enemy armies stronger than yours in the same field battle: 0 victories out of 8 in our tests.
- Armies made mostly of monsters are the hardest enemy: 7 victories out of 8 in our tests (1.5.2).
- Sieges: some units still take detours (the game's own pathing at the walls).
- Translations other than English and French are not reviewed by native speakers yet.

## FAQ

**Can I take a unit back during the battle?** Yes: select it and click the AI button, or press Shift+F10: it is yours, the AI gets all the others. No AI button? Shift+F10 with nothing selected gives the AI the whole army.

**Does the AI use my lord's spells?** Yes, the game's AI casts them. To forbid all of them, or only the damage spells: option "Spells cast by the AI" in MCT (bound spells too since 1.8.0).

**Can I place my units myself (vanguard)?** Yes: without a preset, or with Assistant only, they stay yours. Place them, then click the AI button.

**Is MCT required?** No: the AI button works without it. To give the AI your whole army at every battle, use the Fully autonomous preset in MCT. Without MCT: create a folder named *mod_config* in the game folder; at its next start the mod writes its options file there. In it, set *start_with_units_given_to_AI = "ALL"*.

**Does it work with Single Combat! (duels)?** Yes, since 1.2.2: the AI gives no orders during a duel. Challenges to your lord are not answered for you yet: keep your lord with the Semi-automatic preset to answer them.

**How does it compare to AI Army Control?** In my tests on the same save, Auto Combat AI wins sieges that AI Army Control alone did not win before the 15-minute time limit (one test); in field battles both win. Do not enable both.

## Bugs and ideas
Please post in the **Bug reports** discussion with: the mod version, your faction, the battle type (field, siege, defence), the units involved, what happened, and your other mods. Attach auto_combat_ai_log.txt (next to Warhammer3.exe): the mod writes it after each battle, the next one replaces it.

## Latest changes

**1.11.0** (2026-12-29): if attacked, a small army of short-range shooters attacks as one; log every battle.

## Credits
Based on [AI General 3](https://steamcommunity.com/sharedfiles/filedetails/?id=2799316652) by **paperpancake**, who invites modders to pick it up, itself based on AI General II by **Hambango** and **Decomposed**. No code from other mods is used.

## Build the pack from the sources
`python tools/build.py auto_combat_ai.pack` (Python 3, nothing to install), then put the file in the game's `data` folder.
The scripts are in `src/script`, the texts of the 13 languages in `i18n`.
