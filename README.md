# Embervale 🏰

Autorska gra fantasy łącząca eksplorację świata, turową walkę drużynową i rozwój osady. Projekt prywatnego użytku, z publicznym kodem na GitHubie. Własny świat, bohaterowie, grafiki pixel art i fabuła — bez cudzych assetów.

## 2.5.0-alpha — Dopracowanie

- **Kontroler Android:** lewy drążek steruje ruchem z rzeczywistego indeksu dostępnego pada, D-pad wybiera element menu lub cel w walce, A zatwierdza, B zamyka ekran lub cofa scenę prologu. X = atak podstawowy, Y = zdolność klasowa, LB = zdolność broni, RB = blok, START = pomoc/pauza prologu/zatrzymanie AUTO. Turę i dostępność akcji sprawdza istniejący silnik. Podświetlenie wyboru i opis przycisków; dotyk zachowany. Standardowe mapowanie Androida, syntetyczny test kontrolera w prawdziwej scenie; zgodność fizycznego GameSir Cyclone 2 do sprawdzenia na urządzeniu.
- **Pomoc → Ekran i efekty:** wybór 30/60 FPS, ograniczenie mgły, błysków, ruchu kamery prologu i animacji ciosów, wysoki kontrast, większe dopasowywane etykiety. Preferencje urządzenia zapisują się niezależnie od trzech kampanii. Logika walki i kolizji pozostaje bez zmian.
- **Wydajność:** ograniczone pamięci podręczne stylów i dopasowania tekstu, ponowne wykorzystanie listy dekoracji, póki okno fragmentów mapy nie zmienia się. Nie pomijamy obiektów kolizji. Bez obietnic konkretnego FPS na tablecie przed pomiarem fizycznym.
- **Balans:** ukończenie rzeczywistych aktów I–VI na wszystkich czterech trudnościach w testowanym przebiegu, bez sztucznego zwiększania zasobów. Trudny i Koszmar wymagają eksploracji, ulepszeń i przygotowania drużyny. Sprawdzone rzeczywiste początki Nowej Gry+ i ukończenie 50. wyprawy po wykorzystaniu zdobytych punktów atrybutów (poziom 65, trofeum Korona legend). Szczegółowy długi test: `godot --headless --script tests/endgame_ladder_test.gd`.
- **Bezpieczny zapis:** automatyczne nagrody przy granicach zasobów i punktów nie tworzą nieprawidłowego zapisu. Format v19 zachowany. Test release obejmuje instalację wcześniejszego podpisanego 2.3, prawdziwą walkę oraz dwa sloty, aktualizację APK bez odinstalowania i sprawdzenie obu zachowanych kampanii; następnie świeży scenariusz na emulatorze. Fizyczne testy końcowe wymagają zgody użytkownika.

## 2.4.0-alpha — Próby legend

- **Endgame w osadzie:** po odebraniu nagrody Aktu VI wróć do osady i otwórz Próby (Pomoc → Próby i Nowa Gra+ lub Osada → Próby). Wyzwanie dnia generuje deterministyczny oddział i nagrodę według daty UTC, działa bez Internetu i nie daje nagrody drugi raz za ten sam lub wcześniejszy dzień. Gra korzysta z lokalnego zegara urządzenia, bez serwerowej weryfikacji daty.
- **50 wypraw:** kolejne poziomy odblokowuje faktyczne zwycięstwo w walce turowej; więcej przeciwników, role i co piąty etap z bossem. Rzadkie i legendarne warianty wyposażenia z góry widoczne na karcie wraz z nagrodą. Nagrodę za dany poziom odbierasz raz, przegrana pozwala spróbować ponownie. Nie ma płatności ani zewnętrznych usług. Pięć trofeów za wygrane dzienne i ukończone wyprawy.
- **Nowa Gra+:** po zakończeniu fabuły i powrocie do osady wybierz pusty slot oraz potwierdź utworzenie kampanii. Zachowuje poziom, EXP, punkty, odblokowanych bohaterów, szyk, rozwój, ekwipunek, ustawienia oraz historię prób; resetuje mapę, fabułę, osadę, zasoby, zadania i badania. Trudność wzrasta (minimum Normalny), wrogowie są skalowani według cyklu i krainy. Oryginalny zapis pozostaje dostępny; zajęte i uszkodzone sloty są chronione.
- Zapis v19 migruje v18 i wcześniejsze wersje, nie zapisuje chwilowego stanu walki. Testy obejmują pełną kampanię z realnymi starciami, wygraną i przegraną próbę, wyprawy, deterministyczne daty, odporność na powtórną nagrodę, zachowanie slotu źródłowego i dotykowy interfejs. Android: test na emulatorze, nie na urządzeniu użytkownika.

## 2.3.0-alpha — Sztuka bitwy

- **Większe grupy:** oddziały zewnętrznych sektorów (elity i minibossowie) mogą mieć czterech przeciwników. Cztery odrębne cele w układzie 2×2, z HP, rolą, inicjatywą, osłoną i statusami. Każdy żywy wróg ma własną turę na rundę. Stabilne identyfikatory dawnych spotkań i map.
- **Role:** kontroler nakłada mróz (−12 SPD, −12% obrażeń) lub znamię (+12% otrzymywanych obrażeń, gdy działa); wsparcie leczy rannych i wzmacnia oddział; obrońcy blokują wręcz i mogą wzmocnić pancerz (+8); zabójca atakuje najsłabszą tylną linię. Trucizna ogranicza leczenie przeciwnika, Podatność neutralizuje dodatkowy pancerz. Osiem nowych oryginalnych sprite'ów (cztery role, dwa warianty krain).
- **Blok:** dodatkowa legalna akcja każdego bohatera; zmniejsza następny otrzymany cios o 45% i chroni przed nową klątwą, do własnej następnej tury. Zużywa normalną inicjatywę i ładuje umiejętności.
- **Bossowie:** trzy fazy przy progach 66% i 33% HP. Sześć regionalnych profili (rozdarcia, zamiecie, pożogi, topiel, miedziana skorupa, zaćmienie), różne sekwencje ataków, wzmocnienie lub wysysanie HP. Zawczasu widać zapowiedź akcji, cel i podpowiedź o przeciwdziałaniu. Aura fazy, animacje osłony, leczenia i wzmocnienia towarzyszą rzeczywistym zmianom statystyk.
- **AUTO:** ocenia te same legalne akcje co ręczna walka, przewiduje tury przeciwników, priorytetowo usuwa groźne role, dobiera leczenie, blok i statusy. Ograniczony budżet do 72 symulacji na decyzję, bez zmieniania rzeczywistych danych ani RNG podczas preview. Nie gwarantuje matematycznie optymalnego rozwiązania.
- Zachowany format zapisu v18; nowe efekty walki są wyłącznie chwilowe. Testy obejmują wszystkie trudności, pełne kampanie, prawdziwe walki oddziałów, fazy, statusy, izolację AUTO, obsługę dotyku i przejście rzeczywistej walki w emulatorze Androida.

