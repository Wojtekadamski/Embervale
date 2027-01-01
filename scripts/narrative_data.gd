extends RefCounted
## Narrative data is deliberately independent of Campaign so save validation can
## evaluate the same objective rules against a loaded dictionary and live state.
const Frontier=preload("res://scripts/frontier_data.gd")
const Dungeon=preload("res://scripts/dungeon_data.gd")

const FACTIONS=[
	{"name":"Węzeł Kartografów","desc":"Wędrowni uczeni chronią pamięć dawnego królestwa. Znajomość szlaków obniża ceny u kupców; zaufani otrzymują dostęp do skarbca pod Akacjami.","threshold":3,"region":4,"site_local":4,"vault":"Skarbiec pod Akacjami","reward":[330,90,90,150,2]},
	{"name":"Żelazna Warta","desc":"Strażnicy przysiąg bronią osad i przemierzają niebezpieczne granice. Zaufanie zapewnia przywileje handlowe i dostęp do zbrojowni gwiazd.","threshold":3,"region":5,"site_local":7,"vault":"Zbrojownia Gwiazd","reward":[450,75,120,190,3]}
]

# Objective entries [kind, realm, id]. Frontier ids are local 0..7; the helper
# translates them through the stable Frontier.ids mapping. Gate id is floor id.
const ACTS=[
	{"name":"V • Ciernie przysięgi","intro":["Ivar: Gdy zgasła korona, odżyły trakty wschodu. W ruinach świątyni strażnicy ukrywają tablice, które mogą uwolnić krainę od klątwy.","Kartografowie chcą odzyskać pamięć dawnych domów; Warta woli rozbroić niebezpieczną straż. To ty zadecydujesz, komu powierzyć wyprawę."],"choices":[
		{"label":"Ocal szlak karawan","goal":"Odkryj Kamień Cierni i Obóz pod klifem, zbierz skrytkę szlaku, pokonaj władcę świątyni.","consequence":"Węzeł Kartografów +2; poznane słabości: -8 pancerza bossów Obserwatorium.","reward":[300,90,60,180,3],"faction":0,"objectives":[["frontier_site",4,2],["frontier_site",4,3],["frontier_cache",4,5],["gate",4,4]]},
		{"label":"Złam stalową straż","goal":"Odkryj Kamień Cierni, pokonaj Straż rozpadliny i władcę świątyni.","consequence":"Żelazna Warta +2; przecięte zasilanie: -12 ataku bossów Obserwatorium.","reward":[420,30,85,200,3],"faction":1,"objectives":[["frontier_site",4,2],["frontier_enemy",4,6],["gate",4,4]]}
	]},
	{"name":"VI • Gwiazdy pod popiołem","intro":["Lyra: W Obserwatorium Nocy zapisano prawdziwą nazwę klątwy. Zaćmienie nie było katastrofą nieba, lecz próbą zatrzymania czasu.","Możemy ocalić archiwum albo zniszczyć źródło rytuału w głębi obserwatorium. Każda z tych dróg pozostawi inny świat."],"choices":[
		{"label":"Ocal archiwum gwiazd","goal":"Odkryj Kamień Zaćmienia, rozwiąż sekrety Tajemnego lustra i Skarbca astralnego oraz oczyść górne piętro Obserwatorium.","consequence":"Węzeł Kartografów +2 reputacji; pamięć przetrwa, nowa kronika królestwa.","reward":[550,160,100,300,4],"faction":0,"objectives":[["frontier_site",5,2],["frontier_site",5,4],["frontier_site",5,7],["gate",5,5]]},
		{"label":"Zgaś zaćmienie","goal":"Odkryj Kamień Zaćmienia, pokonaj Wygnańców gwiazd i oczyść dolne piętro Obserwatorium.","consequence":"Żelazna Warta +2 reputacji; zniszczony rytuał, wolni wędrowcy.","reward":[800,90,150,390,5],"faction":1,"objectives":[["frontier_site",5,2],["frontier_enemy",5,1],["gate",5,11]]}
	]}
]

