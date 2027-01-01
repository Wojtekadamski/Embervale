# Embervale — roadmapa rozwoju

Cel: rozbudowany RPG dark fantasy na Androida, z osadą jako centrum przygotowań, taktycznymi starciami i światem, który warto odkrywać. Priorytet: grywalne wydania etapami na Xiaomi Pad 8 Pro, bez płatnych usług. Poniższe numery są planowanymi etapami, nie terminami publikacji; zakres może się zmienić po testach i uwagach gracza.

## Fundament 0.1–1.9 — zrealizowany

- Cztery krainy po 200×200, odkrywanie w fragmentach, lochy z głębszymi skrzydłami i fabuła czterech aktów.
- 10 bohaterów, drużyna maksymalnie 4, rekrutacja/zamiana w osadzie, atrybuty i 60 węzłów klasowych/20 specjalizacji.
- Walka turowa inicjatywą SPD, niezależne tury wrogów, szyk, bloki strażników, taktyczny AUTO, poziomy trudności.
- Losowe właściwości, pięć zestawów, legendarne efekty, rzemiosło, porównanie egzemplarzy.

## 2.0 — Żywa osada

- [x] Dom osadników, Lazaret, Karawanseraj, Kuźnia reliktów (poziomy 0–3, koszt i twierdza, nowe obiekty na mapie i kolizje).
- [x] Zatrudnianie i obsadzanie drwali, górników i kupców; ilości zasobów zależą od poziomów budynków i obsady, widoczni pracownicy.
- [x] Mikstury wyprawowe z ograniczonym zapasem, leczenie drużyny w lochach poza walką.
- [x] Cztery szlaki karawanowe; płatna wysyłka, czas aktywnej gry, odbiór po powrocie do osady.
- [x] Nasycanie i podnoszenie stopnia wybranego wolnego egzemplarza wyposażenia w kuźni, bez utraty innych kopii.
- [x] Czterej nowi interaktywni NPC, sześć jednorazowych zleceń i ekran zarządzania.
- Kryterium: dotykowa obsługa wszystkich usług, rzeczywiste zmiany zasobów, bez duplikacji przez zapis lub symulację, zachowanie dawnych zapisów i nawigacja do budynków/NPC.

## 2.1 — Eksploracja

- [x] Nowe krainy 200×200 z unikalną estetyką, układem, biomami i drogami, harmonijnie połączone z istniejącą kampanią.
- [x] Rzadkie ukryte lokacje, zagadki terenowe, zdarzenia eksploracyjne, wartościowe punkty i mechanika odkrywania skarbów.
- [x] Wielopoziomowe lochy, klucze i odblokowywanie przejść, więcej sekretów, elit i nagród.
- Kryterium: każdy istotny cel osiągalny, brak przenikania przez teren, niezmienny lokalny zakres renderowania i ograniczenie pamięci podręcznej; zapis migracji map.

## 2.2 — Fabuła i relacje

- [x] Kolejne akty z rozgałęzieniami, konsekwencjami decyzji, osobistymi wątkami bohaterów i zadaniami pobocznymi.
- [x] Reputacja we frakcjach; zlecenia NPC zależne od podjętych działań, dialogi i alternatywne rozwiązania.
- [x] Dziennik z celami i prowadzeniem do kolejnego etapu, bez utraty wcześniej wybranych ścieżek.
- [x] Czterokadrowy prolog z pauzą, przewijaniem i pominięciem; trzy niezależne sloty z migracją starego zapisu.
- Kryterium: każda ścieżka kampanii ukończalna, wybory rzeczywiście wpływają na rozgrywkę, nagrody jednorazowe.

## 2.3 — Walka i przeciwnicy

- [x] Nowe role wrogów (kontrola, wsparcie, obrońcy, zabójcy), większe grupy z czytelną kolejką SPD.
- [x] Bossowie z unikatowymi kilkufazowymi mechanikami, przewidywalne telegrapy i przeciwdziałania.
- [x] Więcej statusów i interakcji klasowych; sprawniejsze AUTO z tymi samymi legalnymi akcjami, co ręczna walka.
- Kryterium: odrębne testy trudności, synergie, algorytm nie oszukuje i nie pomija tur; animacje zgodne ze stanem.

## 2.4 — Endgame

- [x] Cykliczne wyzwania offline, 50 wypraw o rosnącej trudności i pięć trofeów.
- [x] Deterministyczne rzadkie/legendarne warianty łupów, jawne nagrody i cele długoterminowe (bez pay-to-win).
- [x] New Game+ jako świadomy wybór pustego slotu z opisem przenoszonego postępu.
- Kryterium: brak blokad postępu i exploitu nieskończonych nagród; wyraźne rozróżnienie trybów, bezpieczne zapisy.

## 2.5 — Dopracowanie i testy na urządzeniach

- [ ] Testy i dostrojenie wydajności pełnej wersji na fizycznym Xiaomi Pad 8 Pro (po udostępnieniu ADB; wydania pośrednie wyłącznie na emulatorze), różnych rozdzielczościach, kontrolerze GameSir Cyclone 2.
- [x] Czytelniejsze UI, zachowany dotyk, ergonomia kontrolera, pomoc, ograniczone efekty i ustawienia dostępności.
- [x] Model i testy czterech trudności, ochrona granic zasobów; procedura aktualizacji na emulatorze z dwoma istniejącymi slotami.
- Kryterium: brak utraty postępu po aktualizacji, podpisany APK, testy urządzenia i udokumentowane poprawki.

Każde wydanie: testy modelu, uruchomienie przez prawdziwy interfejs, CI Android, podpis i zgodność certyfikatu, publikacja dopiero po zaliczeniu testów. Fizyczne testy urządzenia oznaczamy osobno od emulatora.
