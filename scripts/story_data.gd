extends RefCounted
## Each choice selects a persistent objective, reward and, in Act III, a boss modifier.
const ACTS=[
	{"name":"I • Ostatnia iskra","intro":["Elara: Dawna Twierdza była strażnicą królestwa.","Dziś uchodźcy marzną za jej murami. Co odbudujemy najpierw?"],"choices":[
		{"label":"Odbuduj domy","goal":"Zbierz cztery złoża w Dolinie Żaru.","reward":[70,30,15,30,1],"consequence":"Dostawy wzmacniają osadę."},
		{"label":"Oczyść trakt","goal":"Pokonaj wilka i zbójców.","reward":[95,0,20,45,1],"consequence":"Handlarze płacą za bezpieczną drogę."}]},
	{"name":"II • Korona z lodu","intro":["Orin: Król Zimy uwięził naszych zwiadowców w śniegu.","Mogę wysłać ludzi po zapasy albo odbić drogę na fortecę."],"choices":[
		{"label":"Ratuj ocalałych","goal":"Zbierz trzy złoża w Srebrnych Przełęczach.","reward":[100,40,25,55,1],"consequence":"Ocaleni oddają zapasy na odbudowę."},
		{"label":"Przełam straż","goal":"Pokonaj lodowego rysia i kryształowego strażnika.","reward":[150,0,30,75,2],"consequence":"Zdobywasz doświadczenie starej gwardii."}]},
	{"name":"III • Zdradzone przymierze","intro":["Nyra: To nie Popielny Władca stworzył klątwę.","Zatopił królestwo, by uwięzić jego królową. Otwórzmy drogę."],"choices":[
		{"label":"Rozbij pieczęcie","goal":"Pokonaj Żarłocznego Cienia i Władcę Popiołu.","reward":[180,20,40,90,2],"consequence":"Królowa będzie mieć o 12 mniej pancerza."},
		{"label":"Odczytaj kroniki","goal":"Zbadaj Monolit i Spaloną Kaplicę; pokonaj Władcę.","reward":[160,40,30,100,2],"consequence":"Królowa będzie zadawać o 12 mniej obrażeń."}]},
	{"name":"IV • Zatopiona korona","intro":["Selene: Byłam przewoźniczką przed wielką powodzią.","Królowa więzi ostatnie dusze w mokradłach. Jak zakończymy klątwę?"],"choices":[
		{"label":"Złóż koronę w popiół","goal":"Pokonaj trzy straże i Królową Topielisk.","reward":[350,20,70,200,3],"consequence":"Zakończenie: Wolne Królestwo. Korona zostaje zniszczona."},
		{"label":"Uwolnij dusze królowej","goal":"Zbadaj cztery miejsca i pokonaj Królową Topielisk.","reward":[250,80,40,240,4],"consequence":"Zakończenie: Odnowione Przymierze. Dusze odnajdują spokój."}]}
]
