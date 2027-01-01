extends RefCounted
## Player actions, not real time, recharge specials. Enemy responds after a bounded number of actions.
const DIFFICULTIES=[
	{"name":"Fabularny","hp":0.83,"atk":0.76,"reward":0.90,"speed":0,"desc":"Więcej czasu na naukę; słabsi wrogowie."},
	{"name":"Normalny","hp":1.0,"atk":1.0,"reward":1.0,"speed":0,"desc":"Standardowe starcia i pełne nagrody."},
	{"name":"Trudny","hp":1.32,"atk":1.24,"reward":1.12,"speed":1,"desc":"Większa wytrzymałość i szybsza odpowiedź wroga."},
	{"name":"Koszmar","hp":1.65,"atk":1.48,"reward":1.24,"speed":2,"desc":"Mocne ciosy, znacznie częstsze kontrataki."}
]
const WEAPON_SKILLS={
	1:{"name":"Salwa łowcy","desc":"Dodatkowe obrażenia: 75% ATK.","cd":4,"color":"a7da92"},
	2:{"name":"Krąg płomieni","desc":"Dodatkowy żar i podpalenie na 3 rundy.","cd":5,"color":"ffa363"},
	3:{"name":"Cięcie w mroku","desc":"Dodatkowe przebicie i podatność na 2 rundy.","cd":4,"color":"b3b2ec"},
	4:{"name":"Lodowe więzy","desc":"Osłabienie ciosów na 2 rundy i dodatkowy atak.","cd":5,"color":"a0ddf2"},
	5:{"name":"Pożeracz dusz","desc":"Cios i leczenie; +12 obraż. poniżej połowy HP.","cd":5,"color":"e8b969"}
}

const ATTRIBUTES=[
	{"name":"Siła","short":"STR","desc":"+2 ATK dla wojowników; +1 ATK dla innych."},
	{"name":"Zręczność","short":"DEX","desc":"+3 SPD; +2 ATK łucznika/łotra; co 2 punkty +1 OBR."},
	{"name":"Kondycja","short":"CON","desc":"+12 maks. HP i bieżącego zdrowia."},
	{"name":"Inteligencja","short":"INT","desc":"+2 ATK magów, +2 obr. zdolności specjalnej."},
	{"name":"Mądrość","short":"WIS","desc":"+3 do leczenia i +1 do tarczy klasowej."},
	{"name":"Szczęście","short":"LCK","desc":"+3% szansy na krytyk (150% obrażeń)."}
]