## 2.2.0-alpha — Przysięgi i pamięć

- **Prolog:** cztery oryginalne, animowane kadry pixel art opisujące Koronę, noc zdrady, zatopioną stolicę oraz powrót Aldena, Liory i Miry. Łagodne zbliżenia i stopniowe przejścia, czytelne polskie napisy, pauza/wznowienie, wstecz/dalej i pominięcie. Po prologu pozostaje dotychczasowe wprowadzenie do sterowania. Pomoc → Obejrzyj prolog umożliwia powtórkę bez resetowania kampanii.
- **Trzy sloty zapisu:** Pomoc → Zapisy. Wybierz pusty slot, by rozpocząć nową kampanię, lub wczytaj istniejącą. Automatyczny zapis i zapis przed przełączeniem, ręczny przycisk Zapisz aktywny; poziom, kraina i loch na karcie. Wcześniejszy plik pozostaje slotem 1, obecny slot pamiętany po restarcie. Wadliwy plik nie zostanie automatycznie nadpisany. Import i eksport dotyczą aktywnego slotu, import wymaga potwierdzenia. Wybór slotu nie kasuje innych kampanii.
- **Akty V i VI:** Ivar i Lyra prowadzą przez Miedziane Pustkowia i Zaćmienie. Dwie decyzje na akt, różne cele, nagrody i cztery zakończenia nowego rozdziału. Wybór w Akcie V wpływa na pancerz lub atak bossów Aktu VI. Dziennik prowadzi do kolejnych celów i do NPC.
- **Frakcje:** Kartografowie i Żelazna Warta, reputacja za rzeczywiste zakończenia aktów i historie bohaterów. Rabat do 4 zł, bez dodatniego arbitrażu sprzedaży; trzech punktów reputacji i odkrycia ukrytej lokacji wymaga specjalny skarbiec. Nagrody odbierane raz.
- **Historie bohaterów:** 10 osobnych wątków, po dwie trwałe decyzje i cel. Rozpoczynanie i odbiór w osadzie po rekrutacji, z wymaganiem poziomu. Decyzja daje rzeczywistą premię do statystyki konkretnego bohatera i reputację po ukończeniu celu. Dziennik ma osobne śledzenie historii i frakcji.
- Zapis v18 migruje v1–17; dotychczasowe decyzje, zasoby, drużyna, łupy i lochy pozostają. Nowe kampanie są niezależne. Testy obejmują pełne przejścia narracji, wszystkie gałęzie bohaterów, przywracanie i ochronę slotów, ekran prologu i dotykową obsługę; APK sprawdzamy na emulatorze Androida.

## 2.1.0-alpha — Za horyzontem

- Sześć krain po 200×200 (240 tys. pól), w tym Miedziane Pustkowia i Krainy Zaćmienia. Na Mapie świata wybierz Dalsze krainy. Pustkowia otwierają się po ukończeniu Aktu IV, a Zaćmienie po pokonaniu bossa Świątyni Cierni. Każda nowa kraina ma 98 oddziałów, 98 miejsc odkryć i 98 skrytek; własne sektory, przeszkody, krajobraz i kolory. Renderowanie i pamięć podręczna pozostają lokalne.
- Nowe miejsca: ukryte zagadki z trzema odpowiedziami; poprawna odpowiedź daje dodatkowe złoto, EXP i relikt. Zdarzenia z wędrowcami: pomóż za surowce lub zbadaj bez pomocy. Wybór i nagroda są jednorazowe. Dziennik wypraw prowadzi do kamienia otwierającego świątynię, elity i sekretu.
- Dwa nowe wejścia do lochów i drugie piętro każdego z sześciu lochów. W menu LOCH odczytaj kolejność znaków, dotknij nazwy runy i drużyna dojdzie do niej korytarzami. Zła kolejność resetuje postęp zagadki, a rozwiązanie tworzy trwały klucz. Po pokonaniu bossa pierwszego piętra użyj schodów; na drugim czekają cztery nowe spotkania i skarbiec zamknięty do zwycięstwa. Każde piętro ma oddzielną mapę odkryć i kolizje; powrót schodami lub wyjście do świata.
- Zapis v17 migruje v1–16, zachowuje identyfikatory starych krain i lochów. Nowy postęp run, odkrycia i piętro są zapisywane. Testy modelu, dotyku i kolizji obejmują nowe krainy, zagadki, zdarzenia, schody, łupy i migrację; testy pakietu APK na emulatorze Androida. Fizyczne urządzenie zostaje na stabilnej wersji do kolejnego pełnego testu.

## 2.0.0-alpha — Żywa osada

- Plan dalszych wydań i kryteria etapów: [roadmapa 2.0–2.5](docs/roadmap.md).
- Osada → Żywa osada: cztery dodatkowe budynki, każdy poziom 0–3 z wymaganiem Twierdzy i kosztem. Dom osadników zwiększa limit o 2 na poziom (2–8 miejsc). Zatrudniaj i przydziel drwali, górników, kupców; limit roli to 2 × poziom tartaku, kopalni lub targu. Pracownik zwiększa dochód co 20 s aktywnej gry: +2 drewna, +2 kamienia lub +1 złota. Wolni mieszkańcy nie produkują. W osadzie widać nowe obiekty, pracowników przy stanowiskach i czterech nowych NPC; budynki fizycznie blokują ruch, a drogi i zejścia pozostają osiągalne.
- Lazaret: uwarz miksturę (8 zł / 4 dr / 3 kam), maks. 2 + poziom Lazaretu sztuk. Przycisk Mikstura na HUD lochu, poza walką, leczy wszystkich żywych rannych o 30/35/40% maks. HP zależnie od poziomu; nie wskrzesza i nie zużywa się przy pełnym zdrowiu.
- Karawanseraj: cztery szlaki, z wymaganiami krainy i poziomu budynku. Koszt wysyłki pobierany raz; jedna aktywna karawana, 40–90 s aktywnej gry, czas zatrzymuje się w walce i podczas wyłączenia gry. Nagroda czeka do powrotu do osady. Przy pełnym magazynie nie znika; odbiór dokładnie raz.
- Kuźnia reliktów (wymaga Warsztatu run): wejdź w szczegóły konkretnego wolnego egzemplarza → Kuźnia. Standardowemu przedmiotowi nadaj wybraną właściwość I, istniejącej podnieś stopień o 1, zawsze w granicach rzadkości i poziomu kuźni (I, II, na poziomie 3 także III–IV). Koszt surowców i złota; noszony egzemplarz najpierw zdejmij. Nie tworzy dodatkowego przedmiotu ani legendarnych baz.
- Czterej nowi NPC: Mara (pracownicy i zlecenia), Tessa (Lazaret), Riven (karawany), Darian (kuźnia). Dostęp bezpośrednio na mapie lub druga strona listy mieszkańców. Tablica zleceń osady zawiera 6 jednorazowych zadań powiązanych z faktyczną obsadą, świeżo wykonanymi usługami, dostawą materiałów i pokonywaniem oddziałów. Wszystkie nowe transakcje w osadzie tylko na miejscu, zachowujemy dotychczasowe budynki i funkcje.
- Zapis v16 migruje v1–15; dotychczasowe posiadłości, postacie, przedmioty (w tym warianty), punkty, aktywne zlecenia, rany i cała kampania pozostają. Nowe usługi początkowo nie zbudowane, 2 wolnych pracowników. Testy modelu i dotykowego interfejsu weryfikują koszty, nagrody, ograniczenia i migracje, brak duplikacji płatności, nawigację do nowych NPC i do wszystkich punktów pogranicza po zbudowaniu osady.

