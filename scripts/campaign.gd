extends RefCounted
## Pure simulation; UI and persistence are deliberately separate.
const VERSION = 1
const HEROES = [
	{"name":"Alden", "role":"Strażnik", "hp":156, "atk":17, "def":7,"cost":0,"color":"c49567","skill":"Tarcza — osłania drużynę"},
	{"name":"Liora", "role":"Łuczniczka", "hp":98, "atk":25, "def":2,"cost":0,"color":"71b58d","skill":"Strzał — trafienie krytyczne"},
	{"name":"Mira", "role":"Uzdrowicielka", "hp":90, "atk":12, "def":2,"cost":0,"color":"b0d9ce","skill":"Uzdrowienie — przywraca HP"},
	{"name":"Vey", "role":"Mag", "hp":86, "atk":32, "def":2,"cost":55,"color":"ad9bdd","skill":"Żar — obrażenia obszarowe"},
	{"name":"Bram", "role":"Berserker", "hp":124, "atk":27, "def":4,"cost":75,"color":"ec936a","skill":"Gniew — mocniejsze ciosy przy niskim HP"},
	{"name":"Sera", "role":"Paladynka", "hp":145, "atk":20, "def":6,"cost":90,"color":"f0cc76","skill":"Aegis — leczenie i osłona"}
]
const BUILDINGS = [
	{"name":"Twierdza","gold":55,"wood":35,"stone":20,"effect":"Odblokowuje dalszy rozwój"},
	{"name":"Tartak","gold":30,"wood":15,"stone":10,"effect":"+ drewno podczas gry"},
	{"name":"Kopalnia","gold":35,"wood":18,"stone":12,"effect":"+ kamień podczas gry"},
	{"name":"Kuźnia","gold":40,"wood":20,"stone":20,"effect":"+ 3 ataku za poziom"},
	{"name":"Karczma","gold":40,"wood":25,"stone":15,"effect":"Tańsze rekrutacje"}
]
const ENEMIES = [
	{"name":"Leśny wilk","pos":[9,7],"hp":125,"atk":20,"gold":25,"xp":25,"radius":0.95,"color":"849fba"},
	{"name":"Zbójcy","pos":[14,9],"hp":195,"atk":31,"gold":40,"xp":40,"radius":1.0,"color":"ba8560"},
	{"name":"Kamienny golem","pos":[16,17],"hp":310,"atk":39,"gold":65,"xp":65,"radius":1.2,"color":"a59b8c"},
	{"name":"Strażnik Otchłani","pos":[22,17],"hp":650,"atk":52,"gold":150,"xp":150,"radius":1.4,"color":"bf84c8"}
]
const RESOURCES = [
	{"pos":[5,8],"type":"wood","amount":18}, {"pos":[8,12],"type":"wood","amount":20},
	{"pos":[11,4],"type":"stone","amount":16}, {"pos":[16,6],"type":"stone","amount":20},
	{"pos":[12,15],"type":"gold","amount":30}, {"pos":[17,12],"type":"wood","amount":25},
	{"pos":[20,9],"type":"gold","amount":45}, {"pos":[20,21],"type":"stone","amount":30}
]
var gold:int = 65
var wood:int = 25
var stone:int = 15
var level:int = 1
var xp:int = 0
var building_levels:Array = [1,1,1,1,1]
var party:Array = [0,1,2]
var gear:Array = [0,0,0,0,0,0]
var defeated:Array = []
var gathered:Array = []
var position:Vector2 = Vector2(4,4)
var hp:Array = []
var quest:int = 0
var production:float = 0.0
var battle:int = -1
var enemy_hp:int = 0
var turn:int = 0
var result:String = ""

func _init():
	heal()

func max_hp(i:int)->int:
	return int(HEROES[i].hp) + (level-1)*12 + int(gear[i])*7

func attack(i:int)->int:
	return int(HEROES[i].atk)+(level-1)*3+(int(building_levels[3])-1)*3+int(gear[i])*5

func heal():
	hp=[]
	for i in HEROES.size():
		hp.append(max_hp(i))

func recruit(i:int)->bool:
	if i<0 or i>=HEROES.size() or party.has(i) or party.size()>=6:
		return false
	var cost:int = maxi(15, int(HEROES[i].cost)-(int(building_levels[4])-1)*10)
	if gold<cost or battle>=0:
		return false
	gold-=cost
	party.append(i)
	hp[i]=max_hp(i)
	return true

func equip(i:int)->bool:
	if not party.has(i) or battle>=0 or gear[i]>=5:
		return false
	var cost:int=20+int(gear[i])*20
	if gold<cost or stone<5:
		return false
	gold-=cost
	stone-=5
	gear[i]+=1
	hp[i]=mini(max_hp(i),int(hp[i])+7)
	return true

func cost(i:int)->Array:
	var lv:int=building_levels[i]
	return [int(BUILDINGS[i].gold)*lv,int(BUILDINGS[i].wood)*lv,int(BUILDINGS[i].stone)*lv]

func upgrade(i:int)->bool:
	if i<0 or i>=BUILDINGS.size() or battle>=0 or building_levels[i]>=5:
		return false
	if i!=0 and building_levels[i]>=building_levels[0]+1:
		return false
	var c:Array=cost(i)
	if gold<c[0] or wood<c[1] or stone<c[2]:
		return false
	gold-=c[0]
	wood-=c[1]
	stone-=c[2]
	building_levels[i]+=1
	return true

func produce(dt:float):
	if battle>=0:
		return
	production+=dt
	while production>=20:
		production-=20
		wood+=int(building_levels[1])*3
		stone+=int(building_levels[2])*2
		gold+=int(building_levels[0])*2

