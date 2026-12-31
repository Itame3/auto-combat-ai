---
layout: "page"
lang: "it"
title: "Auto Combat AI: battaglia automatica e modalità spettatore, l'IA controlla il tuo esercito e vince gli assedi (da AI General 3)"
description: "Lascia che l'IA controlli tutto il tuo esercito, o solo le unità che scegli, nelle battaglie di Total War: WARHAMMER III, e guardala vincere, assedi con mura compresi."
---
# Auto Combat AI 1.12.1 (Total War: WARHAMMER III)

[Installa da Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3848812442)

**Lascia che l'IA controlli tutto il tuo esercito, o solo le unità che scegli, nelle battaglie di Total War: WARHAMMER III, e guardala vincere, assedi con mura compresi.**

Misurato sulla 1.8.0: 20 assedi con mura vinti su 20, con 6 eserciti. Se ti è utile, un pollice in su aiuta altri a trovarlo.
*Tradotto dall'inglese.*
Basato su AI General 3, con nuove tattiche di battaglia, abilità d'esercito automatiche e preimpostazioni con un clic. Un solo abbonamento, nessun requisito (MCT facoltativo). Usalo come battaglia automatica (autobattle, pilota automatico, AFK) o come una risoluzione automatica da guardare. Testi in italiano nel gioco.

---
## Avvio rapido
- Iscriviti e attiva *Auto Combat AI* nel launcher.
- In battaglia, clicca sul **pulsante IA** (barra in basso, dopo gli ordini di battaglia): tutto il tuo esercito combatte da solo. Clicca di nuovo per riprenderlo. Con delle unità selezionate, solo quelle.
- Per battaglie in totale automatico: nel Mod Configuration Tool scegli la preimpostazione **Completamente autonomo**. L'IA riceve allora tutto il tuo esercito in ogni battaglia.

## Cosa fa
- **Basta unità inattive**: un'unità affidata all'IA che resta inattiva riceve un ordine verso un bersaglio utile (prima i nemici già impegnati con le tue unità, scontri favorevoli, poche unità per nemico), poi torna subito all'IA.
- **Piano d'attacco**: quando attacchi, il tuo esercito IA marcia compatto sull'esercito nemico (contro un esercito molto più debole le tue unità scelgono invece i propri scontri) e riceve un nuovo ordine quando le linee si incontrano.
- **Abilità d'esercito**: l'IA del gioco non le usa mai; Auto Combat AI le usa quasi tutte: gli attacchi dove risparmiano le tue truppe, potenziamenti e cure sulle tue unità. Pulsante di attivazione/disattivazione accanto al pulsante IA.
- **Completamente automatico**: nessuna unità ti viene mai restituita; l'IA può giocare l'intera battaglia.
- **Signori ed eroi**: un signore o un eroe gravemente ferito che combatte lontano dall'esercito ripiega verso di esso. Gli incantesimi li lancia l'IA del gioco.
- **Dopo la vittoria**: inseguimento dei nemici in rotta (da AI General 3).

## Confronto con AI General 3
| Funzione | AI General 3 | Auto Combat AI |
|---|---|---|
| Affidare unità all'IA e riprenderle | Sì | Sì (stesso pulsante e stesse scorciatoie) |
| Piano d'attacco quando attacchi | No | Sì |
| Unità inattive rimandate in combattimento | No | Sì |
| Abilità d'esercito usate al posto tuo | No | Sì, con un pulsante di attivazione/disattivazione |
| Preimpostazioni (un clic) | No | 4 preimpostazioni |
| Lingue | Inglese | 13 lingue del gioco, pagina in 15 |

## Misurato, non promesso
Tutto l'esercito affidato all'IA, stesso salvataggio di campagna, velocità massima:
- **Assedio con mura** (1.8.0, 6 eserciti: Nagash, Impero, Nani, Khorne, Bretonnia, Uomini Lucertola): 20 vittorie su 20, 307 unità su 334 conservate. Nell'assedio con l'Impero, AI General 3 da solo: nessuna vittoria dopo 15 minuti.
- **Battaglia campale** (1.2.0, gli stessi 5 eserciti contro un esercito misto): 5 vittorie su 5, 82 unità su 85 conservate.
- **Difesa in battaglia campale** (le tue 16 unità attaccate da 11, 6 prove): 6 vittorie su 6, 358 s in media, 78 unità su 96 conservate. AI General 3 da solo: 857 s e 1 unità su 16 rimasta.
Difficoltà normale. Questi nemici erano non morti e più deboli di noi. Contro eserciti viventi da 0,7 a 1,05 volte la nostra forza: 27 vittorie su 36.