## 1.9.0-alpha — Ekwipunek, właściwości i zestawy

- Łupy z realnych walk, skrzyń i ukończonego rzemiosła mają losową dodatkową właściwość: ATK +2–5, HP +8–20, OBR +1–4, SPD +3–6, krytyk +2–5 pkt proc. albo regeneracja +1–4 HP/rundę. Stopień I–IV ogranicza rzadkość (pospolity I, rzadki I–II, epicki I–III, legendarny I–IV). Ten sam model przedmiotu może mieć różne właściwości; identyczne warianty grupują się w stos. Sklep sprzedaje egzemplarze standardowe, stare przedmioty zachowują bazowe statystyki. AUTO nie zużywa losowań podczas podglądania hipotetycznej walki.
- Ekwipunek pokazuje dokładne wolne / posiadane egzemplarze, właściwość, przewidywane Δ ATK/HP/OBR, paginację; dotknij nazwy, by porównać również SPD, szansę krytyka, efekty, obecnie założony przedmiot i przewidywane premie zestawu. Załóż i sprzedaj wybrany wariant, niezależnie od innych kopii tego samego modelu. Nie da się sprzedać ani zużyć w warsztacie egzemplarza noszonego przez bohatera. Sprzedawca i rzemiosło z listy zbiorczej używają najniższego stopnia wolnej kopii (standardowy najpierw). Cena sprzedaży +3 zł za stopień właściwości. Zapis v15 migruje v1–14, zachowuje wszystkie egzemplarze jako standardowe, wraz z noszonym wyposażeniem i ranami.
- **Zestawy:** premie naliczane osobno na każdym bohaterze, znikają przy zdjęciu odpowiedniej części. Ekran Zestawy pokazuje pięć kompletów i posiadane elementy.

| Zestaw | Broń / pancerz / amulet | 2 części | 3 części (dodatkowo) |
|---|---|---|---|
| Łowca szlaku | Łuk łowcy / Płaszcz podróżnika / Ziołowy talizman | +4 SPD | +5 pkt proc. krytyka |
| Strażnik Run | Żelazny miecz / Kolczuga Run / Bursztynowy amulet | +2 OBR | +6 odbicia |
| Korona Zimy | Lodowa włócznia / Pancerz Króla Zimy / Księżycowy talizman | +18 HP | +6 osłabienia co 3 rundy |
| Dziedzictwo Popiołu | Ostrze Władcy Popiołu / Płyty Popiołu / Krwawy kamień | +5 ATK | +5 wysysania HP |
| Światło Słońca | Kostur Żaru / Żelazny kirys / Relikwia Słońca | +4 leczenia | −5 otrzymanych obrażeń |

- Cztery legendarne relikty mają unikatowe efekty: Popielne Ostrze +12 obr. specjalnego ciosu przy HP poniżej połowy, Pancerz Króla Zimy pierwszy bezpośredni cios w rundzie redukuje o 6 i spowalnia napastnika o 8 na 2 rundy, Płyty Popiołu po pierwszym bezpośrednim trafieniu podpalają (5 na 2 rundy), Relikwia Słońca po użyciu umiejętności klasowej leczy najsłabszego żywego sojusznika o 8 HP. Wszystkie działają w modelu i symulacji AUTO, bez dodatkowych tur.
- Testy obejmują rozkład właściwości i ograniczenie stopnia, dokładne ilości, ochronę założonego egzemplarza, sprzedaż, jednorazowe rzemiosło, wszystkie zestawy, rzeczywiste statystyki i efekty legendarne, migrację zapisów, porównanie/wybór dotykiem i paginację.

## 1.8.0-alpha — Drzewka klasowe i mistrzostwa

- Każdy z 10 bohaterów ma własne dwie gałęzie po trzy węzły (60 unikatowych węzłów, 20 specjalizacji). Odblokowanie na poziomach drużyny 2 / 5 / 8 kosztuje 1 / 1 / 2 pkt z istniejącej puli rozwoju, wspólnej z atrybutami i talentami. Dwie pierwsze rangi obu gałęzi można łączyć; trzecią rangę można kupić tylko w jednej. Maksymalnie 5 aktywnych węzłów na bohatera. Wszystkie efekty są używane przez silnik, a nie tylko opisane w UI.
- **Drużyna → Bohaterowie → Rozwój i formacja → Drzewko**. Widoczne wymagania, koszt, efekty, specjalizacja i stan każdej gałęzi. Reset wyłącznie w osadzie po potwierdzeniu zwraca dokładnie wszystkie wydane w drzewku punkty (bez zmiany atrybutów, starych talentów, ekwipunku i postępu). Nauka/reset zabronione w walce. Zapis v14 automatycznie migruje v1–13; wcześniejsze punkty, wyposażenie, talenty i atrybuty pozostają.

