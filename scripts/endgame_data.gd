extends RefCounted
## Pure, local generation. A UTC calendar day always produces the same challenge.
const Kit=preload("res://scripts/gear_variants.gd")
const Loot=preload("res://scripts/loot_data.gd")
const BATTLE_DAILY=40000
const BATTLE_EXPEDITION=40001
const MAX_TIER=50
const MAX_NG=50
const MAX_DAY=2932896 # Last Unix day in year 9999, well within integer arithmetic.
const DAILY_NAMES=["Rada popiołu","Krąg zaćmienia","Bractwo topieli","Sfora cierni","Straż zimy","Sąd żaru"]
const ROLE_NAMES={"defender":"Strażnik","support":"Kapłan","assassin":"Zabójca","controller":"Tkacz klątw","brute":"Łupieżca","boss":"Mistrz próby"}
const PATTERNS={"defender":"guard","support":"heal","assassin":"flank","controller":"frost","brute":"cleave"}
const BOSS_PATTERNS=["cleave","blizzard","inferno","tide","inferno","blizzard"]
const ART={"defender":2,"support":2,"assassin":1,"controller":2,"brute":0,"boss":3}
const TROPHIES=[
	{"name":"Znamię odnowy","description":"Wygraj pierwszą próbę dnia.","key":"daily","count":1},
	{"name":"Wierny strażnik","description":"Wygraj 7 różnych prób dnia.","key":"daily","count":7},
	{"name":"W drodze po chwałę","description":"Ukończ 3. wyprawę.","key":"expedition","count":3},
	{"name":"Mistrz wyzwań","description":"Ukończ 10. wyprawę.","key":"expedition","count":10},
	{"name":"Korona legend","description":"Ukończ 50. wyprawę.","key":"expedition","count":50}
]

static func day_now()->int:
	return floori(Time.get_unix_time_from_system()/86400.0)

static func group(seed:int,tier:int,daily:bool)->Dictionary:
	# Bounded integer pseudo-randomness, not engine RNG or user data.
	var realm:int=posmod(seed*37+13,6)
	var formations:Array=[["defender","assassin","support"],["controller","brute","assassin"],["defender","controller","support"],["assassin","controller","brute","support"],["defender","assassin","controller","support"],["boss","controller","support"]]
	var formation:Array=formations[posmod(seed*11+seed/7,formations.size())].duplicate()
	if not daily:
		formation=formations[posmod(tier-1,formations.size())].duplicate()
		if tier%5==0:formation=["boss","defender","controller","support"]
		elif tier>=4 and formation.size()==3:formation.append("assassin")
	# Relative to the closing acts: first tier is deliberately below temple boss HP;
	# each tier adds HP/ATK while the player's rewards continue to build the party.
	var scale:float=1.0+(tier-1)*.07
	if daily:scale=1.0+posmod(seed,4)*.06
	var foes:Array=[]
	for j in formation.size():
		var role:String=formation[j]
		var hp:int={"defender":1560,"support":1090,"assassin":1170,"controller":1260,"brute":1440,"boss":2740}[role]
		var atk:int={"defender":124,"support":116,"assassin":156,"controller":131,"brute":151,"boss":184}[role]
		var armor:int={"defender":22,"support":8,"assassin":10,"controller":12,"brute":15,"boss":20}[role]
		var pattern:String=BOSS_PATTERNS[realm] if role=="boss" else PATTERNS[role]
		foes.append({"name":ROLE_NAMES[role]+" • "+DAILY_NAMES[realm],"role":role,"hp":roundi(hp*scale),"atk":roundi(atk*scale),"armor":armor+floori(tier/5.0),"pattern":pattern,"art":mini(realm,3)*4+ART[role]})
	var loot:int=[9,10,13,14,15][posmod(seed,5)]
	var reward:Array=[260,75,60,420,1] if daily else [180+tier*35,50+tier*7,40+tier*6,300+tier*55,1+(1 if tier%5==0 else 0)]
	var title:String="Próba dnia • "+DAILY_NAMES[realm] if daily else "Wyprawa %d • %s"%[tier,DAILY_NAMES[realm]]
	return {"name":title,"pos":[4,4],"foes":foes,"tier":2 if formation.has("boss") else 1,"realm":realm,"gold":reward[0],"xp":reward[3],"loot":loot,"reward":reward,"loot_roll":Kit.roll(loot,seed*109+43)}