const COMPANIONS=[
	{"title":"Przysięga Aldena","intro":"Tarcza Aldena nosi herb zniszczonej strażnicy. Czy odnowi dawną przysięgę, czy wybierze obronę ludzi żyjących dziś?","region":0,"level":2,"choices":[
		{"label":"Odnowić przysięgę","goal":"Zbadaj Kaplicę ostatniej iskry.","consequence":"+2 obrony; Węzeł Kartografów +1.","reward":[60,15,20,45,1],"faction":0,"bonus_stat":"defense","bonus_value":2,"objectives":[["poi",0,0]]},
		{"label":"Chronić żywych","goal":"Pokonaj zbójców na trakcie.","consequence":"+4 ataku; Żelazna Warta +1.","reward":[80,10,15,55,1],"faction":1,"bonus_stat":"attack","bonus_value":4,"objectives":[["enemy",0,1]]}]},
	{"title":"Strzała Liory","intro":"Liora zostawiła w lesie jedyny trop prowadzący do zaginionej siostry. Najpierw musi wybrać między cierpliwym śledztwem a zemstą.","region":0,"level":2,"choices":[
		{"label":"Czytać ślady","goal":"Zbadaj Porzucony wóz.","consequence":"+5 szybkości; Węzeł Kartografów +1.","reward":[60,25,5,45,1],"faction":0,"bonus_stat":"speed","bonus_value":5,"objectives":[["poi",0,1]]},
		{"label":"Wytropić sforę","goal":"Pokonaj Leśnego wilka.","consequence":"+4 ataku; Żelazna Warta +1.","reward":[70,5,15,55,1],"faction":1,"bonus_stat":"attack","bonus_value":4,"objectives":[["enemy",0,0]]}]},
	{"title":"Pamięć Miry","intro":"Mira pomaga rannym, lecz wciąż nie zna losu swoich nauczycieli. Przy kaplicy i studni ocalały ślady ich ostatnich dni.","region":0,"level":2,"choices":[
		{"label":"Ocalić imiona","goal":"Zbadaj Studnię pamięci.","consequence":"+2 obrony; Węzeł Kartografów +1.","reward":[55,20,15,50,1],"faction":0,"bonus_stat":"defense","bonus_value":2,"objectives":[["poi",0,3]]},
		{"label":"Nieść pomoc dalej","goal":"Zbierz kamień z zachodniego złoża i drewno z pierwszej polany.","consequence":"+5 szybkości; Żelazna Warta +1.","reward":[65,15,10,50,1],"faction":1,"bonus_stat":"speed","bonus_value":5,"objectives":[["resource",0,2],["resource",0,0]]}]},
	{"title":"Żar Veya","intro":"Vey obawia się ognia własnych zaklęć. Kamienny golem przypomina mu, dlaczego pradawne runy nie mogą pozostać bez nadzoru.","region":0,"level":3,"choices":[
		{"label":"Zrozumieć pieczęć","goal":"Zbadaj Strażnicę bez imienia.","consequence":"+2 obrony; Węzeł Kartografów +1.","reward":[75,20,15,65,1],"faction":0,"bonus_stat":"defense","bonus_value":2,"objectives":[["poi",0,2]]},
		{"label":"Wypalić klątwę","goal":"Pokonaj Kamiennego golema.","consequence":"+5 ataku; Żelazna Warta +1.","reward":[100,10,20,75,1],"faction":1,"bonus_stat":"attack","bonus_value":5,"objectives":[["enemy",0,2]]}]},
	{"title":"Gniew Brama","intro":"Bram stracił oddział w Dolinie Żaru. Odnaleziony obóz może pomóc mu wrócić do ludzi, zamiast samotnie ścigać winnych.","region":0,"level":3,"choices":[
		{"label":"Złożyć broń przy ognisku","goal":"Odkryj Obóz Wędrowców.","consequence":"+2 obrony; Węzeł Kartografów +1.","reward":[90,25,10,65,1],"faction":0,"bonus_stat":"defense","bonus_value":2,"objectives":[["frontier_site",0,3]]},
		{"label":"Dokończyć bitwę","goal":"Pokonaj Strażnika Otchłani.","consequence":"+5 ataku; Żelazna Warta +1.","reward":[115,10,20,90,1],"faction":1,"bonus_stat":"attack","bonus_value":5,"objectives":[["enemy",0,3]]}]},
	{"title":"Światło Sery","intro":"Sera niosła światło przez wiele nocy, choć zakon porzucił jej rodzinę. Chce wybrać nowy sens swej służby.","region":0,"level":3,"choices":[
		{"label":"Przywrócić wspomnienia","goal":"Zbadaj Kaplicę ostatniej iskry i Studnię pamięci.","consequence":"+3 obrony; Węzeł Kartografów +1.","reward":[90,30,20,75,1],"faction":0,"bonus_stat":"defense","bonus_value":3,"objectives":[["poi",0,0],["poi",0,3]]},
		{"label":"Przysiąc osadzie","goal":"Pokonaj Strażnika Otchłani.","consequence":"+5 szybkości; Żelazna Warta +1.","reward":[110,10,25,85,1],"faction":1,"bonus_stat":"speed","bonus_value":5,"objectives":[["enemy",0,3]]}]},
	{"title":"Zimowe korzenie Nyma","intro":"Nym słyszy w lodzie ostatnie drzewo przełęczy. Musi zdecydować, czy przywrócić jego pamięć, czy oczyścić drogę od stworzeń mrozu.","region":1,"level":4,"choices":[
		{"label":"Usłyszeć drzewo","goal":"Zbadaj Kamień północnego wiatru i Obóz zaginionej wyprawy.","consequence":"+5 szybkości; Węzeł Kartografów +1.","reward":[120,35,25,90,2],"faction":0,"bonus_stat":"speed","bonus_value":5,"objectives":[["poi",1,4],["poi",1,5]]},
		{"label":"Odeprzeć mróz","goal":"Pokonaj Białą Wiedźmę.","consequence":"+5 ataku; Żelazna Warta +1.","reward":[155,20,30,110,2],"faction":1,"bonus_stat":"attack","bonus_value":5,"objectives":[["enemy",1,6]]}]},
	{"title":"Cień Rooka","intro":"Rook kiedyś handlował sekretami za przełęczą. Dawni wspólnicy zostawili ślad przy zamarzniętej szkatułce.","region":1,"level":4,"choices":[
		{"label":"Oddać księgę długów","goal":"Zbadaj Zamarznięty schowek.","consequence":"+5 szybkości; Węzeł Kartografów +1.","reward":[135,20,20,100,2],"faction":0,"bonus_stat":"speed","bonus_value":5,"objectives":[["poi",1,7]]},
		{"label":"Rozbić straż cieni","goal":"Pokonaj Kryształowego strażnika.","consequence":"+5 ataku; Żelazna Warta +1.","reward":[165,10,25,115,2],"faction":1,"bonus_stat":"attack","bonus_value":5,"objectives":[["enemy",1,5]]}]},
	{"title":"Ostatnia mikstura Iony","intro":"Iona odkrywa zapiski alchemików, którzy ratowali ludzi przed Pożogą. Nie chce powtórzyć ich błędów.","region":2,"level":6,"choices":[
		{"label":"Zachować receptury","goal":"Zbadaj Monolit złamanego przymierza i Spaloną kaplicę.","consequence":"+3 obrony; Węzeł Kartografów +1.","reward":[180,40,30,125,2],"faction":0,"bonus_stat":"defense","bonus_value":3,"objectives":[["poi",2,10],["poi",2,11]]},
		{"label":"Zniszczyć próby","goal":"Pokonaj Żarłocznego cienia.","consequence":"+6 ataku; Żelazna Warta +1.","reward":[220,15,40,145,2],"faction":1,"bonus_stat":"attack","bonus_value":6,"objectives":[["enemy",2,10]]}]},
	{"title":"Pieśń Fenna","intro":"Fenn szuka ostatniej zwrotki pieśni z dnia zdrady. W ruinach może ją zachować albo uczynić z niej pieśń zwycięstwa.","region":2,"level":6,"choices":[
		{"label":"Zachować głosy","goal":"Zbadaj Cmentarz popielnych i Skład ostatnich obrońców.","consequence":"+6 szybkości; Węzeł Kartografów +1.","reward":[185,45,25,130,2],"faction":0,"bonus_stat":"speed","bonus_value":6,"objectives":[["poi",2,8],["poi",2,9]]},
		{"label":"Zaśpiewać przeciw klątwie","goal":"Pokonaj Władcę Popiołu.","consequence":"+6 ataku; Żelazna Warta +1.","reward":[240,15,40,160,2],"faction":1,"bonus_stat":"attack","bonus_value":6,"objectives":[["enemy",2,11]]}]}
]

