extends RefCounted
const Loot=preload("res://scripts/loot_data.gd")
## Variant 0 is the original unrolled item; codes 1..24 encode trait and tier.
## Identical rolls stack, distinct rolls retain their own quantities and equipment references.
const TRAITS=["atk","hp","def","speed","crit_chance","regen"]
const TRAIT_NAMES=["Siła","Witalność","Pancerz","Szybkość","Precyzja","Regeneracja"]
const VALUES=[[2,3,4,5],[8,12,16,20],[1,2,3,4],[3,4,5,6],[2,3,4,5],[1,2,3,4]]
const LABELS=["ATK","HP","OBR","SPD","% kryt.","HP/rundę"]
const VARIANTS=1+24
const SETS=[
	{"name":"Łowca szlaku","ids":[1,6,11],"two":{"speed":4},"three":{"crit_chance":5},"desc2":"+4 SPD","desc3":"+5 pkt proc. krytyka"},
	{"name":"Strażnik Run","ids":[0,8,12],"two":{"def":2},"three":{"thorns":6},"desc2":"+2 OBR","desc3":"+6 odbitych obrażeń"},
	{"name":"Korona Zimy","ids":[4,9,13],"two":{"hp":18},"three":{"frost":6},"desc2":"+18 HP","desc3":"+6 osłabienia co 3 rundy"},
	{"name":"Dziedzictwo Popiołu","ids":[5,10,14],"two":{"atk":5},"three":{"leech":5},"desc2":"+5 ATK","desc3":"+5 wysysania HP na atak"},
	{"name":"Światło Słońca","ids":[2,7,15],"two":{"healing":4},"three":{"ward":5},"desc2":"+4 leczenia","desc3":"−5 otrzymanych obrażeń"}
]
const LEGENDARY={
	5:"Pożeracz dusz: specjalny cios +12 obrażeń przy HP poniżej połowy.",
	9:"Lodowy pancerz: pierwszy bezpośredni cios/rundę −6 obraż. i spowolnienie wroga 8/2 rundy.",
	10:"Żar odwetowy: pierwsze bezpośrednie trafienie/rundę podpala napastnika (5/2 rundy).",
	15:"Promień życia: wybór zdolności klasowej leczy najsłabszego żywego sojusznika o 8 HP."
}
static func grade(code:int)->int:return (code-1)%4+1 if code>0 else 0
static func trait_index(code:int)->int:return floori((code-1)/4.0) if code>0 else -1
static func valid(id:int,code:int)->bool:
	return id>=0 and id<Loot.ITEMS.size() and code>=0 and code<VARIANTS and grade(code)<=int(Loot.ITEMS[id].rarity)+1
static func roll(id:int,entropy:int)->int:
	var kind:int=posmod(entropy,TRAITS.size())
	var rank:int=1+posmod(floori(entropy/float(TRAITS.size())),int(Loot.ITEMS[id].rarity)+1)
	return 1+kind*4+rank-1
static func amount(code:int)->int:return VALUES[trait_index(code)][grade(code)-1] if code>0 and code<VARIANTS else 0
static func bonus(code:int,key:String)->int:
	return amount(code) if code>0 and code<VARIANTS and TRAITS[trait_index(code)]==key else 0
static func label(code:int)->String:
	return "Standardowy" if code==0 else TRAIT_NAMES[trait_index(code)]+" "+["","I","II","III","IV"][grade(code)] + " • +"+str(amount(code))+" "+LABELS[trait_index(code)]
static func value(id:int,code:int)->int:return int(Loot.ITEMS[id].value)+grade(code)*3
static func empty_counts()->Array:
	var result:Array=[]
	for id in Loot.ITEMS.size():
		var row:Array=[];row.resize(VARIANTS-1);row.fill(0);result.append(row)
	return result
static func set_id(item:int)->int:
	for i in SETS.size():
		if SETS[i].ids.has(item):return i
	return -1
static func set_count(equipment:Array,hero:int,id:int)->int:
	var count:int=0
	for slot in 3:
		if SETS[id].ids.has(equipment[hero*3+slot]):count+=1
	return count
static func set_bonus(equipment:Array,hero:int,key:String)->int:
	var total:int=0
	for id in SETS.size():
		var count:int=set_count(equipment,hero,id)
		if count>=2:total+=int(SETS[id].two.get(key,0))
		if count>=3:total+=int(SETS[id].three.get(key,0))
	return total
static func stat(equipment:Array,rolls:Array,hero:int,key:String)->int:
	var total:int=set_bonus(equipment,hero,key)
	for slot in 3:
		var index:int=hero*3+slot
		var id:int=equipment[index]
		if id>=0:total+=int(Loot.ITEMS[id].get(key,0))+bonus(rolls[index],key)
	return total
static func effect(equipment:Array,rolls:Array,hero:int,key:String)->int:
	var total:int=set_bonus(equipment,hero,key)
	for slot in 3:
		var index:int=hero*3+slot
		var id:int=equipment[index]
		if id>=0:
			if Loot.ITEMS[id].effect==key:total+=int(Loot.ITEMS[id].power)
			total+=bonus(rolls[index],key)
	return total
