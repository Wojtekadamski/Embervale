# Embervale 🏰

Autorska gra fantasy łącząca eksplorację świata, automatyczną walkę drużynową i rozwój osady. Projekt prywatnego użytku, z publicznym kodem na GitHubie. Własny świat, bohaterowie, grafiki wektorowe i fabuła — bez cudzych assetów.

## Pierwszy grywalny prototyp (0.1.0-alpha)

- Izometryczna mapa doliny 25 × 25, podążająca kamera, minimapa, eksploracja dotykiem (na PC także WASD/strzałki; lewy analog kontrolera).
- Trzech startowych bohaterów, trzech do rekrutacji. Strażnik, łuczniczka, uzdrowicielka, mag, berserker, paladynka: różne umiejętności.
- Walki w czasie rzeczywistym w rundach, 4 spotkania, boss z atakiem obszarowym, poziomy i wyposażenie, odwrót po porażce.
- Osada, 5 budynków, złoto, drewno, kamień, zbieranie zasobów i produkcja w trakcie gry.
- Krótka kampania w trzech etapach; samouczek, automatyczny lokalny zapis. Brak konta, reklam, płatności i obowiązkowego internetu.
- W Pomoc można ręcznie sprawdzić, czy na GitHubie pojawiło się nowsze wydanie APK. Pierwszy prototyp nie instaluje aktualizacji automatycznie.
- Grafiki są na razie rysowane przez silnik jako oryginalne wektory; później planujemy sprite'y i animacje.

## Uruchomienie

1. Pobierz Godot 4.8 (wersję standardową, nie .NET) z [oficjalnego serwisu](https://godotengine.org/download/).
2. Sklonuj repozytorium i zaimportuj plik `project.godot`.
3. Uruchom F6/F5 (główna scena: `main.tscn`; F5).
4. Android: zainstaluj szablony eksportu zgodne z wersją Godot, JDK 17 i Android SDK; ustaw ścieżki w Editor Settings. Preset **Android** jest gotowy dla ARM64 i x86_64. Eksport debug służy wyłącznie do testów; dla kolejnych aktualizacji potrzebny jest stały klucz wydania, którego nie przechowujemy w repo.

## Testy

```bash
godot --headless --editor --import --quit
godot --headless --script tests/campaign_test.gd
# Uruchom z osobnym XDG_DATA_HOME, by nie nadpisać własnej kampanii:
XDG_DATA_HOME="$(mktemp -d)" godot --headless --script tests/ui_smoke.gd
```

GitHub Actions sprawdza model gry i ekran wejściowy oraz przygotowuje testowy APK. Artefakt CI nie jest stabilnym podpisanym wydaniem. Niepotwierdzone jeszcze: działanie na fizycznym Xiaomi Pad 8 Pro, rzeczywiste aktualizacje APK, wydajność urządzeń mobilnych.

## Roadmapa

1. Dopracowanie oprawy, animacji, sterowania dotykowego oraz pierwszej kampanii.
2. Nowe regiony, bohaterowie, ekwipunek, talenty, zróżnicowane formacje, więcej bossów.
3. Zadania od NPC, fabuła i wieloetapowe lochy, gospodarka osady, drzewa badań.
4. Podpisane wydania APK z mechanizmem aktualizacji i zachowaniem postępu.
5. Opcjonalnie później kooperacja — na razie priorytetem jest offline.

## Technologia
Godot 4.8 • GDScript • GL Compatibility • konfiguracja landscape • zapis JSON z walidacją i atomowym zastąpieniem. Kod nie wymaga dodatkowego pluginu ani klucza API.
