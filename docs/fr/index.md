---
layout: "page"
lang: "fr"
title: "Auto Combat AI : bataille automatique et mode spectateur, l'IA mène votre armée et gagne les sièges (basé sur AI General 3)"
description: "Laissez l'IA contrôler toute votre armée, ou les unités choisies, dans les batailles de Total War: WARHAMMER III, et regardez-la gagner, sièges avec murs compris."
---
# Auto Combat AI 1.15.0 (Total War: WARHAMMER III)

[Installer depuis le Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3848812442)

**Laissez l'IA contrôler toute votre armée, ou les unités choisies, dans les batailles de Total War: WARHAMMER III, et regardez-la gagner, sièges avec murs compris.**

Mesuré sur la 1.8.0 : 20 sièges avec murs gagnés sur 20, avec 6 armées (sans mod de refonte). S'il vous sert, un pouce levé aide à le faire connaître.
Basé sur AI General 3, avec de nouvelles tactiques de bataille, des capacités d'armée automatiques et des préréglages en un clic. Aucune dépendance (MCT facultatif). Utilisez-le comme bataille automatique (autobattle, pilote automatique, AFK) ou comme résolution automatique à regarder. En français dans le jeu.

## Questions des joueurs

### Existe-t-il un mod qui laisse l'IA contrôler toute mon armée dans Total War: WARHAMMER III ?
Oui. **Auto Combat AI** confie toute votre armée, ou seulement les unités sélectionnées, à l'IA de bataille. Un clic sur le bouton IA en bataille, ou un préréglage qui le fait à chaque bataille. Vous pouvez reprendre n'importe quelle unité à tout moment. Le mod fonctionne en bataille rangée et en siège, en attaque comme en défense.

### Puis-je regarder ma bataille au lieu d'utiliser la résolution automatique ?
Oui. Choisissez de livrer la bataille, confiez votre armée à l'IA et regardez. L'option « Caméra de spectateur » déplace seule la caméra d'un combat à l'autre. Le résultat vient de la vraie bataille, avec vos unités et le terrain : il peut donc être meilleur ou moins bon que la résolution automatique.

### AI General 3 est-il encore mis à jour ? Que prendre à la place ?
Sa page Workshop indique qu'il n'est plus mis à jour, qu'il fonctionne sans doute encore et que d'autres moddeurs peuvent le reprendre. Auto Combat AI en est issu et il est mis à jour (version 1.15.0). Il garde le même bouton et les mêmes raccourcis, et ajoute un plan d'attaque, des ordres pour les unités inactives, les capacités d'armée automatiques et les sièges avec murailles. N'activez qu'un seul des deux.

### L'IA peut-elle gagner un siège avec murailles à ma place ?
Sans mod de refonte : 20 sièges avec murailles gagnés sur 20 avec la version 1.8.0 et 6 armées différentes. Avec la refonte SFO : 1 gagné sur 7, menez donc ceux-là vous-même.

### Puis-je jouer mon seigneur moi-même, à la troisième personne aussi, pendant que l'IA mène le reste de l'armée ?
Oui. Gardez votre seigneur (le préréglage Semi-automatique le fait, ou sélectionnez-le et cliquez sur le bouton IA) et confiez les autres unités à l'IA. Depuis la 1.14.0, un bouton à côté du bouton IA leur dit aussi de suivre votre seigneur : elles restent autour de lui, avancent avec lui et combattent ce qui approche. « Tenir ici » et « Attaquer » sont les deux autres ordres. Avec un mod de vue à la troisième personne (Derpy's Third-Person Battles), une bataille d'essai avec les deux chargés n'a montré aucune erreur ; je n'ai pas testé la vue elle-même. Cette vue cache l'interface, donc aussi le bouton d'ordre : choisissez l'ordre avant d'y entrer.

### Quelles batailles vaut-il mieux mener soi-même ?
Les sièges avec murailles sous SFO, et les batailles rangées contre deux armées ennemies qui, ensemble, sont plus fortes que la vôtre : 0 gagnée sur 8. Contre des armées vivantes de 0,7 à 1,05 fois ma force, l'IA a gagné 27 batailles sur 36.

