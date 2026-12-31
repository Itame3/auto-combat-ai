---
layout: "page"
lang: "de"
title: "Auto Combat AI: automatische Schlacht & Zuschauermodus, KI steuert Eure Armee, gewinnt Belagerungen (auf Basis von AI General 3)"
description: "Lasst die KI Eure ganze Armee oder nur gewählte Einheiten in Schlachten von Total War: WARHAMMER III steuern und seht ihr beim Siegen zu, auch bei Belagerungen mit Mauern."
---
# Auto Combat AI 1.12.1 (Total War: WARHAMMER III)

[Im Steam Workshop installieren](https://steamcommunity.com/sharedfiles/filedetails/?id=3848812442)

**Lasst die KI Eure ganze Armee oder nur gewählte Einheiten in Schlachten von Total War: WARHAMMER III steuern und seht ihr beim Siegen zu, auch bei Belagerungen mit Mauern.**

Gemessen mit 1.8.0: 20 von 20 Belagerungen mit Mauern gewonnen, mit 6 Armeen. Gefällt es Euch? Ein Daumen hoch hilft anderen beim Finden.
*Aus dem Englischen.*
Basiert auf AI General 3, mit neuen Schlachttaktiken, automatischen Armeefähigkeiten und Voreinstellungen per Klick. Ein Abonnement, keine Abhängigkeit (MCT optional). Nutzt ihn als automatische Schlacht (Autobattle, Autopilot, AFK) oder als automatisches Gefecht zum Zuschauen. Texte im Spiel auf Deutsch.

---
## Schnellstart
- Abonniert den Mod und aktiviert *Auto Combat AI* im Launcher.
- Klickt in der Schlacht auf die **KI-Schaltfläche** (untere Leiste, nach den Schlachtbefehlen): Eure ganze Armee kämpft von selbst. Ein weiterer Klick gibt sie Euch zurück. Sind Einheiten ausgewählt, nur diese.
- Für Schlachten ganz ohne Eingreifen: Wählt im Mod Configuration Tool die Voreinstellung **Vollständig autonom**. Die KI erhält dann in jeder Schlacht Eure ganze Armee.

## Was der Mod tut
- **Keine untätigen Einheiten mehr**: Eine der KI übergebene Einheit, die untätig herumsteht, erhält einen Befehl zu einem sinnvollen Ziel (zuerst Feinde, die bereits mit Euren Einheiten kämpfen, günstige Paarungen, einige Einheiten pro Feind) und geht dann sofort zurück an die KI.
- **Angriffsplan**: Wenn Ihr angreift, marschiert Eure KI-Armee geschlossen auf die feindliche Armee zu (gegen eine viel schwächere Armee suchen sich Eure Einheiten stattdessen eigene Kämpfe) und erhält einen neuen Befehl, wenn die Linien aufeinandertreffen.
- **Armeefähigkeiten**: Die KI des Spiels setzt sie nie ein; Auto Combat AI setzt fast alle ein: Schläge dort, wo sie Eure Truppen verschonen, Stärkungen und Heilungen auf Eure Einheiten. Ein/Aus-Schaltfläche neben der KI-Schaltfläche.
- **Vollautomatisch**: Keine Einheit wird Euch je zurückgegeben; die KI kann die ganze Schlacht schlagen.
- **Fürsten und Helden**: Ein schwer verwundeter Fürst oder Held, der abseits der Armee kämpft, zieht sich zu ihr zurück. Zauber wirkt die KI des Spiels.
- **Nach dem Sieg**: Verfolgung fliehender Feinde (aus AI General 3).

## Im Vergleich zu AI General 3
| Funktion | AI General 3 | Auto Combat AI |
|---|---|---|
| Einheiten an die KI übergeben und zurücknehmen | Ja | Ja (gleiche Schaltfläche und Tastenkürzel) |
| Angriffsplan, wenn Ihr angreift | Nein | Ja |
| Untätige Einheiten zurück in den Kampf geschickt | Nein | Ja |
| Armeefähigkeiten für Euch eingesetzt | Nein | Ja, mit Ein/Aus-Schaltfläche |
| Voreinstellungen (ein Klick) | Nein | 4 Voreinstellungen |

## Gemessen, nicht versprochen
Ganze Armee an die KI übergeben, derselbe Kampagnen-Spielstand, höchste Geschwindigkeit:
- **Belagerung mit Mauern** (1.8.0, 6 Armeen: Nagash, Imperium, Zwerge, Khorne, Bretonia, Echsenmenschen): 20 Siege von 20, 307 von 334 Einheiten behalten. Bei der Belagerung mit dem Imperium, AI General 3 allein: kein Sieg nach 15 Minuten.
- **Feldschlacht** (1.2.0, dieselben 5 Armeen gegen eine gemischte Armee): 5 Siege von 5, 82 von 85 Einheiten behalten.
- **Verteidigung in der Feldschlacht** (Eure 16 Einheiten von 11 angegriffen, 6 Durchläufe): 6 Siege von 6, im Schnitt 358 s, 78 von 96 Einheiten behalten. AI General 3 allein: 857 s und 1 von 16 Einheiten übrig.
Normaler Schwierigkeitsgrad. Diese Gegner waren untot und schwächer als wir. Gegen lebende Armeen mit dem 0,7- bis 1,05-Fachen unserer Stärke: 27 Siege in 36 Schlachten.

## Optionen (Mod Configuration Tool, optional)

**Voreinstellungen**: Vollständig autonom, Halbautomatisch (Ihr behaltet Euren Fürsten, Helden mit Fähigkeiten und die Armeefähigkeiten), Nur Assistent (Ihr wählt die Einheiten), Benutzerdefiniert. Dazu: Taktikmodus, Hilfe in Feldschlachten und bei der Verteidigung, Wartezeiten bei Untätigkeit, Armeefähigkeiten, Schutz des Fürsten, Schlachtprotokoll und alle Optionen von AI General 3. Experimentelle Optionen bleiben aus.

## Wo er eingreift
- Landschlachten in der Kampagne: Feldschlachten und Belagerungen, Angriff und Verteidigung. Getestet mit Armeen von 6 Fraktionen.
- Verteidigung Eurer Siedlungen: seit 1.2.2 halten Eure Einheiten ihre Stellungen, bis der Feind sie erreicht, und seit 1.3.0 kaufen Eure Vorräte Türme und Barrikaden (seit 1.4.0 auch während der Schlacht).
- Mehrspieler: nur die Steuerung von AI General 3; unsere Taktiken und die Armeefähigkeiten bleiben aus.
- Benutzerdefinierte Schlachten, Quest- und Überlebensschlachten: dieselben Skripte, noch nicht mit unseren Taktiken getestet.

## Kompatibilität
- **Nicht kombinieren mit** AI General 3, AI Army Control, Ars Tactica 2, AI General: Unified Tactics oder AI Generalissimus (jeder gibt denselben Einheiten Befehle). Mit ihnen bleibt Auto Combat AI aus, und der Berater erklärt Euch, warum. Better Battle AI funktioniert zusammen damit (4 von 4 Schlachten gewonnen): gebt nicht beiden dieselben Einheiten.
- Kann einer laufenden Kampagne hinzugefügt oder daraus entfernt werden (kein Kampagnenskript).
- **Getestet mit SFO und Radious**: Feldschlachten mit beiden gewonnen; Belagerung mit Mauern mit Radious gewonnen, mit SFO 0 von 3.

## Bekannte Probleme
- Zwei feindliche Armeen, die zusammen stärker sind als Eure, in einer Feldschlacht: 0 Siege aus 8 im Test.
- Armeen, die vor allem aus Monstern bestehen, sind der härteste Gegner: Die KI gewinnt, verliert aber mehr Einheiten. Daran wird gearbeitet.
- Die Ergebnisse von Belagerungen schwanken von Schlacht zu Schlacht (die Wegfindung des Spiels selbst an den Mauern).
- Übersetzungen außer Englisch und Französisch sind noch nicht von Muttersprachlern geprüft.

## FAQ

**Kann ich eine Einheit während der Schlacht zurücknehmen?** Ja: Wählt sie aus und klickt auf die KI-Schaltfläche oder drückt Umschalt+F10: Sie gehört Euch, die KI bekommt alle anderen. Keine KI-Schaltfläche? Umschalt+F10 ohne Auswahl gibt der KI die ganze Armee.

**Nutzt die KI die Zauber meines Fürsten?** Ja, die KI des Spiels wirkt sie für die Einheiten, die sie steuert.

**Ist MCT erforderlich?** Nein: Die KI-Schaltfläche funktioniert auch ohne. Um der KI in jeder Schlacht Eure ganze Armee zu übergeben, nutzt die Voreinstellung Vollständig autonom in MCT.

**Wie schlägt es sich im Vergleich zu AI Army Control?** In meinen Tests mit demselben Spielstand gewinnt Auto Combat AI Belagerungen, die AI Army Control allein in 10 Minuten nicht gewann; in Feldschlachten gewinnen beide. Aktiviert nicht beide.

## Fehler und Ideen
Bitte postet in der Diskussion **Bug reports** und nennt: die Mod-Version, Eure Fraktion, den Schlachttyp (Feld, Belagerung, Verteidigung), die beteiligten Einheiten, was passiert ist, und Eure anderen Mods. Hängt bitte auch auto_combat_ai_log.txt an (neben Warhammer3.exe): Die Mod schreibt es am Ende jeder Schlacht, die nächste ersetzt es.

## Neueste Änderungen

**1.12.1** (2026-12-31): Die Artillerie schießt nur dann zuerst auf Infanterie, wenn der Feind ein Riesenmonster hat: sonst kostete es Einheiten.

## Danksagung
Basiert auf [AI General 3](https://steamcommunity.com/sharedfiles/filedetails/?id=2799316652) von **paperpancake**, der Modder einlädt, es weiterzuführen, und das selbst auf AI General II von **Hambango** und **Decomposed** basiert. Es wird kein Code aus anderen Mods verwendet.
