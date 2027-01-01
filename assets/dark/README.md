# Embervale — Dark fantasy

Nowy styl został wykonany na prośbę użytkownika, by zachować pixel art, ale zmienić klimat na mroczne fantasy. Własne sprite'y powstały z dwóch **oryginalnych wygenerowanych** atlasów, bez kopiowania grafik z innych gier. Wszystkie są skompilowane do rozdzielczych, ostrych atlasów z przezroczystością i kotwicą na stopach/podstawie obiektu. W rendererze używane jest filtrowanie nearest-neighbour.

## Grafiki
- `heroes.png`: 12 postaci, 4×3, identyczne indeksy jak w assets/pixel/heroes.png, nowe poważne sylwetki z ciemnymi tkaninami, stalą, mosiądzem i skórą.
- `objects.png`: 12 obiektów 4×3, identyczna kolejność jak w assets/pixel/objects.png. Zamek gotycki, warsztaty, karczma, namiot, ciemne i oblodzone drzewa, skały, kryształ, skrzynia.
- `terrain.png`: 48 deterministycznych kafelków w 3 biomach (las w zmierzchu, lodowa przełęcz, ogniste ruiny). Przygaszona paleta, subtelne ślady na podłożu.
- `light.png`: radialna tekstura światła ognia; `mist.png`: miękka niskorozdzielcza mgła; `vignette.png`: przyciemnienie brzegów.
- `icon.png`: ciemna ikona z oryginalnym gotyckim zamkiem.
- Przeciwnicy zachowują własne charakterystyczne sylwetki z assets/pixel/enemies.png, z przygaszonym tintem w świecie gry.

## Brief źródłowy
Wbudowany generator obrazów: dwa nowe arkusze 4×3 na przezroczystym tle, dark fantasy, poważne średniowieczne sylwetki, charcoal iron, muted burgundy, worn brass, dark forest, faded parchment, cool moonlight and restrained amber edge lights. Brak gore, tekstu, logotypów, dekoracji poza komórkami. Obiekty w tej samej perspektywie 3/4, gotycka architektura, wytarte łupkowe dachy, ciepłe okna i zniszczona stolarka. Produkcyjny processing do niskorozdzielczych atlasów — `tools/prepare_dark_art.py`. Do uruchomienia gry nie potrzeba generatora ani Pythona.
