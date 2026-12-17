# Auto Combat AI: public change notes (Steam Workshop)

Each version: English then French, as in the Workshop "Change Notes" tab.

---

## 1.6.3 (2026-12-17)

### English
**Changed**
- When your army is caught in an ambush, it now counter-attacks with the whole army instead of letting the game's AI stand on the defensive. 1.6.2 did this for the army that sets the ambush; 1.6.3 does it for the ambushed army too.

**Tested**
- 3 test ambushes where an army of 27 units catches our 16 (lost either way, a very uneven fight): 2, 1 and 10 enemy units left standing at the end, against 13, 14 and 12 without the change; two of the three battles held until the time limit. 174 automatic checks inside the game. Battles other than ambushes do not change.

### Français
**Modifié**
- Quand votre armée tombe dans une embuscade, elle contre-attaque maintenant avec toute l'armée au lieu de laisser l'IA du jeu rester sur la défensive. La 1.6.2 le faisait pour l'armée qui tend l'embuscade ; la 1.6.3 le fait aussi pour l'armée embusquée.

**Testé**
- 3 embuscades de test où une armée de 27 unités surprend nos 16 (perdues dans tous les cas, combat très déséquilibré) : 2, 1 et 10 unités ennemies encore debout à la fin, contre 13, 14 et 12 sans le changement ; deux des trois batailles ont tenu jusqu'à la limite de temps. 174 vérifications automatiques dans le jeu. Les batailles autres que les embuscades ne changent pas.

---

## 1.6.2 (2026-12-17)

### English
**Changed**
- Ambush battles: the whole army now marches on the enemy army even when the enemy is much weaker. Before, against a weak enemy the march was left out (it only cost units in easy field wins), so in an ambush part of the army stood idle or chased at an angle. Thanks to perforin for the report.

**Fixed**
- Four small leftovers from AI General 3 found by new code checks (variables created by mistake); no change in battles.

**Tested**
- 12 ambush battles against mixed, cavalry and monster armies, with and without the change: all won. Against the weaker mixed army: 273 s on average instead of 280 s, all units kept, idle unit time down from 538 to 23 unit-seconds. Against cavalry and monsters (not weaker) nothing changes. 3 ordinary field battles identical to the second to 1.6.0, 173 automatic checks inside the game.

### Français
**Modifié**
- Embuscades : toute l'armée marche maintenant sur l'armée ennemie même quand l'ennemi est bien plus faible. Avant, contre un ennemi faible, la marche n'était pas donnée (elle ne faisait que coûter des unités dans les victoires faciles en terrain), donc en embuscade une partie de l'armée restait inactive ou poursuivait en biais. Merci à perforin pour le signalement.

**Corrigé**
- Quatre petits restes d'AI General 3 trouvés par de nouveaux contrôles du code (variables créées par erreur) ; aucun changement en bataille.

**Testé**
- 12 embuscades contre des armées mixte, de cavalerie et de monstres, avec et sans le changement : toutes gagnées. Contre l'armée mixte, plus faible : 273 s en moyenne au lieu de 280 s, toutes les unités gardées, temps d'inaction passé de 538 à 23 unité-secondes. Contre la cavalerie et les monstres (pas plus faibles), rien ne change. 3 batailles de terrain ordinaires identiques à la seconde à la 1.6.0, 173 vérifications automatiques dans le jeu.

---

## 1.6.1 (2026-12-15)

### English
**Removed**
- The 1.6.0 option "Winds of magic kept from the AI". A check battle showed the game does not lower the army's winds this way: the AI ended up with more winds, not fewer (it spent 52 against 39 without the option). Sorry for the noise. The 1.6.0 fix for lords and heroes stuck after an ability cast stays.

**Tested**
- Same code as 1.5.6 for battles plus the 1.6.0 cast fix: 6 battles identical to the second to 1.5.6 (measured for 1.6.0 with the option off), 171 automatic checks inside the game.

### Français
**Retiré**
- L'option « Vents de magie réservés » de la 1.6.0. Une bataille de contrôle a montré que le jeu ne baisse pas les vents de l'armée de cette façon : l'IA finissait avec plus de vents, pas moins (52 dépensés contre 39 sans l'option). Désolé pour ce faux départ. La correction de la 1.6.0 pour les seigneurs et héros bloqués après le lancer d'une capacité reste.