static func objective_id(objective:Array)->int:
	return int(Frontier.ids(int(objective[1]))[int(objective[2])]) if String(objective[0]).begins_with("frontier_") else int(objective[2])

static func contains_id(ids:Array,id:int)->bool:
	return ids.any(func(n):return int(n)==id)

# source is either a Campaign or its already type-validated saved data.
static func objective_met(source,objective:Array)->bool:
	var kind:String=objective[0];var id:int=objective_id(objective)
	match kind:
		"poi":return contains_id(source.get("discovered"),id)
		"enemy":return contains_id(source.get("defeated"),id)
		"resource":return contains_id(source.get("gathered"),id)
		"frontier_site":return contains_id(source.get("frontier_sites"),id)
		"frontier_enemy":return contains_id(source.get("frontier_defeated"),id)
		"frontier_cache":return contains_id(source.get("frontier_caches"),id)
		"gate":return Dungeon.enemy_ids(id).all(func(j):return contains_id(source.get("dungeon_defeated"),j))
	return false

static func objectives_met(source,objectives:Array)->bool:
	return objectives.all(func(objective):return objective_met(source,objective))

static func reputation(source,faction:int)->int:
	var total:int=0
	var choices:Array=source.get("late_act_choices");var claimed:Array=source.get("late_act_claimed")
	for i in ACTS.size():
		if claimed[i]>0 and choices[i]>=0 and ACTS[i].choices[int(choices[i])].faction==faction:total+=2
	choices=source.get("companion_choices");claimed=source.get("companion_claimed")
	for i in COMPANIONS.size():
		if claimed[i]>0 and choices[i]>=0 and COMPANIONS[i].choices[int(choices[i])].faction==faction:total+=1
	return total
