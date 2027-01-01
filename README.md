# Embervale 🏰

Autorska gra fantasy łącząca eksplorację świata, automatyczną walkę drużynową i rozwój osady. Projekt prywatnego użytku, z publicznym kodem na GitHubie. Własny świat, bohaterowie, grafiki wektorowe i fabuła — bez cudzych assetów.

## 0.2.0-alpha — Ostatnia iskra

- Trzy różne, izometryczne krainy 25 × 25: Dolina Żaru, Srebrne Przełęcze i Popielne Ruiny. Podążająca kamera, minimapa, mapa podróży; każdą kolejną krainę odblokowuje boss.
- 10 bohaterów, 6 w aktywnej drużynie i rezerwa. Wymiana formacji (wybór pierwszej linii), różne umiejętności klas i ekwipunek.
- 12 starć, w tym 3 regionalni bossowie; osłona, obszarowe ataki, spowolnienie, wysysanie zdrowia i pożoga.
- Poziomy i punkty talentów; osobny rozwój talentu klasowego oraz Witalności (+14 HP na rangę) dla każdego bohatera.
- 5 budynków osady, zbieranie zasobów, produkcja; badania Taktyka, Gospodarka i Medycyna z poziomami.
- Kampania w 5 etapach; zadania od trzech NPC z osobnymi nagrodami, kronika i samouczek.
- Autorska grafika wektorowa, szczegóły budynków, zróżnicowana roślinność, śnieg i popiół.
- Zapisywanie offline; migracja postępów z v1 do v2, jeśli Android zachowuje dane aplikacji. Brak konta, reklam, płatności i obowiązkowego internetu.
- W Pomoc można ręcznie sprawdzić, czy na GitHubie pojawiło się nowsze wydanie APK. Instalacja aktualizacji pozostaje w gestii użytkownika.

## Sterowanie
Dotknij ziemi, aby ruszyć drużynę. Podejdź do złotych znaczników, aby zbierać. Bohaterowie automatycznie walczą, gdy zbliżą się do przeciwnika. Z kroniki można podejść do NPC, przyjąć zadanie i odebrać nagrodę po spełnieniu celu. Kliknij Mapa świata, aby podróżować. Drużyna -> Rozwój i formacja otwiera kartę bohatera; Osada -> Akademia i badania pozwala kupować technologie. Na PC także WASD, strzałki i lewy analog kontrolera; dotykowy interfejs zachowany na Androidzie.

## Uruchomienie

1. Pobierz Godot 4.8 (wersję standardową, nie .NET) z [oficjalnego serwisu](https://godotengine.org/download/).
2. Sklonuj repozytorium i zaimportuj plik `project.godot`.
3. Uruchom F5 (główna scena: `main.tscn`).
4. Android: zainstaluj szablony eksportu zgodne z wersją Godot, JDK 17 i Android SDK; ustaw ścieżki w Editor Settings. Preset **Android** jest gotowy dla ARM64 i x86_64. Eksport debug służy wyłącznie do testów; dla kolejnych aktualizacji potrzebny jest stały klucz wydania, którego nie przechowujemy w repo.

**Uwaga dotycząca debug APK:** podpisy testowe z różnych uruchomień CI mogą się różnić. Android może wymagać odinstalowania wcześniejszej wersji, co usuwa zapis lokalny. Nie wymuszamy reinstalacji; nie odinstalowuj, jeśli chcesz zachować postęp. Migracja save działa przy aktualizacji podpisanej tym samym kluczem.

## Testy

```bash
godot --headless --editor --import --quit
godot --headless --script tests/campaign_test.gd
godot --headless --script tests/progression_test.gd
XDG_DATA_HOME="$(mktemp -d)" godot --headless --script tests/ui_smoke.gd
```

GitHub Actions sprawdza model gry (w tym pełną kampanię z realną ekonomią), sterowanie UI, zrzuty rzeczywiście renderowanej gry, przygotowuje i weryfikuje APK oraz uruchamia je w emulatorze Androida. Artefakt CI nie jest stabilnym podpisanym wydaniem. Fizyczny Xiaomi Pad 8 Pro: test pozostaje do wykonania.

## Roadmapa
1. [x] Prototyp: eksploracja, walka, osada, zapis.
2. [x] Druga faza: regiony, bohaterowie, formacja, talenty, badania, NPC i kampania.
3. [ ] Rozbudowane animacje i grafika postaci, lochy z osobnymi mapami, łupy o rzadkościach, przedmioty z cechami, zadania losowe.
4. [ ] Podpisane wydania APK ze stałym kluczem i mechanizmem pobierania aktualizacji.
5. [ ] Opcjonalnie kooperacja — na razie priorytetem jest offline.

## Technologia
Godot 4.8 • GDScript • GL Compatibility • konfiguracja landscape • zapis JSON z walidacją i atomowym zastąpieniem. Kod nie wymaga dodatkowego pluginu ani klucza API.