| Bohater | Gałąź 1 | Gałąź 2 |
|---|---|---|
| Alden | Nieugięty obrońca (osłona tyłu) | Mściciel (front i kontratak) |
| Liora | Snajper (tył i krytyki) | Łowca znaków (podatność, krwawienie) |
| Mira | Świetlisty medyk (leczenie ratunkowe) | Kapłanka bojowa (atak i tarcza) |
| Vey | Piromanta (żar + podatność) | Mag mrozu (spowolnienie i roztrzaskanie) |
| Bram | Krwawe ostrze (krwawienie i niski HP) | Żelazna furia (obrona i odbicie) |
| Sera | Strażniczka przysięgi (chroni innych na froncie) | Światło odkupienia (leczenie silniejsze z Mirą) |
| Nym | Druid odnowy (odnowa i leczenie) | Władca cierni (spowolnienie i obrażenia) |
| Rook | Skrytobójca (krytyki i otwarcie walki) | Infiltrator (specjalny cios omija wrogą straż) |
| Iona | Toksykolog (trucizna + płonący wróg) | Mistrz korozji (podatność i penetracja) |
| Fenn | Bard wojenny (Hymn silniejszy z tyłu) | Pieśniarz ukojenia (odnowa i osłona) |

- AUTO symuluje rozwinięte postacie na kopiach stanu, z nowymi premiami, zasięgiem i efektami. Testy obejmują każdy węzeł, koszty, wymagania, blokady, realne modyfikatory walki i synergie, odczyt zapisu, dotykowy reset oraz pełną kampanię z punktami zdobytymi podczas gry (także bez nowych węzłów).

## 1.7.0-alpha — Szyk taktyczny i kolizje

- **Front i tył:** w panelu Drużyna aktywne miejsca są podzielone na dwie linie. Dotknij dwóch aktywnych miejsc w osadzie, aby zamienić bohaterów; dotychczasowe podmienianie rezerwy nadal działa. Front: +8% obrażeń w zwarciu i −2 obrażenia od bezpośrednich trafień. Tył: +5% obrażeń dystansowych, −15% obrażeń wręcz, dopóki żyje front. Po upadku frontu tył zostaje odsłonięty. Strażnik i paladyn na froncie chronią innych; wrodzy łucznicy celują w najbardziej rannego bohatera tylnej linii.
- Żyjący wrogi obrońcy blokują ataki wręcz na pozostałe jednostki; dystans i zdolności wsparcia omijają osłonę z dodatkowym +3 pancerza celu. Typ ataku podstawowego wynika z założonej broni, a bez niej z klasy. Niedostępne akcje są blokowane w modelu, interfejsie i AUTO. Kolejka SPD nie zmienia się. Zapis v13 i wszystkie dotychczasowe postacie, przedmioty i postęp pozostają zgodne.
- Jedna siatka kolizji dla ruchu dotykowego, myszy, klawiatury i kontrolera: skały, drzewa, budynki podstawowe, bariery i ściany lochów. Ścieżki A* omijają przeszkody, bez skrótu przez stare obszary i bez dopisywania bezpośredniego kroku do nieosiągalnego celu. Przejścia pozostają otwarte, wszystkie cele są osiągalne; logiczna siatka nie przechowuje grafik ani nie odkrywa mgły wojny. Sprawdzanie segmentów zapobiega przeskakiwaniu przez róg lub przeszkodę po długiej klatce. Drużyna zwęża szyk w przesmykach, nie rozpoczyna walki przez mur, ruch zamrożony także podczas końcowej animacji. W turowym widoku walki animacje wręcz nie przesuwają całego bohatera przez dekoracje; cios to animacja w miejscu i efekt trafienia.
- Testy obejmują 4 pełne siatki 200×200, osiągalność wszystkich 1176 celów pogranicza, lochy i zmianę celu w trakcie ruchu, blokadę ruchu podczas walki, szyk, przebicie osłony, AI, pełną kampanię oraz realne uruchomienie APK.

## 1.6.0-alpha — Inicjatywa i czteroosobowa drużyna

- Każda żywa jednostka (bohater i każdy z wrogów w oddziale) ma jedną własną turę w rundzie. Kolejka ustalana na początku rundy malejąco według **SPD**, remisy są stabilne. Polegli są pomijani. Wróg wykonuje swoją turę automatycznie, gracz w swojej wybiera atak i cel, a AUTO symuluje również nadchodzące tury wrogów. Nie ma już ręcznego wyboru kolejnego atakującego bohatera; efekty i leczenie cykliczne kończą się raz na rundę, nie przy każdym kontrataku.
- SPD zależy od klasy (np. łotrzyk 84, łuczniczka 76, strażnik 56, paladynka 48), Zręczność dodaje +3 SPD za punkt; lekki łuk / sztylet +5, ciężka broń −3, ciężki pancerz obniża szybkość. Zręczność nadal wpływa także na wcześniejsze premie. Szybkość wroga zależy od roli, trudności i spowolnienia. Na arenie widoczna kolejka i SPD.
- Zamiast jednego wspólnego kontrataku wszystkie żywe jednostki wrogiej grupy działają niezależnie (łucznik atakuje tył, kapłan może leczyć). Dostosowane indywidualne obrażenia grup do 2–3 tur wroga; ograniczenie do czterech bohaterów i pełna kampania normalna testowane bez sztucznych dopłat do zasobów.
- **Drużyna maksymalnie 4 aktywnych bohaterów.** Menu Drużyna otwiera podgląd czterech slotów, SPD/ATK/HP i całej rezerwy. W osadzie wybierz osobę z rezerwy, następnie Podmień/Dodaj; zmiana szyku, dobieranie do zespołu i rekrutacja wyłącznie w osadzie. Poza osadą podgląd pozostaje dostępny, ale wymiana jest zablokowana.
- Zapis v13 migruje v1–12. Wcześniejsza grupa 5–6 osób zachowuje do czterech aktywnych (co najmniej jednego żywego), pozostali trafiają do rezerwy. Wszystkie odblokowane postacie, atrybuty, talenty, przedmioty i postęp pozostają. Testy osobnych tur siedmiu jednostek, sortowania SPD, pomijania poległych, blokady zmiany składu, zapisu, AUTO i realnych dwóch ścieżek kampanii na normalnej trudności.

## 1.5.0-alpha — Sztuka starcia i taktyczne AUTO

