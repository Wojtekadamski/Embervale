extends RefCounted
## Prices, requirements and production time in seconds of active play.
const FACILITIES=[
	{"name":"Targowisko","gold":35,"wood":20,"stone":10,"effect":"Kupno i sprzedaż; wyższy poziom daje rabat.","art":3},
	{"name":"Warsztat run","gold":45,"wood":20,"stone":25,"effect":"Wytwarzanie przedmiotów; wyższy poziom skraca czas.","art":5},
	{"name":"Magazyn","gold":40,"wood":30,"stone":15,"effect":"Dodatkowe zasoby i miejsce w kolejce zleceń.","art":7}
]
# Exact input item IDs/counts, gold/wood/stone costs, output item or resource batch.
# Legendary boss rewards remain exclusive.
const ORDERS=[
	{"name":"Łuk łowcy","level":1,"region":0,"input":0,"count":1,"cost":[14,12,0],"item":1,"output":[0,0,0],"seconds":20},
	{"name":"Żelazny kirys","level":1,"region":0,"input":6,"count":1,"cost":[14,0,14],"item":7,"output":[0,0,0],"seconds":20},
	{"name":"Bursztynowy amulet","level":1,"region":0,"input":11,"count":1,"cost":[16,0,10],"item":12,"output":[0,0,0],"seconds":22},
	{"name":"Sztylet cienia","level":1,"region":0,"input":0,"count":1,"cost":[17,0,12],"item":3,"output":[0,0,0],"seconds":24},
	{"name":"Kolczuga Run","level":2,"region":1,"input":7,"count":1,"cost":[35,10,20],"item":8,"output":[0,0,0],"seconds":35},
	{"name":"Lodowa włócznia","level":2,"region":1,"input":1,"count":1,"cost":[42,18,18],"item":4,"output":[0,0,0],"seconds":35},
	{"name":"Księżycowy talizman","level":2,"region":1,"input":12,"count":1,"cost":[35,10,20],"item":13,"output":[0,0,0],"seconds":35},
	{"name":"Kostur Żaru","level":3,"region":2,"input":3,"count":1,"cost":[45,25,25],"item":2,"output":[0,0,0],"seconds":45},
	{"name":"Krwawy kamień","level":3,"region":2,"input":13,"count":1,"cost":[45,15,20],"item":14,"output":[0,0,0],"seconds":45},
	{"name":"Obróbka drewna","level":1,"region":0,"input":-1,"count":0,"cost":[8,0,4],"item":-1,"output":[0,18,0],"seconds":20},
	{"name":"Wydobycie kamienia","level":1,"region":0,"input":-1,"count":0,"cost":[10,5,0],"item":-1,"output":[0,0,18],"seconds":24}
]
const SHOP=[
	{"id":0,"price":34,"level":1},
	{"id":6,"price":34,"level":1},
	{"id":11,"price":34,"level":1},
	{"id":1,"price":68,"level":2},
	{"id":7,"price":75,"level":2},
	{"id":12,"price":68,"level":2},
	{"id":3,"price":75,"level":3}
]
const VILLAGERS=[
	{"name":"Kupiec Rowan","role":"Handel","pos":[2,4],"art":11,"desc":"Kupuję i sprzedaję wyposażenie oraz surowce."},
	{"name":"Runmistrz Kael","role":"Rzemiosło","pos":[4.5,2.4],"art":3,"desc":"Z wolnego wyposażenia i surowców wykuję lepsze."},
	{"name":"Strażniczka Isolde","role":"Zlecenia","pos":[4.2,6.5],"art":10,"desc":"Osada potrzebuje zapasów i bezpiecznych dróg."},
	{"name":"Zarządczyni Mara","role":"Pracownicy","pos":[1.4,3.1],"art":2,"desc":"Rozdzielam pracę i zbieram zlecenia mieszkańców."},
	{"name":"Zielarka Tessa","role":"Lazaret","pos":[5.8,7.3],"art":6,"desc":"Przygotowuję mikstury lecznicze na wyprawy."},
	{"name":"Wędrowiec Riven","role":"Karawany","pos":[7.6,3.8],"art":9,"desc":"Prowadzę karawany między krainami."},
	{"name":"Kowal Darian","role":"Kuźnia reliktów","pos":[7.4,6.2],"art":4,"desc":"Nasycam właściwości wolnych przedmiotów."}
]
const CONTRACTS=[
	{"name":"Odbudowa palisady","desc":"Dostarcz 20 drewna i 10 kamienia.","reward":[45,25],"cost":[0,20,10]},
	{"name":"Bezpieczny trakt","desc":"Pokonaj leśnego wilka i zbójców.","reward":[55,35],"cost":[0,0,0]},
	{"name":"Pierwsze zlecenie","desc":"Ukończ 1 zamówienie w warsztacie po przyjęciu.","reward":[45,30],"cost":[0,0,0]}
]
