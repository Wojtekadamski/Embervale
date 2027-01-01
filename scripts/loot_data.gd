extends RefCounted
const SLOTS=["Broń","Pancerz","Amulet"]
const RARITIES=["Pospolity","Rzadki","Epicki","Legendarny"]
const COLORS=["b7b3a5","87b7df","b995dc","e8b969"]
# Slot 0 weapon / 1 armor / 2 charm. Effects are consumed by campaign combat.
const ITEMS=[
	{"name":"Żelazny miecz","slot":0,"rarity":0,"atk":5,"hp":0,"def":1,"effect":"first","power":5,"desc":"Pierwszy cios +5","value":12},
	{"name":"Łuk łowcy","slot":0,"rarity":1,"atk":8,"hp":0,"def":0,"effect":"crit","power":9,"desc":"Co 3 rundę +9 obrażeń","value":25},
	{"name":"Kostur Żaru","slot":0,"rarity":2,"atk":13,"hp":0,"def":0,"effect":"burn","power":14,"desc":"Co 3 rundę dodatkowy żar +14","value":48},
	{"name":"Sztylet cienia","slot":0,"rarity":1,"atk":8,"hp":0,"def":0,"effect":"first","power":18,"desc":"Pierwszy cios +18","value":28},
	{"name":"Lodowa włócznia","slot":0,"rarity":2,"atk":15,"hp":0,"def":2,"effect":"frost","power":8,"desc":"Co 3 rundę mróz osłabia cios wroga","value":55},
	{"name":"Ostrze Władcy Popiołu","slot":0,"rarity":3,"atk":24,"hp":15,"def":2,"effect":"leech","power":8,"desc":"Każdy atak przywraca do 8 HP","value":110},
	{"name":"Płaszcz podróżnika","slot":1,"rarity":0,"atk":0,"hp":22,"def":2,"effect":"regen","power":2,"desc":"+2 HP po rundzie","value":12},
	{"name":"Żelazny kirys","slot":1,"rarity":1,"atk":0,"hp":32,"def":6,"effect":"ward","power":3,"desc":"Osłona: -3 otrzymanych obrażeń","value":28},
	{"name":"Kolczuga Run","slot":1,"rarity":2,"atk":3,"hp":40,"def":8,"effect":"thorns","power":8,"desc":"Odbija 8 obrażeń przy trafieniu","value":50},
	{"name":"Pancerz Króla Zimy","slot":1,"rarity":3,"atk":0,"hp":65,"def":12,"effect":"ward","power":7,"desc":"Osłona: -7 otrzymanych obrażeń","value":105},
	{"name":"Płyty Popiołu","slot":1,"rarity":3,"atk":6,"hp":70,"def":12,"effect":"thorns","power":15,"desc":"Odbija 15 obrażeń przy trafieniu","value":115},
	{"name":"Ziołowy talizman","slot":2,"rarity":0,"atk":0,"hp":14,"def":0,"effect":"regen","power":3,"desc":"+3 HP po rundzie","value":12},
	{"name":"Bursztynowy amulet","slot":2,"rarity":1,"atk":5,"hp":12,"def":0,"effect":"healing","power":5,"desc":"+5 do umiejętności leczenia","value":25},
	{"name":"Księżycowy talizman","slot":2,"rarity":2,"atk":6,"hp":24,"def":3,"effect":"frost","power":5,"desc":"Co 3 rundę osłabia cios wroga","value":48},
	{"name":"Krwawy kamień","slot":2,"rarity":2,"atk":8,"hp":12,"def":0,"effect":"leech","power":5,"desc":"Każdy atak przywraca do 5 HP","value":52},
	{"name":"Relikwia Słońca","slot":2,"rarity":3,"atk":12,"hp":35,"def":4,"effect":"healing","power":12,"desc":"+12 do umiejętności leczenia","value":110}
]
const WORLD_DROPS=[0,6,7,8,1,13,4,9,3,14,10,5,12,8,13,15]