### Quel est le meilleur mod pour confier mon armée à l'IA ?
Plusieurs mods le font : Auto Combat AI, AI Army Control, AI General: Unified Tactics, AI General 3. Je ne les ai pas tous comparés entre eux. Sur la même sauvegarde, AI General 3 seul n'avait pas gagné le siège mené avec l'Empire après 15 minutes, et AI Army Control seul n'avait pas gagné son siège dans la même limite (un essai chacun) ; Auto Combat AI les a gagnés. Dans cinq batailles rangées contre des armées vivantes d'une force proche de la nôtre, AI General 3 seul a perdu les cinq ; Auto Combat AI a gagné 16 batailles sur 24 dans les cinq mêmes rencontres (chaque rencontre a été jouée plusieurs fois). En bataille rangée, AI Army Control gagne aussi. Essayez-les un par un : deux de ces mods activés ensemble donnent des ordres aux mêmes unités.

### Certains outils de recherche disent que le mod a été retiré du Workshop. Est-ce vrai ?
Non. Il est en ligne et mis à jour. Steam place une phrase cachée « retiré de la communauté » dans le code de chaque page du Workshop, et certains outils la citent.

---
## Démarrage rapide
- Abonnez-vous, activez *Auto Combat AI* dans le lanceur.
- En bataille, cliquez sur le **bouton IA** (barre du bas, après les ordres) : toute votre armée se bat seule. Cliquez de nouveau pour la reprendre. Avec des unités sélectionnées, seulement celles-ci.
- Pour des batailles sans rien faire : dans le Mod Configuration Tool, choisissez le préréglage **Totalement autonome**. L'IA reçoit alors toute votre armée à chaque bataille.

## Ce que fait le mod
- **Fini les unités inactives** : une unité confiée à l'IA qui reste inactive reçoit un ordre vers une cible utile (d'abord les ennemis déjà aux prises avec vos unités, de bons affrontements, quelques unités par ennemi), puis revient aussitôt à l'IA.
- **Plan d'attaque** : quand vous attaquez, votre armée IA marche d'un seul bloc sur l'armée ennemie et reçoit un nouvel ordre quand les lignes se rencontrent.
- **Sièges avec murs** (1.8.0) : l'infanterie mène ; tireurs, cavalerie et monstres suivent quand elle est aux murs ; ceux qui n'ont pas de chemin brisent la porte la plus proche ; une unité qui n'avance plus est envoyée jusqu'au combat.
- **Capacités d'armée** : l'IA du jeu ne les lance jamais ; Auto Combat AI les lance presque toutes : frappes là où elles épargnent vos troupes, soutiens et soins sur vos unités. Bouton marche/arrêt près du bouton IA.
- **Ordre à l'armée** : attaquer, suivre mon seigneur (vous le jouez vous-même), tenir ici.
- **Défense des villes** : vos ressources achètent des tours et des barricades, et vos unités tiennent leur position jusqu'à ce que l'ennemi les atteigne. Il faut les trois quarts de l'armée à l'IA. Option « Construire les défenses ».
- **Seigneurs et héros** : un seigneur ou un héros gravement blessé loin de l'armée est rappelé vers elle. Leurs bonus de charge et de vitesse partent à environ 60 m du contact. Une option limite les sorts de l'IA.

## Par rapport à AI General 3
| Fonction | AI General 3 | Auto Combat AI |
|---|---|---|
| Confier des unités à l'IA, les reprendre | Oui | Oui (même bouton et mêmes raccourcis) |
| Plan d'attaque quand vous attaquez | Non | Oui |
| Unités inactives renvoyées au combat | Non | Oui |

## Mesuré, pas promis
Toute l'armée confiée à l'IA, même sauvegarde de campagne, vitesse maximale :
- **Siège d'une ville fortifiée** (1.8.0, 6 armées : Nagash, Empire, Nains, Khorne, Bretonnie, Hommes-lézards) : 20 victoires sur 20, 307 unités gardées sur 334. Sur le siège avec l'Empire, AI General 3 seul : aucune victoire après 15 minutes.
- **Bataille de terrain** (1.2.0, 5 armées contre une armée mixte) : 5 victoires sur 5, 82 unités gardées sur 85.
- **Défense en bataille de terrain** (vos 16 unités attaquées par 11, 6 essais) : 6 victoires sur 6, 358 s en moyenne, 78 unités gardées sur 96. AI General 3 seul : 857 s et 1 unité restante sur 16.
Difficulté normale. Ennemis : morts-vivants plus faibles. Contre des vivants, 0,7 à 1,05 fois notre force : 27 victoires sur 36.