- Osobne animacje przygotowania, lotu pocisku, doskoku, trafienia, odrzutu i kontrataku; efekty cięć, strzał, ognia, lodu, trucizny, cienia, leczenia, osłony i wzmocnienia. Bossowie mają wyraźne fazy kontrataku, fale i obrażenia poszczególnych bohaterów. Paski HP zmieniają się w kolejności animowanych zdarzeń; ekran zwycięstwa czeka na zakończenie efektu. Grafika wykorzystuje własne sprite'y i rysowane w kodzie efekty, bez pożyczonych assetów.
- Przycisk **AUTO** na arenie włącza taktycznego automatycznego gracza. Analizuje wszystkie legalne ataki bohaterów i cele; symuluje je na kopiach stanu, ocenia obrażenia, wyeliminowanie niebezpiecznych wrogów, przeżywalność drużyny, leczenie, tarcze, efekty i cooldowny. Dla czterech najlepszych opcji przeprowadza ograniczoną analizę następnej akcji. Używa oczekiwanej wartości krytyka w przewidywaniu, bez podglądania prawdziwego losowania. Wykonuje akcję tym samym silnikiem co gracz, bez dodatkowych tur ani obrażeń. To heurystyka z dwukrokową analizą, nie dowód globalnej optymalności. Można zatrzymać AUTO po bieżącej animacji.
- Przycisk Tempo ×1 / ×2 steruje długością animacji, nie zmienia mechaniki ani liczby akcji. Domyślna walka ręczna; oba ustawienia zapisują się w v12 (migracja v1–11).
- Testy AUTO: nie modyfikuje prawdziwego stanu podczas symulacji, nie narusza kolejności ani cooldownów i nie zużywa losowań, wybiera cel w grupie, użyteczne leczenie i zdolności broni. Test interfejsu uruchamia i zatrzymuje AUTO, weryfikuje zakończenie animacji przed wynikiem i kontratak bossa.

## 1.4.0-alpha — Rozległe królestwa i głębokie lochy

- Wszystkie cztery krainy mają teraz **200 × 200 pól**, czyli 40 000 pól każda (11,1× względem 1.3). Dotychczasowy zoom i pole widzenia bez zmian. Teren i dekoracje generowane w fragmentach 10 × 10 wokół kamery, pamięć podręczna maksymalnie 25 aktywnych fragmentów; nawigacja A* wykorzystuje logiczną siatkę aktualnej krainy. Odkrywanie zapisuje odwiedzone fragmenty, atlas zasłania nieodkryte obszary mgłą wojny.
- Szesnaście sektorów w każdej krainie, nowe drogi, przeszkody i przejścia. Po 98 oddziałów, odkryć i składów zasobów na krainę (łącznie 392 każdego rodzaju); 18 punktów szybkiej podróży na krainę (72 łącznie). Każdy z 15 nowych sektorów ma własny obóz. Nowe punkty zachowują poprzednie identyfikatory i układ 1.3. Warianty spotkań: straże, kapłani, łucznicy, zasadzki, elity i minibossowie; skarby i ryzykowne wydarzenia.
- Mapa → Mapa krainy → Cała kraina pozwala wybrać jeden z 16 sektorów, obejrzeć odkryty fragment lub wyruszyć na nieodkryty obszar. Minimapę przesuwamy względem drużyny, aby była czytelna przy nowym rozmiarze. Widoczne obozy wybiera się w danym sektorze.
- Lochy rozbudowane z 17×17 do **35×35**, zachowane dotychczasowe komnaty i identyfikatory. Cztery lochy, po 10 przeciwników (40 łącznie), w tym boss zewnętrzny i głęboki, po 5 skrzyń (20 łącznie), po 7 pułapek (28 łącznie). Nowe boczne komnaty i większe skrzydła, czwarta Krypta Zatopionej Korony odblokowana odkryciem Obelisku koronacji. Głęboki boss wymaga wygrania wszystkich wcześniejszych starć; w podziemiu użyj przycisku LOCH na kompasie, aby zobaczyć odkrytą mapę i poprowadzić drużynę do następnego przeciwnika.
- Zapis v11 migruje v1–10, nie resetuje starych odkryć, statystyk, ekwipunku ani pokonanych przeciwników. Stary atlas 60×60 pozostaje odsłonięty w odblokowanych krainach, nieznane dalsze sektory są ukryte. Nowe postępy eksploracji i mgła w lochu zapisują się między sesjami.
- Testy obejmują wszystkie nowe punkty, ścieżki do sektorów, zachowanie identyfikatorów, odkrywanie i zapis mgły, cztery lochy, tajne komnaty, blokady bossów, rzeczywisty dotyk atlasu i przejście do dalekiego sektora. Brak nowych krain w tym etapie.

## 1.3.0-alpha — Pogranicze

- Każda z czterech krain ma teraz mapę 60 × 60 zamiast 25 × 25 (5,76× więcej pól). Dawne miejsca, identyfikatory i postępy pozostały na swoich współrzędnych. Osobne przebiegi rzek i wąwozów, przejezdne mosty, drogi i odnogi; nawigacja A* prowadzi drużynę wokół fizycznych przeszkód.
- 32 nowe oddziały (8 w każdej krainie, po 2–3 osobnych przeciwników), w tym cztery elity i czterej minibossowie. W arenie dotknij konkretnego wroga: każdy ma własne HP, zbroję i statusy. Kontratakuje kolejny żywy przeciwnik, pozostali zwiększają jego siłę; łucznicy atakują ostatnią linię, kapłani leczą rannych, strażnicy mają pancerz, bestie obszarowe ciosy. Cztery oddziały zasadzki ujawniają się dopiero po zbliżeniu lub śledzeniu zadania. Pokonanie ostatniego wroga przyznaje łup raz. Dotychczasowe starcia pojedyncze nadal grywalne.
- 32 nowe miejsca do odkrycia (w tym 8 ukrytych do momentu zbliżenia lub śledzenia zadania), 32 składy zasobów i 12 obozów szybkiej podróży. W zwykłym miejscu można zbadać je ostrożnie albo zaryzykować: 50% na podwójne złoto i +20 EXP, inaczej pułapka odbierająca 15% maks. HP żywym bohaterom. Każde wydarzenie jednorazowe.
- Mapa → Mapa krainy: pełny plan 60 × 60, znaczniki oddziałów, odkryć, zapasów i drużyny, kliknięcie prowadzi do celu. Po rozpaleniu sygnału w obozie można przenieść się do niego i odpocząć. Dziennik zadań → Eksploracja pogranicza wskazuje kolejne niedokończone wydarzenie.
- Zapis v10 migruje v1–9, nowe listy odkryć, zapasów i pokonanych grup; istniejące kampanie, atrybuty i ekwipunek pozostają. Testy ścieżek do każdego nowego miejsca, mostów, walk grupowych, oddzielnych statusów, leczenia wroga, ataku na tył, jednorazowej nagrody, migracji, rzeczywistego dotyku atlasu/areny i powrotu do gry.

## 1.2.0-alpha — Taktyka i rozwój drużyny

