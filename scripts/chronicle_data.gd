extends RefCounted
## Two linked incidents per region. Costs/rewards: gold, wood, stone; rewards also XP and talents.
## The first decision changes the second scene and its reward; both remain optional.
const TALES=[
	{"site":0,"title":"Ogień przy kaplicy","intro":"Pod schodami kaplicy kryje się rodzina uchodźców. Mają list od kupca, lecz brakuje im opału.","choices":[
		{"label":"Podziel się drewnem","cost":[0,12,0],"reward":[0,0,0,35,1],"outcome":"Ocaleni obiecują wsparcie kupców."},
		{"label":"Przyjmij zapłatę za eskortę","cost":[0,0,0],"reward":[35,0,0,20,0],"outcome":"Rodzina rusza do wozu, pamiętając dług."}]},
	{"site":1,"title":"Dług za bezpieczną drogę","intro":"Przy porzuconym wozie czeka rodzina z kaplicy. Kupiec oferuje zapasy w zamian za pomoc.","follow":["Ocaleni oddają część zapasów bez zapłaty.","Kupiec pamięta koszt poprzedniej eskorty."],"bonus":[[0,18,8],[15,0,0]],"choices":[
		{"label":"Zawieź zapasy do osady","cost":[0,0,0],"reward":[0,20,15,35,0],"outcome":"Wozy zaopatrują odbudowywaną twierdzę."},
		{"label":"Sprzedaj ładunek","cost":[0,0,0],"reward":[65,0,0,20,0],"outcome":"Kupcy wracają na trakt handlowy."}]},
	{"site":4,"title":"Znak zagubionego patrolu","intro":"Pod lodową runą odnajdujesz zwiadowcę. Pragnie ostrzec obóz, ale jego dłonie są odmrożone.","choices":[
		{"label":"Oddaj zapasy medyczne","cost":[25,0,0],"reward":[0,0,0,65,1],"outcome":"Zwiadowca zdradza położenie składu."},
		{"label":"Zabierz mapę i ruszaj","cost":[0,0,0],"reward":[50,0,0,30,0],"outcome":"Patrol zostawia szyfr do zamkniętej skrzyni."}]},
	{"site":5,"title":"Ostatni rozkaz","intro":"W opuszczonym obozie leżą zapiski zwiadowców. Stare pieczęcie wskazują schowek królewskiej straży.","follow":["Zwiadowca wskazał ukryty skład broni i kamienia.","Mapa prowadzi do skrzyni z żołdem patrolu."],"bonus":[[0,0,30],[45,0,0]],"choices":[
		{"label":"Zachowaj rozkazy patrolu","cost":[0,0,0],"reward":[25,0,0,80,1],"outcome":"Historia zaginionych nie zostanie zapomniana."},
		{"label":"Odzyskaj zapasy","cost":[0,0,0],"reward":[30,35,25,40,0],"outcome":"Zapas zimowy trafia do osady."}]},
	{"site":8,"title":"Imiona w popiele","intro":"Prochy obrońców leżą w rozdartej krypcie. Na płycie odkrywasz obietnicę ochrony ostatniego składu.","choices":[
		{"label":"Odbuduj płytę pamięci","cost":[0,0,25],"reward":[0,0,0,85,2],"outcome":"Dawny znak strażników zostaje odtworzony."},
		{"label":"Odzyskaj żeton straży","cost":[0,0,0],"reward":[75,0,0,45,0],"outcome":"Żeton może otworzyć skarbiec obrońców."}]},
	{"site":9,"title":"Przysięga ostatniej warty","intro":"W składzie pojawia się echo strażnika. Nie poznał końca wojny, lecz pamięta swoją przysięgę.","follow":["Odnowiona płyta przekonała echo do wydania zapasów.","Żeton otwiera ukrytą skrytkę z zapłatą."],"bonus":[[0,35,30],[80,0,0]],"choices":[
		{"label":"Uwolnij echo od przysięgi","cost":[0,0,0],"reward":[40,0,0,120,1],"outcome":"Echo wreszcie opuszcza spaloną ziemię."},
		{"label":"Odbierz skarbiec","cost":[0,0,0],"reward":[130,20,20,60,0],"outcome":"Skarbiec finansuje wyprawę na mokradła."}]},
	{"site":12,"title":"Cena przeprawy","intro":"Pod bramą czeka duch wioślarza. Prosi o drewno na łódź albo zapłatę za przewóz zagubionych dusz.","choices":[
		{"label":"Napraw łódź","cost":[0,45,0],"reward":[0,0,0,100,2],"outcome":"Duch obiecuje pomóc w kaplicy."},
		{"label":"Zapłać wioślarzowi","cost":[60,0,0],"reward":[0,0,30,70,1],"outcome":"Wioślarz przekazuje srebrny znak przewozu."}]},
	{"site":13,"title":"Świece pod wodą","intro":"W kaplicy dusze trzymają zgaszone świece. Zostały tu od dnia koronacji.","follow":["Wioślarz zabiera dusze i pozostawia dary rodzin.","Srebrny znak pozwala otworzyć dawną skarbonę."],"bonus":[[0,50,45],[100,0,0]],"choices":[
		{"label":"Odprowadź dusze do brzegu","cost":[0,0,0],"reward":[40,0,0,160,2],"outcome":"Ich imiona wracają do kroniki królestwa."},
		{"label":"Ocal dary kaplicy","cost":[0,0,0],"reward":[170,30,30,90,0],"outcome":"Dary pomagają odbudować zatopione ziemie."}]}
]
static func at_site(site:int)->int:
	for i in TALES.size():
		if TALES[i].site==site:return i
	return -1
