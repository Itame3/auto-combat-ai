---
layout: "page"
lang: "it"
title: "Auto Combat AI: battaglia automatica e modalità spettatore, l'IA controlla il tuo esercito e vince gli assedi (da AI General 3)"
description: "Lascia che l'IA controlli tutto il tuo esercito, o solo le unità che scegli, nelle battaglie di Total War: WARHAMMER III, e guardala vincere, assedi con mura compresi."
---
# Auto Combat AI 1.15.0 (Total War: WARHAMMER III)

[Installa da Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3848812442)

**Lascia che l'IA controlli tutto il tuo esercito, o solo le unità che scegli, nelle battaglie di Total War: WARHAMMER III, e guardala vincere, assedi con mura compresi.**

Misurato sulla 1.8.0: 20 assedi con mura vinti su 20, con 6 eserciti. Se ti è utile, un pollice in su aiuta altri a trovarlo.
*Tradotto dall'inglese.*
Basato su AI General 3, con nuove tattiche di battaglia, abilità d'esercito automatiche e preimpostazioni con un clic. Un solo abbonamento, nessun requisito (MCT facoltativo). Usalo come battaglia automatica (autobattle, pilota automatico, AFK) o come una risoluzione automatica da guardare. Testi in italiano nel gioco.

## Domande dei giocatori

### Esiste una mod che lascia controllare all'IA tutto il mio esercito in Total War: WARHAMMER III?
Sì. **Auto Combat AI** affida all'IA di battaglia tutto il tuo esercito, o solo le unità che selezioni. Basta un clic sul pulsante IA in battaglia, oppure una preimpostazione che lo fa in ogni battaglia. Puoi riprendere qualsiasi unità in ogni momento. Funziona nelle battaglie campali e negli assedi, in attacco e in difesa.

### Posso guardare la mia battaglia invece di usare la risoluzione automatica?
Sì. Scegli di combattere la battaglia, affida il tuo esercito all'IA e guarda. L'opzione "Telecamera da spettatore" sposta da sola la telecamera da uno scontro all'altro. Il risultato viene dalla battaglia vera, con le tue unità e il terreno, quindi può essere migliore o peggiore di quello della risoluzione automatica.

### AI General 3 viene ancora aggiornata? Cosa posso usare al suo posto?
La sua pagina del Workshop dice che non viene più aggiornata, che probabilmente funziona ancora e che altri modder possono riprenderla. Auto Combat AI si basa su di essa e viene aggiornata (versione 1.15.0). Mantiene lo stesso pulsante e le stesse scorciatoie, e aggiunge un piano d'attacco, ordini per le unità inattive, abilità dell'esercito automatiche e assedi con mura. Attiva solo una delle due.

### L'IA può vincere un assedio con mura al posto mio?
Senza mod overhaul: 20 assedi con mura vinti su 20 con la versione 1.8.0, con 6 eserciti diversi. Con l'overhaul SFO: 1 vinto su 7, quindi quelli guidali tu.

