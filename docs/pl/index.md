---
layout: "page"
lang: "pl"
title: "Auto Combat AI: automatyczna bitwa i tryb widza, SI dowodzi twoją armią i wygrywa oblężenia (na bazie AI General 3)"
description: "Pozwól SI dowodzić całą armią albo tylko wybranymi oddziałami w bitwach Total War: WARHAMMER III i patrz, jak wygrywa, też oblężenia z murami."
---
# Auto Combat AI 1.15.0 (Total War: WARHAMMER III)

[Zainstaluj z Warsztatu Steam](https://steamcommunity.com/sharedfiles/filedetails/?id=3848812442)

**Pozwól SI dowodzić całą armią albo tylko wybranymi oddziałami w bitwach Total War: WARHAMMER III i patrz, jak wygrywa, też oblężenia z murami.**

Zmierzone w 1.8.0: 20 wygranych oblężeń z murami na 20, z 6 armiami. Jeśli ci pomaga, łapka w górę pomaga innym go znaleźć.
*Przetłumaczono z angielskiego.*
Na bazie AI General 3, z nowymi taktykami bitewnymi, automatycznymi zdolnościami armii i ustawieniami wstępnymi na jedno kliknięcie. Jedna subskrypcja, żadnych wymagań (MCT opcjonalny). Działa jako automatyczna bitwa (autobattle, autopilot, AFK) albo jako automatyczne rozstrzygnięcie, które możesz oglądać. Teksty w grze po polsku.

## Pytania graczy

### Czy jest mod, który pozwala SI dowodzić całą moją armią w Total War: WARHAMMER III?
Tak. **Auto Combat AI** oddaje całą twoją armię albo tylko zaznaczone jednostki pod kontrolę bitewnej SI. Wystarczy jedno kliknięcie przycisku SI w bitwie albo ustawienie wstępne, które robi to w każdej bitwie. Każdą jednostkę możesz odebrać w dowolnym momencie. Mod działa w bitwach w polu i w oblężeniach, w ataku i w obronie.

### Czy mogę oglądać swoją bitwę zamiast używać automatycznego rozstrzygnięcia?
Tak. Wybierz stoczenie bitwy, oddaj armię SI i oglądaj. Opcja „Kamera widza” sama przenosi kamerę od starcia do starcia. Wynik pochodzi z prawdziwej bitwy, z twoimi jednostkami i terenem, więc może być lepszy albo gorszy niż przy automatycznym rozstrzygnięciu.

### Czy AI General 3 jest jeszcze aktualizowany? Czego użyć zamiast niego?
Na jego stronie w Warsztacie jest napisane, że nie jest już aktualizowany, że prawdopodobnie nadal działa i że inni moderzy mogą go przejąć. Auto Combat AI powstał na jego bazie i jest aktualizowany (wersja 1.15.0). Zachowuje ten sam przycisk i te same skróty, a dodaje plan ataku, rozkazy dla bezczynnych jednostek, automatyczne zdolności armii i oblężenia z murami. Włącz tylko jeden z tych dwóch modów.

### Czy SI może wygrać za mnie oblężenie z murami?
Bez dużego moda typu overhaul: 20 wygranych oblężeń z murami na 20 w wersji 1.8.0, rozegranych 6 różnymi armiami. Z overhaulem SFO: 1 wygrane na 7, więc w tych dowodź osobiście.

### Czy mogę sam grać swoim lordem, także z widokiem z trzeciej osoby, gdy SI prowadzi resztę armii?
Tak. Zatrzymaj swojego lorda (robi to ustawienie półautomatyczne, albo wybierz go i kliknij przycisk SI), a pozostałe oddziały oddaj SI. Od wersji 1.14.0 przycisk obok przycisku SI każe im też podążać za lordem: trzymają się go, idą razem z nim i walczą z tym, co się zbliży. „Trzymaj pozycję” i „Atakuj” to dwa pozostałe rozkazy. Z modem widoku z trzeciej osoby (Derpy's Third-Person Battles) jedna bitwa testowa z oboma załadowanymi przebiegła bez błędu; samego widoku nie testowałem. Ten widok ukrywa interfejs, także przycisk rozkazu: wybierz rozkaz, zanim go włączysz.

### W których bitwach lepiej dowodzić osobiście?
W oblężeniach z murami przy włączonym SFO oraz w bitwach w polu przeciw dwóm armiom wroga, które razem są silniejsze od twojej: 0 wygranych na 8. SI wygrała 27 bitew na 36 przeciw żywym armiom (nie nieumarłym) o sile od 0,7 do 1,05 mojej.

### Który mod najlepiej nadaje się do oddania armii SI?
Robi to kilka modów: Auto Combat AI, AI Army Control, AI General: Unified Tactics, AI General 3. W moich testach nie wszystkie zostały porównane ze sobą. Na tym samym zapisie gry sam AI General 3 po 15 minutach nadal nie wygrał oblężenia rozgrywanego armią Imperium, a sam AI Army Control nie wygrał swojego oblężenia w tym samym limicie czasu (po jednej próbie); Auto Combat AI wygrał oba. W pięciu bitwach w polu przeciw żywym armiom o sile zbliżonej do naszej sam AI General 3 przegrał wszystkie pięć; Auto Combat AI wygrał 16 z 24 bitew w tych samych pięciu zestawieniach (każde rozegrano kilka razy). W bitwach w polu AI Army Control też wygrywa. Wypróbuj je po kolei: dwa takie mody włączone naraz wydają rozkazy tym samym jednostkom.

### Niektóre narzędzia wyszukiwania twierdzą, że mod usunięto z Warsztatu. Czy to prawda?
Nie. Mod jest dostępny i aktualizowany. Steam umieszcza ukryte zdanie „usunięto ze społeczności” w kodzie każdej strony Warsztatu, a niektóre narzędzia je cytują.

---
## Szybki start
- Zasubskrybuj i włącz *Auto Combat AI* w launcherze.
- W bitwie kliknij **przycisk SI** (dolny pasek, za rozkazami bitewnymi): cała twoja armia walczy sama. Kliknij ponownie, aby ją odebrać. Przy zaznaczonych oddziałach dotyczy to tylko ich.
- Aby bitwy toczyły się same: w Mod Configuration Tool wybierz ustawienie wstępne **W pełni autonomiczne**. SI dostaje wtedy całą twoją armię w każdej bitwie.

## Co robi
- **Koniec z bezczynnymi oddziałami**: oddział oddany SI, który stoi bezczynnie, dostaje jeden rozkaz ku przydatnemu celowi (najpierw wrogowie walczący już z twoimi oddziałami, dobre zestawienia, kilka oddziałów na wroga), po czym od razu wraca pod SI.
- **Plan ataku**: gdy atakujesz, twoja armia SI rusza na armię wroga jako całość (przeciw dużo słabszej armii twoje oddziały same wybierają walki) i dostaje nowe rozkazy, gdy linie się zetrą.
- **Zdolności armii**: SI gry nigdy ich nie używa; Auto Combat AI używa prawie wszystkich: uderzenia tam, gdzie oszczędzą twoje wojska, wzmocnienia i leczenie na twoje oddziały. Przycisk wł./wył. obok przycisku SI.
- **Rozkaz dla armii** (1.14.0): jeden przycisk dla wszystkich oddziałów SI: atakuj, podążaj za moim lordem, trzymaj pozycję.
- **W pełni automatycznie**: żaden oddział nigdy nie wraca do ciebie; SI może rozegrać całą bitwę.
- **Lordowie i bohaterowie**: ciężko ranny lord lub bohater walczący z dala od armii wycofuje się do niej. Zaklęcia rzuca SI gry.
- **Po zwycięstwie**: SI ściga uciekających wrogów.

## Porównanie z AI General 3
| Funkcja | AI General 3 | Auto Combat AI |
|---|---|---|
| Oddawanie oddziałów SI i ich odbieranie | Tak | Tak (ten sam przycisk i skróty) |
| Plan ataku, gdy atakujesz | Nie | Tak |
| Bezczynne oddziały wracają do walki | Nie | Tak |
| Zdolności armii używane za ciebie | Nie | Tak, z przyciskiem wł./wył. |
| Ustawienia wstępne (jedno kliknięcie) | Nie | 4 ustawienia |
| Języki | Angielski | 13 języków gry, strona w 15 |

## Zmierzone, nie obiecane
Cała armia oddana SI, ten sam zapis kampanii, maksymalna prędkość:
- **Oblężenie z murami** (1.8.0, 6 armii: Nagash, Imperium, Krasnoludy, Khorne, Bretonia, Jaszczuroludzie): 20 zwycięstw na 20, zachowane 307 z 334 oddziałów. W oblężeniu Imperium sam AI General 3: brak zwycięstwa po 15 minutach.
- **Bitwa polowa** (1.2.0, te same 5 armii przeciw armii mieszanej): 5 zwycięstw na 5, zachowane 82 z 85 oddziałów.
- **Obrona w polu** (twoje 16 oddziałów atakowanych przez 11, 6 prób): 6 zwycięstw na 6, średnio 358 s, zachowane 78 z 96 oddziałów. Sam AI General 3: 857 s i pozostał 1 oddział z 16.
Poziom normalny. Ci wrogowie byli nieumarli i słabsi od nas. Przeciw żywym armiom o sile 0,7 do 1,05 naszej: 27 zwycięstw na 36.

## Opcje (Mod Configuration Tool, opcjonalny)

**Ustawienia wstępne**: W pełni autonomiczne, Półautomatyczne (zachowujesz lorda, bohaterów ze zdolnościami i zdolności armii), Tylko asystent (sam wybierasz oddziały), Własne. Dalej: tryb taktyk, pomoc w bitwach polowych i w obronie, czasy bezczynności, zdolności armii, ochrona lorda, dziennik bitwy i wszystkie opcje AI General 3. Opcje eksperymentalne pozostają wyłączone.

## Gdzie działa
- Bitwy lądowe w kampanii: bitwy polowe i oblężenia, atak i obrona. Testowane z armiami 6 frakcji.
- Obrona twoich osad: od 1.2.2 twoje oddziały trzymają pozycje, aż wróg do nich dotrze, a od 1.3.0 twoje zapasy kupują wieże i barykady (od 1.4.0 także w trakcie bitwy).
- Gra wieloosobowa: tylko kontrola AI General 3; nasze taktyki i zdolności armii pozostają wyłączone.
- Bitwy własne, fabularne i bitwy o przetrwanie: te same skrypty, jeszcze nietestowane z naszymi taktykami.

## Kompatybilność
- **Nie łącz z** AI General 3, AI Army Control, Ars Tactica 2, AI General: Unified Tactics ani AI Generalissimus (każdy z nich wydaje rozkazy tym samym oddziałom). Wtedy Auto Combat AI pozostaje wyłączony, a doradca wyjaśnia dlaczego. Better Battle AI działa razem z nim (wygrane bitwy: 4 z 4): nie oddawaj obu tych samych oddziałów.
- Można bezpiecznie dodać do trwającej kampanii lub z niej usunąć (brak skryptu kampanii).
- Mody jednostek i frakcji: powinny działać (oddziały są odczytywane z gry).
- **Przetestowane z SFO i Radious**: bitwy w polu wygrane z oboma; oblężenie z murami wygrane z Radious, z SFO 1 na 7.

## Znane problemy
- Dwie armie wroga silniejsze od twojej w jednej bitwie polowej: 0 zwycięstw na 8 w naszych testach.
- Armie złożone głównie z potworów to najtrudniejszy przeciwnik: SI wygrywa, ale traci więcej oddziałów. Trwają prace.
- Wyniki oblężeń różnią się między bitwami (wyznaczanie ścieżek przez samą grę przy murach).
- Tłumaczenia inne niż angielskie i francuskie nie zostały jeszcze sprawdzone przez rodzimych użytkowników języka.

## FAQ

**Czy mogę odebrać oddział w trakcie bitwy?** Tak: zaznacz go i kliknij przycisk SI albo naciśnij Shift+F10: jest twój, a SI ma wszystkie pozostałe. Brak przycisku SI? Shift+F10 bez zaznaczenia oddaje SI całą armię.

**Czy SI używa zaklęć mojego lorda?** Tak, SI gry rzuca je za oddziały, które kontroluje.

**Czy MCT jest wymagany?** Nie: przycisk SI działa bez niego. Aby oddawać SI całą armię w każdej bitwie, użyj ustawienia wstępnego W pełni autonomiczne w MCT.

**Jak wypada w porównaniu z AI Army Control?** W moich testach na tym samym zapisie Auto Combat AI wygrywa oblężenia, których sam AI Army Control nie wygrał w 10 minut; w bitwach polowych wygrywają oba. Nie włączaj obu.

## Błędy i pomysły
Napisz w dyskusji **Bug reports** (zgłoszenia błędów), podając: wersję moda, swoją frakcję, typ bitwy (polowa, oblężenie, obrona), biorące udział oddziały, co się stało i swoje inne mody. Dołącz też auto_combat_ai_log.txt (obok Warhammer3.exe): mod zapisuje go na koniec każdej bitwy, a następna go zastępuje.

## Ostatnie zmiany

**1.15.0** (2027-01-01): Pan Przemian używa darmowego Błękitnego Ognia; poprawiono „podążaj za moim lordem” w obronie.

**1.11.0** (2026-12-29): zaatakowana mała armia strzelców o krótkim zasięgu atakuje całością, zamiast czekać; dziennik po każdej bitwie.

Pełna historia w zakładce Lista zmian (Change Notes).

## Podziękowania
Na bazie [AI General 3](https://steamcommunity.com/sharedfiles/filedetails/?id=2799316652) autorstwa **paperpancake**, który zachęca modderów do przejęcia go, a ten z kolei powstał na bazie AI General II autorstwa **Hambango** i **Decomposed**. Nie użyto kodu z innych modów.
