extends RefCounted
## New settlement services remain optional; previous five core buildings and facilities stay intact.
const BUILDINGS=[
	{"name":"Dom osadników","desc":"+2 miejsca dla pracowników na poziom.","cost":[45,30,15],"pos":[1,2],"art":6,"service":"workers"},
	{"name":"Lazaret","desc":"Przygotuj mikstury na wyprawy do lochów.","cost":[40,20,20],"pos":[5,7],"art":2,"service":"infirmary"},
	{"name":"Karawanseraj","desc":"Wysyłaj kupców na szlaki handlowe.","cost":[50,25,20],"pos":[8,3],"art":3,"service":"caravan"},
	{"name":"Kuźnia reliktów","desc":"Nadawaj i wzmacniaj właściwości wolnych przedmiotów.","cost":[55,20,35],"pos":[7,7],"art":5,"service":"forge"}
]
const JOBS=[
	{"name":"Drwale","resource":"drewna","rate":2,"pos":[2.2,7.3],"art":4},
	{"name":"Górnicy","resource":"kamienia","rate":2,"pos":[6.7,1.8],"art":0},
	{"name":"Kupcy","resource":"złota","rate":1,"pos":[2.7,4.7],"art":9}
]
const ROUTES=[
	{"name":"Leśny szlak","level":1,"region":0,"cost":[18,0,0],"reward":[0,18,8],"seconds":40},
	{"name":"Kamienna przełęcz","level":1,"region":0,"cost":[12,10,0],"reward":[0,0,24],"seconds":55},
	{"name":"Targ Srebrnych Przełęczy","level":2,"region":1,"cost":[0,16,12],"reward":[43,0,0],"seconds":75},
	{"name":"Karawana Popielnych Ruin","level":3,"region":2,"cost":[25,5,5],"reward":[0,30,30],"seconds":90}
]
const CONTRACTS=[
	{"name":"Ręce do pracy","desc":"Przydziel co najmniej 2 pracowników.","cost":[0,0,0],"reward":[35,25]},
	{"name":"Zapasy dla wyprawy","desc":"Uwarz miksturę po przyjęciu zlecenia.","cost":[0,0,0],"reward":[35,30]},
	{"name":"Otwarte szlaki","desc":"Odbierz karawanę po przyjęciu zlecenia.","cost":[0,0,0],"reward":[45,35]},
	{"name":"Sztuka runiczna","desc":"Ulepsz właściwość po przyjęciu zlecenia.","cost":[0,0,0],"reward":[45,40]},
	{"name":"Rozbudowa murów","desc":"Dostarcz 30 drewna i 20 kamienia.","cost":[0,30,20],"reward":[75,45]},
	{"name":"Patrol osady","desc":"Pokonaj 2 oddziały pogranicza.","cost":[0,0,0],"reward":[50,45]}
]
const POTION_COST=[8,4,3]