### Posso giocare io il mio lord, anche in terza persona, mentre l'IA guida il resto dell'esercito?
Sì. Tieni il tuo lord (lo fa la preimpostazione Semiautomatico, oppure selezionalo e clicca il pulsante IA) e affida le altre unità all'IA. Dalla 1.14.0 un pulsante accanto a quello dell'IA ordina loro anche di seguire il tuo lord: gli restano attorno, si muovono con lui e combattono ciò che si avvicina. "Tenere qui" e "Attaccare" sono gli altri due ordini. Con un mod in terza persona (Derpy's Third-Person Battles), una battaglia di prova con entrambi caricati non ha dato errori; non ho provato la visuale in sé. Quella visuale nasconde l'interfaccia, anche il pulsante dell'ordine: scegli l'ordine prima di entrarci.

### Quali battaglie è meglio guidare di persona?
Gli assedi con mura con SFO, e le battaglie campali contro due eserciti nemici che insieme sono più forti del tuo: 0 vinte su 8. Contro eserciti di viventi (non di Nonmorti) con una forza da 0,7 a 1,05 volte la mia, l'IA ha vinto 27 battaglie su 36.

### Qual è la mod migliore per affidare il mio esercito all'IA?
Lo fanno diverse mod: Auto Combat AI, AI Army Control, AI General: Unified Tactics, AI General 3. Non le ho confrontate tutte tra loro. Sullo stesso salvataggio, AI General 3 da sola non aveva ancora vinto dopo 15 minuti l'assedio giocato con l'esercito dell'Impero, e AI Army Control da sola non aveva vinto il suo assedio entro lo stesso limite (una prova ciascuna); Auto Combat AI li ha vinti. In cinque battaglie campali contro eserciti di viventi di forza vicina alla nostra, AI General 3 da sola le ha perse tutte e cinque; Auto Combat AI ha vinto 16 battaglie su 24 negli stessi cinque scontri (ogni scontro è stato giocato più volte). Nelle battaglie campali vince anche AI Army Control. Provale una alla volta: due di queste mod attive insieme danno ordini alle stesse unità.

### Alcuni strumenti di ricerca dicono che la mod è stata rimossa dal Workshop. È vero?
No. È online e viene aggiornata. Steam inserisce una frase nascosta, "rimosso dalla comunità", nel codice di ogni pagina del Workshop, e alcuni strumenti la citano.

---
## Avvio rapido
- Iscriviti e attiva *Auto Combat AI* nel launcher.
- In battaglia, clicca sul **pulsante IA** (barra in basso, dopo gli ordini di battaglia): tutto il tuo esercito combatte da solo. Clicca di nuovo per riprenderlo. Con delle unità selezionate, solo quelle.
- Per battaglie in totale automatico: nel Mod Configuration Tool scegli la preimpostazione **Completamente autonomo**. L'IA riceve allora tutto il tuo esercito in ogni battaglia.

## Cosa fa
- **Basta unità inattive**: un'unità affidata all'IA che resta inattiva riceve un ordine verso un bersaglio utile (prima i nemici già impegnati con le tue unità, scontri favorevoli, poche unità per nemico), poi torna subito all'IA.
- **Piano d'attacco**: quando attacchi, il tuo esercito IA marcia compatto sull'esercito nemico (contro un esercito molto più debole le tue unità scelgono invece i propri scontri) e riceve un nuovo ordine quando le linee si incontrano.
- **Abilità d'esercito**: l'IA del gioco non le usa mai; Auto Combat AI le usa quasi tutte: gli attacchi dove risparmiano le tue truppe, potenziamenti e cure sulle tue unità. Pulsante di attivazione/disattivazione accanto al pulsante IA.
- **Ordine all'esercito** (1.14.0): un pulsante per tutte le unità dell'IA: attaccare, seguire il mio lord, tenere qui.
- **Completamente automatico**: nessuna unità ti viene mai restituita; l'IA può giocare l'intera battaglia.
- **Signori ed eroi**: un signore o un eroe gravemente ferito che combatte lontano dall'esercito ripiega verso di esso. Gli incantesimi li lancia l'IA del gioco.
- **Dopo la vittoria**: l'IA insegue i nemici in rotta.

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
- **Testato con SFO e Radious**: battaglie campali vinte con entrambi; assedio con mura vinto con Radious, con SFO 1 su 7.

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

**1.15.0** (2027-01-01): il Signore del Mutamento usa il suo Fuoco blu gratuito; "seguire il mio lord" corretto in difesa.

## Riconoscimenti
Basato su [AI General 3](https://steamcommunity.com/sharedfiles/filedetails/?id=2799316652) di **paperpancake**, che invita i modder a riprenderlo, a sua volta basato su AI General II di **Hambango** e **Decomposed**. Non viene usato codice di altre mod.
