---
layout: "page"
lang: "cs"
title: "Auto Combat AI: automatická bitva a režim diváka, AI velí vaší armádě a vyhrává obléhání (na bázi AI General 3)"
description: "Nech AI ovládat celou tvou armádu, nebo jen vybrané jednotky, v bitvách Total War: WARHAMMER III a dívej se, jak vyhrává, včetně obléhání s hradbami."
---
# Auto Combat AI 1.14.0 (Total War: WARHAMMER III)

[Nainstalovat z Workshopu služby Steam](https://steamcommunity.com/sharedfiles/filedetails/?id=3848812442)

**Nech AI ovládat celou tvou armádu, nebo jen vybrané jednotky, v bitvách Total War: WARHAMMER III a dívej se, jak vyhrává, včetně obléhání s hradbami.**

Změřeno ve verzi 1.8.0: 20 vyhraných obléhání s hradbami z 20, se 6 různými armádami. Pokud ti funguje, palec nahoru pomůže ostatním hráčům ho najít.
*Přeloženo z angličtiny.*
Založeno na AI General 3, s novými bitevními taktikami, automatickými schopnostmi armády a předvolbami na jedno kliknutí. Jeden odběr, žádné závislosti (MCT volitelně). Funguje jako automatická bitva (autobattle, autopilot, AFK) nebo jako automatické rozhodnutí bitvy, které lze sledovat. Texty ve hře jsou česky.

## Otázky hráčů

### Existuje mod, který nechá AI ovládat celou moji armádu v Total War: WARHAMMER III?
Ano. **Auto Combat AI** svěří celou vaši armádu, nebo jen vybrané jednotky, bitevní AI. Stačí jedno kliknutí na tlačítko AI v bitvě, nebo předvolba, která to udělá v každé bitvě. Kteroukoli jednotku si můžete kdykoli vzít zpět. Funguje v polních bitvách i při obléhání, v útoku i v obraně.

### Můžu svou bitvu sledovat, místo abych použil automatické rozhodnutí?
Ano. Zvolte, že bitvu vybojujete, svěřte armádu AI a dívejte se. Možnost „Divácká kamera“ sama přesouvá kameru od jednoho střetu k druhému. Výsledek vychází ze skutečné bitvy, s vašimi jednotkami a terénem, takže může být lepší i horší než při automatickém rozhodnutí.

### Je AI General 3 ještě aktualizován? Co použít místo něj?
Na jeho stránce ve Workshopu stojí, že už se neaktualizuje, že nejspíš stále funguje a že ho mohou převzít jiní modeři. Auto Combat AI z něj vychází a je aktualizován (verze 1.14.0). Zachovává stejné tlačítko i zkratky a přidává útočný plán, rozkazy pro nečinné jednotky, automatické schopnosti armády a obléhání s hradbami. Zapněte jen jeden z nich.

### Dokáže za mě AI vyhrát obléhání s hradbami?
Bez overhaul modu: 20 vyhraných obléhání s hradbami z 20 ve verzi 1.8.0, se 6 různými armádami. S overhaulem SFO: 1 vyhrané ze 7, takže tato obléhání veďte sami.

### Mohu hrát za svého šlechtice sám, i z pohledu třetí osoby, zatímco AI vede zbytek armády?
Ano. Nechte si svého šlechtice (zařídí to poloautomatické nastavení, nebo ho vyberte a klikněte na tlačítko AI) a ostatní jednotky předejte AI. Od verze 1.14.0 jim tlačítko vedle tlačítka AI také nařídí šlechtice následovat: zůstávají kolem něj, jdou s ním a bojují s tím, co se přiblíží. „Držet zde“ a „Útočit“ jsou další dva rozkazy. S modem pro pohled třetí osoby (Derpy's Third-Person Battles) proběhla jedna zkušební bitva s oběma načtenými bez chyby; samotný pohled jsem nezkoušel. Tento pohled skryje rozhraní i tlačítko rozkazu: zvolte rozkaz předem.

### Které bitvy je lepší vést osobně?
Obléhání s hradbami s modem SFO a polní bitvy proti dvěma nepřátelským armádám, které jsou dohromady silnější než ta vaše: 0 vyhraných z 8. Proti živým armádám (ne nemrtvým) o síle 0,7- až 1,05násobku síly mé armády vyhrála AI 27 bitev z 36.

### Který mod je nejlepší na svěření armády AI?
Umí to několik modů: Auto Combat AI, AI Army Control, AI General: Unified Tactics, AI General 3. V mých testech nebyly mezi sebou porovnány všechny. Na stejné uložené pozici samotný AI General 3 ani po 15 minutách nevyhrál obléhání hrané za armádu Říše a samotný AI Army Control nevyhrál své obléhání ve stejném limitu (po jednom pokusu); Auto Combat AI je vyhrál. V pěti polních bitvách proti živým armádám o síle blízké té naší prohrál samotný AI General 3 všech pět; Auto Combat AI vyhrál 16 bitev z 24 ve stejných pěti střetnutích (každé se hrálo několikrát). V polních bitvách vyhrává i AI Army Control. Zkoušejte je po jednom: dva takové mody zapnuté zároveň dávají rozkazy stejným jednotkám.

### Některé vyhledávací nástroje tvrdí, že byl mod z Workshopu odstraněn. Je to pravda?
Ne. Je online a aktualizovaný. Steam vkládá do kódu každé stránky Workshopu skrytou větu „odstraněno z komunity“ a některé nástroje ji citují.

---
## Rychlý start
- Přihlaste se k odběru a zapněte *Auto Combat AI* v launcheru.
- V bitvě klikněte na **tlačítko AI** (spodní lišta, za bitevními rozkazy): celá vaše armáda bojuje sama. Dalším kliknutím ji vezmete zpět. S vybranými jednotkami platí jen pro ně.
- Pro bitvy bez vašeho zásahu: v Mod Configuration Tool zvolte předvolbu **Plně autonomní**. AI pak v každé bitvě dostane celou vaši armádu.

## Co dělá
- **Konec nečinných jednotek**: jednotka svěřená AI, která stojí nečinně, dostane jeden rozkaz k užitečnému cíli (nejprve nepřátelé, kteří už bojují s vašimi jednotkami, výhodné souboje, několik jednotek na nepřítele), a pak se hned vrátí AI.
- **Útočný plán**: když útočíte, vaše armáda AI vyrazí na nepřátelskou armádu jako celek (proti mnohem slabší armádě si jednotky volí vlastní souboje) a při střetu linií dostane nové rozkazy.
- **Schopnosti armády**: AI hry je nikdy nepoužívá; Auto Combat AI použije téměř všechny: údery tam, kde ušetří vaše jednotky, posily a léčení na vaše jednotky. Tlačítko zap./vyp. vedle tlačítka AI.
- **Rozkaz armádě** (1.14.0): jedno tlačítko pro všechny jednotky AI: útočit, následovat mého šlechtice, držet zde.
- **Plně automaticky**: žádná jednotka se vám nikdy nevrací; AI může odehrát celou bitvu.
- **Lordi a hrdinové**: těžce zraněný lord nebo hrdina bojující daleko od armády se k ní stáhne. Kouzla sesílá AI hry.
- **Po vítězství**: AI pronásleduje prchající nepřátele.

## Srovnání s AI General 3
| Funkce | AI General 3 | Auto Combat AI |
|---|---|---|
| Svěřit jednotky AI a vzít je zpět | Ano | Ano (stejné tlačítko a zkratky) |
| Útočný plán, když útočíte | Ne | Ano |
| Nečinné jednotky poslané zpět do boje | Ne | Ano |
| Schopnosti armády použité za vás | Ne | Ano, s tlačítkem zap./vyp. |
| Předvolby (jedno kliknutí) | Ne | 4 předvolby |
| Jazyky | Angličtina | 13 jazyků hry, stránka v 15 |

## Změřeno, ne slíbeno
Celá armáda svěřená AI, stejná uložená pozice kampaně, maximální rychlost:
- **Obléhání s hradbami** (1.8.0, 6 armád: Nagash, Impérium, Trpaslíci, Khorne, Bretonnie, Ještěrani): 20 vítězství z 20, zachováno 307 z 334 jednotek. Při obléhání s armádou Impéria samotný AI General 3: žádné vítězství ani po 15 minutách.
- **Polní bitva** (1.2.0, stejných 5 armád proti smíšené armádě): 5 vítězství z 5, zachováno 82 z 85 jednotek.
- **Obrana v poli** (vašich 16 jednotek napadených 11 jednotkami, 6 běhů): 6 vítězství z 6, průměrně 358 s, zachováno 78 z 96 jednotek. Samotný AI General 3: 857 s a zbyla 1 jednotka z 16.
Normální obtížnost. Tito nepřátelé byli nemrtví a slabší než my. Proti živým armádám o síle 0,7 až 1,05 naší: 27 vítězství z 36.

## Možnosti (Mod Configuration Tool, volitelné)

**Předvolby**: Plně autonomní, Poloautomatické (necháte si lorda, hrdiny se schopnostmi a schopnosti armády), Jen asistent (jednotky volíte vy), Vlastní. Dále: režim taktik, pomoc v polních bitvách a při obraně, prodlevy nečinnosti, schopnosti armády, ochrana lorda, záznam bitvy a všechny možnosti AI General 3. Experimentální možnosti zůstávají vypnuté.

## Kde funguje
- Pozemní bitvy v kampani: polní bitvy a obléhání, útok i obrana. Testováno s armádami 6 frakcí.
- Obrana tvých sídel: od 1.2.2 tvé jednotky drží pozice, dokud k nim nepřítel nedorazí, a od 1.3.0 tvé zásoby kupují věže a barikády (od 1.4.0 i během bitvy).
- Hra více hráčů: jen ovládání AI General 3; naše taktiky a schopnosti armády zůstávají vypnuté.
- Vlastní, příběhové bitvy a bitvy o přežití: stejné skripty, s našimi taktikami zatím netestováno.

## Kompatibilita
- **Nekombinujte s** AI General 3, AI Army Control, Ars Tactica 2, AI General: Unified Tactics ani AI Generalissimus (každý z nich dává rozkazy stejným jednotkám). S nimi zůstane Auto Combat AI vypnutý a rádce vám vysvětlí proč. Better Battle AI s ním funguje (vyhrané bitvy: 4 z 4): nedávejte oběma stejné jednotky.
- Lze bezpečně přidat do rozehrané kampaně nebo z ní odebrat (žádný skript kampaně).
- Mody jednotek a frakcí: měly by fungovat (jednotky se načítají ze hry).
- **Testováno s SFO a Radious**: polní bitvy vyhrány s oběma; obléhání s hradbami vyhráno s Radious, s SFO 1 ze 7.
- **Testováno se čtyřmi mody AI**: AI Coordinated Assault, Siege AI & Mechanics Overhaul, DeepWar AI, Hecleas AI Overhaul: 6 vyhraných bitev z 6.

## Známé problémy
- Dvě nepřátelské armády silnější než vaše v jedné polní bitvě: 0 vítězství z 8 v našich testech.
- Armády složené převážně z monster jsou nejtěžším protivníkem: AI vyhrává, ale ztrácí více jednotek. Pracuje se na tom.
- Výsledky obléhání se liší bitvu od bitvy (vlastní hledání cest hry u hradeb).
- Jiné překlady než anglický a francouzský zatím nezkontrolovali rodilí mluvčí.

## Časté dotazy

**Můžu si během bitvy vzít jednotku zpět?** Ano: vyberte ji a klikněte na tlačítko AI, nebo stiskněte Shift+F10: je vaše a AI má všechny ostatní. Chybí tlačítko AI? Shift+F10 bez výběru předá AI celou armádu.

**Používá AI kouzla mého lorda?** Ano, AI hry je sesílá za jednotky, které ovládá.

**Je MCT nutný?** Ne: tlačítko AI funguje i bez něj. Chcete-li AI svěřit celou armádu v každé bitvě, použijte v MCT předvolbu Plně autonomní.

**Jak si stojí proti AI Army Control?** V mých testech na stejné uložené pozici Auto Combat AI vyhrává obléhání, která samotný AI Army Control nevyhrál za 10 minut; v polních bitvách vyhrávají oba. Nezapínejte oba.

## Chyby a nápady
Pište do diskuze **Bug reports** (hlášení chyb) a uveďte: verzi modu, vaši frakci, typ bitvy (polní, obléhání, obrana), zapojené jednotky, co se stalo a vaše další mody. Přiložte také auto_combat_ai_log.txt (vedle Warhammer3.exe): mod ho zapisuje na konci každé bitvy a další bitva ho přepíše.

## Poslední změny

**1.14.0** (2027-01-01): tlačítko rozkazu armádě, klávesa pro kouzla AI, automatický začátek bitvy.

Celá historie je na kartě Change Notes (poznámky ke změnám).

## Poděkování
Založeno na [AI General 3](https://steamcommunity.com/sharedfiles/filedetails/?id=2799316652) od **paperpancake**, který vyzývá moddery, aby v něm pokračovali; ten sám vychází z AI General II od **Hambango** a **Decomposed**. Nepoužívá se žádný kód z jiných modů.