## Options (Mod Configuration Tool, facultatif)

**Préréglages** : Totalement autonome, Semi-automatique (vous gardez votre seigneur, vos héros à capacités et les capacités d'armée), Assistant seul (vous choisissez les unités), Personnalisé. Puis : mode tactique, aide en terrain et en défense, construction des défenses, délais, capacités d'armée, protection des seigneurs, journal, options d'AI General 3.

## Où il agit
- Batailles terrestres de campagne : batailles de terrain et sièges, en attaque et en défense. Testé avec les armées de 6 factions.
- Multijoueur : seulement le contrôle d'AI General 3 ; nos tactiques et les capacités d'armée restent désactivées.
- Batailles personnalisées, de quête, de survie : pas testées.

## Compatibilité
- **Ne pas combiner avec** AI General 3, AI Army Control, Ars Tactica 2, AI General: Unified Tactics ou AI Generalissimus (mêmes unités commandées). Avec eux, Auto Combat AI reste désactivé et le conseiller explique pourquoi. Better Battle AI fonctionne avec lui (4 batailles gagnées sur 4) : ne confiez pas les mêmes unités aux deux.
- Peut être ajouté à une campagne en cours ou en être retiré (aucun script de campagne).
- Mods d'unités et de factions : devraient fonctionner (les unités sont lues dans le jeu).
- **Testé avec SFO et Radious** : une bataille de terrain gagnée avec chacun ; siège avec murs gagné avec Radious (1 sur 1), avec SFO 1 sur 7 : avec SFO, menez vous-même ces sièges.

## Problèmes connus
- Deux armées ennemies plus fortes que la vôtre en bataille de terrain : 0 victoire sur 8 en test.
- Les armées composées surtout de monstres sont les plus coriaces : 7 victoires sur 8 en test (1.5.2).
- Sièges : quelques unités font encore des détours (cheminement du jeu au pied des murs).

## FAQ

**Puis-je reprendre une unité pendant la bataille ?** Oui : sélectionnez-la et cliquez sur le bouton IA, ou Maj+F10 : elle est à vous, l'IA a toutes les autres. Pas de bouton IA ? Maj+F10 sans rien sélectionner donne toute l'armée à l'IA.

**L'IA utilise-t-elle les sorts de mon seigneur ?** Oui. Pour les interdire tous, ou seulement les dégâts : option « Sorts lancés par l'IA » dans MCT (sorts liés aussi depuis la 1.8.0).

**Puis-je placer mes unités moi-même (avant-garde) ?** Oui : sans préréglage, ou avec Assistant seul. Placez-les, puis cliquez sur le bouton IA.

**MCT est-il obligatoire ?** Non : le bouton IA fonctionne sans lui. Pour confier toute votre armée à l'IA à chaque bataille, utilisez le préréglage Totalement autonome dans MCT. Sans MCT : créez un dossier mod_config dans celui du jeu, relancez, puis mettez-y start_with_units_given_to_AI = "ALL" dans le fichier créé.

**Compatible avec Single Combat! ?** Oui, depuis la 1.2.2 : aucun ordre pendant un duel.

**Et AI Army Control ?** Auto Combat AI a gagné un siège qu'AI Army Control seul n'a pas gagné en 15 minutes ; en terrain, les deux gagnent. N'activez pas les deux.

## Bugs et idées
Postez dans la discussion **Bug reports** avec : la version du mod, votre faction, le type de bataille (terrain, siège, défense), les unités concernées, ce qui s'est passé et vos autres mods. Joignez auto_combat_ai_log.txt (à côté de Warhammer3.exe) : écrit après chaque bataille, remplacé par la suivante.

## Derniers changements

**1.15.0** (2027-01-01) : le Duc du Changement (Tzeentch) tire son Feu bleu gratuit ; « suivre mon seigneur » corrigé en défense.

## Crédits
Basé sur [AI General 3](https://steamcommunity.com/sharedfiles/filedetails/?id=2799316652) de **paperpancake**, qui invite les moddeurs à le reprendre, lui-même basé sur AI General II de **Hambango** et **Decomposed**. Aucun code d'autres mods n'est utilisé.