**Testé**
- Même code que la 1.5.6 pour les batailles plus la correction de la 1.6.0 : 6 batailles identiques à la seconde à la 1.5.6 (mesurées pour la 1.6.0 avec l'option désactivée), 171 vérifications automatiques dans le jeu.

---

## 1.6.0 (2026-12-15)

### English
**New option**
- "Winds of magic kept from the AI" (Mod Configuration Tool, slider 0 to 200, off by default): the game's AI may only spend the winds of magic above this reserve. The reserve is put aside during the battle and given back at the end. The game has no script call to stop the AI's spells, so the army's winds are lowered instead: your own spells cannot use that share either. Above your army's maximum, the AI casts no spell.

**Fixes**
- If the check after a lord's or hero's ability cast failed, the unit stayed marked as busy for the whole battle (no more casts, and a hurt lord was not sent back to the army). The error is now written to the battle log and the unit released.

**Tested**
- 6 battles identical to the second to 1.5.6 with the option off (mixed army and cavalry), no error in the logs; one battle with a reserve of 100: winds put aside and given back, victory; 174 automatic checks inside the game.

### Français
**Nouvelle option**
- « Vents de magie réservés » (Mod Configuration Tool, réglette de 0 à 200, désactivée par défaut) : l'IA du jeu ne peut dépenser que les vents de magie au-dessus de cette réserve. La réserve est mise de côté pendant la bataille et rendue à la fin. Le jeu n'offre aucun appel de script pour arrêter les sorts de l'IA, donc les vents de l'armée sont baissés : vos propres sorts ne peuvent pas utiliser cette part non plus. Au-dessus du maximum de votre armée, l'IA ne lance aucun sort.

**Corrections**
- Si la vérification après le lancer d'une capacité d'un seigneur ou d'un héros échouait, l'unité restait marquée occupée toute la bataille (plus de lancer, et un seigneur blessé n'était plus renvoyé vers l'armée). L'erreur est maintenant écrite dans le journal de bataille et l'unité libérée.

**Testé**
- 6 batailles identiques à la seconde à la 1.5.6 avec l'option désactivée (armée mixte et cavalerie), aucune erreur dans les journaux ; une bataille avec une réserve de 100 : vents mis de côté puis rendus, victoire ; 174 vérifications automatiques dans le jeu.

---

## 1.5.6 (2026-12-15)

### English
**Fixes**
- With 1.5.5, a player's battle still stopped right after his army arrived as a reinforcement, with no error from the mod's own timers. Every battle timer (the game's, other mods', ours) now runs through a guard: one that fails stops alone, the rest of the battle goes on, and the battle log gets a line starting with TIMER_ERROR that names where it came from.
- A hurt lord kept by the mod to cast an ability is no longer sent back to the army in the middle of the cast.
- The battle log's FORCES line also gives the strength of your own army alone (army=).

**Tested**
- 6 battles identical to the second to 1.5.5 (mixed army and cavalry), no error in the logs; taking the lord back from the AI and giving him again, in a field battle and in a settlement siege: the battle goes on; 170 automatic checks inside the game.

### Français
**Corrections**
- Avec la 1.5.5, la bataille d'un joueur s'arrêtait encore juste après l'arrivée de son armée en renfort, sans erreur des minuteurs du mod. Tous les minuteurs de la bataille (du jeu, des autres mods, les nôtres) passent maintenant par une protection : celui qui échoue s'arrête seul, le reste de la bataille continue, et le journal de bataille reçoit une ligne commençant par TIMER_ERROR qui dit d'où il vient.
- Un seigneur blessé que le mod retient pour lancer une capacité n'est plus renvoyé vers l'armée en plein lancer.
- La ligne FORCES du journal de bataille donne aussi la force de votre seule armée (army=).

**Testé**
- 6 batailles identiques à la seconde à la 1.5.5 (armée mixte et cavalerie), aucune erreur dans les journaux ; seigneur repris à l'IA puis rendu, en bataille rangée et en siège de ville : la bataille continue ; 170 vérifications automatiques dans le jeu.

---

## 1.5.5 (2026-12-15)

### English
**Fixes**
- A player whose army joined a battle as a reinforcement saw our battle log stop and the AI button stop answering after taking a unit back. Every timer of the mod (AI button, hotkeys, reinforcement check, rally, chase) is now protected: an error there is written to the battle log (`CALLBACK_ERROR`) and no longer stops the others.
- With no unit of yours on the field yet, the attack plan now waits for your army to arrive; each start step is protected on its own.

**Tested**
- 6 battles identical to the second to 1.5.4 (mixed army and cavalry), no error in the logs; 168 automatic checks inside the game.

### Français
**Corrections**
- Un joueur dont l'armée arrivait en renfort voyait notre journal de bataille s'arrêter et le bouton IA ne plus répondre après avoir repris une unité. Tous les minuteurs du mod (bouton IA, raccourcis, renforts, ralliement, poursuite) sont maintenant protégés : une erreur y est écrite dans le journal (`CALLBACK_ERROR`) et n'arrête plus les autres.
- Sans aucune de vos unités encore sur le terrain, le plan d'attaque attend l'arrivée de votre armée ; chaque étape du démarrage est protégée à part.

**Testé**
- 6 batailles identiques à la seconde à la 1.5.4 (armée mixte et cavalerie), aucune erreur dans les journaux ; 168 vérifications automatiques dans le jeu.

---

## 1.5.4 (2026-12-15)

### English
**Fixes**
- When your army joins a battle as a reinforcement (arriving after the start), the battle log stopped at its first line. The start of our tactics is now protected: an error there is written to the log and no longer stops them, the first lines are written at once, and a line shows when your army enters.

**Tested**
- 5 battles identical to the second to 1.5.3 (mixed army, settlement attacks); settlement defence 3 victories out of 3; 163 automatic checks inside the game.

### Français
**Corrections**
- Quand votre armée rejoint une bataille en renfort (après le début), le journal de bataille s'arrêtait à sa première ligne. Le démarrage de nos tactiques est maintenant protégé : une erreur y est écrite dans le journal et ne les arrête plus, les premières lignes sont écrites tout de suite, et une ligne signale l'arrivée de votre armée.

**Testé**
- 5 batailles identiques à la seconde à la 1.5.3 (armée mixte, attaques de ville) ; défense de ville 3 victoires sur 3 ; 163 vérifications automatiques dans le jeu.

---

## 1.5.3 (2026-12-10)

### English
**Fixes**
- A lord or hero that is shooting is no longer sent into a nearby melee: the order, repeated every 15 s, kept breaking off its fire.
- Two option tooltips that share their English text were left untranslated in some languages: they are translated now. The option texts on the campaign map were checked with the game in Chinese.

**Tested**
- 26 battles, no victory lost: 20 field battles (mixed, cavalry and monster armies) identical to the second to 1.5.2, 6 settlement attacks won as with 1.5.1; 157 automatic checks inside the game.

### Français
**Corrections**
- Un seigneur ou un héros en train de tirer n'est plus envoyé dans une mêlée voisine : l'ordre, répété toutes les 15 s, interrompait son tir.
- Deux infobulles d'options qui partagent le même texte anglais restaient non traduites dans certaines langues : elles sont traduites. Les textes des options sur la carte de campagne ont été vérifiés avec le jeu en chinois.

**Testé**
- 26 batailles, aucune victoire perdue : 20 batailles rangées (armées mixtes, de cavalerie et de monstres) identiques à la seconde à la 1.5.2, 6 attaques de ville gagnées comme en 1.5.1 ; 157 vérifications automatiques dans le jeu.

---

## 1.5.2 (2026-12-10)

### English
**AI**
- A lord or hero standing out of a melee that at least 2 of your units fight within 60 m joins it after 15 s (field battles, above half its hit points). In our tests: no victory lost in 12 field battles against mixed and cavalry armies, 7 victories out of 8 against a monster army instead of 5, and more units kept against cavalry (78 out of 96 instead of 71).

**Fixes**
- The option texts (Mod Configuration Tool) showed in English on the campaign map while they were translated in the main menu and in battle: they now follow the game language there too. Checked in a French campaign.

**Tested**
- 26 battles against 1.5.1 behaviour (mixed, cavalry and monster armies), 154 automatic checks inside the game.

### Français
**IA**
- Un seigneur ou un héros resté hors d'une mêlée que livrent au moins 2 de vos unités à moins de 60 m la rejoint après 15 s (batailles rangées, au-dessus de la moitié de ses points de vie). Dans nos tests : aucune victoire perdue sur 12 batailles rangées contre des armées mixtes et de cavalerie, 7 victoires sur 8 contre une armée de monstres au lieu de 5, et plus d'unités gardées contre la cavalerie (78 sur 96 au lieu de 71).

**Corrections**
- Les textes des options (Mod Configuration Tool) restaient en anglais sur la carte de campagne alors qu'ils étaient traduits au menu principal et en bataille : ils suivent maintenant la langue du jeu là aussi. Vérifié dans une campagne en français.

**Testé**
- 26 batailles contre le comportement de la 1.5.1 (armées mixtes, de cavalerie et de monstres), 154 vérifications automatiques dans le jeu.

---

## 1.5.1 (2026-12-09)

### English
**AI**
- Artillery commanded by Auto Combat AI no longer picks a single lord or hero as its target (most shots miss one entity): it aims at regiments instead. In our dwarf siege tests our artillery orders on lords and heroes went from 7 out of 71 to none, with 3 victories out of 3 both ways. Shots the game's own AI chooses are unchanged.

**Fixes**
- A lord who drinks a potion while the battle is being won keeps chasing the enemy instead of standing still for a few seconds.
- If the game refuses to schedule the end of a lord's potion or boost, the lord is given back to the AI at once instead of staying unused.
- An error in the defence-building part (siege defence) is written to the log instead of being passed to the game.

**Tested**
- Against 1.5.0, 6 seeds: field battles identical, settlement attacks 6 victories out of 6 for both versions. Nagash with the potion of speed: drunk about 55 m before contact, 3 victories out of 3. 151 automatic checks inside the game, on patch 9.0.6.

### Français
**IA**
- L'artillerie commandée par Auto Combat AI ne vise plus un seigneur ou un héros seul (la plupart des tirs ratent une seule entité) : elle vise les régiments. Dans nos sièges de test avec les nains, nos ordres d'artillerie sur seigneurs et héros sont passés de 7 sur 71 à aucun, avec 3 victoires sur 3 dans les deux cas. Les tirs choisis par l'IA du jeu ne changent pas.

**Corrections**
- Un seigneur qui boit une potion pendant que la bataille est gagnée continue de poursuivre l'ennemi au lieu de rester immobile quelques secondes.
- Si le jeu refuse de programmer la fin de la potion ou du bonus d'un seigneur, le seigneur est rendu à l'IA tout de suite au lieu de rester inutilisé.
- Une erreur dans la construction des défenses (défense de ville) est écrite dans le journal au lieu d'être transmise au jeu.

**Testé**
- Contre la 1.5.0, 6 graines : batailles rangées identiques, attaques de ville 6 victoires sur 6 pour les deux versions. Nagash avec la potion de vitesse : bue à environ 55 m du contact, 3 victoires sur 3. 151 vérifications automatiques dans le jeu, sur le patch 9.0.6.

---

## 1.5.0 (2026-12-04)

### English
**AI**
- Your lords and heroes now use their own charge and speed boosts when the AI commands them: the potion of speed and abilities such as Deadly Onslaught (not yet seen in our test battles) are used about 60 m before contact. Healing potions and fight boosts are left to the game's own AI, which already uses them.

**Stability**
- An error inside Auto Combat AI's battle script is now written to its log instead of being passed to the game: before, it could stop the battle's other timed scripts, other mods' included.

**Performance**
- The army abilities part reads each unit's position once per update instead of once per pair of units.

**Tested**
- Nagash carrying a potion of speed, 6 seeds against mixed and monster armies: 12 victories out of 12 with the new behaviour, 10 out of 12 without; monster battles about 100 seconds shorter on average, as many units kept.
- No change elsewhere: 13 scenarios (4 player armies against a mixed army, cavalry, monsters, settlement attack) replayed with 1.4.0's results (one settlement battle on a second run). 149 automatic checks inside the game.

### Français
**IA**
- Vos seigneurs et héros utilisent maintenant leurs propres bonus de charge et de vitesse quand l'IA les commande : la potion de vitesse et des capacités comme Attaque Dévastatrice (pas encore vue dans nos batailles de test) sont utilisées à environ 60 m du contact. Les potions de soin et les bonus de combat restent à l'IA du jeu, qui les utilise déjà.

**Stabilité**
- Une erreur dans le script de bataille d'Auto Combat AI est maintenant écrite dans son journal au lieu d'être transmise au jeu : avant, elle pouvait arrêter les autres scripts minutés de la bataille, ceux des autres mods compris.

**Performances**
- La partie capacités d'armée lit la position de chaque unité une fois par mise à jour au lieu d'une fois par paire d'unités.

**Testé**
- Nagash avec une potion de vitesse, 6 graines contre des armées mixtes et de monstres : 12 victoires sur 12 avec le nouveau comportement, 10 sur 12 sans ; batailles contre les monstres environ 100 secondes plus courtes en moyenne, autant d'unités gardées.
- Aucun changement ailleurs : 13 scénarios (4 armées du joueur contre une armée mixte, cavalerie, monstres, attaque de ville) rejoués avec les résultats de la 1.4.0 (une bataille de ville au second essai). 149 vérifications automatiques dans le jeu.

---

## 1.4.0 (2026-12-03)

### English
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

### Français
**Défense des villes**
- Les tours et barricades sont maintenant aussi achetées pendant la bataille, pas seulement au déploiement : quand vos ressources augmentent, et pour reconstruire ce que l'ennemi détruit (emplacements vérifiés toutes les 20 secondes).

**Performances**
- Grandes batailles : chaque unité est lue une fois par mise à jour au lieu d'une fois par ennemi (environ trois fois moins de travail à 80 unités par camp dans notre test).

**Compatibilité**
- AI Generalissimus activé en même temps qu'Auto Combat AI est maintenant détecté comme AI General 3 et AI Army Control : Auto Combat AI reste désactivé dans cette bataille et le conseiller vous explique pourquoi (les deux mods donneraient des ordres aux mêmes unités). Le message cite les trois mods, dans les 13 langues.

**Corrigé**
- Défense de ville : le journal de construction d'une bataille pouvait se retrouver dans la suivante, et la dernière tour achetée juste avant la bataille n'était pas comptée dans le journal.

**Options**
- Les préréglages activent aussi « Construire les défenses ».

**Testé**
- Défense de siège (une garnison de 14 contre 10, 3 graines) : avec la construction pendant la bataille, 3 victoires sur 3 (33 unités gardées sur 42) là où la 1.3.0 faisait 2 victoires et une défense tenue jusqu'à la limite de temps (14 sur 42).
- Batailles de terrain (armées mixte, de cavalerie et de monstres) et attaque de ville, 10 batailles : 9 victoires. Les 6 rejouées le même jour avec la 1.3.0 et le nouveau calcul allégé donnent exactement les mêmes résultats (dont une bataille de monstres perdue des deux côtés). 139 vérifications automatiques dans le jeu.

---

## 1.3.0 (2026-12-03)

### English
**New: the AI builds your defences**
- Defending a settlement with your army given to the AI: during the deployment, your supplies now buy towers and barricades. Spots that can take a tower come first, then the spots nearest the enemy; on each one the AI picks the best option your supplies still pay for. Thanks perforin for the idea!
- New option in the Mod Configuration Tool: "Build defences" (on by default). Turn it off to place them yourself. Your supplies are only spent when the AI commands at least three quarters of your army.

**AI**
- A wavering unit is no longer sent back into a fight while its morale is about to break; the AI keeps it until it steadies.

**Tested**
- Siege defence (a garrison of 14 against 10, 3 seeds): with the towers, 2 outright victories where the garrison could only hold until the time limit before (7 and 3 units kept instead of 6 and 1).
- Field battles (mixed, cavalry, monster and ranged armies) and sieges, 2 seeds each: 11 victories out of 11, same results as 1.2.2. 125 automatic checks inside the game.

### Français
**Nouveau : l'IA construit vos défenses**
- En défense de ville avec votre armée confiée à l'IA : pendant le déploiement, vos ressources achètent maintenant des tours et des barricades. Les emplacements qui acceptent une tour d'abord, puis les plus proches de l'ennemi ; sur chacun, l'IA prend la meilleure option que vos ressources paient encore. Merci perforin pour l'idée !
- Nouvelle option dans le Mod Configuration Tool : « Construire les défenses » (activée par défaut). Désactivez-la pour les placer vous-même. Vos ressources ne sont dépensées que si l'IA commande au moins les trois quarts de votre armée.

**IA**
- Une unité qui vacille n'est plus renvoyée au combat quand son moral est sur le point de céder ; l'IA la garde jusqu'à ce qu'elle se reprenne.

**Testé**
- Défense de siège (une garnison de 14 contre 10, 3 graines) : avec les tours, 2 victoires nettes là où la garnison ne faisait que tenir jusqu'à la limite de temps (7 et 3 unités gardées au lieu de 6 et 1).
- Batailles de terrain (armées mixte, de cavalerie, de monstres et de tireurs) et sièges, 2 graines chacun : 11 victoires sur 11, mêmes résultats que la 1.2.2. 125 vérifications automatiques dans le jeu.

---

## 1.2.2 (2026-12-02)

### English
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

### Français
**Corrigé**
- Avec Single Combat! installé, les armées dirigées par l'IA ne fuient plus au bout de quelques secondes. Single Combat! ajoute ses effets de moral à votre armée sous forme de capacités d'armée cachées, et Auto Combat AI les lançait toutes, une toutes les 2 secondes. Il ne lance plus que les capacités affichées dans votre barre de capacités d'armée. Merci krishkrush pour le signalement !
- Duels de Single Combat! : pendant un duel, l'IA ne donne plus d'ordres aux unités que Single Combat! a arrêtées, votre seigneur en duel compris.
- Défense d'une ville : vos unités confiées à l'IA gardent maintenant leur position jusqu'à ce que l'ennemi soit proche, puis rejoignent le combat (avant, les tactiques du mod restaient inactives dans les batailles de ville que vous défendez).

**Interface**
- Le bouton IA a maintenant une infobulle, qui précise aussi que l'étoile à côté active seulement les capacités d'armée. Merci perforin !

**Testé**
- Avec Single Combat! et un duel forcé contre une armée mixte : perdu 0/16 avant le correctif, gagné 16/16 après.
- Défense de siège (une garnison de 14 contre 10) : tenue jusqu'à la limite de temps avec 4 unités au lieu de 3.
- Batailles de terrain et sièges comme en 1.2.1, et 119 vérifications automatiques dans le jeu.

---

## 1.2.1 (2026-12-02)

### English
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

### Français
**Interface**
- Les boutons de l'IA et des capacités d'armée ne disparaissent plus sous les boutons de l'unité (tir à volonté, escarmouche) quand vous sélectionnez une unité : ils gardent maintenant une place fixe après eux.

**IA**
- Premier contact : les unités qui choisissent une cible au même moment se répartissent maintenant sur les ennemis proches au lieu de toutes courir vers le plus proche (la règle « quelques unités par ennemi » s'applique dès la première seconde).
- Les javelots, haches de lancer et autres unités hybrides gardent leur mode corps à corps quand l'IA les envoie sur une cible ; seuls les archers, la cavalerie de tir et l'artillerie passent en mode tir.

**Corrigé**
- Après la victoire, la poursuite libère de nouveau vos unités normalement (une protection interne restait active).

**Page**
- La page Workshop est maintenant disponible en 16 langues.

**Testé**
- 30 batailles automatiques contre la 1.2.0 (batailles de terrain contre des armées mixte, de cavalerie, de monstres et de tireurs, et sièges ; 3 graines chacune) : toutes gagnées, sièges environ 17 s plus rapides en moyenne.
- Nouveaux tests en défense : défense en rase campagne contre une armée mixte, 3 victoires sur 3 (comme la 1.2.0) ; défense de siège, une garnison de 14 unités seule contre 10 assaillants : la ville tient jusqu'à la limite de temps sur chaque graine, alors qu'AI General 3 seul la perd.

---

## 1.2.0 (2026-12-02)

### English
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

### Français
**IA**
- Batailles de terrain : contre une armée ennemie beaucoup plus faible, votre armée ne marche plus sur elle d'un seul bloc ; vos unités prennent leurs propres combats et gagnent avec moins de pertes (mêmes 6 batailles de test : mêmes victoires, 67 unités gardées au lieu de 61).
- Les batailles restent entièrement automatiques : la cavalerie et les monstres très blessés ne sont plus retirés ni rendus par défaut. L'option reste dans MCT (expérimentale, désactivée) ; activée, l'unité se repose maintenant derrière l'armée sous le contrôle de l'IA et reprend le combat quand un ennemi approche.
- Les ogres, minotaures, trolls et autre infanterie monstrueuse sont maintenant traités comme des grandes unités dans le choix des cibles.

**Interface**
- Bouton des capacités d'armée plus discret : une étoile plate, dorée quand il est activé et grise quand il est désactivé, sans cadre vif. Merci Green Raven !

**Corrigé**
- Avec « Écrire un journal de bataille », le jeu pouvait se figer jusqu'à 0,8 s de temps en temps pendant l'enregistrement du journal.
- Bouton des capacités d'armée : le désactiver puis le réactiver ne change plus le moment où les capacités sont lancées.

**Testé**
- Nouveau banc de test : en plus de mon armée des Comtes Vampires, des armées faites d'unités de l'Empire, des Nains, de Khorne, de Bretonnie et des Hommes-lézards, en bataille de terrain et en siège. Version finale : 10 batailles, 10 victoires (terrain : 82 unités gardées sur 85 ; sièges : 71 sur 85). Le siège avec l'Empire, perdu au temps avant les corrections de cette version, est maintenant gagné ; AI General 3 seul ne le gagnait pas non plus.
- 121 batailles automatiques depuis la 1.1.4, et 109 vérifications automatiques dans le jeu.

---

## 1.1.4 (2026-12-01)

### English
**AI**
- Badly hurt cavalry, chariots and monsters are now pulled out of the fight in sieges too. Same siege, 6 runs each: 10.7 of 16 units kept on average instead of 8.7, about 25 s faster.

**Corrected**
- The 1.1.3 numbers came from 3 battles only. Measured again over 21 field battles (and a test bench that now replays a battle exactly): 13.3 of 16 units kept on average with the withdrawal, 12.3 without, same duration. Still a gain, smaller than announced.

### Français
**IA**
- La cavalerie, les chars et les monstres très blessés sont maintenant retirés du combat en siège aussi. Même siège, 6 essais chacun : 10,7 unités sur 16 gardées en moyenne au lieu de 8,7, environ 25 s plus rapide.

**Corrigé**
- Les chiffres de la 1.1.3 venaient de 3 batailles seulement. Mesuré à nouveau sur 21 batailles de terrain (avec un banc de test qui rejoue maintenant une bataille à l'identique) : 13,3 unités sur 16 gardées en moyenne avec le retrait, 12,3 sans, même durée. C'est toujours un gain, plus petit qu'annoncé.

---

## 1.1.3 (2026-12-01)

### English
**AI**
- Badly hurt cavalry, chariots and monsters (under 30% of their hit points, in melee) are pulled out of the fight in field battles: they are handed back to you and walk behind the army, so they are not lost. Same field battle, 3 runs: 14.3 of 16 units kept on average instead of 13.0 (one run with no loss at all), about 20 s longer. Option in MCT: [i]Pull badly hurt cavalry and monsters out[/i].

**Fixed**
- The AI and army abilities buttons follow the row of battle orders if it moves during the battle.

### Français
**IA**
- En bataille de terrain, la cavalerie, les chars et les monstres très blessés (sous 30 % de leurs points de vie, au corps à corps) sont retirés du combat : ils vous sont rendus et reculent derrière l'armée, pour ne pas les perdre. Même bataille de terrain, 3 essais : 14,3 unités sur 16 gardées en moyenne au lieu de 13,0 (un essai sans aucune perte), environ 20 s de plus. Option dans MCT : [i]Retirer la cavalerie et les monstres très blessés[/i].

**Corrigé**
- Les boutons IA et capacités d'armée suivent la rangée des ordres de bataille si elle bouge pendant la bataille.

---

## 1.1.2 (2026-12-01)

### English
**Fixed**
- With a large army, the AI button and the army abilities button were partly or fully hidden under the winds of magic dial (bottom right), so the army abilities button could not be clicked. Both buttons are now in the row of battle orders, right after the withdraw button. If another interface mod takes that place, they stay where they were.
- The army abilities button is now there from the deployment on (it only appeared once the battle had started).
- Monstrous infantry with "mon" in its unit key (morghasts, crypt horrors) now counts as a large unit for target choice: it is no longer sent head-on into spears.

### Français
**Corrigé**
- Avec une grande armée, le bouton IA et le bouton des capacités d'armée étaient en partie ou entièrement cachés sous le cadran des vents de magie (en bas à droite) : impossible de cliquer sur le bouton des capacités. Les deux boutons sont maintenant dans la rangée des ordres de bataille, juste après le bouton de retraite. Si un autre mod d'interface occupe cette place, ils restent où ils étaient.
- Le bouton des capacités d'armée est maintenant là dès le déploiement (il n'apparaissait qu'une fois la bataille commencée).
- L'infanterie monstrueuse dont la clé d'unité contient « mon » (morghasts, horreurs des cryptes) compte maintenant comme une grande unité pour le choix des cibles : elle n'est plus envoyée de face contre des lances.

---

## 1.1.1 (2026-12-01)

### English
**Fixed**
- Cavalry cycle charges stayed off for players who updated from 1.0.0 with MCT: MCT had kept 1.0.0's setting (off). They are now on for everyone, as intended in 1.1.0. If you switched them off yourself in 1.1.0, switch them off again in MCT (section [i]Auto Combat AI Tactics[/i]).

### Français
**Corrigé**
- Les charges en cycle de la cavalerie restaient désactivées pour les joueurs passés de la 1.0.0 avec MCT : MCT gardait le réglage de la 1.0.0 (désactivé). Elles sont maintenant activées pour tout le monde, comme prévu en 1.1.0. Si vous les aviez désactivées vous-même en 1.1.0, désactivez-les à nouveau dans MCT (section [i]Tactiques d'Auto Combat AI[/i]).

---

## 1.1.0 (2026-12-01)

### English
**AI**
- Cavalry cycle charges, on by default in field battles: cavalry stuck in melee for 12 seconds pulls back 70 m, then charges again. Same field battle, 3 runs: victory in 320 to 326 s with 13 of 16 units left each time (1.0.0: 290 to 642 s, 7 to 15 units left).

**Fixed**
- Sieges: shooters avoided enemies already fighting your units, which on the walls means nearly all of them, so they stopped supporting the assault. Same siege, 3 runs: victory in 497 to 588 s with 10 to 13 units left (1.0.0: 430 to 749 s, 6 to 14 units left).

**Saves**: safe to update during a campaign. (Players who had 1.0.0 with MCT kept cycle charges off: fixed in 1.1.1.)

### Français
**IA**
- Charges en cycle de la cavalerie, activées par défaut en bataille de terrain : une cavalerie bloquée 12 secondes au corps à corps recule de 70 m, puis charge à nouveau. Même bataille de terrain, 3 essais : victoire en 320 à 326 s avec 13 unités sur 16 à chaque fois (1.0.0 : 290 à 642 s, 7 à 15 unités).

**Corrigé**
- Sièges : les tireurs évitaient les ennemis déjà au contact de vos unités, c'est-à-dire presque tous ceux des murs, et ne soutenaient plus l'assaut. Même siège, 3 essais : victoire en 497 à 588 s avec 10 à 13 unités restantes (1.0.0 : 430 à 749 s, 6 à 14 unités).

**Sauvegardes** : mise à jour possible en cours de campagne. (Les joueurs passés de la 1.0.0 avec MCT gardaient les charges en cycle désactivées : corrigé en 1.1.1.)

---

## 1.0.0 (2026-11-30)

### English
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

### Français
Première version publique d'Auto Combat AI, basée sur AI General 3 de paperpancake.

**Ajouts**
- Tactiques pour les unités confiées à l'IA : quand vous attaquez, l'armée IA reçoit l'ordre
  d'attaquer, et une unité qui reste inactive reçoit un ordre vers une cible utile (ennemis déjà
  au contact d'abord, bons adversaires, une à trois unités par ennemi), puis revient à l'IA.
- Batailles de terrain : avec (presque) toute l'armée confiée à l'IA, elle marche sur l'armée
  ennemie avec le planificateur du jeu, et reçoit de nouveau l'ordre quand les lignes se rencontrent.
- Capacités d'armée : lancées automatiquement dès que la mêlée commence, là où le plus de vos
  unités se battent, avec un bouton marche/arrêt dans la barre du bas.
- Un seigneur ou un héros gravement blessé, loin de l'armée, se replie vers elle.
- Préréglages dans les options (MCT) : Totalement autonome, Semi-automatique, Assistant seul,
  Personnalisé.

**IA**
- Mesuré sur le même siège : AI General 3 seul ne gagnait pas après 15 minutes ; Auto Combat AI
  gagne en 7 minutes environ (430 s) avec 14 unités sur 16.

**Performances**
- Environ 1 ms de script toutes les 2 secondes en bataille (3 ms au plus, mesuré).

**Compatibilité**
- Si AI General 3 ou AI Army Control est aussi activé, Auto Combat AI reste éteint en bataille et
  le conseiller explique pourquoi (les deux contrôleraient les mêmes unités).
- Multijoueur : seul le contrôle d'AI General 3 ; nos tactiques n'y sont pas encore testées.

**Langues**
- Options dans les 13 langues du jeu ; anglais et français relus, corrections bienvenues.

**Problèmes connus**
- La défense en bataille de terrain n'est pas encore validée (le plan de défense expérimental est
  désactivé).
- Une seule sauvegarde de campagne mesurée pour l'instant (Nagash) ; retours bienvenus sur les
  autres factions.

**Sauvegardes et installation**
- Abonnez-vous et activez le mod dans le lanceur. Peut être ajouté ou retiré d'une campagne en
  cours (aucun script de campagne ; les options valent pour toutes les campagnes).
