extends RefCounted
## Two mutually exclusive mastery paths per class. Lower ranks may mix;
## their effects are data-driven and applied by the shared combat engine.
const LEVELS=[2,5,8]
const COSTS=[1,1,2]
const PATHS=[
	[
		{"name":"Nieugięty obrońca","icon":"shield","nodes":[["Żelazna postawa","+2 OBR",{"defense":2}],["Mur tarcz","Na froncie: −3 obraż. bezpośrednie",{"front_guard":3}],["Bastion drużyny","Tarcza +6, jeśli żyje tylny szereg",{"shield_rear":6}]]},
		{"name":"Mściciel","icon":"slash","nodes":[["Ciężki cios","+4 ATK",{"attack":4}],["Kontratak","Na froncie: odbija 5 obrażeń",{"front_thorns":5}],["Sąd stali","Wręcz na froncie: +10 obrażeń",{"front_damage":10}]]}
	],
	[
		{"name":"Snajper","icon":"arrow","nodes":[["Pewna ręka","+4 ATK",{"attack":4}],["Oko sokoła","+6 pkt proc. szansy na krytyk",{"crit":6}],["Daleki strzał","Dystans z tyłu: +10 obrażeń",{"rear_damage":10}]]},
		{"name":"Łowca znaków","icon":"root","nodes":[["Lekki krok","+5 SPD",{"speed":5}],["Oznaczenie","Przebicie: Podatność +3 przez 2 rundy",{"mark_on_skill":3}],["Dobić rannych","+12 obraż. przeciw krwawiącym",{"bleeding_damage":12}]]}
	],
	[
		{"name":"Świetlisty medyk","icon":"heal","nodes":[["Łaska życia","+18 maks. HP",{"hp":18}],["Uzdrawiające dłonie","Każde własne leczenie +5 HP",{"healing":5}],["Ostatnia iskra","Leczenie +12 przy celu poniżej 35% HP",{"emergency_heal":12}]]},
		{"name":"Kapłanka bojowa","icon":"light","nodes":[["Światło gniewu","+4 ATK",{"attack":4}],["Promień światła","Umiejętność klasowa +6 obrażeń",{"skill_damage":6}],["Święta osłona","Łaska nakłada drużynie tarczę 5",{"shield_on_skill":5}]]}
	],
	[
		{"name":"Piromanta","icon":"fire","nodes":[["Płomień wewnętrzny","+4 ATK",{"attack":4}],["Piekący żar","Podpalenie Pożogi +4 obraż./rundę",{"burn":4}],["Spalona zbroja","Podpalenie +6, gdy wróg podatny",{"burn_combo":6}]]},
		{"name":"Mag mrozu","icon":"ice","nodes":[["Zimny umysł","+5 SPD",{"speed":5}],["Szron","Pożoga spowalnia wroga o 8 przez 2 rundy",{"slow_on_skill":8}],["Roztrzaskanie","+10 obrażeń przeciw spowolnionym",{"slow_damage":10}]]}
	],
	[
		{"name":"Krwawe ostrze","icon":"bleed","nodes":[["Stalowe ciało","+18 maks. HP",{"hp":18}],["Rozrywanie","Rozdarcie: krwawienie +4 na rundę",{"bleed":4}],["Ostatni gniew","+12 obrażeń poniżej połowy HP",{"low_hp_damage":12}]]},
		{"name":"Żelazna furia","icon":"shield","nodes":[["Gruba skóra","+2 OBR",{"defense":2}],["Wytrzymałość","Na froncie: −3 obraż. bezpośrednie",{"front_guard":3}],["Ochrona berserka","Na froncie: odbija 8 obrażeń",{"front_thorns":8}]]}
	],
	[
		{"name":"Strażniczka przysięgi","icon":"shield","nodes":[["Poświęcenie","+2 OBR",{"defense":2}],["Święta tarcza","Tarcza Pieczęci +4",{"shield":4}],["Przymierze tarcz","Na froncie osłania inne fronty: −3 obraż.",{"ally_front_guard":3}]]},
		{"name":"Światło odkupienia","icon":"heal","nodes":[["Żywotność","+18 maks. HP",{"hp":18}],["Ukojenie","Każde własne leczenie +5 HP",{"healing":5}],["Podwójna łaska","Pieczęć: +8 HP wszystkim, gdy Mira żyje",{"heal_mira_combo":8}]]}
	],
	[
		{"name":"Druid odnowy","icon":"heal","nodes":[["Dąb życia","+18 maks. HP",{"hp":18}],["Ziołolecznictwo","Własne leczenie +5 HP",{"healing":5}],["Wieczna zieleń","Odnowa z Korzeni: +7 HP/rundę",{"renew":7}]]},
		{"name":"Władca cierni","icon":"root","nodes":[["Cierniowy cios","+4 ATK",{"attack":4}],["Pętające korzenie","Spowolnienie Korzeni +5",{"slow":5}],["Ciernie pod stopami","+10 obrażeń przeciw spowolnionym",{"slow_damage":10}]]}
	],
	[
		{"name":"Skrytobójca","icon":"shadow","nodes":[["Błyskawiczny krok","+5 SPD",{"speed":5}],["Precyzyjne ostrze","+6 pkt proc. szansy na krytyk",{"crit":6}],["Zabójcze otwarcie","Pierwszy atak w walce +14 obrażeń",{"first_damage":14}]]},
		{"name":"Infiltrator","icon":"shadow","nodes":[["Ostre ostrze","+4 ATK",{"attack":4}],["Przez szczelinę","Cios w cień omija wrogą straż",{"pierce_guard":1}],["Znak słabości","+10 obrażeń przeciw podatnym",{"vulnerable_damage":10}]]}
	],
	[
		{"name":"Toksykolog","icon":"poison","nodes":[["Skoncentrowany eliksir","+4 ATK",{"attack":4}],["Jad","Trucizna Kwasu +4 obraż./rundę",{"poison":4}],["Żrący płomień","Trucizna +6, gdy wróg płonie",{"poison_combo":6}]]},
		{"name":"Mistrz korozji","icon":"poison","nodes":[["Sprawne mieszanie","+5 SPD",{"speed":5}],["Rozpuszczalnik","Podatność z Kwasu +3",{"vulnerable":3}],["Łamacz pancerzy","Ataki ignorują do 6 pancerza podatnych",{"penetration":6}]]}
	],
	[
		{"name":"Bard wojenny","icon":"hymn","nodes":[["Pieśń ostrza","+4 ATK",{"attack":4}],["Głośniejszy hymn","Premia Hymnu +3 ATK",{"rally":3}],["Marsz zwycięstwa","Hymn: +3 ATK dodatkowo, gdy Fenn z tyłu",{"rear_rally":3}]]},
		{"name":"Pieśniarz ukojenia","icon":"heal","nodes":[["Silne serce","+18 maks. HP",{"hp":18}],["Kołysanka","Hymn nakłada Odnowę 5 HP przez 2 rundy",{"renew_on_skill":5}],["Pieśń ochronna","Hymn nakłada tarczę 5 przez 2 rundy",{"shield_on_skill":5}]]}
	]
]
static func bonus(ranks:Array,hero:int,key:String)->int:
	var sum:int=0
	for branch in 2:
		for k in int(ranks[hero*2+branch]):sum+=int(PATHS[hero][branch].nodes[k][2].get(key,0))
	return sum

static func invested(ranks:Array,hero:int)->int:
	var sum:int=0
	for branch in 2:
		for k in int(ranks[hero*2+branch]):sum+=COSTS[k]
	return sum