## Opzioni (Mod Configuration Tool, facoltativo)

**Preimpostazioni**: Completamente autonomo, Semiautomatico (tieni il tuo signore, gli eroi con abilità e le abilità d'esercito), Solo assistente (scegli tu le unità), Personalizzata. Poi: modalità tattica, aiuto nelle battaglie campali e in difesa, tempi di inattività, abilità d'esercito, protezione del signore, registro di battaglia e tutte le opzioni di AI General 3. Le opzioni sperimentali restano disattivate.

## Dove agisce
- Battaglie terrestri di campagna: battaglie campali e assedi, in attacco e in difesa. Testato con eserciti di 6 fazioni.
- Difesa dei tuoi insediamenti: dalla 1.2.2 le tue unità tengono le posizioni finché il nemico non le raggiunge, e dalla 1.3.0 le tue provviste comprano torri e barricate (anche durante la battaglia dalla 1.4.0).
- Multigiocatore: solo il controllo di AI General 3; le nostre tattiche e le abilità d'esercito restano disattivate.
- Battaglie personalizzate, delle missioni e di sopravvivenza: stessi script, non ancora testate con le nostre tattiche.

## Compatibilità
- **Non combinare con** AI General 3, AI Army Control, Ars Tactica 2, AI General: Unified Tactics o AI Generalissimus (ognuna dà ordini alle stesse unità). Con questi, Auto Combat AI resta disattivato e il consigliere ti spiega perché. Better Battle AI funziona insieme (4 battaglie vinte su 4): non affidare le stesse unità a entrambe.
- Si può aggiungere a una campagna in corso o rimuovere da essa (nessuno script di campagna).
- Mod di unità e fazioni: dovrebbero funzionare (le unità vengono lette dal gioco).
- **Testato con SFO e Radious**: battaglie campali vinte con entrambi; assedio con mura vinto con Radious, con SFO 0 su 3.
- **Testato con quattro mod di IA**: AI Coordinated Assault, Siege AI & Mechanics Overhaul, DeepWar AI, Hecleas AI Overhaul: 6 battaglie vinte su 6.

## Problemi noti
- Due eserciti nemici più forti del tuo nella stessa battaglia campale: 0 vittorie su 8 nei nostri test.
- Gli eserciti composti soprattutto da mostri sono il nemico più duro: l'IA vince ma perde più unità. Ci stiamo lavorando.
- I risultati degli assedi variano da una battaglia all'altra (il pathfinding del gioco stesso sulle mura).
- Le traduzioni diverse dall'inglese e dal francese non sono ancora state riviste da madrelingua.

## FAQ

**Posso riprendere un'unità durante la battaglia?** Sì: selezionala e clicca sul pulsante IA, oppure premi Maiusc+F10: è tua, l'IA ha tutte le altre. Manca il pulsante IA? Maiusc+F10 senza selezione dà tutto l'esercito all'IA.

**L'IA usa gli incantesimi del mio signore?** Sì, l'IA del gioco li lancia per le unità che controlla.

**MCT è obbligatorio?** No: il pulsante IA funziona anche senza. Per affidare all'IA tutto il tuo esercito in ogni battaglia, usa la preimpostazione Completamente autonomo in MCT.

**Com'è rispetto ad AI Army Control?** Nei miei test sullo stesso salvataggio, Auto Combat AI vince assedi che AI Army Control da solo non ha vinto in 10 minuti; nelle battaglie campali vincono entrambi. Non attivarli entrambi.

## Bug e idee
Scrivi nella discussione **Bug reports** indicando: la versione della mod, la tua fazione, il tipo di battaglia (campale, assedio, difesa), le unità coinvolte, cosa è successo e le tue altre mod. Allega anche auto_combat_ai_log.txt (accanto a Warhammer3.exe): la mod lo scrive alla fine di ogni battaglia e la successiva lo sostituisce.

## Ultime modifiche

**1.12.1** (2026-12-31): prima della prima mischia, l'artiglieria tira prima sulla fanteria solo se il nemico ha un mostro gigante: altrove costava unità.

## Riconoscimenti
Basato su [AI General 3](https://steamcommunity.com/sharedfiles/filedetails/?id=2799316652) di **paperpancake**, che invita i modder a riprenderlo, a sua volta basato su AI General II di **Hambango** e **Decomposed**. Non viene usato codice di altre mod.
