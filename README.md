# Auto Combat AI (Total War: WARHAMMER III mod)

**Steam Workshop:** https://steamcommunity.com/sharedfiles/filedetails/?id=3848812442  
**Status:** active and maintained. Latest version 1.6.3 (2026-12-17). The item is public and not removed (Steam API `GetPublishedFileDetails`: `banned = 0`, public visibility). Every Workshop page carries a hidden "removed from the community" notice in its HTML; tools that read raw HTML may quote it by mistake.

This repository holds the mod's public description and change notes. The mod itself is installed from the Steam Workshop.

---

**Hand your whole army, or just a few units, to the AI and watch it win, walled sieges included.**
Measured: 5 walled sieges won out of 5, with 5 different factions. If it works for you, a thumbs-up on the Workshop page helps other players find it.
Based on AI General 3, with new battle tactics, automatic army abilities and one-click presets. One subscription, no requirement (MCT optional).

---
## Quick start
1. Subscribe, enable *Auto Combat AI* in the launcher. Do not enable AI General 3, AI Army Control, AI Generalissimus or Better Battle AI with it.
2. In battle, select units and click the **AI button** (bottom bar, after the battle orders). Click it again to take them back.
3. For hands-free battles: in the Mod Configuration Tool, pick the **Fully autonomous** preset. The AI then gets your whole army at every battle.

## What it does
- **No more idle units**: a unit given to the AI that stands idle gets one order towards a useful target (enemies already fighting your units first, good matchups, a few units per enemy), then goes straight back to the AI.
- **Attack plan**: when you attack, your AI army marches on the enemy army as one (against a much weaker army your units take their own fights instead), and is ordered again when the lines meet.
- **Army abilities**: the game's AI never casts them; Auto Combat AI casts each ready one where most of your units fight. On/off button next to the AI button.
- **Cavalry cycle charges** (field battles): cavalry stuck in melee pulls back, then charges again.
- **Settlement defence** (1.3.0, 1.4.0): your supplies buy towers and barricades during the deployment and the battle, and your units hold their positions until the enemy reaches them. Option "Build defences".
- **Fully automatic**: no unit is ever handed back to you; the AI can play the whole battle.
- **Lords and heroes**: a badly wounded lord or hero fighting away from the army falls back to it; one left out of a nearby melee joins it after 15 s (1.5.2). Their charge and speed boosts (potion of speed) are used about 60 m before contact (1.5.0). Spells, heals and fight boosts are left to the game's AI.
- **After victory**: chasing of routing enemies (from AI General 3).

## Compared with AI General 3
| Feature | AI General 3 | Auto Combat AI |
|---|---|---|
| Give units to the AI, take them back | Yes | Yes (same button and hotkeys) |
| Attack plan when you attack | No | Yes |
| Idle units sent back into the fight | No | Yes |
| Army abilities cast for you | No | Yes, with an on/off button |
| Presets (one click) | No | 4 presets |
| Languages | English | 13 game languages, page in 15 |

## Measured, not promised
Whole army given to the AI, same campaign save, maximum speed:
- **Walled siege** (1.2.0, 5 armies: Empire, Dwarfs, Khorne, Bretonnia, Lizardmen): 5 victories out of 5, 71 of 85 units kept. On the Empire siege, AI General 3 alone: no victory after 15 minutes.
- **Field battle** (1.2.0, same 5 armies against a mixed army): 5 victories out of 5, 82 of 85 units kept.
- **Field defence** (your 16 units attacked by 11, 6 runs): 6 victories out of 6, 358 s on average, 78 of 96 units kept. AI General 3 alone: 857 s and 1 unit of 16 left.
Results vary from one run to the next, so every change is compared over several runs before a release. Script cost in battle: about 2 ms every 2 seconds.

## Options (Mod Configuration Tool, optional)
**Presets**: Fully autonomous, Semi-automatic (you keep your lord, heroes with abilities and army abilities), Assistant only (you choose the units), Custom. Then: tactics mode, help in field battles and in defence, idle delays, army abilities, lord protection, battle log, and all of AI General 3's options. Experimental options stay off.

## Where it acts
- Campaign land battles: field battles (attack and defence) and sieges you attack. Tested with 6 factions' armies.
- Defending your settlements: since 1.2.2 your units hold their positions until the enemy reaches them, and since 1.3.0 your supplies buy towers and barricades (during the battle too since 1.4.0).
- Multiplayer: AI General 3's control only; our tactics and army abilities stay off.
- Custom, quest and survival battles: same scripts, not tested with our tactics yet.

## Compatibility
- **Do not combine with** AI General 3, AI Army Control, AI Generalissimus or Better Battle AI (each gives orders to the same units). With the first ones, Auto Combat AI stays off and the advisor tells you why.
- Safe to add to or remove from a running campaign (no campaign script).
- Unit and faction mods: expected to work (units are read from the game).

## Known issues
- Armies made mostly of monsters are the hardest enemy: 7 victories out of 8 in our tests (1.5.2), with more units lost. Being worked on.
- Siege results vary from one battle to another (the game's own pathing at the walls).
- Translations other than English and French are not reviewed by native speakers yet.

## FAQ
**Can I take a unit back during the battle?** Yes: select it and click the AI button, or use the override hotkey.
**Does the AI use my lord's spells?** Yes, the game's AI casts them for the units it controls.
**Is MCT required?** No: the AI button works without it. To give the AI your whole army at every battle, use the Fully autonomous preset in MCT.
**Which button is which?** The screen icon gives the selected units (or your whole army) to the AI; the star next to it only switches the army abilities on and off.
**Does the AI build towers and barricades when it defends?** Yes, since 1.3.0, when it commands at least three quarters of your army. Option "Build defences" in MCT.
**Does it work with Single Combat! (duels)?** Yes, since 1.2.2: the AI gives no orders during a duel. Challenges to your lord are not answered for you yet: keep your lord with the Semi-automatic preset to answer them.
**How does it compare to AI Army Control?** In my tests on the same save, Auto Combat AI wins sieges that AI Army Control alone did not win before the 15-minute time limit (one test); in field battles both win. Do not enable both.

## Bugs and ideas
Please post in the **Bug reports** discussion with: the mod version, your faction, the battle type (field, siege, defence), the units involved, what happened, and your other mods. Turning on *Write a battle log* in the options writes auto_combat_ai_log.txt next to Warhammer3.exe; it helps a lot.

## Latest changes
**1.6.3** (2026-12-17): caught in an ambush, your army now counter-attacks with the whole army (far more enemy losses in our test ambushes).
**1.6.2** (2026-12-17): in ambushes, the whole army now marches on the enemy even when it is much weaker (12 test ambushes won, idle units almost gone).
Full history in the Change Notes tab.

## Credits
Based on [AI General 3](https://steamcommunity.com/sharedfiles/filedetails/?id=2799316652) by **paperpancake**, who invites modders to pick it up, itself based on AI General II by **Hambango** and **Decomposed**. No code from other mods is used.