- Osobna arena walki, bez upływu tur w czasie rzeczywistym. Wybierz dowolnego żywego bohatera, podstawowy atak, zdolność klasową albo zdolność broni; nie można użyć tej samej postaci dwa razy z rzędu, chyba że jest jedyną żywą. Zdolności ładują się liczbą akcji drużyny; wrogowie odpowiadają po widocznej liczbie akcji. Przed kontratakiem widać zamiar wroga (np. fala, osłona, wysysanie). Po starciu ekran wyniku i powrót na mapę.
- Pięć własnych specjalności rzadkich/epickich/legendarnych broni: Salwa łowcy, Krąg płomieni, Cięcie w mroku, Lodowe więzy i Pożeracz dusz. Zdolności broni mają niezależne ładowanie; działają tylko na założonej broni. Zachowane premie pasywne ekwipunku.
- Cztery trudności wybierane w Pomoc → Trudność poza walką: Fabularny, Normalny, Trudny, Koszmar. Zmieniają realne HP/ATK wrogów, częstość kontrataku i XP/złoto. Domyślna Normalna, bez resetu zapisu.
- W karcie bohatera → Atrybuty: Siła, Zręczność, Kondycja, Inteligencja, Mądrość, Szczęście (bazowo 10, do +10). Siła +2 ATK dla wojowników, +1 dla pozostałych; Zręczność +2 ATK łuczniczki/łotrzyka oraz +1 OBR co 2 punkty; Kondycja +12 maks. HP; Inteligencja +2 ATK klas magicznych i +2 obrażeń zdolności; Mądrość +3 leczenia i +1 osłony; Szczęście +3 pkt proc. na krytyk (150%). Każda inwestycja zużywa jeden wspólny punkt rozwoju, obok talentów.
- Kronika → Lista zadań: kampania, akt, zadanie poboczne, opowieści. Wybierz Idź do celu lub Podróżuj do celu — zaznaczony cel prowadzi do kolejnego zasobu, wroga, NPC lub odkrycia. Po wykonaniu cel zmienia się automatycznie; znacznik mapy i kompasu pokazuje kierunek oraz miejsce. Nie odblokowuje zamkniętych krain.
- Migracja zapisu v1–8 do v9, zachowane postępy; nowych atrybutów nie nadpisujemy istniejącymi talentami. Pełne dwie ścieżki kampanii testowane nowym silnikiem turowym, testy wszystkich broni, trudności, atrybutów, blokad i dotykowego sterowania na arenie.

## 1.1.0-alpha — Opowieści z pogranicza

- Osiem nowych wydarzeń fabularnych, po dwa w każdej z czterech krain. Pomóż uchodźcom, odnajdź zwiadowcę, uwolnij echo strażnika i poznaj historię przewoźnika. Dalsza opowieść zależy od poprzedniego wyboru i daje inną nagrodę.
- Kronika → Opowieści krainy pokazuje stan obu wydarzeń i prowadzi do miejsca. Zbadaj obiekt, wybierz Opowieść i podejmij decyzję. Koszt, nagroda i konsekwencja widoczne przed wyborem; decyzji ani nagród nie można powtarzać. Wydarzenia są opcjonalne.
- Zapis v7 migruje v1–6, zachowuje wcześniejsze odkrycia i postęp. Już zbadane miejsca pozwalają przejść nowe opowieści, bez restartu kampanii.
- Testy wszystkich kombinacji decyzji, rzeczywistych nagród, ograniczeń, migracji i interakcji dotykowej.

## 1.0.0-alpha — Podpisane aktualizacje (wersja rozwojowa)

- Wydania Androida otrzymują stały, odrębny certyfikat podpisu Embervale. Workflow publikuje APK i plik SHA-256 dopiero po testach, weryfikacji podpisu, pakietu i numeru kompilacji oraz uruchomieniu podpisanego APK na emulatorze.
- Pomoc → Sprawdź aktualizacje. W podpisanej instalacji na Androidzie 9+ można pobrać nowsze APK bezpośrednio, zobaczyć postęp, anulować i po weryfikacji przekazać je systemowemu instalatorowi. Sprawdzane są adres dokładnego pliku GitHub Release, rozmiar, SHA-256, nazwa pakietu, nowszy build, zgodność podpisu z zainstalowaną grą i publicznym odciskiem wydania. Instalację potwierdza użytkownik; jeśli Android wymaga zezwolenia, wróć z ustawień i wybierz Zainstaluj ponownie.
- Pomoc → Kopia zapisu. Eksport JSON do wybranego pliku i odczyt przez systemowy dialog; zapis jest weryfikowany przed przywróceniem i zastąpienie bieżącego postępu wymaga potwierdzenia. Dialog Androida wymaga obsługiwanej wersji systemu. Testy modelu pokrywają eksport i import, odrzucanie niepoprawnego zapisu, rozmiaru oraz błędnych danych aktualizacji.
- **Pierwsza podpisana instalacja:** starsze debugowe APK mogą mieć inny certyfikat. Android wtedy odmówi aktualizacji; nie odinstalowuj gry z ważnym zapisem bez uzyskania kopii. Wcześniejsze wersje debug nie wszystkie miały eksport zapisu. Kolejne wydania podpisane tym samym certyfikatem zachowują dane.
- [Procedura wydania i bezpieczeństwo](docs/RELEASE.md).

## 0.9.0-alpha — Zatopiona korona

Kampania oryginalnego świata rozpisana na cztery akty: **Ostatnia iskra**, **Korona z lodu**, **Zdradzone przymierze** i **Zatopiona korona**. W kronice wybierz Fabułę lub podejdź do regionalnego NPC. Każdy dialog oferuje dwie trwałe decyzje, które zmieniają cel i nagrodę. Pierwsze dwa dodatkowe wątki nie blokują wcześniejszych zapisów ani podróży; ukończenie Aktu III u Nyry otwiera nową krainę i wpływa na pancerz lub siłę jej finałowego bossa. W Akcie IV zdecyduj, co stanie się z koroną.

- Czwarta, grywalna kraina 25×25: Zatopione Królestwo, nowa przewoźniczka Selene, cztery odkrycia, osiem złóż, trzej strażnicy i Królowa Topielisk. Ostatni boss wymaga decyzji oraz pokonania trzech straży; naprzemiennie wysysa HP i wywołuje falę obszarową.
- Dwa zakończenia, różne cele epilogu, jednorazowe nagrody i trwałe wybory. Odkrycia uzupełniają historię klątwy; główny wątek jest powiązany z eksploracją, walką i zasobami osady.
- Nowe oryginalne grafiki mokradeł: 12 sprite'ów (czterech przeciwników, cztery miejsca, NPC, wierzba, skały, chata), 16 kafelków, mroczna zielono-turkusowa mgła. [Atlas i proces](assets/story/README.md).
- Migracja save v1–5 do v6, stare trzy lochy i ekonomia zachowane. Gracze po poprzednim finale mogą wrócić do Nyry i ukończyć nowy wątek, bez restartu kampanii.
- Testy obu ścieżek przez wszystkie 16 walk w czterech krainach z rzeczywistą ekonomią, wyników wyboru, migracji z poprzedniego finału i dotykowego wejścia do nowego regionu.