func gather(i:int)->bool:
	if i<0 or i>=RESOURCES.size() or gathered.has(i) or battle>=0:
		return false
	var r:Dictionary=RESOURCES[i]
	if position.distance_to(point(r.pos))>1.3:
		return false
	match r.type:
		"wood": wood+=r.amount
		"stone": stone+=r.amount
		"gold": gold+=r.amount
	gathered.append(i)
	advance_quest()
	return true

static func point(p:Array)->Vector2:
	return Vector2(float(p[0]),float(p[1]))

func begin(i:int)->bool:
	if i<0 or i>=ENEMIES.size() or defeated.has(i) or battle>=0:
		return false
	if position.distance_to(point(ENEMIES[i].pos))>float(ENEMIES[i].radius)+0.4:
		return false
	battle=i
	enemy_hp=ENEMIES[i].hp
	turn=0
	result="Do boju!"
	return true

func fight_round()->String:
	if battle<0:
		return ""
	turn+=1
	var damage:int=0
	var alive:Array=[]
	for i in party:
		if hp[i]<=0:
			continue
		alive.append(i)
		var d:int=attack(i)
		if i==1 and turn%3==0: d*=2
		if i==3 and turn%3==0: d+=18
		if i==4 and hp[i]<max_hp(i)/2: d+=15
		damage+=d
	if alive.is_empty():
		return lose()
	enemy_hp=maxi(0,enemy_hp-damage)
	if enemy_hp==0:
		var e:Dictionary=ENEMIES[battle]
		defeated.append(battle)
		gold+=int(e.gold)
		xp+=int(e.xp)
		battle=-1
		while xp>=level*45:
			xp-=level*45
			level+=1
		heal()
		advance_quest()
		result="Zwycięstwo! +%d złota, +%d EXP"%[e.gold,e.xp]
		return result
	var target:int=alive[0]
	var hit:int=maxi(1,int(ENEMIES[battle].atk)-int(HEROES[target].def))
	if alive.has(0) and turn%3==0: hit=roundi(hit*0.55)
	if battle==3 and turn%3==0:
		for i in alive: hp[i]=maxi(0,int(hp[i])-maxi(1,hit/2))
	else:
		hp[target]=maxi(0,int(hp[target])-hit)
	if alive.has(2) and hp[2]>0 and turn%2==0:
		for i in alive:
			if hp[i]>0 and hp[i]<max_hp(i):
				hp[i]=mini(max_hp(i),int(hp[i])+18)
				break
	if alive.has(5) and hp[5]>0 and turn%3==0:
		for i in alive:
			if hp[i]>0: hp[i]=mini(max_hp(i),int(hp[i])+8)
	if party.all(func(i): return hp[i]<=0):
		return lose()
	result="Runda %d · zadano %d obrażeń"%[turn,damage]
	return result

func lose()->String:
	battle=-1
	position=Vector2(4,4)
	heal()
	result="Odwrót do osady — spróbuj ulepszyć drużynę."
	return result

func advance_quest():
	if quest==0 and gathered.size()>=2:
		quest=1
		gold+=25
	if quest==1 and defeated.has(0):
		quest=2
		wood+=20
		stone+=15
	if quest==2 and defeated.has(3):
		quest=3
		gold+=100

func snapshot()->Dictionary:
	return {"version":VERSION,"gold":gold,"wood":wood,"stone":stone,"level":level,"xp":xp,"building_levels":building_levels.duplicate(),"party":party.duplicate(),"gear":gear.duplicate(),"defeated":defeated.duplicate(),"gathered":gathered.duplicate(),"pos":[position.x,position.y],"quest":quest}

func restore(data:Dictionary)->bool:
	if data.get("version")!=VERSION:
		return false
	for key in ["gold","wood","stone","level","xp","quest"]:
		if not data.has(key) or not (typeof(data[key]) in [TYPE_INT,TYPE_FLOAT]) or data[key]<0 or data[key]>1000000:
			return false
	for key in ["building_levels","gear","party","defeated","gathered","pos"]:
		if not data.get(key) is Array:
			return false
	if data.building_levels.size()!=5 or data.gear.size()!=6 or data.pos.size()!=2 or data.party.is_empty() or data.party.size()>6: return false
	for item in data.pos:
		if not typeof(item) in [TYPE_FLOAT,TYPE_INT] or item<0 or item>24: return false
	for i in data.building_levels:
		if not typeof(i) in [TYPE_FLOAT,TYPE_INT] or i<1 or i>5 or i!=int(i): return false
	for i in data.gear:
		if not typeof(i) in [TYPE_FLOAT,TYPE_INT] or i<0 or i>5 or i!=int(i): return false
	for key_limit in [["party",6],["defeated",ENEMIES.size()],["gathered",RESOURCES.size()]]:
		var seen:Array=[]
		for i in data[key_limit[0]]:
			if not typeof(i) in [TYPE_FLOAT,TYPE_INT] or i<0 or i>=key_limit[1] or i!=int(i) or seen.has(i): return false
			seen.append(i)
	if data.level<1 or data.quest>3: return false
	gold=int(data.gold)
	wood=int(data.wood)
	stone=int(data.stone)
	level=int(data.level)
	xp=int(data.xp)
	quest=int(data.quest)
	building_levels=data.building_levels.map(func(n): return int(n))
	gear=data.gear.map(func(n): return int(n))
	party=data.party.map(func(n): return int(n))
	defeated=data.defeated.map(func(n): return int(n))
	gathered=data.gathered.map(func(n): return int(n))
	position=point(data.pos)
	battle=-1
	heal()
	return true