## 0.8.0-alpha — Rozbudowa osady

- Trzy nowe budynki rozbudowywane do poziomu 3: Targowisko (handel i rabaty), Warsztat run (receptury i szybsza produkcja) oraz Magazyn (dodatkowy dochód drewna/kamienia i miejsca w kolejce). Budynki pojawiają się na mapie osady po budowie. Twierdza ogranicza ich poziom.
- Siedem ofert zakupu wyposażenia i wymiana złota na drewno/kamień w obie strony. Różne ceny kupna i sprzedaży, więc nie można bez końca pomnażać złota.
- Dziewięć receptur wyposażenia i dwa zlecenia surowcowe. Zlecenia zużywają zasoby i wyłącznie wolne egzemplarze przedmiotów. Legendarne łupy pozostają nagrodami bossów; lepsze receptury wymagają odkrycia dalszych krain.
- Kolejka od jednej do czterech pozycji, zależna od Magazynu. Zlecenia są wykonywane kolejno, kiedy gra działa poza walką; nie ma odliczania przy zamkniętej aplikacji. Gotowe zlecenie dostarcza przedmiot/surowce tylko raz, pełny magazyn wstrzymuje odbiór.
- Trzech nowych interaktywnych mieszkańców: Kupiec Rowan (zakup/sprzedaż wyposażenia i surowców), Runmistrz Kael (zlecenia warsztatu), Strażniczka Isolde (trzy jednorazowe kontrakty: dostawa zasobów, bezpieczny trakt, wykonanie zlecenia). Dotknij NPC na mapie lub wybierz go w menu Mieszkańcy osady; drużyna podchodzi, by rozpocząć rozmowę. Nagrody są przyznawane tylko raz.
- Osada → Handel i warsztat: buduj obiekty, otwieraj targowisko, wybierz recepturę i obserwuj czas. Sprzedaż wyposażenia nadal dostępna w ekwipunku. Bez płatności i konta.
- Zapis v5 zachowuje wszystkie dotychczasowe postępy i rany bohaterów, preferencję zdolności, nowe budynki, kontrakty, kolejkę, pozostały czas i licznik produkcji. Migracja od v1–v4. Czytelniejszy przestrzenny szyk podczas walki.

## 0.7.0-alpha — Sztuka walki

- Wszystkich dziesięciu bohaterów ma własną aktywną umiejętność, niezależną od dotychczasowego talentu pasywnego. Talenty wzmacniają zdolności.
- Dotknij przycisku AUTO/RĘCZNIE podczas starcia; portret z wykrzyknikiem oznacza gotowość, liczba oznacza rundy odpoczynku, a haczyk oznacza zaplanowaną aktywację. Zdolność wykonuje się w kolejnej rundzie. Ataki podstawowe pozostają automatyczne. Tryb ręczny daje więcej czasu na decyzję.
- Osiem efektów: podpalenie, krwawienie, trucizna, podatność (obniża pancerz), tarcza, spowolnienie (osłabia cios), odnowa i hymn. Efekty mają skończony czas, odświeżane bez nieograniczonego kumulowania. Kwas wzmacnia magię i łotra, krwawienie wspiera łuczniczkę, paladyn wspiera strażnika, druid wspiera uzdrowicielkę.
- Kolorowe pociski i efekty trafień, liczby obrażeń, podgląd użytych umiejętności i pozostałych statusów, kamienne tekstury ścian podziemi. Zapis v4 nadal działa, dodatkowo zachowuje preferowany tryb zdolności.
- Testy obejmują wszystkie umiejętności, blokady kolejki i cooldownu, wygaśnięcie statusów, synergie, zachowanie starego zapisu oraz dotykową obsługę w prawdziwym lochu.

## 0.6.0-alpha — Podziemia i łupy

- 16 autorskich przedmiotów: sześć broni, pięć pancerzy, pięć amuletów, cztery rzadkości i indywidualne efekty bojowe. Każdy bohater ma trzy oddzielne sloty. Przedmioty można zdobywać, zakładać, zdejmować i sprzedawać tylko gdy ich egzemplarz jest wolny. Poprzedni poziom wzmocnienia bohatera zachowany.
- Łupy za pierwsze pokonanie wroga, unikalne nagrody z bossów oraz skrzynie. Efekty faktycznie wpływają na kalkulację obrażeń, osłonę, leczenie, odbicie i regenerację.
- Trzy osobne lochy: Krypta Bez Imion, Lodowe Katakumby i Piekielna Kuźnia. Każdy z czterema nowymi spotkaniami, w tym bossem chronionym przez trzech strażników, dwoma skrzyniami, trzema widocznymi pułapkami i odrębnymi pomieszczeniami. Ściany są fizyczną granicą ścieżki; kliknięty cel wyznacza trasę A*, tapnięcie skrzyni lub wroga prowadzi w jego kierunku. Odkrycie określonej lokacji odblokowuje wejście.
- W lochu po normalnym zwycięstwie drużyna odzyskuje tylko część HP (pełne przy poziomie lub bossie), pułapka odbiera HP i nie zastępuje śmierci w walce. Można wyjść i wrócić, zachowując pokonanych przeciwników i skrzynie.
- Zapis v4 obejmuje ekwipunek, HP, położenie w podziemiach, łupy i pułapki. Migracja v1/v2/v3 zachowuje stan, a pokonani wcześniej w kampanii wrogowie przy migracji przyznają należne łupy.
- Nowe ikonki przedmiotów i oryginalni przeciwnicy (12 sprite'ów). [Opis atlasów](assets/loot/README.md).

Użyj medalionu bohatera → **Ekwipunek**, wybierz slot i załóż dostępny przedmiot. Fioletowa brama na mapie prowadzi do lochu, którego wymagane odkrycie wyświetla się przy wejściu. [Kolejne etapy rozwoju](docs/ROADMAP.md).

## 0.5.0-alpha — Kroniki Doliny

- Autorski RPG HUD: emblemat królestwa, ikonograficzne zasoby, okrągłe medaliony drużyny i głównych akcji, kompas-minimapa, ozdobne ramy, Cinzel w nagłówkach; czytelny tekst polski.
- Gęstsza, bardziej naturalna mapa: kręte ścieżki, lasy, skały, płoty, ruiny, obozy i dodatkowe dekoracje również za granicami dostępnego terenu. Nie są dodatkowymi przeszkodami mechanicznymi.
- 12 faktycznie interaktywnych odkryć (4 na region): kaplice, porzucone wozy, strażnice, studnie, runy, groby i schowki. Dotknięcie prowadzi drużynę do miejsca, otwiera okno z fragmentem fabuły i jednorazową nagrodą (surowce, EXP, talenty). Fioletowy punkt minimapy oznacza nieodkryte miejsce.
- Migracja zapisów v1/v2→v3, zachowane wcześniejsze postępy, kampania, bohaterowie i badania.

[Opis nowych atlasów i fontu](assets/world/README.md).

## 0.4.0-alpha — Dark fantasy

- Nowe oryginalne sylwetki dziesięciu bohaterów, postaci NPC i gotyckich budynków: pociemniała stal, surowe skóry, czarne dachy i tkaniny, światła w oknach.
- Mroczne kafelki lasu, lodowej przełęczy i popielnych ruin, ambient światła pochodni, przelatująca mgła, śnieg i iskry. Ciepłe światło ognia kontrastuje z chłodnym otoczeniem.
- Ciemny interfejs z mosiężnymi obramowaniami i czytelnym tekstem, nowa ikona, bardziej czytelna formacja i osobna warstwa etykiet.
- Styl pixel art, dotychczasowe mechaniki oraz zapis zachowane; oryginalne wcześniejsze atlasy pozostają w repozytorium.

[Opis dark-fantasy atlasów i efektów](assets/dark/README.md).

## 0.3.0-alpha — Pixel art

- Nowa spójna oprawa: 12 spriteów bohaterów/NPC, 12 przeciwników, 12 obiektów środowiska, 48 wariantów terenu w trzech biomach.
- Rzeczywiste piksele, filtrowanie nearest-neighbour, cienie, odbicie kierunku ruchu, animowane podskoki kroków i efekty trafień; przeprojektowane ramki UI i ikona aplikacji.
- Zachowane mechaniki, zapisy i cała kampania z 0.2.0.

[Opis atlasów i procesu przygotowania](assets/pixel/README.md).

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
Dotknij ziemi, aby ruszyć drużynę. Dotknij obiektu oznaczonego gwiazdą, aby odwiedzić i zbadać odkrycie. Fioletowe punkty na kompasie wskazują miejsca do odkrycia. Podejdź do złotych znaczników, aby zbierać. Zbliżenie do przeciwnika otwiera osobną arenę walki turowej; dotknij bohatera, wybierz atak lub zdolność i zmieniaj postać po akcji. Z kroniki można podejść do NPC, przyjąć zadanie i odebrać nagrodę po spełnieniu celu. Kliknij Mapa świata, aby podróżować. Drużyna -> Rozwój i formacja otwiera kartę bohatera; Osada -> Akademia i badania pozwala kupować technologie. Na PC także WASD, strzałki i lewy analog kontrolera; dotykowy interfejs zachowany na Androidzie.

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
godot --headless --script tests/discovery_test.gd
godot --headless --script tests/loot_dungeon_test.gd
godot --headless --script tests/combat_test.gd
godot --headless --script tests/economy_test.gd
godot --headless --script tests/story_test.gd
godot --headless --script tests/chronicle_test.gd
godot --headless --script tests/tactics_test.gd
godot --headless --script tests/frontier_test.gd
godot --headless --script tests/expansion_test.gd
godot --headless --script tests/ai_test.gd
godot --headless --script tests/initiative_test.gd
XDG_DATA_HOME="$(mktemp -d)" godot --headless --script tests/initiative_ui.gd
godot --headless --script tests/update_backup_test.gd
godot --headless --script tests/pixel_art_test.gd
XDG_DATA_HOME="$(mktemp -d)" godot --headless --script tests/ui_smoke.gd
```

GitHub Actions sprawdza model gry (w tym pełną kampanię z realną ekonomią), sterowanie UI, zrzuty rzeczywiście renderowanej gry, przygotowuje i weryfikuje APK oraz uruchamia je w emulatorze Androida. Artefakt CI nie jest stabilnym podpisanym wydaniem. Fizyczny Xiaomi Pad 8 Pro: test pozostaje do wykonania.

## Roadmapa
1. [x] Prototyp: eksploracja, walka, osada, zapis.
2. [x] Druga faza: regiony, bohaterowie, formacja, talenty, badania, NPC i kampania.
3. [x] Pixelartowa oprawa postaci, przeciwników i środowiska, podstawowe efekty i animacja ruchu.
4. [x] Lochy z osobnymi mapami, łupy o rzadkościach i przedmioty z cechami (0.6.0).
5. [x] Aktywne umiejętności, statusy, synergie i efekty walki (0.7.0).
6. [x] Rozbudowa osady, gospodarka, handel i produkcja (0.8.0).
7. [x] Cztery akty, rozgałęziona fabuła, nowy region i dwa zakończenia (0.9.0).
8. [x] Workflow stałego podpisu APK i mechanizm pobierania oraz sprawdzania aktualizacji (1.0.0-alpha).
9. [x] Arena turowa, zdolności broni, trudności, atrybuty i lista zadań (1.2.0).
10. [x] Większe mapy 60×60, zróżnicowane grupy wrogów, elity, minibossowie i eksploracja (1.3.0).
11. [x] 200×200, fragmenty mapy i mgła wojny, cztery większe lochy (1.4.0).
12. [x] Animacje starć i taktyczne AUTO (1.5.0).
13. [x] Inicjatywa SPD, osobne tury wszystkich jednostek i czteroosobowa drużyna zarządzana w osadzie (1.6.0).
14. [x] Taktyczny szyk dwóch linii, osłona obrońców i spójna kolizja terenu (1.7.0).
15. [x] 60 węzłów klasowych, 20 specjalizacji, synergie i bezpieczny reset (1.8.0).
16. [x] Losowe właściwości egzemplarzy, pięć zestawów, legendarne efekty i porównanie (1.9.0).
17. [x] Żywa osada: pracownicy, nowe budynki, mikstury, karawany, kuźnia i mieszkańcy (2.0.0).
14. [ ] Kolejne krainy.
15. [ ] Opcjonalnie kooperacja — na razie priorytetem jest offline.

## Technologia
Godot 4.8 • GDScript • GL Compatibility • konfiguracja landscape • zapis JSON z walidacją i atomowym zastąpieniem. Kod nie wymaga dodatkowego pluginu ani klucza API.
