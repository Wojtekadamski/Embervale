extends RefCounted
## Pure simulation; the renderer never changes combat rules.
const VERSION = 19
const Endgame=preload("res://scripts/endgame_data.gd")
const Roles=preload("res://scripts/combat_roles.gd")
const Narrative=preload("res://scripts/narrative_data.gd")
const Village=preload("res://scripts/settlement_data.gd")
const Kit=preload("res://scripts/gear_variants.gd")
const Classes=preload("res://scripts/class_tree.gd")
const PARTY_CAP=4
const Frontier=preload("res://scripts/frontier_data.gd")
const Tactics=preload("res://scripts/tactics_data.gd")
const Chronicle=preload("res://scripts/chronicle_data.gd")
const Story=preload("res://scripts/story_data.gd")
const Economy=preload("res://scripts/economy_data.gd")
const Skills=preload("res://scripts/skill_data.gd")
const Loot=preload("res://scripts/loot_data.gd")
const Dungeon=preload("res://scripts/dungeon_data.gd")
const HEROES = [
	{"name":"Alden","role":"Strażnik","hp":156,"atk":17,"def":7,"cost":0,"color":"c49567","skill":"Tarcza — osłania drużynę","talent":"Bastion","passive":"Silniejsza tarcza","region":0},
	{"name":"Liora","role":"Łuczniczka","hp":98,"atk":25,"def":2,"cost":0,"color":"71b58d","skill":"Strzał — trafienie krytyczne","talent":"Celność","passive":"Mocniejszy krytyk","region":0},
	{"name":"Mira","role":"Uzdrowicielka","hp":90,"atk":12,"def":2,"cost":0,"color":"b0d9ce","skill":"Uzdrowienie — przywraca HP","talent":"Łaska","passive":"Większe leczenie","region":0},
	{"name":"Vey","role":"Mag","hp":86,"atk":32,"def":2,"cost":55,"color":"ad9bdd","skill":"Żar — dodatkowe obrażenia","talent":"Płomień","passive":"Silniejszy Żar","region":0},
	{"name":"Bram","role":"Berserker","hp":124,"atk":27,"def":4,"cost":75,"color":"ec936a","skill":"Gniew — mocniejsze ciosy przy niskim HP","talent":"Furia","passive":"Większy bonus Gniewu","region":0},
	{"name":"Sera","role":"Paladynka","hp":145,"atk":20,"def":6,"cost":90,"color":"f0cc76","skill":"Aegis — leczenie całej drużyny","talent":"Światło","passive":"Silniejsze Aegis","region":0},
	{"name":"Nym","role":"Druid","hp":112,"atk":18,"def":3,"cost":130,"color":"87bc7b","skill":"Odnowa — leczy najsłabszego sojusznika","talent":"Korzenie","passive":"Większa Odnowa","region":1},
	{"name":"Rook","role":"Łotrzyk","hp":91,"atk":35,"def":3,"cost":145,"color":"759ca9","skill":"Zasadzka — potężny pierwszy atak","talent":"Cień","passive":"Silniejsza Zasadzka","region":1},
	{"name":"Iona","role":"Alchemiczka","hp":102,"atk":28,"def":3,"cost":185,"color":"deaa68","skill":"Kwas — osłabia pancerz wroga","talent":"Destylacja","passive":"Silniejsza korozja","region":2},
	{"name":"Fenn","role":"Bard","hp":105,"atk":15,"def":3,"cost":180,"color":"b9a2c6","skill":"Hymn — wzmacnia ataki całej drużyny","talent":"Harmonia","passive":"Silniejszy Hymn","region":2}
]
const BUILDINGS = [
	{"name":"Twierdza","gold":55,"wood":35,"stone":20,"effect":"Odblokowuje dalszy rozwój"},
	{"name":"Tartak","gold":30,"wood":15,"stone":10,"effect":"+ drewno podczas gry"},
	{"name":"Kopalnia","gold":35,"wood":18,"stone":12,"effect":"+ kamień podczas gry"},
	{"name":"Kuźnia","gold":40,"wood":20,"stone":20,"effect":"+ 3 ataku za poziom"},
	{"name":"Karczma","gold":40,"wood":25,"stone":15,"effect":"Tańsze rekrutacje"}
]
const REGIONS=[
	{"name":"Dolina Żaru","subtitle":"Zielone lasy i pierwsza osada","npc":"Starsza Elara","task":"Pomoc dla osady","desc":"Zbierz cztery złoża w Dolinie Żaru.","resource_count":4,"reward":65},
	{"name":"Srebrne Przełęcze","subtitle":"Śnieg, kryształ i lodowa forteca","npc":"Kapitan Orin","task":"Zaginiony patrol","desc":"Pokonaj dwa pierwsze wrogie oddziały.","resource_count":0,"reward":120},
	{"name":"Popielne Ruiny","subtitle":"Spękane ziemie i serce pradawnej klątwy","npc":"Archiwistka Nyra","task":"Echa przeszłości","desc":"Zbierz trzy złoża i pokonaj dwa oddziały.","resource_count":3,"reward":200},
	{"name":"Zatopione Królestwo","subtitle":"Mokradła, zatopione ruiny i pradawna korona","npc":"Przewoźniczka Selene","task":"Ślady topielców","desc":"Zbierz trzy złoża i pokonaj dwie straże.","resource_count":3,"reward":260},
	{"name":"Miedziane Pustkowia","subtitle":"Ciernie, rdzawy piach i kamienne rozpadliny","npc":"Kartograf Ivar","task":"Świątynia Cierni","desc":"Zbadaj Kamień Cierni i pokonaj straż świątyni."},
	{"name":"Krainy Zaćmienia","subtitle":"Czarne kryształy, zorza i gwiezdne ruiny","npc":"Astronomka Lyra","task":"Obserwatorium Nocy","desc":"Odkryj Kamień Zaćmienia i otwórz dolne piętro."}
]
const RESEARCH=[
	{"name":"Taktyka","effect":"+4 ataku całej drużynie / poziom","gold":70,"wood":25,"stone":20},
	{"name":"Gospodarka","effect":"+3 drewna, +2 kamienia i +2 złota / cykl","gold":65,"wood":30,"stone":25},
	{"name":"Medycyna","effect":"+10 HP wszystkim i +4 do leczenia / poziom","gold":80,"wood":25,"stone":25}
]
const ENEMIES = [
	{"name":"Leśny wilk","pos":[9,7],"hp":125,"atk":20,"gold":25,"xp":25,"radius":0.95,"color":"849fba","pattern":"normal","armor":0},
	{"name":"Zbójcy","pos":[14,9],"hp":195,"atk":31,"gold":40,"xp":40,"radius":1.0,"color":"ba8560","pattern":"normal","armor":2},
	{"name":"Kamienny golem","pos":[16,17],"hp":310,"atk":39,"gold":65,"xp":65,"radius":1.2,"color":"a59b8c","pattern":"guard","armor":5},
	{"name":"Strażnik Otchłani","pos":[22,17],"hp":650,"atk":52,"gold":150,"xp":150,"radius":1.4,"color":"bf84c8","pattern":"cleave","armor":4},
	{"name":"Lodowy ryś","pos":[9,5],"hp":430,"atk":47,"gold":75,"xp":85,"radius":1.0,"color":"b9e3eb","pattern":"frost","armor":4},
	{"name":"Kryształowy strażnik","pos":[14,11],"hp":560,"atk":59,"gold":95,"xp":105,"radius":1.1,"color":"70a5bb","pattern":"guard","armor":8},
	{"name":"Biała Wiedźma","pos":[17,18],"hp":610,"atk":62,"gold":110,"xp":135,"radius":1.1,"color":"c9c4ef","pattern":"frost","armor":5},
	{"name":"Król Zimy","pos":[22,17],"hp":1220,"atk":78,"gold":250,"xp":260,"radius":1.4,"color":"93cce5","pattern":"blizzard","armor":9},
	{"name":"Popielny ogar","pos":[8,8],"hp":700,"atk":75,"gold":130,"xp":155,"radius":0.95,"color":"d28267","pattern":"cleave","armor":6},
	{"name":"Rycerz Echa","pos":[14,7],"hp":930,"atk":90,"gold":170,"xp":185,"radius":1.0,"color":"a58c95","pattern":"guard","armor":12},
	{"name":"Żarłoczny cień","pos":[17,17],"hp":1080,"atk":95,"gold":200,"xp":230,"radius":1.2,"color":"aa719c","pattern":"drain","armor":8},
	{"name":"Władca Popiołu","pos":[22,20],"hp":2150,"atk":115,"gold":500,"xp":550,"radius":1.5,"color":"df7966","pattern":"inferno","armor":13},
	{"name":"Upiór Mokradeł","pos":[9,7],"hp":1450,"atk":110,"gold":200,"xp":220,"radius":1.0,"color":"79a995","pattern":"drain","armor":9},
	{"name":"Rycerz Topieli","pos":[14,9],"hp":1700,"atk":120,"gold":240,"xp":260,"radius":1.1,"color":"82a695","pattern":"guard","armor":15},
	{"name":"Kapłanka Utonionych","pos":[17,15],"hp":1950,"atk":130,"gold":280,"xp":310,"radius":1.2,"color":"a2b9bc","pattern":"frost","armor":11},
	{"name":"Królowa Topielisk","pos":[22,19],"hp":3500,"atk":148,"gold":650,"xp":700,"radius":1.5,"color":"b0c6b0","pattern":"tide","armor":17}
]
const RESOURCES = [
	{"pos":[5,8],"type":"wood","amount":18}, {"pos":[8,12],"type":"wood","amount":20},
	{"pos":[11,4],"type":"stone","amount":16}, {"pos":[16,6],"type":"stone","amount":20},
	{"pos":[12,15],"type":"gold","amount":30}, {"pos":[17,12],"type":"wood","amount":25},
	{"pos":[20,9],"type":"gold","amount":45}, {"pos":[20,21],"type":"stone","amount":30},
	{"pos":[5,7],"type":"stone","amount":30},{"pos":[7,11],"type":"wood","amount":32},
	{"pos":[11,4],"type":"gold","amount":50},{"pos":[14,5],"type":"stone","amount":38},
	{"pos":[12,15],"type":"wood","amount":35},{"pos":[17,12],"type":"gold","amount":65},
	{"pos":[20,8],"type":"stone","amount":55},{"pos":[20,22],"type":"gold","amount":90},
	{"pos":[5,7],"type":"gold","amount":80},{"pos":[7,11],"type":"wood","amount":50},
	{"pos":[11,4],"type":"stone","amount":55},{"pos":[16,5],"type":"gold","amount":100},
	{"pos":[12,15],"type":"wood","amount":65},{"pos":[17,12],"type":"stone","amount":75},
	{"pos":[20,9],"type":"gold","amount":130},{"pos":[20,22],"type":"stone","amount":90},
	{"pos":[5,7],"type":"wood","amount":80},{"pos":[7,11],"type":"gold","amount":100},
	{"pos":[11,4],"type":"stone","amount":80},{"pos":[16,5],"type":"wood","amount":100},
	{"pos":[12,15],"type":"gold","amount":130},{"pos":[17,12],"type":"stone","amount":110},
	{"pos":[20,8],"type":"gold","amount":180},{"pos":[20,22],"type":"wood","amount":120}
]
const DISCOVERIES=[
	{"name":"Kaplica ostatniej iskry","pos":[7,5],"art":2,"lore":"W niszy wciąż płonie świeca. Wyryte słowa opisują pierwszych strażników doliny.","reward":[15,0,0,15,1]},
	{"name":"Porzucony wóz","pos":[11,10],"art":3,"lore":"Kupcy uszli do warowni. W zamkniętym kufrze zostawili trochę zapasów.","reward":[25,15,8,0,0]},
	{"name":"Strażnica bez imienia","pos":[18,13],"art":1,"lore":"W ruinach wieży znajduje się starożytny rozkaz obrony Doliny Żaru.","reward":[20,0,20,25,0]},
	{"name":"Studnia pamięci","pos":[21,5],"art":11,"lore":"Woda jest gorzka, ale na dnie błyszczy miedziany medalion.","reward":[35,0,0,15,0]},
	{"name":"Kamień północnego wiatru","pos":[6,4],"art":5,"lore":"Runy pokryte szronem budzą wspomnienie dawnej potęgi Króla Zimy.","reward":[20,0,0,25,1]},
	{"name":"Obóz zaginionej wyprawy","pos":[10,10],"art":6,"lore":"Zostały tylko namioty, ślady stóp i skrzynie pełne żywności oraz drewna.","reward":[35,25,15,0,0]},
	{"name":"Brama srebrnych ruin","pos":[18,13],"art":0,"lore":"Kamienna arkada prowadziła niegdyś do podziemnego królestwa.","reward":[25,0,30,35,0]},
	{"name":"Zamarznięty schowek","pos":[21,6],"art":7,"lore":"Srebrne skrzynie leżały pod lodem. Ukryto w nich resztki królewskiego skarbca.","reward":[55,0,10,15,0]},
	{"name":"Cmentarz popielnych","pos":[6,4],"art":4,"lore":"Na nagrobkach widnieją nazwiska tych, którzy powstrzymali pierwszą pożogę.","reward":[25,0,0,35,1]},
	{"name":"Skład ostatnich obrońców","pos":[10,10],"art":7,"lore":"Pod osmalonym płótnem zachowały się materiały do odbudowy osady.","reward":[50,35,25,0,0]},
	{"name":"Monolit złamanego przymierza","pos":[18,13],"art":5,"lore":"Pęknięte runy zdradzają, kto pozwolił Władcy Popiołu przedostać się do królestwa.","reward":[40,0,20,45,1]},
	{"name":"Spalona kaplica","pos":[21,7],"art":0,"lore":"Wśród zwęglonych murów ukryto ostatnie relikty pradawnego zakonu.","reward":[65,10,25,35,0]},
	{"name":"Brama Utonionych","pos":[7,5],"art":4,"lore":"Odwrócone runy otwierają wrota do dawnego królestwa. Ślady Selene wciąż pozostają na mokrym kamieniu.","reward":[65,20,20,50,1]},
	{"name":"Kaplica milczących","pos":[11,11],"art":5,"lore":"Kapłani przysięgli chronić żywych. Ich imiona zostały wymazane, lecz świece nadal płoną pod wodą.","reward":[70,15,35,60,0]},
	{"name":"Łódź ostatniej przeprawy","pos":[18,12],"art":6,"lore":"W zbutwiałej łodzi odnajdujesz listy rodzin, których nigdy nie przewieziono na bezpieczny brzeg.","reward":[90,60,20,45,0]},
	{"name":"Obelisk koronacji","pos":[21,7],"art":7,"lore":"Napis odkrywa prawdę: królowa próbowała przywrócić umarłych poddanych, ale korona zatrzymała ich dusze.","reward":[100,10,30,70,1]}
]
const NPC_POS=Vector2(5,3)
var gold:int=65
var wood:int=25
var stone:int=15
var level:int=1
var xp:int=0
var building_levels:Array=[1,1,1,1,1]
var party:Array=[0,1,2]
var owned:Array=[0,1,2]
var gear:Array=[]
var talents:Array=[]
var tree_ranks:Array=[]
var vitality:Array=[]
var points:int=0
var research:Array=[0,0,0]
var defeated:Array=[]
var gathered:Array=[]
var discovered:Array=[]
var item_counts:Array=[]
var item_variants:Array=[]
var equipment:Array=[]
var equipment_rolls:Array=[]
var legendary_rounds:Array=[]
var last_loot:int=-1
var last_roll:int=0
var dungeon:int=-1
var world_return:Vector2=Vector2(4,4)
var dungeon_defeated:Array=[]
var dungeon_chests:Array=[]
var dungeon_traps:Array=[]
var rune_progress:Array=[0,0,0,0,0,0]
var position:Vector2=Vector2(4,4)
var hp:Array=[]
var quest:int=0
var sidequests:Array=[0,0,0,0]
var act_choices:Array=[-1,-1,-1,-1]
var act_claimed:Array=[0,0,0,0]

var tale_choices:Array=[-1,-1,-1,-1,-1,-1,-1,-1]

func tale_unlocked(i:int)->bool:
	return i>=0 and i<Chronicle.TALES.size() and (i%2==0 or tale_choices[i-1]>=0)

func tale_reward(i:int,choice:int)->Array:
	var reward:Array=Chronicle.TALES[i].choices[choice].reward.duplicate()
	if i%2==1 and tale_choices[i-1]>=0:
		var bonus:Array=Chronicle.TALES[i].bonus[tale_choices[i-1]]
		for j in 3:reward[j]+=bonus[j]
	return reward

func can_resolve_tale(i:int,choice:int)->bool:
	if not tale_unlocked(i) or choice<0 or choice>1 or battle>=0 or dungeon>=0 or tale_choices[i]>=0:return false
	var site:int=Chronicle.TALES[i].site
	return discovery_region(site)==region and discovered.has(site) and position.distance_to(point(DISCOVERIES[site].pos))<=1.5 and can_pay(Chronicle.TALES[i].choices[choice].cost)

func resolve_tale(i:int,choice:int)->bool:
	if not can_resolve_tale(i,choice):return false
	var reward:Array=tale_reward(i,choice)
	if not spend(Chronicle.TALES[i].choices[choice].cost):return false
	tale_choices[i]=choice
	gold=mini(1000000,gold+int(reward[0]))
	wood=mini(1000000,wood+int(reward[1]))
	stone=mini(1000000,stone+int(reward[2]))
	var before:int=level
	gain_xp(int(reward[3]))
	points=mini(1000000,points+int(reward[4]))
	if level>before:heal()
	return true

## New Acts V and VI. All four original act ids/fields remain stable.
var late_act_choices:Array=[-1,-1]
var late_act_claimed:Array=[0,0]
var companion_choices:Array=[-1,-1,-1,-1,-1,-1,-1,-1,-1,-1]
var companion_claimed:Array=[0,0,0,0,0,0,0,0,0,0]
var faction_reward_claimed:Array=[0,0]
var tracked_companion:int=-1
var tracked_faction:int=-1

## Endgame victories join the save's high-water marks; no separate claim can be repeated.
var daily_last_day:int=-1
var daily_wins:int=0
var expedition_best:int=0
var ng_plus_tier:int=0
var active_daily_day:int=-1
var active_expedition_tier:int=0

func endgame_unlocked()->bool:return late_act_claimed[1]>0
func ng_plus_available()->bool:return endgame_unlocked() and at_settlement() and ng_plus_tier<Endgame.MAX_NG
func endgame_daily_day()->int:return Endgame.day_now()
func endgame_active()->bool:return battle in [Endgame.BATTLE_DAILY,Endgame.BATTLE_EXPEDITION]
func endgame_kind()->String:return "daily" if battle==Endgame.BATTLE_DAILY else "expedition" if battle==Endgame.BATTLE_EXPEDITION else ""

func combat_difficulty()->int:return maxi(difficulty,1) if ng_plus_tier>0 else difficulty

func ng_plus_scale(realm:int)->float:
	if ng_plus_tier<=0:return 1.0
	# Old realms remain meaningful for returning heroes without overinflating
	# final bosses. Additional NG+ tiers apply a bounded linear escalation.
	return (1.0+float(5-clampi(realm,0,5))*.70)*(1.0+float(ng_plus_tier)*.12)

func endgame_reward(group:Dictionary)->Array:
	var reward:Array=group.reward.duplicate()
	var factor:float=Tactics.DIFFICULTIES[combat_difficulty()].reward
	for i in 4:reward[i]=roundi(reward[i]*factor)
	return reward

func endgame_info(group:Dictionary,available:bool,completed:bool)->Dictionary:
	return {"title":group.name,"description":"Pokonaj cały oddział w walce turowej. Nagroda zostanie przyznana automatycznie po zwycięstwie.","group":group,"reward":endgame_reward(group),"available":available,"completed":completed,"loot":group.loot,"loot_name":Loot.ITEMS[group.loot].name,"loot_roll":group.loot_roll}

func daily_info(day:int=-1)->Dictionary:
	if day==-1:day=endgame_daily_day()
	var group:Dictionary=Endgame.group(clampi(day,0,Endgame.MAX_DAY),1,true)
	var completed:bool=day<=daily_last_day
	var available:bool=endgame_unlocked() and at_settlement() and initiative_mode and day>=0 and day<=Endgame.MAX_DAY and not completed and daily_wins<1000000 and can_narrative_reward(endgame_reward(group)) and item_counts[group.loot]<999
	var info:Dictionary=endgame_info(group,available,completed)
	info.day=day
	info.date=Time.get_date_string_from_unix_time(clampi(day,0,Endgame.MAX_DAY)*86400)
	if completed:info.description="Dzisiejsza nagroda została już odebrana lub data jest wcześniejsza od ostatniego zwycięstwa. Następna próba po zmianie dnia UTC."
	return info

func expedition_info(tier:int=-1)->Dictionary:
	if tier==-1:tier=mini(Endgame.MAX_TIER,expedition_best+1)
	var group:Dictionary=Endgame.group(clampi(tier,1,Endgame.MAX_TIER)*31,clampi(tier,1,Endgame.MAX_TIER),false)
	var completed:bool=tier>0 and tier<=expedition_best
	var available:bool=endgame_unlocked() and at_settlement() and initiative_mode and tier==expedition_best+1 and tier<=Endgame.MAX_TIER and can_narrative_reward(endgame_reward(group)) and item_counts[group.loot]<999
	var info:Dictionary=endgame_info(group,available,completed)
	info.tier=tier
	info.description="Każda ukończona wyprawa odblokowuje trudniejszy oddział. Poziom można nagrodzić tylko raz."
	if expedition_best==Endgame.MAX_TIER:info.description="Wszystkie 50 wypraw ukończone. Korona legend zdobyta."
	return info

func endgame_trophies()->Array:
	var result:Array=[]
	for t in Endgame.TROPHIES:
		var record:Dictionary=t.duplicate()
		record.earned=(daily_wins if t.key=="daily" else expedition_best)>=int(t.count)
		result.append(record)
	return result

func begin_daily(day:int=-1)->bool:
	var info:Dictionary=daily_info(day)
	if not info.available:return false
	active_daily_day=info.day
	active_expedition_tier=0
	return _begin_endgame(Endgame.BATTLE_DAILY)

func begin_expedition(tier:int=-1)->bool:
	var info:Dictionary=expedition_info(tier)
	if not info.available:return false
	active_expedition_tier=info.tier
	active_daily_day=-1
	return _begin_endgame(Endgame.BATTLE_EXPEDITION)

func _begin_endgame(id:int)->bool:
	if id not in [Endgame.BATTLE_DAILY,Endgame.BATTLE_EXPEDITION] or not endgame_unlocked() or not at_settlement() or not initiative_mode:return false
	if id==Endgame.BATTLE_DAILY and (active_daily_day<0 or not daily_info(active_daily_day).available):return false
	if id==Endgame.BATTLE_EXPEDITION and (active_expedition_tier<1 or not expedition_info(active_expedition_tier).available):return false
	battle=id
	turn=0;last_loot=-1
	reset_combat()
	foe_hp=[];foe_effects=[]
	var g:Dictionary=group_data()
	for j in g.foes.size():
		foe_hp.append(int(group_foe(j).hp))
		foe_effects.append({})
	foe_target=0;enemy_hp=foe_hp[0]
	result=g.name+" • inicjatywa"
	prepare_initiative()
	return true

func _win_endgame()->String:
	if not endgame_active() or not live_foes().is_empty():return ""
	var group:Dictionary=group_data()
	var reward:Array=endgame_reward(group)
	# Defend against malformed callers and the resource/inventory hard caps.
	# In a normal encounter these capacities were reserved before the battle.
	var eligible:bool=endgame_unlocked() and can_narrative_reward(reward) and item_counts[group.loot]<999
	if battle==Endgame.BATTLE_DAILY:eligible=eligible and active_daily_day>daily_last_day and daily_wins<1000000
	else:eligible=eligible and active_expedition_tier==expedition_best+1 and active_expedition_tier<=Endgame.MAX_TIER
	last_final_hp=hp.duplicate()
	if eligible:
		if battle==Endgame.BATTLE_DAILY:
			daily_last_day=active_daily_day;daily_wins+=1
		else:expedition_best=active_expedition_tier
		grant_narrative_reward(reward)
		last_loot=int(group.loot);last_roll=int(group.loot_roll)
		item_counts[last_loot]+=1
		if last_roll>0:item_variants[last_loot][last_roll-1]+=1
		result="Zwycięstwo! "+group.name+" • +%d złota, +%d EXP • %s (%s)"%[reward[0],reward[3],Loot.ITEMS[last_loot].name,Kit.label(last_roll)]
	else:result="Zwycięstwo! Nagroda nieprzyznana — brak miejsca lub próba już rozliczona."
	battle=-1;active_daily_day=-1;active_expedition_tier=0
	heal()
	return result

func can_narrative_reward(reward:Array)->bool:
	if gold>1000000-int(reward[0]) or wood>1000000-int(reward[1]) or stone>1000000-int(reward[2]):return false
	var projected_xp:int=xp+int(reward[3]);var projected_level:int=level;var projected_points:int=points+int(reward[4])
	while projected_xp>=projected_level*45:
		projected_xp-=projected_level*45
		projected_level+=1
		projected_points+=2
	return projected_xp<=1000000 and projected_level<=1000000 and projected_points<=1000000

func grant_narrative_reward(reward:Array):
	gold=mini(1000000,gold+int(reward[0]))
	wood=mini(1000000,wood+int(reward[1]))
	stone=mini(1000000,stone+int(reward[2]))
	var before:int=level
	gain_xp(int(reward[3]))
	points=mini(1000000,points+int(reward[4]))
	if level>before:heal()

func can_choose_late_act(choice:int)->bool:
	var i:int=region-4
	return i>=0 and i<2 and choice>=0 and choice<=1 and near_story_npc() and act_claimed[3]>0 and highest_region()>=region and (i==0 or late_act_claimed[0]>0) and late_act_choices[i]<0

func choose_late_act(choice:int)->bool:
	if not can_choose_late_act(choice):return false
	late_act_choices[region-4]=choice
	return true

func late_act_ready(r:int)->bool:
	var i:int=r-4
	if i<0 or i>=2 or late_act_choices[i]<0 or late_act_claimed[i]>0:return false
	return act_claimed[3]>0 and (i==0 or late_act_claimed[0]>0) and Narrative.objectives_met(self,Narrative.ACTS[i].choices[late_act_choices[i]].objectives)

func can_claim_late_act()->bool:
	if not near_story_npc() or not late_act_ready(region):return false
	return can_narrative_reward(Narrative.ACTS[region-4].choices[late_act_choices[region-4]].reward)

func claim_late_act()->bool:
	if not can_claim_late_act():return false
	var i:int=region-4
	var reward:Array=Narrative.ACTS[i].choices[late_act_choices[i]].reward
	late_act_claimed[i]=1
	grant_narrative_reward(reward)
	return true

func late_ending()->String:
	if late_act_claimed[1]==0:return ""
	if late_act_choices[1]==0:
		return "Kronika wolnych szlaków" if late_act_choices[0]==0 else "Kronika żelaznej straży"
	return "Świt wolnych miast" if late_act_choices[0]==0 else "Ostatnia przysięga gwiazd"

func faction_reputation(i:int)->int:
	return Narrative.reputation(self,i) if i>=0 and i<Narrative.FACTIONS.size() else 0

func faction_discount()->int:
	# Bounded rebate even after all companion stories; selling never beats buying.
	return mini(4,maxi(faction_reputation(0),faction_reputation(1)))

func faction_accessible(i:int)->bool:
	if i<0 or i>=Narrative.FACTIONS.size():return false
	var f:Dictionary=Narrative.FACTIONS[i]
	return faction_reputation(i)>=f.threshold and highest_region()>=f.region

func faction_site_id(i:int)->int:
	if i<0 or i>=Narrative.FACTIONS.size():return -1
	var f:Dictionary=Narrative.FACTIONS[i]
	return int(Frontier.ids(f.region)[f.site_local])

func can_claim_faction(i:int)->bool:
	if battle>=0 or dungeon>=0 or not faction_accessible(i) or faction_reward_claimed[i]>0:return false
	var f:Dictionary=Narrative.FACTIONS[i];var site:int=faction_site_id(i)
	return region==f.region and frontier_sites.has(site) and position.distance_to(point(Frontier.site(site).pos))<=1.5 and can_narrative_reward(f.reward)

func claim_faction(i:int)->bool:
	if not can_claim_faction(i):return false
	faction_reward_claimed[i]=1
	grant_narrative_reward(Narrative.FACTIONS[i].reward)
	return true

func companion_unlocked(i:int)->bool:
	if i<0 or i>=Narrative.COMPANIONS.size():return false
	var c:Dictionary=Narrative.COMPANIONS[i]
	return owned.has(i) and level>=c.level and highest_region()>=c.region

func can_choose_companion(i:int,choice:int)->bool:
	return companion_unlocked(i) and choice>=0 and choice<=1 and companion_choices[i]<0 and at_settlement()

func choose_companion(i:int,choice:int)->bool:
	if not can_choose_companion(i,choice):return false
	companion_choices[i]=choice
	return true

func companion_ready(i:int)->bool:
	if not companion_unlocked(i) or companion_choices[i]<0 or companion_claimed[i]>0:return false
	return Narrative.objectives_met(self,Narrative.COMPANIONS[i].choices[companion_choices[i]].objectives)

func can_claim_companion(i:int)->bool:
	if not at_settlement() or not companion_ready(i):return false
	return can_narrative_reward(Narrative.COMPANIONS[i].choices[companion_choices[i]].reward)

func claim_companion(i:int)->bool:
	if not can_claim_companion(i):return false
	companion_claimed[i]=1
	grant_narrative_reward(Narrative.COMPANIONS[i].choices[companion_choices[i]].reward)
	return true

func companion_bonus(i:int,stat:String)->int:
	if i<0 or i>=Narrative.COMPANIONS.size() or companion_choices[i]<0 or companion_claimed[i]==0:return 0
	var c:Dictionary=Narrative.COMPANIONS[i].choices[companion_choices[i]]
	return int(c.bonus_value) if c.bonus_stat==stat else 0

func narrative_objective_target(objective:Array)->Dictionary:
	var kind:String=objective[0];var realm:int=objective[1];var id:int=Narrative.objective_id(objective)
	match kind:
		"poi":return task_place(kind,id,realm,"Zbadaj: "+DISCOVERIES[id].name)
		"enemy":return task_place(kind,id,realm,"Pokonaj: "+ENEMIES[id].name)
		"resource":return task_place(kind,id,realm,"Zbierz wskazane złoże")
		"gate":return {"kind":"gate","id":realm,"region":realm,"pos":point(Dungeon.MAPS[realm].entry),"goal":"Oczyść: "+Dungeon.MAPS[id].name,"done":false}
		"frontier_site","frontier_enemy","frontier_cache":
			var d:Dictionary=Frontier.site(id) if kind=="frontier_site" else Frontier.group(id) if kind=="frontier_enemy" else Frontier.cache(id)
			return {"kind":kind,"id":id,"region":realm,"pos":point(d.pos),"goal":("Zbadaj: "+d.name if kind=="frontier_site" else "Pokonaj: "+d.name if kind=="frontier_enemy" else "Zbierz wskazaną skrytkę"),"done":false}
	return {"kind":"npc","id":0,"region":0,"pos":NPC_POS,"done":true,"goal":"Brak dalszego celu"}

func late_act_target(r:int)->Dictionary:
	var i:int=r-4
	if i<0 or i>=2:return {"kind":"npc","id":0,"region":0,"pos":NPC_POS,"done":true,"goal":"Brak aktu"}
	if late_act_claimed[i]>0:return {"kind":"npc","id":0,"region":r,"pos":NPC_POS,"done":true,"goal":"Akt ukończony"}
	if i==1 and late_act_claimed[0]==0:return late_act_target(4)
	if late_act_choices[i]<0:return task_place("npc",0,r,"Porozmawiaj z "+REGIONS[r].npc)
	for objective in Narrative.ACTS[i].choices[late_act_choices[i]].objectives:
		if not Narrative.objective_met(self,objective):return narrative_objective_target(objective)
	return task_place("npc",0,r,"Odbierz nagrodę u "+REGIONS[r].npc)

func companion_target(i:int)->Dictionary:
	if i<0 or i>=Narrative.COMPANIONS.size():return {"kind":"npc","id":0,"region":0,"pos":NPC_POS,"done":true,"goal":"Brak historii"}
	var c:Dictionary=Narrative.COMPANIONS[i]
	if companion_claimed[i]>0:return {"kind":"npc","id":0,"region":0,"pos":NPC_POS,"done":true,"goal":"Historia ukończona"}
	if not owned.has(i):return task_place("npc",0,0,"Zrekrutuj bohatera: "+HEROES[i].name)
	if level<c.level or highest_region()<c.region:return task_place("npc",0,0,"Wymagany poziom %d i kraina %s"%[c.level,REGIONS[c.region].name])
	if companion_choices[i]<0:return task_place("npc",0,0,"Porozmawiaj z "+HEROES[i].name+" w osadzie")
	for objective in c.choices[companion_choices[i]].objectives:
		if not Narrative.objective_met(self,objective):return narrative_objective_target(objective)
	return task_place("npc",0,0,"Wróć do osady i zakończ historię: "+HEROES[i].name)

func faction_target(i:int)->Dictionary:
	if i<0 or i>=Narrative.FACTIONS.size():return {"kind":"npc","id":0,"region":0,"pos":NPC_POS,"done":true,"goal":"Brak frakcji"}
	var f:Dictionary=Narrative.FACTIONS[i]
	if faction_reward_claimed[i]>0:return {"kind":"npc","id":0,"region":f.region,"pos":NPC_POS,"done":true,"goal":"Nagroda frakcji odebrana"}
	if faction_reputation(i)<f.threshold:return task_place("npc",0,0,"Zdobądź reputację: %d/%d"%[faction_reputation(i),f.threshold])
	if highest_region()<f.region:return task_place("npc",0,0,"Odblokuj krainę: "+REGIONS[f.region].name)
	var id:int=faction_site_id(i)
	return {"kind":"frontier_site","id":id,"region":f.region,"pos":point(Frontier.site(id).pos),"goal":"Otwórz: "+f.vault,"done":false}

func pin_companion(i:int)->bool:
	if battle>=0 or not companion_unlocked(i) or companion_claimed[i]>0:return false
	tracked_companion=i
	tracked_faction=-1
	return true

func pin_faction(i:int)->bool:
	if battle>=0 or not faction_accessible(i) or faction_reward_claimed[i]>0:return false
	tracked_faction=i
	tracked_companion=-1
	return true

func active_target()->Dictionary:
	if tracked_companion>=0:return companion_target(tracked_companion)
	if tracked_faction>=0:return faction_target(tracked_faction)
	return task_target(tracked_task)

func near_story_npc()->bool:
	return battle<0 and dungeon<0 and position.distance_to(NPC_POS)<=1.45

func choose_act(i:int)->bool:
	if region>=4 or not near_story_npc() or i<0 or i>1 or act_choices[region]>=0:return false
	act_choices[region]=i
	return true

func act_ready(i:int)->bool:
	if i<0 or i>=Story.ACTS.size() or act_choices[i]<0 or act_claimed[i]>0:return false
	var choice:int=act_choices[i]
	match i:
		0:return gathered.filter(func(n):return resource_region(n)==0).size()>=4 if choice==0 else defeated.has(0) and defeated.has(1)
		1:return gathered.filter(func(n):return resource_region(n)==1).size()>=3 if choice==0 else defeated.has(4) and defeated.has(5)
		2:return defeated.has(11) and (defeated.has(10) if choice==0 else discovered.has(10) and discovered.has(11))
		3:return defeated.has(15) and (defeated.has(12) and defeated.has(13) and defeated.has(14) if choice==0 else discovered.has(12) and discovered.has(13) and discovered.has(14) and discovered.has(15))
	return false

func claim_act()->bool:
	if not near_story_npc() or not act_ready(region):return false
	var reward:Array=Story.ACTS[region].choices[act_choices[region]].reward
	act_claimed[region]=1
	gold=mini(1000000,gold+int(reward[0]))
	wood=mini(1000000,wood+int(reward[1]))
	stone=mini(1000000,stone+int(reward[2]))
	var before:int=level
	gain_xp(int(reward[3]))
	points=mini(1000000,points+int(reward[4]))
	if level>before:heal()
	return true

func ending()->String:
	if act_claimed[3]==0:return ""
	return "Wolne Królestwo" if act_choices[3]==0 else "Odnowione Przymierze"

var region:int=0
var production:float=0.0
var facilities:Array=[0,0,0]
var orders:Array=[]
var completed_orders:int=0
var contracts:Array=[0,0,0]
var order_goal:int=0
var village_buildings:Array=[0,0,0,0]
var worker_total:int=2
var workers:Array=[0,0,0]
var potions:int=0
var brewed_total:int=0
var caravan_route:int=-1
var caravan_remaining:float=0.0
var caravan_completed:int=0
var tempered_total:int=0
var village_contracts:Array=[0,0,0,0,0,0]
var village_goals:Array=[0,0,0,0,0,0]

func village_cost(id:int)->Array:
	var factor:int=1+int(village_buildings[id])
	return Village.BUILDINGS[id].cost.map(func(n):return int(n)*factor)

func can_build_village(id:int)->bool:
	return id>=0 and id<Village.BUILDINGS.size() and at_settlement() and village_buildings[id]<3 and village_buildings[id]<building_levels[0] and (id!=3 or facilities[1]>0) and can_pay(village_cost(id))

func build_village(id:int)->bool:
	if not can_build_village(id) or not spend(village_cost(id)):return false
	village_buildings[id]+=1
	return true

func worker_capacity()->int:return 2+2*int(village_buildings[0])
func workers_assigned()->int:return int(workers[0])+int(workers[1])+int(workers[2])
func worker_limit(job:int)->int:
	return [int(building_levels[1])*2,int(building_levels[2])*2,int(facilities[0])*2][job] if job in [0,1,2] else 0
func worker_cost()->Array:return [20+5*worker_total,5,0]
func can_hire()->bool:return at_settlement() and worker_total<worker_capacity() and can_pay(worker_cost())
func hire_worker()->bool:
	if not can_hire() or not spend(worker_cost()):return false
	worker_total+=1
	return true
func can_assign(job:int,change:int)->bool:
	if not at_settlement() or job not in [0,1,2] or change not in [-1,1]:return false
	return workers[job]>0 if change<0 else workers_assigned()<worker_total and workers[job]<worker_limit(job)
func assign_worker(job:int,change:int)->bool:
	if not can_assign(job,change):return false
	workers[job]+=change
	return true
func worker_output()->Array:
	return [int(workers[2])*Village.JOBS[2].rate,int(workers[0])*Village.JOBS[0].rate,int(workers[1])*Village.JOBS[1].rate]
func potion_capacity()->int:return 2+int(village_buildings[1]) if village_buildings[1]>0 else 0
func potion_percent()->int:return 25+5*int(village_buildings[1])
func can_brew()->bool:return at_settlement() and potions<potion_capacity() and brewed_total<1000000 and can_pay(Village.POTION_COST)
func brew()->bool:
	if not can_brew() or not spend(Village.POTION_COST):return false
	potions+=1;brewed_total+=1
	return true
func can_use_potion()->bool:
	return battle<0 and dungeon>=0 and potions>0 and alive_heroes().any(func(i):return hp[i]<max_hp(i))
func use_potion()->bool:
	if not can_use_potion():return false
	potions-=1
	for hero in alive_heroes():hp[hero]=mini(max_hp(hero),int(hp[hero])+maxi(1,roundi(max_hp(hero)*potion_percent()/100.0)))
	return true
func can_send_caravan(id:int)->bool:
	if id<0 or id>=Village.ROUTES.size() or not at_settlement() or caravan_route>=0 or caravan_completed>=1000000:return false
	var route:Dictionary=Village.ROUTES[id]
	return village_buildings[2]>=route.level and highest_region()>=route.region and can_pay(route.cost)
func send_caravan(id:int)->bool:
	if not can_send_caravan(id) or not spend(Village.ROUTES[id].cost):return false
	caravan_route=id;caravan_remaining=float(Village.ROUTES[id].seconds)
	return true
func caravan_ready()->bool:return caravan_route>=0 and caravan_remaining<=0
func can_claim_caravan()->bool:
	if not at_settlement() or not caravan_ready() or caravan_completed>=1000000:return false
	var reward:Array=Village.ROUTES[caravan_route].reward
	return gold+reward[0]<=1000000 and wood+reward[1]<=1000000 and stone+reward[2]<=1000000
func claim_caravan()->bool:
	if not can_claim_caravan():return false
	var reward:Array=Village.ROUTES[caravan_route].reward
	gold+=reward[0];wood+=reward[1];stone+=reward[2]
	caravan_route=-1;caravan_remaining=0;caravan_completed+=1
	return true
func temper_target(id:int,roll:int,kind:int)->int:
	if not Kit.valid(id,roll) or kind<0 or kind>=Kit.TRAITS.size():return -1
	if roll>0 and Kit.trait_index(roll)!=kind:return -1
	var next:int=kind*4+Kit.grade(roll)+1
	if Kit.grade(roll)>=4 or not Kit.valid(id,next):return -1
	return next
func temper_cost(id:int,roll:int)->Array:
	var grade:int=Kit.grade(roll)+1
	return [12+grade*8+int(Loot.ITEMS[id].rarity)*4,4+grade*3,3+grade*4]
func can_temper(id:int,roll:int,kind:int)->bool:
	if not at_settlement() or village_buildings[3]<=0 or tempered_total>=1000000:return false
	var target:int=temper_target(id,roll,kind)
	return target>=1 and Kit.grade(target)<=[0,1,2,4][int(village_buildings[3])] and available(id,roll)>0 and can_pay(temper_cost(id,roll))
func temper_variant(id:int,roll:int,kind:int)->int:
	if not can_temper(id,roll,kind) or not spend(temper_cost(id,roll)):return -1
	var target:int=temper_target(id,roll,kind)
	if roll>0:item_variants[id][roll-1]-=1
	item_variants[id][target-1]+=1
	tempered_total+=1
	return target
func village_contract_ready(id:int)->bool:
	if id<0 or id>=village_contracts.size() or village_contracts[id]!=1:return false
	match id:
		0:return workers_assigned()>=2
		1:return brewed_total>=village_goals[id]
		2:return caravan_completed>=village_goals[id]
		3:return tempered_total>=village_goals[id]
		4:return can_pay(Village.CONTRACTS[id].cost)
		5:return frontier_defeated.size()>=2
	return false
func village_contract_interact(id:int)->bool:
	if not at_settlement() or id<0 or id>=village_contracts.size():return false
	if village_contracts[id]==0:
		var counters:Array=[0,brewed_total,caravan_completed,tempered_total,0,0]
		if id in [1,2,3] and counters[id]>=1000000:return false
		village_goals[id]=int(counters[id])+1 if id in [1,2,3] else 0
		village_contracts[id]=1
		return true
	if not village_contract_ready(id):return false
	var contract:Dictionary=Village.CONTRACTS[id]
	if gold+contract.reward[0]>1000000 or not spend(contract.cost):return false
	village_contracts[id]=2;gold+=contract.reward[0]
	var before:int=level;gain_xp(contract.reward[1]);if level>before:heal()
	return true


func near_villager(i:int)->bool:
	return i>=0 and i<Economy.VILLAGERS.size() and region==0 and dungeon<0 and battle<0 and position.distance_to(point(Economy.VILLAGERS[i].pos))<=1.45

func contract_ready(i:int)->bool:
	if i<0 or i>=contracts.size() or contracts[i]!=1:return false
	match i:
		0:return can_pay(Economy.CONTRACTS[i].cost)
		1:return defeated.has(0) and defeated.has(1)
		2:return completed_orders>=order_goal
	return false

func contract_interact(i:int)->bool:
	if not near_villager(2) or i<0 or i>=contracts.size():return false
	if contracts[i]==0:
		if i==2 and completed_orders>=1000000:return false
		contracts[i]=1
		if i==2:order_goal=mini(1000000,completed_orders+1)
		return true
	if not contract_ready(i):return false
	var contract:Dictionary=Economy.CONTRACTS[i]
	if not spend(contract.cost):return false
	contracts[i]=2
	gold=mini(1000000,gold+int(contract.reward[0]))
	var before:int=level
	gain_xp(int(contract.reward[1]))
	if level>before:heal()
	return true


func facility_cost(i:int)->Array:
	var f:Dictionary=Economy.FACILITIES[i]
	var factor:int=1+int(facilities[i])
	return [f.gold*factor,f.wood*factor,f.stone*factor]

func facility_allowed(i:int)->bool:
	return i>=0 and i<facilities.size() and battle<0 and dungeon<0 and facilities[i]<3 and facilities[i]<building_levels[0]

func can_pay(c:Array)->bool:
	return gold>=c[0] and wood>=c[1] and stone>=c[2]

func build_facility(i:int)->bool:
	if not facility_allowed(i) or not spend(facility_cost(i)):return false
	facilities[i]+=1
	return true

func shop_price(index:int)->int:
	return maxi(1,int(Economy.SHOP[index].price)-2*maxi(0,int(facilities[0])-1)-faction_discount())

func can_buy(index:int)->bool:
	if index<0 or index>=Economy.SHOP.size() or battle>=0 or dungeon>=0:return false
	var offer:Dictionary=Economy.SHOP[index]
	return facilities[0]>=offer.level and gold>=shop_price(index) and item_counts[offer.id]<999

func buy_item(index:int)->bool:
	if not can_buy(index):return false
	gold-=shop_price(index)
	grant_item(int(Economy.SHOP[index].id))
	return true

func trade_cost(resource:int)->int:
	return (18 if resource==0 else 20)-maxi(0,int(facilities[0])-1)-faction_discount()

func can_trade(resource:int,buy:bool)->bool:
	if resource<0 or resource>1 or facilities[0]<1 or battle>=0 or dungeon>=0:return false
	if buy:return gold>=trade_cost(resource) and (wood if resource==0 else stone)<=999990
	return (wood if resource==0 else stone)>=10 and gold<=999993

func trade(resource:int,buy:bool)->bool:
	if not can_trade(resource,buy):return false
	if buy:
		gold-=trade_cost(resource)
		if resource==0:wood+=10
		else:stone+=10
	else:
		gold+=6 if resource==0 else 7
		if resource==0:wood-=10
		else:stone-=10
	return true

func queue_capacity()->int:
	return 1+int(facilities[2])

func order_time(i:int)->int:
	return maxi(5,int(Economy.ORDERS[i].seconds)-3*maxi(0,int(facilities[1])-1))

func can_order(i:int)->bool:
	if i<0 or i>=Economy.ORDERS.size() or battle>=0 or dungeon>=0 or orders.size()>=queue_capacity():return false
	var r:Dictionary=Economy.ORDERS[i]
	if facilities[1]<r.level or highest_region()<r.region or not can_pay(r.cost):return false
	if r.input>=0 and available(r.input)<r.count:return false
	if r.item>=0 and int(item_counts[r.item])+orders.filter(func(o):return Economy.ORDERS[int(o.id)].item==r.item).size()>=999:return false
	return true

func enqueue_order(i:int)->bool:
	if not can_order(i):return false
	var r:Dictionary=Economy.ORDERS[i]
	if not spend(r.cost):return false
	if r.input>=0:
		for j in int(r.count):remove_free_variant(r.input,weakest_variant(r.input))
	orders.append({"id":i,"duration":order_time(i),"remaining":float(order_time(i))})
	return true

func advance_orders(dt:float):
	var remaining:float=dt
	while not orders.is_empty():
		var job:Dictionary=orders[0]
		var spent:float=minf(remaining,float(job.remaining))
		job.remaining=maxf(0,float(job.remaining)-spent)
		remaining-=spent
		if job.remaining>0:return
		var r:Dictionary=Economy.ORDERS[job.id]
		# A full inventory cannot destroy or duplicate a crafted output.
		if r.item>=0:
			if item_counts[r.item]>=999:return
			grant_item(r.item,true)
			last_loot=-1
		else:
			if gold+r.output[0]>1000000 or wood+r.output[1]>1000000 or stone+r.output[2]>1000000:return
			gold+=r.output[0]
			wood+=r.output[1]
			stone+=r.output[2]
		orders.pop_front()
		completed_orders=mini(1000000,completed_orders+1)
		if remaining<=0:return

var battle:int=-1
var enemy_hp:int=0
var turn:int=0
var result:String=""
# Combat state is encounter-local. The saved v4 campaign remains compatible.
var auto_skills:bool=true # Legacy regression-only preference.
var auto_battle:bool=false
var battle_fast:bool=false
var simulation:bool=false
var initiative_mode:bool=true # Production battles use SPD; old simulations retain a regression path.
var hero_combat_effects:Dictionary={}
var foe_combat_buffs:Dictionary={}
var initiative_order:Array=[]
var initiative_index:int=0
const ENEMY_UNIT_OFFSET:int=100
const BASE_SPEED=[56,76,61,55,66,48,59,84,64,69]
var last_action_hp:Array=[]
var last_final_hp:Array=[]
var last_foe_after_action:Array=[]
var last_single_after_action:int=0
var counter_damage:Dictionary={}
var counter_pattern:String=""
var counter_foe_id:int=-1
var counter_healed_foe:int=-1
var difficulty:int=1
var attributes:Array=[]
const ATTRIBUTE_CAP:int=10

func tree_bonus(hero:int,key:String)->int:
	return Classes.bonus(tree_ranks,hero,key)

func tree_rank(hero:int,branch:int)->int:
	return int(tree_ranks[hero*2+branch])

func tree_cost(hero:int,branch:int)->int:
	var rank:int=tree_rank(hero,branch)
	return Classes.COSTS[rank] if rank<3 else 0

func can_learn_tree(hero:int,branch:int)->bool:
	if battle>=0 or hero<0 or hero>=HEROES.size() or not owned.has(hero) or branch<0 or branch>1:return false
	var rank:int=tree_rank(hero,branch)
	return rank<3 and level>=Classes.LEVELS[rank] and points>=Classes.COSTS[rank] and (rank!=2 or tree_rank(hero,1-branch)<3)

func learn_tree(hero:int,branch:int)->bool:
	if not can_learn_tree(hero,branch):return false
	var before:int=max_hp(hero)
	points-=tree_cost(hero,branch)
	tree_ranks[hero*2+branch]+=1
	if hp[hero]>0:hp[hero]=mini(max_hp(hero),int(hp[hero])+max_hp(hero)-before)
	return true

func tree_invested(hero:int)->int:
	return Classes.invested(tree_ranks,hero)

func can_reset_tree(hero:int)->bool:
	return hero>=0 and hero<HEROES.size() and owned.has(hero) and at_settlement() and tree_invested(hero)>0 and points+tree_invested(hero)<=1000000

func reset_tree(hero:int)->bool:
	if not can_reset_tree(hero):return false
	var before:int=max_hp(hero)
	points+=tree_invested(hero)
	tree_ranks[hero*2]=0;tree_ranks[hero*2+1]=0
	if hp[hero]>0:hp[hero]=clampi(int(hp[hero])-(before-max_hp(hero)),1,max_hp(hero))
	return true

func specialization(hero:int)->String:
	for branch in 2:
		if tree_rank(hero,branch)==3:return Classes.PATHS[hero][branch].name
	return ""

func tree_heal(hero:int,alive:Array,amount:int)->int:
	var result:int=amount+tree_bonus(hero,"healing")
	if alive.any(func(i):return hp[i]>0 and float(hp[i])/max_hp(i)<.35):result+=tree_bonus(hero,"emergency_heal")
	return result

func attribute(hero:int,stat:int)->int:
	return int(attributes[hero*6+stat])

func allocate_attribute(hero:int,stat:int)->bool:
	if battle>=0 or hero<0 or hero>=HEROES.size() or not owned.has(hero) or stat<0 or stat>=6 or points<1 or attribute(hero,stat)>=ATTRIBUTE_CAP:return false
	points-=1
	attributes[hero*6+stat]+=1
	if stat==2 and hp[hero]>0:hp[hero]=mini(max_hp(hero),int(hp[hero])+12)
	return true

func attribute_attack(i:int)->int:
	return attribute(i,0)*(2 if i in [0,4,5] else 1)+attribute(i,1)*(2 if i in [1,7] else 0)+attribute(i,3)*(2 if i in [2,3,6,8,9] else 0)

func defense(i:int)->int:
	return int(HEROES[i].def)+item_stat(i,"def")+floori(attribute(i,1)/2.0)+tree_bonus(i,"defense")+companion_bonus(i,"defense")

func critical_chance(i:int)->int:
	return 3*attribute(i,5)+tree_bonus(i,"crit")+item_stat(i,"crit_chance")

var last_actor:int=-1
var actions_in_round:int=0
var action_budget:int=1
var weapon_cooldowns:Array=[]
var acted_heroes:Array=[]
var action_count:int=0
var last_weapon:int=-1
var last_counter:bool=false
var last_critical:bool=false

func set_difficulty(i:int)->bool:
	if battle>=0 or i<0 or i>=Tactics.DIFFICULTIES.size():return false
	difficulty=maxi(i,1) if ng_plus_tier>0 else i
	return true

func alive_heroes()->Array:
	return party.filter(func(i):return hp[i]>0)

func next_budget()->int:
	return maxi(1,alive_heroes().size()-int(Tactics.DIFFICULTIES[difficulty].speed))

func hero_speed(i:int)->int:
	var speed:int=BASE_SPEED[i]+3*attribute(i,1)+tree_bonus(i,"speed")+item_stat(i,"speed")+companion_bonus(i,"speed")
	var w:int=equipment[i*3]
	var a:int=equipment[i*3+1]
	if w in [1,3]:speed+=5
	if w in [4,5]:speed-=3
	if a in [7,8,9,10]:speed-=4+int(Loot.ITEMS[a].rarity)
	return maxi(10,speed-12*int(hero_effects(i).get("chill",0)>0))

func foe_speed(j:int)->int:
	var e:Dictionary=group_foe(j) if frontier_active() else enemy_data(battle)
	var speed:int={"flank":77,"guard":46,"heal":60,"cleave":57,"frost":64,"blizzard":65,"inferno":58,"tide":63,"drain":66,"normal":62}.get(e.pattern,60)
	speed+=int(Tactics.DIFFICULTIES[difficulty].speed)*5
	var slow:int=status("slow") if not frontier_active() or j==foe_target else int(foe_effects[j].get("slow",[0,0])[1])
	return maxi(10,speed-mini(25,slow))

func current_unit()->int:
	return int(initiative_order[initiative_index]) if battle>=0 and initiative_index>=0 and initiative_index<initiative_order.size() else -1

func enemy_due()->bool:
	return initiative_mode and current_unit()>=ENEMY_UNIT_OFFSET

func unit_alive(unit_id:int)->bool:
	if unit_id<ENEMY_UNIT_OFFSET:return unit_id>=0 and unit_id<HEROES.size() and party.has(unit_id) and hp[unit_id]>0
	var j:int=unit_id-ENEMY_UNIT_OFFSET
	return j>=0 and j<foe_hp.size() and foe_hp[j]>0 if frontier_active() else j==0 and enemy_hp>0

func unit_speed(unit_id:int)->int:
	return hero_speed(unit_id) if unit_id<ENEMY_UNIT_OFFSET else foe_speed(unit_id-ENEMY_UNIT_OFFSET)

func unit_name(unit_id:int)->String:
	if unit_id<0:return ""
	if unit_id<ENEMY_UNIT_OFFSET:return HEROES[unit_id].name
	return group_foe(unit_id-ENEMY_UNIT_OFFSET).name if frontier_active() else enemy_data(battle).name

func prepare_initiative():
	initiative_order=[]
	initiative_index=0
	if not initiative_mode or battle<0:return
	if frontier_active():save_foe_effects()
	for i in alive_heroes():initiative_order.append(i)
	for j in (live_foes() if frontier_active() else [0]):initiative_order.append(ENEMY_UNIT_OFFSET+j)
	initiative_order.sort_custom(func(a,b):
		var x:int=unit_speed(a)
		var y:int=unit_speed(b)
		return a<b if x==y else x>y)

func advance_initiative():
	if battle<0:return
	initiative_index+=1
	while initiative_index<initiative_order.size() and not unit_alive(initiative_order[initiative_index]):initiative_index+=1
	if initiative_index<initiative_order.size():return
	# All surviving units had exactly one scheduled turn. Status damage, healing and duration ticks happen once here.
	turn+=1
	actions_in_round=0
	if frontier_active():
		if group_dots():return
	else:
		var dot:int=status("burn")+status("bleed")+status("poison")
		last_damage+=dot
		if hit_selected(dot,enemy_data(battle)):return
	party_round_passives(alive_heroes())
	for hero in hero_combat_effects:
		for key in hero_combat_effects[hero].keys():
			if key=="guard":continue
			hero_combat_effects[hero][key]-=1
			if hero_combat_effects[hero][key]<=0:hero_combat_effects[hero].erase(key)
	for foe in foe_combat_buffs:
		for key in foe_combat_buffs[foe].keys():
			foe_combat_buffs[foe][key]-=1
			if foe_combat_buffs[foe][key]<=0:foe_combat_buffs[foe].erase(key)
	if frontier_active():group_expire()
	else:expire_statuses()
	prepare_initiative()

func take_enemy_turn()->bool:
	if battle<0 or not enemy_due():return false
	var j:int=current_unit()-ENEMY_UNIT_OFFSET
	var before_target:int=foe_target
	last_casts.clear()
	last_weapon=-1
	last_actor=-1
	last_counter=true
	last_critical=false
	last_hit=0
	last_damage=0
	counter_damage.clear()
	counter_foe_id=j
	counter_healed_foe=-1
	last_action_hp=hp.duplicate()
	last_final_hp=[]
	if frontier_active():select_foe(j)
	var e:Dictionary=group_foe(j) if frontier_active() else enemy_data(battle)
	counter_pattern=String(e.pattern)
	var forecast:Dictionary=foe_intent(j)
	# Every living opponent acts. Individual group strikes are tuned to avoid multiplying the old group counter by 3.
	if frontier_active():e.atk=roundi(e.atk*(.67 if foe_hp.size()==2 else .53 if foe_hp.size()==3 else .42))
	var previous_turn:int=turn
	turn+=1
	var healed:bool=false
	var pattern:String=""
	match String(forecast.kind):
		"heal":
			var weakest:int=forecast.ally_target
			var mult:float=.55 if foe_effect_summary(weakest).has("poison") else 1.0
			foe_hp[weakest]=mini(int(group_foe(weakest).hp),int(foe_hp[weakest])+roundi((e.atk*.75+8)*mult))
			enemy_hp=foe_hp[foe_target]
			counter_healed_foe=weakest
			healed=true
		"buff":
			for target in live_foes():
				if target!=j:apply_foe_buff(target,"rally",2)
			pattern=" • wzmacnia oddział"
		"defend":
			apply_foe_buff(j,"fortify",2)
			pattern=" • mur tarcz"
		_:
			pattern=advanced_enemy_response(e,j,forecast)

	turn=previous_turn
	if battle<0:return true
	if frontier_active() and foe_hp[before_target]>0:select_foe(before_target)
	result=e.name+(" • leczy sojusznika" if healed else pattern if forecast.kind in ["buff","defend"] else " • "+str(last_hit)+" obr."+pattern)
	advance_initiative()
	if last_final_hp.is_empty():last_final_hp=hp.duplicate()
	return true

func can_act(i:int)->bool:
	if battle<0 or i<0 or i>=HEROES.size() or not party.has(i) or hp[i]<=0:return false
	if initiative_mode:return current_unit()==i
	return i!=last_actor or alive_heroes().size()==1

func weapon_skill(i:int)->Dictionary:
	if i<0 or i>=HEROES.size():return {}
	return Tactics.WEAPON_SKILLS.get(int(equipment[i*3]),{})

## Slots 1 and 4 face the enemy; slots 2 and 3 are the protected rear rank.
func front_rank(i:int)->bool:
	return party.find(i) in [0,3]

func living_front()->Array:
	return alive_heroes().filter(func(i):return front_rank(i))

func living_rear()->Array:
	return alive_heroes().filter(func(i):return not front_rank(i))

func swap_slots(a:int,b:int)->bool:
	if not at_settlement() or a==b or a<0 or b<0 or a>=party.size() or b>=party.size():return false
	var i:int=party[a]
	party[a]=party[b]
	party[b]=i
	return true

func ranged_action(i:int,kind:int)->bool:
	if kind==2:return int(equipment[i*3]) in [1,2,4]
	if kind==1:return i in [0,1,2,3,5,6,8,9]
	var w:int=equipment[i*3]
	if w>=0:return w in [1,2,4]
	return i in [1,2,3,6,8,9]

func enemy_guard(j:int)->bool:
	return frontier_active() and j>=0 and j<foe_hp.size() and foe_hp[j]>0 and group_foe(j).pattern=="guard"

func has_enemy_guard()->bool:
	return frontier_active() and live_foes().any(func(j):return enemy_guard(j))

func can_reach(i:int,kind:int,j:int)->bool:
	if not initiative_mode or not frontier_active():return true
	if j<0 or j>=foe_hp.size() or foe_hp[j]<=0:return false
	# Defenders intercept melee; bows, magic and support actions can reach over them.
	return ranged_action(i,kind) or (kind==1 and tree_bonus(i,"pierce_guard")>0) or not has_enemy_guard() or enemy_guard(j)

func can_use_action(i:int,kind:int,j:int=-1)->bool:
	if not can_act(i):return false
	if kind==3:return initiative_mode
	if not can_reach(i,kind,foe_target if j<0 else j):return false
	match kind:
		0:return true
		1:return cooldowns[i]==0
		2:return not weapon_skill(i).is_empty() and weapon_cooldowns[i]==0
	return false

func rank_damage(i:int,kind:int,damage:int)->int:
	if not initiative_mode:return damage
	if ranged_action(i,kind):return roundi(damage*1.05) if not front_rank(i) else damage
	return roundi(damage*1.08) if front_rank(i) else roundi(damage*.85) if not living_front().is_empty() else damage

func choose_enemy_target(e:Dictionary,alive:Array)->int:
	if not initiative_mode:return alive[-1] if e.pattern=="flank" else alive[0]
	var front:Array=living_front()
	var rear:Array=living_rear()
	if e.pattern=="flank" and not rear.is_empty():
		# Ranged flankers aim at the most wounded backline hero.
		rear.sort_custom(func(a,b):return float(hp[a])/max_hp(a)<float(hp[b])/max_hp(b))
		return rear[0]
	if front.is_empty():return alive[0]
	# A living tank on the front line protects the other front-line attacker.
	for i in front:
		if i in [0,5]:return i
	return front[0] if front.size()==1 else front[posmod(turn-1,front.size())]

func cast_weapon(i:int)->int:
	var weapon:int=equipment[i*3]
	weapon_cooldowns[i]=int(Tactics.WEAPON_SKILLS[weapon].cd)
	last_weapon=weapon
	match weapon:
		1:return roundi(attack(i)*.75)
		2:
			apply_status("burn",3,14+roundi(attack(i)*.2))
			return 14
		3:
			apply_status("vulnerable",2,8)
			return roundi(attack(i)*.55)+8
		4:
			apply_status("slow",2,20)
			return roundi(attack(i)*.40)
		5:
			var wounded:bool=hp[i]<max_hp(i)/2.0
			hp[i]=mini(max_hp(i),int(hp[i])+roundi(attack(i)*.55)+8)
			return roundi(attack(i)*.95)+(12 if wounded else 0)
	return 0

var frontier_defeated:Array=[]
var frontier_sites:Array=[]
var frontier_caches:Array=[]
var foe_hp:Array=[]
var foe_target:int=0
var foe_effects:Array=[]
const FOE_STATUS=["burn","bleed","poison","vulnerable","slow"]

func frontier_active()->bool:
	return endgame_active() or (battle>=Frontier.BATTLE_OFFSET and battle<Frontier.BATTLE_OFFSET+Frontier.TOTAL)

func group_data()->Dictionary:
	if battle==Endgame.BATTLE_DAILY:return Endgame.group(active_daily_day,1,true)
	if battle==Endgame.BATTLE_EXPEDITION:return Endgame.group(active_expedition_tier*31,active_expedition_tier,false)
	return Frontier.group(battle-Frontier.BATTLE_OFFSET,initiative_mode)

func group_foe(index:int)->Dictionary:
	var g:Dictionary=group_data()
	var e:Dictionary=g.foes[index].duplicate()
	var diff:Dictionary=Tactics.DIFFICULTIES[combat_difficulty()]
	var scale:float=ng_plus_scale(5 if endgame_active() else region)
	e.hp=roundi(e.hp*diff.hp*scale)
	e.atk=roundi(e.atk*diff.atk*sqrt(scale))
	e.gold=roundi(g.gold*diff.reward)
	e.xp=roundi(g.xp*diff.reward)
	e.loot=g.loot
	e.pos=g.pos
	return e

func live_foes()->Array:
	var ids:Array=[]
	for i in foe_hp.size():
		if foe_hp[i]>0:ids.append(i)
	return ids

func save_foe_effects():
	if not frontier_active() or foe_target<0 or foe_target>=foe_effects.size():return
	var data:Dictionary={}
	for k in FOE_STATUS:
		if statuses.has(k):data[k]=[statuses[k],status_power[k]]
	foe_effects[foe_target]=data

func select_foe(i:int)->bool:
	if not frontier_active() or i<0 or i>=foe_hp.size() or foe_hp[i]<=0:return false
	save_foe_effects()
	foe_target=i
	enemy_hp=foe_hp[i]
	for k in FOE_STATUS:
		statuses.erase(k)
		status_power.erase(k)
	for k in foe_effects[i]:
		statuses[k]=foe_effects[i][k][0]
		status_power[k]=foe_effects[i][k][1]
	return true

func begin_frontier(i:int)->bool:
	if dungeon>=0 or battle>=0 or i<0 or i>=Frontier.TOTAL or Frontier.realm(i)!=region or frontier_defeated.has(i):return false
	var g:Dictionary=Frontier.group(i,initiative_mode)
	if position.distance_to(point(g.pos))>1.3:return false
	battle=Frontier.BATTLE_OFFSET+i
	turn=0
	last_loot=-1
	reset_combat()
	foe_hp=[]
	foe_effects=[]
	for j in g.foes.size():
		foe_hp.append(int(group_foe(j).hp))
		foe_effects.append({})
	foe_target=0
	enemy_hp=foe_hp[0]
	result="Wrogi oddział • inicjatywa"
	prepare_initiative()
	return true

var frontier_event:String=""

func solve_frontier(i:int,answer:int)->bool:
	if i<0 or i>=Frontier.TOTAL or not Frontier.secret(i) or answer<0 or answer>2:return false
	if position.distance_to(point(Frontier.site(i).pos))>1.5 or frontier_sites.has(i) or dungeon>=0 or battle>=0 or Frontier.realm(i)!=region:return false
	if answer!=Frontier.riddle(i).answer:
		frontier_event="Runy milczą. Spróbuj ponownie."
		return false
	return discover_frontier(i,false,true)

func assist_frontier(i:int)->bool:
	if i<0 or i>=Frontier.TOTAL or not Frontier.event(i):return false
	return discover_frontier(i,false,false,true)

func discover_frontier(i:int,risk:bool=false,solved:bool=false,assisted:bool=false)->bool:
	if battle>=0 or dungeon>=0 or i<0 or i>=Frontier.TOTAL or Frontier.realm(i)!=region or frontier_sites.has(i):return false
	var d:Dictionary=Frontier.site(i)
	if Frontier.secret(i) and not solved:return false
	if (risk and d.camp) or position.distance_to(point(d.pos))>1.5:return false
	if assisted:
		if not Frontier.event(i) or not can_pay(Frontier.event_data(i).cost):return false
		spend(Frontier.event_data(i).cost)
	frontier_sites.append(i)
	frontier_event="Odkrycie zapisane."
	var reward:Array=d.reward.duplicate()
	if solved and Frontier.secret(i):
		reward[0]+=int(reward[0]);reward[3]+=60
		grant_item(15,true)
		frontier_event="Zagadka rozwiązana! Ukryty relikt, podwójne złoto i +60 EXP."
	elif assisted:
		var event:Dictionary=Frontier.event_data(i)
		reward[3]+=event.xp
		grant_item(event.loot,true)
		frontier_event="Wędrowcy dziękują. Dodatkowy EXP i rzadki przedmiot."
	elif risk:
		if randi_range(0,1)==1:
			reward[0]+=int(reward[0]) # hidden stash
			reward[3]+=20
			frontier_event="Ukryty skarb! Podwójne złoto i +20 EXP."
		else:
			frontier_event="Pułapka! Każdy żywy bohater traci 15% maks. HP."
	gold=mini(1000000,gold+int(reward[0]));wood=mini(1000000,wood+int(reward[1]));stone=mini(1000000,stone+int(reward[2]))
	var before:int=level
	gain_xp(int(reward[3]));points=mini(1000000,points+int(reward[4]))
	if level>before:heal()
	if frontier_event.begins_with("Pułapka"):
		for hero in party:
			if hp[hero]>0:hp[hero]=maxi(1,int(hp[hero])-roundi(max_hp(hero)*.15))
	return true

func frontier_camp_travel(i:int)->bool:
	if battle>=0 or dungeon>=0 or i<0 or i>=Frontier.TOTAL or not Frontier.is_camp(i) or not frontier_sites.has(i) or Frontier.realm(i)>highest_region():return false
	region=Frontier.realm(i)
	position=point(Frontier.site(i).pos)
	heal()
	return true

func gather_frontier(i:int)->bool:
	if battle>=0 or dungeon>=0 or i<0 or i>=Frontier.TOTAL or Frontier.realm(i)!=region or frontier_caches.has(i):return false
	var d:Dictionary=Frontier.cache(i)
	if position.distance_to(point(d.pos))>.85:return false
	match d.type:
		"gold":gold=mini(1000000,gold+int(d.amount))
		"wood":wood=mini(1000000,wood+int(d.amount))
		"stone":stone=mini(1000000,stone+int(d.amount))
	frontier_caches.append(i)
	return true

func hit_selected(amount:int,e:Dictionary)->bool:
	enemy_hp=maxi(0,enemy_hp-amount)
	if frontier_active():
		foe_hp[foe_target]=enemy_hp
		if enemy_hp==0:
			var alive:Array=live_foes()
			if alive.is_empty():
				win(e)
				return true
			select_foe(alive[0])
	elif enemy_hp==0:
		win(e)
		return true
	return false

func counter_foe(round_number:int)->int:
	var alive:Array=live_foes()
	return alive[posmod(round_number-1,alive.size())] if not alive.is_empty() else 0

func group_counter(alive:Array)->String:
	var prior:int=foe_target
	var attacker:int=counter_foe(turn)
	counter_foe_id=attacker
	select_foe(attacker)
	var e:Dictionary=group_foe(attacker)
	e.atk=roundi(e.atk*(1.0+.12*(live_foes().size()-1)))
	var pattern:String=""
	if e.pattern=="heal":
		var weakest:int=-1
		var ratio:float=1.0
		for i in live_foes():
			var frac:float=float(foe_hp[i])/group_foe(i).hp
			if frac<ratio:ratio=frac;weakest=i
		if weakest>=0:
			foe_hp[weakest]=mini(int(group_foe(weakest).hp),int(foe_hp[weakest])+roundi(e.atk*.75)+8)
			enemy_hp=foe_hp[foe_target]
			last_hit=0
			counter_healed_foe=weakest
			counter_pattern="heal"
			pattern=" • leczenie wroga"
		else:pattern=enemy_response(e,alive)
	else:pattern=enemy_response(e,alive)
	if battle>=0 and foe_hp[prior]>0:select_foe(prior)
	return pattern

func group_dots()->bool:
	var prior:int=foe_target
	for j in live_foes():
		select_foe(j)
		var dot:int=status("burn")+status("bleed")+status("poison")
		last_damage+=dot
		if hit_selected(dot,group_foe(j)):return true
	if foe_hp[prior]>0:select_foe(prior)
	return false

func group_expire():
	save_foe_effects()
	expire_statuses()
	save_foe_effects()
	for j in foe_effects.size():
		if j==foe_target:continue
		for k in foe_effects[j].keys():
			foe_effects[j][k][0]-=1
			if foe_effects[j][k][0]<=0:foe_effects[j].erase(k)

func tactical_copy():
	var c=get_script().new()
	for key in ["initiative_mode","initiative_index","gold","wood","stone","level","xp","points","region","quest","dungeon","position","world_return","battle","enemy_hp","turn","difficulty","foe_target","last_actor","actions_in_round","action_budget","action_count","last_weapon","last_counter","last_critical","last_damage","last_hit","last_loot","last_roll","result","worker_total","potions","brewed_total","caravan_route","caravan_remaining","caravan_completed","tempered_total","tracked_companion","tracked_faction","tracked_task","counter_pattern","counter_foe_id","counter_healed_foe","last_single_after_action","daily_last_day","daily_wins","expedition_best","ng_plus_tier","active_daily_day","active_expedition_tier"]:
		c.set(key,get(key))
	for key in ["building_levels","party","owned","gear","talents","tree_ranks","vitality","research","hp","attributes","equipment","equipment_rolls","item_counts","item_variants","legendary_rounds","village_buildings","workers","village_contracts","village_goals","defeated","gathered","discovered","act_choices","act_claimed","frontier_defeated","dungeon_defeated","rune_progress","late_act_choices","late_act_claimed","companion_choices","companion_claimed","faction_reward_claimed","frontier_sites","frontier_caches","cooldowns","weapon_cooldowns","acted_heroes","queued_skills","last_casts","foe_hp","foe_effects","initiative_order","statuses","status_power","last_action_hp","last_final_hp","counter_damage","hero_combat_effects","foe_combat_buffs","last_foe_after_action"]:
		c.set(key,get(key).duplicate(true))
	c.simulation=true
	return c

func hero_effects(hero:int)->Dictionary:
	return hero_combat_effects.get(hero,{}).duplicate()

func foe_effect_summary(j:int)->Dictionary:
	var data:Dictionary={}
	if battle<0:return data
	if frontier_active():
		if j<0 or j>=foe_hp.size():return data
		if j==foe_target:
			for k in FOE_STATUS:
				if statuses.has(k):data[k]=[statuses[k],status_power[k]]
		else:data=foe_effects[j].duplicate(true)
	else:
		for k in FOE_STATUS:
			if statuses.has(k):data[k]=[statuses[k],status_power[k]]
	for k in foe_combat_buffs.get(j,{}):data[k]=[foe_combat_buffs[j][k],0]
	return data

func apply_foe_buff(j:int,key:String,duration:int):
	if not foe_combat_buffs.has(j):foe_combat_buffs[j]={}
	foe_combat_buffs[j][key]=duration

func apply_hero_effect(hero:int,key:String,duration:int):
	if not hero_combat_effects.has(hero):hero_combat_effects[hero]={}
	hero_combat_effects[hero][key]=duration

func foe_role(j:int=0)->String:
	if battle<0:return ""
	if frontier_active():return Roles.role(group_foe(j)) if j>=0 and j<foe_hp.size() else ""
	return Roles.role(enemy_data(battle),Dungeon.is_boss(Dungeon.from_battle(battle)) if Dungeon.is_battle(battle) else battle in [3,7,11,15])

func foe_role_label(j:int=0)->String:return Roles.LABELS.get(foe_role(j),"")

func foe_phase(j:int=0)->int:
	if foe_role(j)!="boss":return 0
	var fraction:float=float(foe_hp[j])/group_foe(j).hp if frontier_active() else float(enemy_hp)/enemy_data(battle).hp
	return 3 if fraction<=.33 else 2 if fraction<=.66 else 1

func foe_intent(j:int=0)->Dictionary:
	if battle<0 or not unit_alive(ENEMY_UNIT_OFFSET+j) or alive_heroes().is_empty():return {}
	var e:Dictionary=group_foe(j) if frontier_active() else enemy_data(battle)
	var target:int=choose_enemy_target(e,alive_heroes())
	var weak:int=-1
	var ratio:float=1.0
	for k in (live_foes() if frontier_active() else []):
		var frac:float=float(foe_hp[k])/group_foe(k).hp
		if frac<ratio:ratio=frac;weak=k
	var boss_realm:int=int(group_data().realm) if endgame_active() else region
	if foe_role(j)=="boss" and boss_realm>=4:e.boss_profile="copper" if boss_realm==4 else "eclipse"
	var intent:Dictionary=Roles.intent(e,foe_role(j),foe_phase(j),turn+1,target,weak,live_foes().size() if frontier_active() else 1)
	if frontier_active():intent.power=roundi(intent.power*(.67 if foe_hp.size()==2 else .53 if foe_hp.size()==3 else .42))
	return intent

func advanced_enemy_response(e:Dictionary,j:int,forecast:Dictionary)->String:
	var target:int=forecast.target
	var kind:String=forecast.kind
	var before:Array=hp.duplicate()
	var alive:Array=alive_heroes()
	var area:bool=kind=="area"
	var frost:int=0
	if turn%3==0:
		for i in alive:frost+=effect_power(i,"frost")
	var victims:Array=alive if area else [target]
	var total:int=0
	var thorn:int=0
	for i in victims:
		var cover:int=0
		if front_rank(i):
			cover=2+tree_bonus(i,"front_guard")
			for hero in living_front():
				if hero!=i:cover+=tree_bonus(hero,"ally_front_guard")
		var trigger:bool=not area and equipment[i*3+1] in [9,10] and legendary_rounds[i]!=turn
		if trigger:
			legendary_rounds[i]=turn
			if equipment[i*3+1]==9:cover+=6
		var amount:int=int(e.atk)
		if foe_combat_buffs.get(j,{}).has("rally"):amount=roundi(amount*1.12)
		var hit:int=maxi(1,amount-defense(i)-cover-effect_power(i,"ward")-mini(25,frost)-status("shield")-status("slow"))
		if alive.has(0) and turn%3==0:hit=maxi(1,roundi(hit*(.55-float(talents[0])*.08)))
		if area:hit=maxi(1,roundi(hit*(.52 if e.pattern=="tide" else .45))-effect_power(i,"ward"))
		var guarded:bool=hero_effects(i).has("guard")
		var marked:bool=hero_effects(i).has("mark")
		if guarded:
			hit=maxi(1,roundi(hit*.55));hero_combat_effects[i].erase("guard")
		elif kind=="control":
			apply_hero_effect(i,"mark" if e.pattern=="inferno" else "chill",2)
		if marked:hit=maxi(1,roundi(hit*1.12))
		hp[i]=maxi(0,int(hp[i])-hit)
		total+=int(before[i])-int(hp[i])
		counter_damage[i]=int(before[i])-int(hp[i])
		if not area:
			thorn=effect_power(i,"thorns")+(tree_bonus(i,"front_thorns") if front_rank(i) else 0)
			if trigger:
				if equipment[i*3+1]==9:apply_status("slow",2,8)
				else:apply_status("burn",2,5)
	last_hit=total
	if kind=="drain":
		var heal_ratio:float=.35 if status("poison")<=0 else .18
		enemy_hp=mini(int(e.hp),enemy_hp+roundi(total*heal_ratio))
		if frontier_active():foe_hp[foe_target]=enemy_hp
	if alive_heroes().is_empty():lose();return " • "+forecast.label
	hit_selected(thorn,e)
	return " • "+forecast.label

func enemy_intent()->String:
	if battle<0:return ""
	var incoming:int=counter_foe(turn+1) if frontier_active() else 0
	if initiative_mode and frontier_active():
		for k in range(initiative_index,initiative_order.size()):
			if initiative_order[k]>=ENEMY_UNIT_OFFSET and unit_alive(initiative_order[k]):
				incoming=initiative_order[k]-ENEMY_UNIT_OFFSET
				break
	if initiative_mode:
		var intent:Dictionary=foe_intent(incoming)
		if not intent.is_empty():return intent.label+" • "+intent.detail
	var e:Dictionary=group_foe(incoming) if frontier_active() else enemy_data(battle)
	var n:int=turn+1
	if e.pattern=="flank":return "Łucznik • atak na ostatnią linię"
	if e.pattern=="heal":return "Kapłan • leczy rannego lub atakuje"
	if e.pattern=="tide":
		if n%4==0:return "Przypływ • cała drużyna"
		if n%4==2:return "Topiel • wysysanie zdrowia"
	if e.pattern=="inferno" and n%5==0:return "Pożoga • cała drużyna"
	if e.pattern in ["cleave","blizzard","inferno"] and n%3==0:return "Fala • cała drużyna"
	if e.pattern=="drain" and n%3==0:return "Wysysanie zdrowia"
	if e.pattern=="guard" and n%3==0:return "Osłona i kontratak"
	if e.pattern in ["frost","blizzard"] and n%4==0:return "Mróz • osłabione ataki"
	return "Cios w pierwszą linię"

func take_action(i:int,kind:int)->bool:
	if not can_use_action(i,kind):return false
	if hero_combat_effects.has(i):hero_combat_effects[i].erase("guard")
	if kind==3:
		last_actor=i;last_counter=false;last_critical=false;last_weapon=-1;last_casts.clear()
		counter_damage.clear();counter_pattern="";counter_foe_id=-1;counter_healed_foe=-1
		last_damage=0;last_hit=0;last_action_hp=hp.duplicate();last_final_hp=[]
		last_foe_after_action=foe_hp.duplicate();last_single_after_action=enemy_hp
		apply_hero_effect(i,"guard",1)
		actions_in_round+=1;action_count+=1
		result=HEROES[i].name+" • Osłona"
		for j in HEROES.size():
			if cooldowns[j]>0:cooldowns[j]-=1
			if weapon_cooldowns[j]>0:weapon_cooldowns[j]-=1
		advance_initiative()
		if last_final_hp.is_empty():last_final_hp=hp.duplicate()
		return true
	var e:Dictionary=enemy_data(battle)
	var alive:Array=alive_heroes()
	last_casts.clear()
	last_weapon=-1
	last_counter=false
	last_critical=false
	last_hit=0
	counter_damage.clear()
	counter_pattern=""
	counter_foe_id=-1
	counter_healed_foe=-1
	last_action_hp=[]
	last_final_hp=[]
	var bonus:int=0
	if kind==1:bonus=cast_skill(i,alive)+2*attribute(i,3)
	elif kind==2:bonus=cast_weapon(i)+2*attribute(i,3)
	var round_no:int=turn+1
	var d:int=attack(i)+status("rally")
	var rank:int=talents[i]
	var first:bool=not acted_heroes.has(i)
	if i==1 and round_no%3==0:d=d*2+rank*8
	if i==3 and round_no%3==0:d+=18+rank*12
	if i==4 and hp[i]<max_hp(i)/2:d+=15+rank*10
	if i==7 and first:d*=2+rank
	if e.pattern in ["frost","blizzard"] and round_no%4==0:d=roundi(d*.65)
	if alive.has(9) and round_no%3==0:d+=5+int(talents[9])*3
	if first:d+=effect_power(i,"first")+tree_bonus(i,"first_damage")
	if kind==1:d+=tree_bonus(i,"skill_damage")
	if hp[i]<max_hp(i)/2.0:d+=tree_bonus(i,"low_hp_damage")
	if status("bleed")>0:d+=tree_bonus(i,"bleeding_damage")
	if status("slow")>0:d+=tree_bonus(i,"slow_damage")
	if status("vulnerable")>0:d+=tree_bonus(i,"vulnerable_damage")
	if front_rank(i) and not ranged_action(i,kind):d+=tree_bonus(i,"front_damage")
	if not front_rank(i) and ranged_action(i,kind):d+=tree_bonus(i,"rear_damage")
	if round_no%3==0:d+=effect_power(i,"crit")+effect_power(i,"burn")
	var corrosion:int=5+int(talents[8])*3 if alive.has(8) else 0
	var armor:int=maxi(0,int(e.armor)-corrosion-status("vulnerable")-(tree_bonus(i,"penetration") if status("vulnerable")>0 else 0))
	if e.pattern=="guard" and round_no%3==0:armor+=10
	if initiative_mode and frontier_active() and not enemy_guard(foe_target) and has_enemy_guard() and not (kind==1 and tree_bonus(i,"pierce_guard")>0):armor+=3
	if initiative_mode and foe_combat_buffs.get(foe_target if frontier_active() else 0,{}).has("fortify") and status("vulnerable")<=0:armor+=8
	if initiative_mode and hero_effects(i).has("chill"):d=roundi(d*.88)
	var dmg:int=rank_damage(i,kind,maxi(1,d-armor)+bonus)
	# The AI preview uses expected critical damage without touching the actual RNG.
	if simulation:
		dmg=roundi(dmg*(1.0+critical_chance(i)*.005))
	else:
		last_critical=randi_range(1,100)<=critical_chance(i)
		if last_critical:dmg=roundi(dmg*1.5)
	last_actor=i
	action_count+=1
	actions_in_round+=1
	if first:acted_heroes.append(i)
	last_damage=dmg
	var drain:int=effect_power(i,"leech")
	if drain>0:hp[i]=mini(max_hp(i),int(hp[i])+mini(dmg,drain))
	last_action_hp=hp.duplicate()
	var name:String=HEROES[i].name+" • "+("Atak" if kind==0 else Skills.SKILLS[i].short if kind==1 else weapon_skill(i).name)
	result=name+" • "+str(dmg)+" obr."+(" • KRYT." if last_critical else "")
	var ended:bool=hit_selected(dmg,e)
	last_foe_after_action=foe_hp.duplicate()
	last_single_after_action=enemy_hp
	if ended:return true
	for j in HEROES.size():
		if cooldowns[j]>0 and not (kind==1 and i==j):cooldowns[j]-=1
		if weapon_cooldowns[j]>0 and not (kind==2 and i==j):weapon_cooldowns[j]-=1
	if initiative_mode:
		advance_initiative()
		if last_final_hp.is_empty():last_final_hp=hp.duplicate()
		return true
	if actions_in_round>=action_budget:
		turn+=1
		actions_in_round=0
		if frontier_active():
			if group_dots():return true
		else:
			var dot:int=status("burn")+status("bleed")+status("poison")
			last_damage+=dot
			if hit_selected(dot,e):return true
		last_counter=true
		var pattern:String=group_counter(alive) if frontier_active() else enemy_response(e,alive)
		if battle<0:return true
		if frontier_active():group_expire()
		else:expire_statuses()
		action_budget=next_budget()
		result=name+" • %d obr. • Kontratak %d%s"%[last_damage,last_hit,pattern]
	last_final_hp=hp.duplicate()
	return true

var cooldowns:Array=[]
var queued_skills:Array=[]
var last_casts:Array=[]
var statuses:Dictionary={}
var status_power:Dictionary={}
var last_damage:int=0
var last_hit:int=0

func reset_combat():
	hero_combat_effects.clear()
	foe_combat_buffs.clear()
	foe_target=0
	legendary_rounds.resize(HEROES.size());legendary_rounds.fill(-1)
	initiative_order.clear()
	initiative_index=0
	last_action_hp=[]
	last_final_hp=[]
	counter_damage.clear()
	counter_pattern=""
	counter_foe_id=-1
	counter_healed_foe=-1
	cooldowns.resize(HEROES.size())
	cooldowns.fill(0)
	for i in HEROES.size():cooldowns[i]=1+i%3
	queued_skills.clear()
	last_casts.clear()
	statuses.clear()
	status_power.clear()
	last_damage=0
	last_hit=0
	last_actor=-1
	action_count=0
	actions_in_round=0
	action_budget=next_budget()
	weapon_cooldowns.resize(HEROES.size())
	weapon_cooldowns.fill(2)
	acted_heroes.clear()
	last_weapon=-1
	last_counter=false
	last_critical=false

func can_cast(i:int)->bool:
	return battle>=0 and i>=0 and i<HEROES.size() and party.has(i) and hp[i]>0 and cooldowns[i]==0 and not queued_skills.has(i)

func queue_skill(i:int)->bool:
	if not can_cast(i):return false
	queued_skills.append(i)
	return true

func apply_status(key:String,duration:int,power:int):
	statuses[key]=maxi(int(statuses.get(key,0)),duration)
	status_power[key]=maxi(int(status_power.get(key,0)),power)

func status(key:String)->int:
	return int(status_power.get(key,0)) if int(statuses.get(key,0))>0 else 0

func expire_statuses():
	for key in statuses.keys():
		statuses[key]-=1
		if statuses[key]<=0:
			statuses.erase(key)
			status_power.erase(key)

func cast_skill(i:int,alive:Array)->int:
	var rank:int=talents[i]
	var bonus:int=0
	cooldowns[i]=int(Skills.SKILLS[i].cd)
	last_casts.append(i)
	match i:
		0:apply_status("shield",2,12+rank*3+(4 if alive.has(5) else 0)+attribute(i,4)+(tree_bonus(i,"shield_rear") if not living_rear().is_empty() else 0))
		1:
			bonus=roundi(attack(i)*.45)+rank*4+(9 if status("bleed")>0 else 0)
			if tree_bonus(i,"mark_on_skill")>0:apply_status("vulnerable",2,tree_bonus(i,"mark_on_skill"))
		2:heal_weakest(alive,tree_heal(i,alive,22+rank*5+int(research[2])*4+(7 if alive.has(6) else 0)+effect_power(i,"healing")+3*attribute(i,4)))
		3:
			apply_status("burn",3,9+rank*3+tree_bonus(i,"burn")+((5+tree_bonus(i,"burn_combo")) if status("vulnerable")>0 else 0))
			if tree_bonus(i,"slow_on_skill")>0:apply_status("slow",2,tree_bonus(i,"slow_on_skill"))
		4:apply_status("bleed",3,7+rank*3+tree_bonus(i,"bleed")+(5 if hp[i]<max_hp(i)/2 else 0))
		5:
			for j in alive:hp[j]=mini(max_hp(j),int(hp[j])+10+rank*3+effect_power(i,"healing")+3*attribute(i,4)+tree_bonus(i,"healing")+(tree_bonus(i,"heal_mira_combo") if alive.has(2) else 0))
			apply_status("shield",2,8+rank*2+attribute(i,4)+tree_bonus(i,"shield"))
		6:
			apply_status("slow",2,12+rank*3+tree_bonus(i,"slow"))
			apply_status("renew",2,8+rank*3+3*attribute(i,4)+tree_bonus(i,"renew"))
		7:bonus=roundi(attack(i)*.55)+rank*5+(10 if status("vulnerable")>0 else 0)
		8:
			apply_status("poison",3,7+rank*3+tree_bonus(i,"poison")+(tree_bonus(i,"poison_combo") if status("burn")>0 else 0))
			apply_status("vulnerable",3,4+rank*2+tree_bonus(i,"vulnerable"))
		9:apply_status("rally",2,3+rank*2+tree_bonus(i,"rally")+(tree_bonus(i,"rear_rally") if not front_rank(i) else 0))
	if tree_bonus(i,"shield_on_skill")>0:apply_status("shield",2,tree_bonus(i,"shield_on_skill"))
	if tree_bonus(i,"renew_on_skill")>0:apply_status("renew",2,tree_bonus(i,"renew_on_skill"))
	if equipment[i*3+2]==15:heal_weakest(alive,8)
	return bonus


func _init():
	gear.resize(HEROES.size())
	gear.fill(0)
	talents.resize(HEROES.size())
	talents.fill(0)
	tree_ranks.resize(HEROES.size()*2)
	tree_ranks.fill(0)
	vitality.resize(HEROES.size())
	vitality.fill(0)
	item_counts.resize(Loot.ITEMS.size())
	item_counts.fill(0)
	item_variants=Kit.empty_counts()
	equipment_rolls.resize(HEROES.size()*3);equipment_rolls.fill(0)
	legendary_rounds.resize(HEROES.size());legendary_rounds.fill(-1)
	equipment.resize(HEROES.size()*3)
	equipment.fill(-1)
	attributes.resize(HEROES.size()*6)
	attributes.fill(0)
	heal()

func max_hp(i:int)->int:
	return int(HEROES[i].hp)+(level-1)*12+int(gear[i])*7+int(vitality[i])*14+int(research[2])*10+item_stat(i,"hp")+12*attribute(i,2)+tree_bonus(i,"hp")

func attack(i:int)->int:
	return int(HEROES[i].atk)+(level-1)*3+(int(building_levels[3])-1)*3+int(gear[i])*5+int(research[0])*4+item_stat(i,"atk")+attribute_attack(i)+tree_bonus(i,"attack")+companion_bonus(i,"attack")

func item_stat(hero:int,key:String)->int:
	return Kit.stat(equipment,equipment_rolls,hero,key)

func effect_power(hero:int,effect:String)->int:
	return Kit.effect(equipment,equipment_rolls,hero,effect)

func variant_count(id:int,roll:int)->int:
	if not Kit.valid(id,roll):return 0
	if roll>0:return int(item_variants[id][roll-1])
	var count:int=int(item_counts[id])
	for n in item_variants[id]:count-=int(n)
	return count

func available(id:int,roll:int=-1)->int:
	if id<0 or id>=Loot.ITEMS.size():return 0
	if roll<0:return int(item_counts[id])-equipment.count(id)
	var count:int=variant_count(id,roll)
	for index in equipment.size():
		if equipment[index]==id and equipment_rolls[index]==roll:count-=1
	return count

func variants_for_slot(slot:int)->Array:
	var items:Array=[]
	for id in Loot.ITEMS.size():
		if Loot.ITEMS[id].slot!=slot or item_counts[id]<=0:continue
		for roll in Kit.VARIANTS:
			if variant_count(id,roll)>0:items.append({"id":id,"roll":roll,"count":variant_count(id,roll),"free":available(id,roll)})
	return items

func weakest_variant(id:int)->int:
	if available(id,0)>0:return 0
	var best:int=-1
	for roll in range(1,Kit.VARIANTS):
		if available(id,roll)>0 and (best<0 or Kit.grade(roll)<Kit.grade(best)):best=roll
	return best

func best_variant(id:int)->int:
	var best:int=-1
	for roll in Kit.VARIANTS:
		if available(id,roll)>0 and (best<0 or Kit.grade(roll)>Kit.grade(best)):best=roll
	return best

func grant_item(id:int,rolled:bool=false):
	if id<0 or id>=Loot.ITEMS.size():return
	last_loot=-1;last_roll=0
	if item_counts[id]>=999:return
	var roll:int=0
	if rolled:
		# Tactical previews never consume the live RNG.
		var entropy:int=id*97+int(item_counts[id])*17 if simulation else randi()
		roll=Kit.roll(id,entropy)
	item_counts[id]+=1
	if roll>0:item_variants[id][roll-1]+=1
	last_loot=id;last_roll=roll

func equip_variant(hero:int,slot:int,id:int,roll:int)->bool:
	if battle>=0 or hero<0 or hero>=HEROES.size() or not owned.has(hero) or slot<0 or slot>2 or id<-1 or id>=Loot.ITEMS.size():return false
	var index:int=hero*3+slot
	if id==-1:roll=0
	elif not Kit.valid(id,roll) or int(Loot.ITEMS[id].slot)!=slot or available(id,roll)<1:return false
	if equipment[index]==id and equipment_rolls[index]==roll:return false
	var old_max:int=max_hp(hero)
	var old_hp:int=hp[hero]
	equipment[index]=id;equipment_rolls[index]=roll
	# Preserve injury and do not resurrect fallen heroes by changing equipment.
	if old_hp>0:hp[hero]=clampi(old_hp+max_hp(hero)-old_max,1,max_hp(hero))
	return true

func equip_item(hero:int,slot:int,id:int)->bool:
	return equip_variant(hero,slot,id,0 if id==-1 else best_variant(id))

func remove_free_variant(id:int,roll:int)->bool:
	if not Kit.valid(id,roll) or available(id,roll)<1:return false
	item_counts[id]-=1
	if roll>0:item_variants[id][roll-1]-=1
	return true

func sell_variant(id:int,roll:int)->bool:
	if battle>=0 or not Kit.valid(id,roll) or gold+Kit.value(id,roll)>1000000:return false
	if not remove_free_variant(id,roll):return false
	gold+=Kit.value(id,roll)
	return true

func sell_item(id:int)->bool:
	return sell_variant(id,weakest_variant(id))

func preview_variant(hero:int,slot:int,id:int,roll:int)->Dictionary:
	if hero<0 or hero>=HEROES.size() or slot<0 or slot>2 or not Kit.valid(id,roll) or Loot.ITEMS[id].slot!=slot:return {}
	var proposed:Array=equipment.duplicate();var proposed_rolls:Array=equipment_rolls.duplicate()
	proposed[hero*3+slot]=id;proposed_rolls[hero*3+slot]=roll
	var delta:Dictionary={}
	for key in ["atk","hp","def","speed","crit_chance"]:delta[key]=Kit.stat(proposed,proposed_rolls,hero,key)-item_stat(hero,key)
	# Heavy armor and weapons also modify initiative independently of their affixes.
	if slot==0:
		var old:int=equipment[hero*3]
		delta.speed+=(5 if id in [1,3] else -3 if id in [4,5] else 0)-(5 if old in [1,3] else -3 if old in [4,5] else 0)
	elif slot==1:
		var old:int=equipment[hero*3+1]
		delta.speed+=(-4-int(Loot.ITEMS[id].rarity) if id in [7,8,9,10] else 0)-(-4-int(Loot.ITEMS[old].rarity) if old in [7,8,9,10] else 0)
	for key in ["first","crit","burn","frost","regen","ward","thorns","healing","leech"]:delta[key]=Kit.effect(proposed,proposed_rolls,hero,key)-effect_power(hero,key)
	var set_index:int=Kit.set_id(id)
	delta.set=set_index
	delta.set_before=Kit.set_count(equipment,hero,set_index) if set_index>=0 else 0
	delta.set_after=Kit.set_count(proposed,hero,set_index) if set_index>=0 else 0
	return delta

func heal():
	hp=[]
	for i in HEROES.size():
		hp.append(max_hp(i))

static func enemy_region(i:int)->int:
	return floori(i/4.0)
static func resource_region(i:int)->int:
	return floori(i/8.0)
static func discovery_region(i:int)->int:
	return floori(i/4.0)

func highest_region()->int:
	if defeated.has(3) and defeated.has(7) and defeated.has(11) and act_claimed[2]>0:
		if defeated.has(15) and act_claimed[3]>0:return 5 if dungeon_defeated.has(Dungeon.entrance_boss(4)) else 4
		return 3
	if defeated.has(7) and defeated.has(3): return 2
	if defeated.has(3): return 1
	return 0

func travel(i:int)->bool:
	if dungeon>=0 or battle>=0 or i<0 or i>highest_region():return false
	region=i
	position=Vector2(4,4)
	heal()
	return true

func recruit_cost(i:int)->int:
	return maxi(15,int(HEROES[i].cost)-(int(building_levels[4])-1)*10)

func at_settlement()->bool:
	return battle<0 and dungeon<0 and region==0 and position.distance_to(Vector2(4,4))<=5.2

func recruit(i:int)->bool:
	if not at_settlement() or i<0 or i>=HEROES.size() or owned.has(i) or HEROES[i].region>highest_region():return false
	var cost:int=recruit_cost(i)
	if gold<cost:return false
	gold-=cost
	owned.append(i)
	hp[i]=max_hp(i)
	if party.size()<PARTY_CAP:party.append(i)
	return true

func toggle_party(i:int)->bool:
	if not at_settlement() or not owned.has(i):return false
	if party.has(i):
		if party.size()==1:return false
		if hp[i]>0 and party.filter(func(n):return hp[n]>0).size()==1:return false
		party.erase(i)
	else:
		if party.size()>=PARTY_CAP:return false
		party.append(i)
	return true

func swap_party(slot:int,hero:int)->bool:
	if not at_settlement() or slot<0 or slot>=party.size() or not owned.has(hero) or party.has(hero):return false
	if hp[hero]<=0 and party.filter(func(n):return hp[n]>0).size()==1 and hp[party[slot]]>0:return false
	party[slot]=hero
	return true

func front(i:int)->bool:
	if not at_settlement() or not party.has(i) or party[0]==i:return false
	party.erase(i)
	party.push_front(i)
	return true

func equip(i:int)->bool:
	if not owned.has(i) or battle>=0 or gear[i]>=5:return false
	var c:int=20+int(gear[i])*20
	if gold<c or stone<5:return false
	gold-=c
	stone-=5
	gear[i]+=1
	hp[i]=mini(max_hp(i),int(hp[i])+7)
	return true

func learn(i:int,branch:int)->bool:
	if not owned.has(i) or battle>=0 or points<=0 or branch<0 or branch>1:return false
	if branch==0:
		if talents[i]>=3:return false
		talents[i]+=1
	else:
		if vitality[i]>=3 or talents[i]<1:return false
		vitality[i]+=1
		hp[i]=mini(max_hp(i),int(hp[i])+14)
	points-=1
	return true

func cost(i:int)->Array:
	var lv:int=building_levels[i]
	return [int(BUILDINGS[i].gold)*lv,int(BUILDINGS[i].wood)*lv,int(BUILDINGS[i].stone)*lv]

func upgrade(i:int)->bool:
	if i<0 or i>=BUILDINGS.size() or battle>=0 or building_levels[i]>=5:return false
	if i!=0 and building_levels[i]>=building_levels[0]+1:return false
	var c:Array=cost(i)
	if not spend(c):return false
	building_levels[i]+=1
	return true

func research_cost(i:int)->Array:
	var lv:int=1+int(research[i])
	return [int(RESEARCH[i].gold)*lv,int(RESEARCH[i].wood)*lv,int(RESEARCH[i].stone)*lv]

func study(i:int)->bool:
	if i<0 or i>=RESEARCH.size() or battle>=0 or research[i]>=4 or research[i]>=building_levels[0]:return false
	if not spend(research_cost(i)): return false
	research[i]+=1
	if i==2: heal()
	return true

func spend(c:Array)->bool:
	if gold<c[0] or wood<c[1] or stone<c[2]:return false
	gold-=c[0]
	wood-=c[1]
	stone-=c[2]
	return true

func produce(dt:float):
	if battle>=0 or dt<=0 or not is_finite(dt):return
	advance_orders(dt)
	if caravan_route>=0:caravan_remaining=maxf(0,caravan_remaining-dt)
	var work:Array=worker_output()
	production+=dt
	while production>=20:
		production-=20
		wood=mini(1000000,wood+int(building_levels[1])*3+int(research[1])*3+int(facilities[2])*2+work[1])
		stone=mini(1000000,stone+int(building_levels[2])*2+int(research[1])*2+int(facilities[2])+work[2])
		gold=mini(1000000,gold+int(building_levels[0])*2+int(research[1])*2+work[0])

func gather(i:int)->bool:
	if dungeon>=0 or i<0 or i>=RESOURCES.size() or resource_region(i)!=region or gathered.has(i) or battle>=0:return false
	var r:Dictionary=RESOURCES[i]
	if position.distance_to(point(r.pos))>1.3:return false
	match r.type:
		"wood":wood=mini(1000000,wood+r.amount)
		"stone":stone=mini(1000000,stone+r.amount)
		"gold":gold=mini(1000000,gold+r.amount)
	gathered.append(i)
	advance_quest()
	return true

static func point(p:Array)->Vector2:
	return Vector2(float(p[0]),float(p[1]))

func begin(i:int)->bool:
	if dungeon>=0 or i<0 or i>=ENEMIES.size() or enemy_region(i)!=region or defeated.has(i) or battle>=0:return false
	if i==15 and (act_choices[3]<0 or not [12,13,14].all(func(n):return defeated.has(n))):return false
	if position.distance_to(point(ENEMIES[i].pos))>float(ENEMIES[i].radius)+0.4:return false
	battle=i
	last_loot=-1
	enemy_hp=int(enemy_data(i).hp)
	turn=0
	reset_combat()
	result="Do boju!"
	prepare_initiative()
	return true

func dungeon_unlocked(i:int)->bool:
	if i<0 or i>=Frontier.REALMS or i>highest_region():return false
	return frontier_sites.has(Frontier.ids(i)[2]) if i>=4 else discovered.has(int(Dungeon.MAPS[i].required))

func activate_rune(i:int)->bool:
	if dungeon<0 or dungeon>=Frontier.REALMS or battle>=0 or i<0 or i>=3 or rune_progress[dungeon]>=3:return false
	if position.distance_to(Dungeon.RUNES[i])>1.25:return false
	var expected:int=Dungeon.RUNE_ORDER[dungeon][rune_progress[dungeon]]
	rune_progress[dungeon]=rune_progress[dungeon]+1 if i==expected else (1 if i==Dungeon.RUNE_ORDER[dungeon][0] else 0)
	return true

func lower_unlocked(r:int)->bool:
	return r>=0 and r<Frontier.REALMS and rune_progress[r]==3 and dungeon_defeated.has(Dungeon.entrance_boss(r))

func change_floor()->bool:
	if dungeon<0 or battle>=0:return false
	if dungeon<Frontier.REALMS:
		if not lower_unlocked(dungeon) or position.distance_to(Dungeon.STAIR)>1.3:return false
		dungeon+=Frontier.REALMS
		position=Vector2(3,3)
	else:
		if position.distance_to(Vector2(3,3))>1.3:return false
		dungeon-=Frontier.REALMS
		position=Dungeon.STAIR
	return true

func enter_dungeon(i:int)->bool:
	if dungeon>=0 or battle>=0 or i!=region or not dungeon_unlocked(i):return false
	if position.distance_to(point(Dungeon.MAPS[i].entry))>1.55:return false
	world_return=position
	dungeon=i
	position=Vector2(3,3)
	last_loot=-1
	return true

func leave_dungeon()->bool:
	if dungeon<0 or battle>=0:return false
	dungeon=-1
	position=world_return
	heal()
	return true

func enemy_data(id:int)->Dictionary:
	if id in [Endgame.BATTLE_DAILY,Endgame.BATTLE_EXPEDITION] or (id>=Frontier.BATTLE_OFFSET and id<Frontier.BATTLE_OFFSET+Frontier.TOTAL):return group_foe(foe_target)
	var e:Dictionary=(Dungeon.ENEMIES[Dungeon.from_battle(id)] if Dungeon.is_battle(id) else ENEMIES[id]).duplicate()
	if id==15 and act_claimed[2]>0:
		if act_choices[2]==0:e.armor-=12
		else:e.atk-=12
	if late_act_claimed[0]>0 and Dungeon.is_battle(id) and Dungeon.from_battle(id) in [Dungeon.entrance_boss(5),Dungeon.entrance_boss(11)]:
		if late_act_choices[0]==0:e.armor=maxi(0,e.armor-8)
		else:e.atk=maxi(1,e.atk-12)
	var diff:Dictionary=Tactics.DIFFICULTIES[combat_difficulty()]
	var realm_id:int=Dungeon.realm(Dungeon.enemy_dungeon(Dungeon.from_battle(id))) if Dungeon.is_battle(id) else enemy_region(id)
	var scale:float=ng_plus_scale(realm_id)
	e.hp=roundi(e.hp*diff.hp*scale)
	e.atk=roundi(e.atk*diff.atk*sqrt(scale))
	e.gold=roundi(e.gold*diff.reward)
	e.xp=roundi(e.xp*diff.reward)
	return e

func dungeon_outer_cleared(i:int)->bool:
	return dungeon_defeated.has(i*4+3) if i<4 else dungeon_defeated.has(Dungeon.entrance_boss(i))

func dungeon_cleared(i:int)->bool:
	return i>=0 and i<Dungeon.MAPS.size() and Dungeon.enemy_ids(i).all(func(j):return dungeon_defeated.has(j))

func begin_dungeon(i:int)->bool:
	if dungeon<0 or battle>=0 or i<0 or i>=Dungeon.ENEMIES.size() or Dungeon.enemy_dungeon(i)!=dungeon or dungeon_defeated.has(i):return false
	for j in Dungeon.prerequisites(i):
		if not dungeon_defeated.has(j):return false
	var e:Dictionary=Dungeon.ENEMIES[i]
	if position.distance_to(point(e.pos))>float(e.radius)+0.4:return false
	battle=Dungeon.battle_id(i)
	enemy_hp=int(enemy_data(battle).hp)
	turn=0
	last_loot=-1
	reset_combat()
	result="Do boju!"
	prepare_initiative()
	return true

func open_chest(i:int)->bool:
	if dungeon<0 or battle>=0 or i<0 or i>=Dungeon.CHESTS.size() or Dungeon.chest_dungeon(i)!=dungeon or dungeon_chests.has(i):return false
	if dungeon>=Frontier.REALMS and i==Dungeon.chest_ids(dungeon)[-1] and not dungeon_cleared(dungeon):return false
	var c:Dictionary=Dungeon.CHESTS[i]
	if position.distance_to(point(c.pos))>0.85:return false
	dungeon_chests.append(i)
	gold=mini(1000000,gold+int(c.gold))
	grant_item(int(c.loot),true)
	return true

func trigger_trap(i:int)->bool:
	if dungeon<0 or battle>=0 or i<0 or i>=Dungeon.TRAPS.size() or Dungeon.trap_dungeon(i)!=dungeon or dungeon_traps.has(i):return false
	var t:Dictionary=Dungeon.TRAPS[i]
	if position.distance_to(point(t.pos))>0.42:return false
	for hero in party:
		if hp[hero]>0:hp[hero]=maxi(1,int(hp[hero])-int(t.damage))
	dungeon_traps.append(i)
	return true

func win(e:Dictionary)->String:
	if endgame_active():return _win_endgame()
	last_final_hp=hp.duplicate()
	var id:int=battle
	var in_dungeon:bool=Dungeon.is_battle(id)
	if frontier_active():
		frontier_defeated.append(id-Frontier.BATTLE_OFFSET)
		grant_item(int(e.loot),true)
	elif in_dungeon:
		var di:int=Dungeon.from_battle(id)
		dungeon_defeated.append(di)
		grant_item(int(e.loot),true)
	else:
		defeated.append(id)
		grant_item(int(Loot.WORLD_DROPS[id]),true)
	var credited_gold:int=mini(1000000-gold,int(e.gold))
	gold+=credited_gold
	battle=-1
	var before:int=level
	var credited_xp:int=gain_xp(int(e.xp))
	if not in_dungeon or level>before or dungeon_cleared(dungeon) or Dungeon.is_boss(Dungeon.from_battle(id)):
		heal()
	else:
		for i in party:hp[i]=mini(max_hp(i),maxi(1,int(hp[i]))+roundi(max_hp(i)*.27))
	advance_quest()
	result="Zwycięstwo! +%d złota, +%d EXP"%[credited_gold,credited_xp]
	if last_loot>=0:result+=" • "+Loot.ITEMS[last_loot].name+" („"+Kit.label(last_roll)+"”)"
	else:result+=" • Pełny stos łupu"
	return result

func fight_round()->String:
	if battle<0 or frontier_active():return ""
	turn+=1
	var e:Dictionary=enemy_data(battle)
	var damage:int=0
	var alive:Array=party.filter(func(i): return hp[i]>0)
	if alive.is_empty():return lose()
	last_casts.clear()
	# Select only ready, living active heroes; never duplicate a queued cast.
	var casts:Array=queued_skills.duplicate()
	if auto_skills:
		for i in alive:
			if can_cast(i):casts.append(i)
	queued_skills.clear()
	# Setups resolve first so the same round can exploit their synergies.
	for i in [8,4,0,5,6,9,3,1,7,2]:
		if casts.has(i) and alive.has(i) and cooldowns[i]==0:
			damage+=cast_skill(i,alive)
	damage+=status("burn")+status("bleed")+status("poison")
	var corrosion:int=5+int(talents[8])*3 if alive.has(8) else 0
	var armor:int=maxi(0,int(e.armor)-corrosion-status("vulnerable"))
	if e.pattern=="guard" and turn%3==0:armor+=10
	for i in alive:
		var d:int=attack(i)+status("rally")
		var rank:int=talents[i]
		if i==1 and turn%3==0:d=d*2+rank*8
		if i==3 and turn%3==0:d+=18+rank*12
		if i==4 and hp[i]<max_hp(i)/2:d+=15+rank*10
		if i==7 and turn==1:d*=2+rank
		if e.pattern in ["frost","blizzard"] and turn%4==0:d=roundi(d*0.65)
		if alive.has(9) and turn%3==0:d+=5+int(talents[9])*3
		if turn==1:d+=effect_power(i,"first")
		if turn%3==0:d+=effect_power(i,"crit")+effect_power(i,"burn")
		var actual_damage:int=maxi(1,d-armor)
		damage+=actual_damage
		var drain:int=effect_power(i,"leech")
		if drain>0:hp[i]=mini(max_hp(i),int(hp[i])+mini(actual_damage,drain))
	last_damage=damage
	enemy_hp=maxi(0,enemy_hp-damage)
	if enemy_hp==0:return win(e)
	var pattern:String=enemy_response(e,alive)
	if battle<0:return result
	for i in HEROES.size():
		if cooldowns[i]>0 and not last_casts.has(i):cooldowns[i]-=1
	expire_statuses()
	result="Runda %d · %d obr.%s"%[turn,damage,pattern]
	return result

func enemy_response(e:Dictionary,alive:Array,round_passives:bool=true)->String:
	var before_hp:Array=hp.duplicate()
	counter_pattern=String(e.pattern)
	if not frontier_active():counter_foe_id=0
	var target:int=choose_enemy_target(e,alive)
	var frost:int=0
	if turn%3==0:
		for i in alive:frost+=effect_power(i,"frost")
	var cover:int=0
	if initiative_mode and front_rank(target):
		cover=2+tree_bonus(target,"front_guard")
		for hero in living_front():
			if hero!=target:cover+=tree_bonus(hero,"ally_front_guard")
	var area:bool=(e.pattern=="tide" and turn%4==0) or (e.pattern in ["cleave","blizzard","inferno"] and turn%3==0)
	var armor_id:int=equipment[target*3+1]
	var trigger:bool=not area and armor_id in [9,10] and legendary_rounds[target]!=turn
	if trigger:
		legendary_rounds[target]=turn
		if armor_id==9:cover+=6
	var hit:int=maxi(1,int(e.atk)-defense(target)-cover-effect_power(target,"ward")-mini(25,frost)-status("shield")-status("slow"))
	if alive.has(0) and turn%3==0:hit=maxi(1,roundi(hit*(0.55-float(talents[0])*0.08)))
	last_hit=hit
	var pattern:String=""
	if e.pattern=="tide" and turn%4==0:
		for i in alive:hp[i]=maxi(0,int(hp[i])-maxi(1,roundi(hit*.52)-effect_power(i,"ward")))
		pattern=" • przypływ"
	elif e.pattern=="tide" and turn%4==2:
		hp[target]=maxi(0,int(hp[target])-hit)
		enemy_hp=mini(int(e.hp),enemy_hp+roundi(hit*.42))
		pattern=" • topiel"
	elif e.pattern in ["cleave","blizzard","inferno"] and turn%3==0:
		for i in alive:hp[i]=maxi(0,int(hp[i])-maxi(1,roundi(hit*0.45)-effect_power(i,"ward")))
		pattern=" • fala"
	elif e.pattern=="drain" and turn%3==0:
		hp[target]=maxi(0,int(hp[target])-hit)
		enemy_hp=mini(int(e.hp),enemy_hp+roundi(hit*0.7))
		pattern=" • wysysanie"
	else:
		hp[target]=maxi(0,int(hp[target])-hit)
		if e.pattern in ["frost","blizzard"] and turn%4==0:pattern=" • mróz"
	if e.pattern=="inferno" and turn%5==0:
		for i in alive:hp[i]=maxi(0,int(hp[i])-12)
		pattern=" • pożoga"
	counter_damage.clear()
	for i in alive:
		if hp[i]<before_hp[i]:counter_damage[i]=int(before_hp[i])-int(hp[i])
	if party.all(func(i):return hp[i]<=0):
		lose()
		return pattern
	if trigger:
		if armor_id==9:apply_status("slow",2,8)
		else:apply_status("burn",2,5)
	if round_passives:party_round_passives(alive)
	hit_selected(effect_power(target,"thorns")+(tree_bonus(target,"front_thorns") if front_rank(target) else 0),e)
	return pattern

func party_round_passives(alive:Array):
	if alive.has(2) and hp[2]>0 and turn%2==0:
		heal_weakest(alive,tree_heal(2,alive,18+int(talents[2])*8+int(research[2])*4+effect_power(2,"healing")+3*attribute(2,4)))
	if alive.has(5) and hp[5]>0 and turn%3==0:
		for i in alive:
			if hp[i]>0:hp[i]=mini(max_hp(i),int(hp[i])+8+int(talents[5])*4+int(research[2])*4+effect_power(5,"healing")+3*attribute(5,4)+tree_bonus(5,"healing"))
	if alive.has(6) and hp[6]>0 and turn%2==0:
		heal_weakest(alive,tree_heal(6,alive,22+int(talents[6])*9+int(research[2])*4+effect_power(6,"healing")+3*attribute(6,4)))
	if status("renew")>0:heal_weakest(alive,status("renew"))
	for i in alive:
		if hp[i]>0:hp[i]=mini(max_hp(i),int(hp[i])+effect_power(i,"regen"))

func heal_weakest(alive:Array,amount:int):
	var best:int=-1
	var ratio:float=1.0
	for i in alive:
		if hp[i]>0 and float(hp[i])/max_hp(i)<ratio:
			best=i
			ratio=float(hp[i])/max_hp(i)
	if best>=0:hp[best]=mini(max_hp(best),int(hp[best])+amount)

func lose()->String:
	if endgame_active():
		last_final_hp=hp.duplicate()
		battle=-1;active_daily_day=-1;active_expedition_tier=0
		position=Vector2(4,4)
		heal()
		result="Odwrót do obozu — nagroda nie została odebrana. Możesz spróbować ponownie."
		return result
	last_final_hp=hp.duplicate()
	battle=-1
	if dungeon>=0:leave_dungeon()
	else:position=Vector2(4,4)
	heal()
	result="Odwrót do obozu — spróbuj ulepszyć drużynę."
	return result

func advance_quest():
	if quest==0 and gathered.size()>=2:
		quest=1
		gold=mini(1000000,gold+25)
	if quest==1 and defeated.has(0):
		quest=2
		wood=mini(1000000,wood+20)
		stone=mini(1000000,stone+15)
	if quest==2 and defeated.has(3):
		quest=3
		gold=mini(1000000,gold+100)
	if quest==3 and defeated.has(7):
		quest=4
		gold=mini(1000000,gold+150)
	if quest==4 and defeated.has(11):
		quest=5
		gold=mini(1000000,gold+300)
	if quest==5 and defeated.has(15):
		quest=6
		gold=mini(1000000,gold+400)

func side_ready(i:int)->bool:
	if i<0 or i>=4:return false
	var n:int=gathered.filter(func(j): return resource_region(j)==i).size()
	if n<int(REGIONS[i].resource_count):return false
	if i==0:return true
	return defeated.has(i*4) and defeated.has(i*4+1)

func interact_npc()->int:
	if region>=4 or dungeon>=0 or battle>=0 or position.distance_to(NPC_POS)>1.45:return -1
	if sidequests[region]==0:
		sidequests[region]=1
		return 1
	if sidequests[region]==1 and side_ready(region):
		sidequests[region]=2
		gold=mini(1000000,gold+int(REGIONS[region].reward))
		points=mini(1000000,points+1)
		return 2
	return 0

func gain_xp(amount:int)->int:
	# The serialized fields are bounded. Award what fits, then apply real
	# level-up thresholds without ever creating an unloadable save.
	var credited:int=clampi(amount,0,1000000)
	xp+=credited
	while level<1000000 and xp>=level*45:
		xp-=level*45
		level+=1
		points=mini(1000000,points+2)
	var overflow:int=maxi(0,xp-1000000)
	xp-=overflow
	return maxi(0,credited-overflow)

func discover(i:int)->bool:
	if dungeon>=0 or i<0 or i>=DISCOVERIES.size() or discovery_region(i)!=region or battle>=0 or discovered.has(i):return false
	if position.distance_to(point(DISCOVERIES[i].pos))>1.5:return false
	var reward:Array=DISCOVERIES[i].reward
	gold=mini(1000000,gold+int(reward[0]))
	wood=mini(1000000,wood+int(reward[1]))
	stone=mini(1000000,stone+int(reward[2]))
	var before:int=level
	gain_xp(int(reward[3]))
	points=mini(1000000,points+int(reward[4]))
	if level>before:heal()
	discovered.append(i)
	return true

var tracked_task:int=0

func task_pin(i:int)->bool:
	if i<0 or i>4 or battle>=0:return false
	tracked_task=i
	tracked_companion=-1
	tracked_faction=-1
	return true

func task_place(kind:String,id:int,realm:int,goal:String)->Dictionary:
	var pos:Vector2=NPC_POS
	match kind:
		"enemy":pos=point(ENEMIES[id].pos)
		"resource":pos=point(RESOURCES[id].pos)
		"poi":pos=point(DISCOVERIES[id].pos)
	return {"kind":kind,"id":id,"region":realm,"pos":pos,"goal":goal,"done":false}

func next_resource(realm:int,goal:String)->Dictionary:
	for i in range(realm*8,realm*8+8):
		if not gathered.has(i):return task_place("resource",i,realm,goal)
	return task_place("npc",0,realm,"Wróć do "+REGIONS[realm].npc)

func next_enemy(ids:Array,realm:int)->Dictionary:
	for i in ids:
		if not defeated.has(i):return task_place("enemy",i,realm,"Pokonaj: "+ENEMIES[i].name)
	return task_place("npc",0,realm,"Wróć do "+REGIONS[realm].npc)

func next_discovery(ids:Array,realm:int)->Dictionary:
	for i in ids:
		if not discovered.has(i):return task_place("poi",i,realm,"Zbadaj: "+DISCOVERIES[i].name)
	return task_place("npc",0,realm,"Wróć do "+REGIONS[realm].npc)

func act_target(realm:int)->Dictionary:
	if act_claimed[realm]>0:return {"done":true,"goal":"Akt ukończony"}
	if act_choices[realm]<0:return task_place("npc",0,realm,"Wybierz decyzję u "+REGIONS[realm].npc)
	if act_ready(realm):return task_place("npc",0,realm,"Odbierz nagrodę u "+REGIONS[realm].npc)
	var choice:int=act_choices[realm]
	match realm:
		0:
			if choice==0:return next_resource(0,"Zbierz cztery złoża w Dolinie")
			return next_enemy([0,1],0)
		1:
			if choice==0:return next_resource(1,"Zbierz trzy złoża w Przełęczach")
			return next_enemy([4,5],1)
		2:
			if choice==1 and not [10,11].all(func(n):return discovered.has(n)):return next_discovery([10,11],2)
			return next_enemy([10,11] if choice==0 else [11],2)
		3:
			if choice==1 and not [12,13,14,15].all(func(n):return discovered.has(n)):return next_discovery([12,13,14,15],3)
			return next_enemy([12,13,14,15],3)
	return {"done":true,"goal":"Brak dalszego celu"}

func task_target(i:int)->Dictionary:
	if region>=4 and i==1:return late_act_target(region)
	if region>=4 and i in [2,3]:
		var site:int=Frontier.ids(region)[2 if i!=3 else 4]
		var g:Dictionary=Frontier.site(site)
		if not frontier_sites.has(site):return {"kind":"frontier_site","id":site,"region":region,"pos":point(g.pos),"goal":"Zbadaj: "+g.name,"done":false}
		if i==1 and not dungeon_cleared(region):return {"kind":"gate","id":region,"region":region,"pos":point(Dungeon.MAPS[region].entry),"goal":"Wejdź do lochu i pokonaj straż","done":false}
		if i==2 and not frontier_defeated.has(Frontier.ids(region)[7]):
			var enemy:int=Frontier.ids(region)[7]
			return {"kind":"frontier_enemy","id":enemy,"region":region,"pos":point(Frontier.group(enemy).pos),"goal":"Pokonaj elitę: "+Frontier.group(enemy).name,"done":false}
		return {"done":true,"goal":"Cel wyprawy ukończony"}
	match i:
		0:
			match quest:
				0:return next_resource(0,"Zbierz dwa złoża")
				1:return next_enemy([0],0)
				2:return next_enemy([1,2,3],0)
				3:return next_enemy([4,5,6,7],1)
				4:return next_enemy([8,9,10,11],2)
				5,6:
					if act_claimed[2]==0:return act_target(2)
					if act_claimed[3]==0:return act_target(3)
					if late_act_claimed[0]==0:return late_act_target(4)
					if late_act_claimed[1]==0:return late_act_target(5)
					return {"done":true,"goal":"Kampania ukończona"}
		1:return act_target(region)
		2:
			if sidequests[region]==2:return {"done":true,"goal":"Zadanie ukończone"}
			if sidequests[region]==0:return task_place("npc",0,region,"Przyjmij zadanie u "+REGIONS[region].npc)
			if side_ready(region):return task_place("npc",0,region,"Odbierz nagrodę u "+REGIONS[region].npc)
			var n:int=gathered.filter(func(j):return resource_region(j)==region).size()
			if n<int(REGIONS[region].resource_count):return next_resource(region,"Zbierz złoża %d/%d"%[n,REGIONS[region].resource_count])
			return next_enemy([region*4,region*4+1],region)
		3:
			for j in range(region*2,region*2+2):
				if tale_choices[j]<0:return task_place("poi",Chronicle.TALES[j].site,region,"Opowieść: "+Chronicle.TALES[j].title)
			return {"done":true,"goal":"Obie opowieści ukończone"}
		4:
			for j in Frontier.ids(region):
				for kind in ["frontier_site","frontier_enemy","frontier_cache"]:
					var visited:bool=frontier_sites.has(j) if kind=="frontier_site" else frontier_defeated.has(j) if kind=="frontier_enemy" else frontier_caches.has(j)
					if visited:continue
					var d:Dictionary=Frontier.site(j) if kind=="frontier_site" else Frontier.group(j) if kind=="frontier_enemy" else Frontier.cache(j)
					return {"kind":kind,"id":j,"region":region,"pos":point(d.pos),"goal":("Zbadaj: "+d.name if kind=="frontier_site" else "Pokonaj oddział: "+d.name if kind=="frontier_enemy" else "Zbierz zapasy"),"done":false}
			return {"done":true,"goal":"Pogranicze oczyszczone"}
	return {"done":true,"goal":"Brak celu"}

var explored_chunks:Array=[]
var explored_lookup:Dictionary={}
var dungeon_seen:Array=[]
var dungeon_seen_lookup:Dictionary={}

func dungeon_chunk_id(d:int,p:Vector2)->int:
	return d*49+clampi(floori(p.y/5),0,6)*7+clampi(floori(p.x/5),0,6)

func dungeon_explored(d:int,p:Vector2)->bool:
	return p.x>=0 and p.y>=0 and p.x<Dungeon.SIZE and p.y<Dungeon.SIZE and dungeon_seen_lookup.has(dungeon_chunk_id(d,p))

func reveal_dungeon():
	if dungeon<0 or battle>=0:return
	for y in range(clampi(floori((position.y-6)/5),0,6),clampi(floori((position.y+6)/5),0,6)+1):
		for x in range(clampi(floori((position.x-6)/5),0,6),clampi(floori((position.x+6)/5),0,6)+1):
			var id:int=dungeon*49+y*7+x
			if not dungeon_seen_lookup.has(id):
				dungeon_seen_lookup[id]=true
				dungeon_seen.append(id)

func next_dungeon_enemy()->int:
	if dungeon<0:return -1
	for i in Dungeon.enemy_ids(dungeon):
		if not dungeon_defeated.has(i) and Dungeon.prerequisites(i).all(func(j):return dungeon_defeated.has(j)):return i
	return -1

func reveal_world():
	if battle>=0:return
	if dungeon>=0:
		reveal_dungeon()
		return
	var x0:int=clampi(floori((position.x-13)/Frontier.CHUNK),0,Frontier.CHUNKS-1)
	var x1:int=clampi(floori((position.x+13)/Frontier.CHUNK),0,Frontier.CHUNKS-1)
	var y0:int=clampi(floori((position.y-13)/Frontier.CHUNK),0,Frontier.CHUNKS-1)
	var y1:int=clampi(floori((position.y+13)/Frontier.CHUNK),0,Frontier.CHUNKS-1)
	for y in range(y0,y1+1):
		for x in range(x0,x1+1):
			var id:int=region*Frontier.CHUNKS*Frontier.CHUNKS+y*Frontier.CHUNKS+x
			if not explored_lookup.has(id):
				explored_lookup[id]=true
				explored_chunks.append(id)

func is_explored(r:int,p:Vector2)->bool:
	if p.x<0 or p.y<0 or p.x>=Frontier.SIZE or p.y>=Frontier.SIZE:return false
	return explored_lookup.has(Frontier.chunk_id(r,p))

func snapshot()->Dictionary:
	return {"version":VERSION,"daily_last_day":daily_last_day,"daily_wins":daily_wins,"expedition_best":expedition_best,"ng_plus_tier":ng_plus_tier,"late_act_choices":late_act_choices.duplicate(),"late_act_claimed":late_act_claimed.duplicate(),"companion_choices":companion_choices.duplicate(),"companion_claimed":companion_claimed.duplicate(),"faction_reward_claimed":faction_reward_claimed.duplicate(),"tracked_companion":tracked_companion,"tracked_faction":tracked_faction,"rune_progress":rune_progress.duplicate(),"village_buildings":village_buildings.duplicate(),"worker_total":worker_total,"workers":workers.duplicate(),"potions":potions,"brewed_total":brewed_total,"caravan_route":caravan_route,"caravan_remaining":caravan_remaining,"caravan_completed":caravan_completed,"tempered_total":tempered_total,"village_contracts":village_contracts.duplicate(),"village_goals":village_goals.duplicate(),"item_variants":item_variants.duplicate(true),"equipment_rolls":equipment_rolls.duplicate(),"tree_ranks":tree_ranks.duplicate(),"auto_battle":auto_battle,"battle_fast":battle_fast,"dungeon_seen":dungeon_seen.duplicate(),"explored_chunks":explored_chunks.duplicate(),"frontier_defeated":frontier_defeated.duplicate(),"frontier_sites":frontier_sites.duplicate(),"frontier_caches":frontier_caches.duplicate(),"tracked_task":tracked_task,"attributes":attributes.duplicate(),"difficulty":difficulty,"tale_choices":tale_choices.duplicate(),"act_choices":act_choices.duplicate(),"act_claimed":act_claimed.duplicate(),"facilities":facilities.duplicate(),"production":production,"orders":orders.duplicate(true),"completed_orders":completed_orders,"contracts":contracts.duplicate(),"order_goal":order_goal,"auto_skills":auto_skills,"gold":gold,"wood":wood,"stone":stone,"level":level,"xp":xp,"building_levels":building_levels.duplicate(),"party":party.duplicate(),"owned":owned.duplicate(),"gear":gear.duplicate(),"talents":talents.duplicate(),"vitality":vitality.duplicate(),"points":points,"research":research.duplicate(),"defeated":defeated.duplicate(),"gathered":gathered.duplicate(),"discovered":discovered.duplicate(),"item_counts":item_counts.duplicate(),"equipment":equipment.duplicate(),"dungeon":dungeon,"world_return":[world_return.x,world_return.y],"dungeon_defeated":dungeon_defeated.duplicate(),"dungeon_chests":dungeon_chests.duplicate(),"dungeon_traps":dungeon_traps.duplicate(),"hp":hp.duplicate(),"pos":[position.x,position.y],"quest":quest,"region":region,"sidequests":sidequests.duplicate()}

static func valid_int(v,lo:int,hi:int)->bool:
	return typeof(v) in [TYPE_INT,TYPE_FLOAT] and v>=lo and v<=hi and v==int(v)

static func valid_fixed(v,n:int,lo:int,hi:int)->bool:
	if not v is Array or v.size()!=n:return false
	return v.all(func(i):return valid_int(i,lo,hi))

static func valid_ids(v,max_id:int,max_size:int)->bool:
	if not v is Array or v.size()>max_size:return false
	var seen:Array=[]
	for i in v:
		if not valid_int(i,0,max_id-1) or seen.has(i):return false
		seen.append(i)
	return true

func restore(original:Dictionary)->bool:
	var data:Dictionary=original.duplicate(true)
	var legacy:bool=data.get("version") in [1,2,3]
	if data.get("version")==1:
		if not valid_fixed(data.get("gear"),6,0,5) or not valid_int(data.get("level"),1,1000000) or not valid_int(data.get("quest"),0,3) or not valid_ids(data.get("party"),6,6) or not valid_ids(data.get("defeated"),4,4) or not valid_ids(data.get("gathered"),8,8):return false
		data.gear.append_array([0,0,0,0])
		data.owned=data.party.duplicate()
		data.talents=[0,0,0,0,0,0,0,0,0,0]
		data.vitality=data.talents.duplicate()
		data.points=(int(data.level)-1)*2
		data.research=[0,0,0]
		data.region=0
		data.sidequests=[0,0,0]
		data.version=2
	if data.get("version")==2:
		data.discovered=[]
		data.version=3
	if data.get("version")==3:
		if not valid_ids(data.get("defeated"),ENEMIES.size(),ENEMIES.size()):return false
		data.item_counts=[]
		data.item_counts.resize(Loot.ITEMS.size())
		data.item_counts.fill(0)
		for i in data.defeated:data.item_counts[Loot.WORLD_DROPS[int(i)]]+=1
		data.equipment=[]
		data.equipment.resize(HEROES.size()*3)
		data.equipment.fill(-1)
		data.dungeon=-1
		data.world_return=[4,4]
		data.dungeon_defeated=[]
		data.dungeon_chests=[]
		data.dungeon_traps=[]
		data.hp=[]
		data.version=4
	if data.get("version")==4:
		data.facilities=[0,0,0]
		data.orders=[]
		data.completed_orders=0
		data.contracts=[0,0,0]
		data.order_goal=0
		data.production=0.0
		data.version=5
	if data.get("version")==5:
		if valid_fixed(data.get("sidequests"),3,0,2):data.sidequests.append(0)
		# Also tolerate v1–v4 migration fixtures that already hold four slots.
		data.act_choices=[-1,-1,-1,-1]
		data.act_claimed=[0,0,0,0]
		data.version=6
	if data.get("version")==6:
		data.tale_choices=[-1,-1,-1,-1,-1,-1,-1,-1]
		data.version=7
	if data.get("version")==7:
		data.difficulty=1
		data.version=8
	if data.get("version")==8:
		data.attributes=[]
		data.attributes.resize(HEROES.size()*6)
		data.attributes.fill(0)
		data.version=9
	if data.get("version")==9:
		data.frontier_defeated=[]
		data.frontier_sites=[]
		data.frontier_caches=[]
		data.version=10
	var old_map:bool=data.get("version")==10
	if old_map:
		data.explored_chunks=[]
		data.dungeon_seen=[]
		data.version=11
	if data.get("version")==11:
		data.auto_battle=false
		data.battle_fast=false
		data.version=12
	if data.get("version")==12:
		if not valid_ids(data.get("party"),HEROES.size(),6):return false
		if data.party.size()>PARTY_CAP:
			var former:Array=data.party.duplicate()
			data.party.resize(PARTY_CAP)
			if not legacy and data.get("hp") is Array and data.hp.size()==HEROES.size() and data.hp.all(func(n):return typeof(n) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(n))):
				if not data.party.any(func(i):return data.hp[int(i)]>0):
					for i in former.slice(PARTY_CAP):
						if data.hp[int(i)]>0:
							data.party[PARTY_CAP-1]=i
							break
		data.version=13
	if data.get("version")==13:
		data.tree_ranks=[]
		data.tree_ranks.resize(HEROES.size()*2)
		data.tree_ranks.fill(0)
		data.version=14
	if data.get("version")==14:
		data.item_variants=Kit.empty_counts()
		data.equipment_rolls=[];data.equipment_rolls.resize(HEROES.size()*3);data.equipment_rolls.fill(0)
		data.version=15
	if data.get("version")==15:
		data.village_buildings=[0,0,0,0];data.worker_total=2;data.workers=[0,0,0];data.potions=0;data.brewed_total=0
		data.caravan_route=-1;data.caravan_remaining=0.0;data.caravan_completed=0;data.tempered_total=0
		data.village_contracts=[0,0,0,0,0,0];data.village_goals=[0,0,0,0,0,0];data.version=16
	if data.get("version")==16:
		data.rune_progress=[0,0,0,0,0,0];data.version=17
	if data.get("version")==17:
		data.late_act_choices=[-1,-1];data.late_act_claimed=[0,0]
		data.companion_choices=[-1,-1,-1,-1,-1,-1,-1,-1,-1,-1];data.companion_claimed=[0,0,0,0,0,0,0,0,0,0]
		data.faction_reward_claimed=[0,0];data.tracked_companion=-1;data.tracked_faction=-1;data.version=18
	if data.get("version")==18:
		data.daily_last_day=-1;data.daily_wins=0;data.expedition_best=0;data.ng_plus_tier=0;data.version=19
	if data.get("version")!=VERSION:return false
	if not valid_int(data.get("daily_last_day"),-1,Endgame.MAX_DAY) or not valid_int(data.get("daily_wins"),0,1000000) or not valid_int(data.get("expedition_best"),0,Endgame.MAX_TIER) or not valid_int(data.get("ng_plus_tier"),0,Endgame.MAX_NG):return false
	if (data.daily_last_day==-1)!=(data.daily_wins==0) or data.daily_wins>data.daily_last_day+1:return false
	if not valid_fixed(data.get("late_act_choices"),2,-1,1) or not valid_fixed(data.get("late_act_claimed"),2,0,1):return false
	if data.ng_plus_tier==0 and data.late_act_claimed[1]==0 and (data.daily_wins>0 or data.expedition_best>0):return false
	if not valid_fixed(data.get("companion_choices"),HEROES.size(),-1,1) or not valid_fixed(data.get("companion_claimed"),HEROES.size(),0,1):return false
	if not valid_fixed(data.get("faction_reward_claimed"),Narrative.FACTIONS.size(),0,1):return false
	if not valid_int(data.get("tracked_companion"),-1,HEROES.size()-1) or not valid_int(data.get("tracked_faction"),-1,Narrative.FACTIONS.size()-1) or (data.tracked_companion>=0 and data.tracked_faction>=0):return false
	if not valid_fixed(data.get("rune_progress"),Frontier.REALMS,0,3):return false
	if not data.get("auto_battle",false) is bool or not data.get("battle_fast",false) is bool:return false
	if not valid_ids(data.get("explored_chunks"),Frontier.REALMS*Frontier.CHUNKS*Frontier.CHUNKS,Frontier.REALMS*Frontier.CHUNKS*Frontier.CHUNKS) or not valid_ids(data.get("dungeon_seen",[]),Dungeon.MAPS.size()*49,Dungeon.MAPS.size()*49):return false
	for key in ["frontier_defeated","frontier_sites","frontier_caches"]:
		if not valid_ids(data.get(key),Frontier.TOTAL,Frontier.TOTAL):return false
	if not valid_fixed(data.get("attributes"),HEROES.size()*6,0,ATTRIBUTE_CAP) or not valid_int(data.get("tracked_task",0),0,4):return false
	if not valid_int(data.get("difficulty"),0,Tactics.DIFFICULTIES.size()-1):return false
	if not valid_fixed(data.get("tale_choices"),Chronicle.TALES.size(),-1,1):return false
	if not valid_fixed(data.get("act_choices"),4,-1,1) or not valid_fixed(data.get("act_claimed"),4,0,1):return false
	for i in range(4):
		if data.act_claimed[i]>0 and data.act_choices[i]<0:return false
	if not valid_fixed(data.get("contracts",[0,0,0]),3,0,2) or not valid_int(data.get("order_goal",0),0,1000000):return false
	if not valid_fixed(data.get("facilities"),3,0,3) or not valid_int(data.get("completed_orders"),0,1000000):return false
	if not typeof(data.get("production")) in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(data.production)) or data.production<0 or data.production>=20:return false
	if not valid_fixed(data.get("village_buildings"),4,0,3) or not valid_int(data.get("worker_total"),2,8) or not valid_fixed(data.get("workers"),3,0,8):return false
	if data.worker_total>2+2*int(data.village_buildings[0]) or int(data.workers[0])+int(data.workers[1])+int(data.workers[2])>data.worker_total:return false
	if not valid_int(data.get("potions"),0,5) or data.potions>(2+int(data.village_buildings[1]) if data.village_buildings[1]>0 else 0):return false
	for key in ["brewed_total","caravan_completed","tempered_total"]:
		if not valid_int(data.get(key),0,1000000):return false
	if data.potions>data.brewed_total:return false
	if not valid_int(data.get("caravan_route"),-1,Village.ROUTES.size()-1):return false
	if not typeof(data.get("caravan_remaining")) in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(data.caravan_remaining)) or data.caravan_remaining<0:return false
	if data.caravan_route<0 and data.caravan_remaining!=0:return false
	if data.caravan_route>=0:
		var route:Dictionary=Village.ROUTES[int(data.caravan_route)]
		if data.village_buildings[2]<route.level or data.caravan_remaining>route.seconds or data.caravan_completed>=1000000:return false
	if not valid_fixed(data.get("village_contracts"),6,0,2) or not valid_fixed(data.get("village_goals"),6,0,1000000):return false
	for i in 6:
		var goal:int=int(data.village_goals[i]);var phase:int=int(data.village_contracts[i])
		if i in [1,2,3] and phase>0:
			var counters:Array=[0,data.brewed_total,data.caravan_completed,data.tempered_total,0,0]
			if goal<=0 or goal>counters[i]+1 or (phase==2 and goal>counters[i]):return false
		elif goal!=0:return false
	if not data.get("orders") is Array or data.orders.size()>1+int(data.facilities[2]):return false
	for job in data.orders:
		if not job is Dictionary or not valid_int(job.get("id"),0,Economy.ORDERS.size()-1):return false
		var r:Dictionary=Economy.ORDERS[int(job.id)]
		if not valid_int(job.get("duration"),maxi(5,int(r.seconds)-6),int(r.seconds)) or data.facilities[1]<r.level or not typeof(job.get("remaining")) in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(job.remaining)) or job.remaining<0 or job.remaining>job.duration:return false
	if not data.get("auto_skills",true) is bool:return false
	for key in ["gold","wood","stone","xp","points"]:
		if not valid_int(data.get(key),0,1000000):return false
	if not valid_int(data.get("level"),1,1000000) or not valid_int(data.get("quest"),0,6) or not valid_int(data.get("region"),0,Frontier.REALMS-1):return false
	if not valid_fixed(data.get("tree_ranks"),HEROES.size()*2,0,3):return false
	if not data.get("pos") is Array or data.pos.size()!=2:return false
	if not valid_int(data.get("dungeon"),-1,Dungeon.MAPS.size()-1) or not valid_fixed(data.get("item_counts"),Loot.ITEMS.size(),0,999) or not valid_fixed(data.get("equipment"),HEROES.size()*3,-1,Loot.ITEMS.size()-1):return false
	if not data.get("world_return") is Array or data.world_return.size()!=2:return false
	for n in data.world_return:
		if not typeof(n) in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(n)) or n<0 or n>Frontier.SIZE-1:return false
	if not valid_fixed(data.get("equipment_rolls"),HEROES.size()*3,0,Kit.VARIANTS-1) or not data.get("item_variants") is Array or data.item_variants.size()!=Loot.ITEMS.size():return false
	var normalized_variants:Array=[]
	for id in Loot.ITEMS.size():
		if not valid_fixed(data.item_variants[id],Kit.VARIANTS-1,0,999):return false
		var sum:int=0
		for roll in range(1,Kit.VARIANTS):
			var count:int=int(data.item_variants[id][roll-1])
			if count>0 and not Kit.valid(id,roll):return false
			sum+=count
		if sum>int(data.item_counts[id]):return false
		normalized_variants.append(data.item_variants[id].map(func(n):return int(n)))
	var normalized_rolls:Array=data.equipment_rolls.map(func(n):return int(n))
	var normalized_equipment:Array=data.equipment.map(func(n):return int(n))
	var normalized_owned:Array=[]
	if data.get("owned") is Array:normalized_owned=data.owned.map(func(n):return int(n) if typeof(n) in [TYPE_INT,TYPE_FLOAT] else -1)
	for i in HEROES.size():
		var a:int=int(data.tree_ranks[i*2]);var b:int=int(data.tree_ranks[i*2+1])
		if a==3 and b==3:return false
		if maxi(a,b)>0 and (not normalized_owned.has(i) or int(data.level)<Classes.LEVELS[maxi(a,b)-1]):return false
	for index in normalized_equipment.size():
		var id:int=normalized_equipment[index]
		if id>=0 and (int(Loot.ITEMS[id].slot)!=index%3 or not normalized_owned.has(floori(index/3.0)) or normalized_equipment.count(id)>data.item_counts[id]):return false
		var roll:int=normalized_rolls[index]
		if id<0:
			if roll!=0:return false
			continue
		if not Kit.valid(id,roll):return false
		var available_count:int=int(data.item_counts[id]) if roll==0 else normalized_variants[id][roll-1]
		if roll==0:
			for n in normalized_variants[id]:available_count-=n
		var used:int=0
		for j in normalized_equipment.size():
			if normalized_equipment[j]==id and normalized_rolls[j]==roll:used+=1
		if used>available_count:return false
	for item in data.pos:
		if not typeof(item) in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(item)) or item<0 or item>Frontier.SIZE-1:return false
	if not valid_fixed(data.get("building_levels"),5,1,5) or not valid_fixed(data.get("gear"),HEROES.size(),0,5) or not valid_fixed(data.get("talents"),HEROES.size(),0,3) or not valid_fixed(data.get("vitality"),HEROES.size(),0,3) or not valid_fixed(data.get("research"),3,0,4) or not valid_fixed(data.get("sidequests"),4,0,2):return false
	for entry in [["party",HEROES.size(),PARTY_CAP],["owned",HEROES.size(),HEROES.size()],["defeated",ENEMIES.size(),ENEMIES.size()],["gathered",RESOURCES.size(),RESOURCES.size()],["discovered",DISCOVERIES.size(),DISCOVERIES.size()],["dungeon_defeated",Dungeon.ENEMIES.size(),Dungeon.ENEMIES.size()],["dungeon_chests",Dungeon.CHESTS.size(),Dungeon.CHESTS.size()],["dungeon_traps",Dungeon.TRAPS.size(),Dungeon.TRAPS.size()]]:
		if not valid_ids(data.get(entry[0]),entry[1],entry[2]):return false
	for i in Chronicle.TALES.size():
		if data.tale_choices[i]>=0 and (not data.discovered.map(func(n):return int(n)).has(Chronicle.TALES[i].site) or (i%2==1 and data.tale_choices[i-1]<0)):return false
	if data.party.is_empty() or not data.party.all(func(i):return data.owned.has(i)):return false
	for key in ["dungeon_defeated","dungeon_chests","dungeon_traps","frontier_sites"]:
		data[key]=data[key].map(func(n):return int(n))
	var normalized_defeated:Array=data.defeated.map(func(n):return int(n))
	var unlocked:int=2 if normalized_defeated.has(7) and normalized_defeated.has(3) else 1 if normalized_defeated.has(3) else 0
	if unlocked==2 and normalized_defeated.has(11) and data.act_claimed[2]>0:unlocked=3
	for i in range(unlocked+1,4):
		if data.act_choices[i]>=0 or data.act_claimed[i]>0:return false
	if data.act_claimed[2]>0 and not normalized_defeated.has(11):return false
	if data.act_claimed[3]>0 and not normalized_defeated.has(15):return false
	if unlocked==3 and normalized_defeated.has(15) and data.act_claimed[3]>0:
		unlocked=5 if data.dungeon_defeated.has(Dungeon.entrance_boss(4)) else 4
	for i in 2:
		var choice:int=int(data.late_act_choices[i]);var claimed:int=int(data.late_act_claimed[i])
		if choice>=0 and (unlocked<i+4 or data.act_claimed[3]==0 or (i==1 and data.late_act_claimed[0]==0)):return false
		if claimed>0 and (choice<0 or not Narrative.objectives_met(data,Narrative.ACTS[i].choices[choice].objectives)):return false
	for i in HEROES.size():
		var choice:int=int(data.companion_choices[i]);var claimed:int=int(data.companion_claimed[i]);var record:Dictionary=Narrative.COMPANIONS[i]
		if choice>=0 and (not normalized_owned.has(i) or data.level<record.level or unlocked<record.region):return false
		if claimed>0 and (choice<0 or not Narrative.objectives_met(data,record.choices[choice].objectives)):return false
	for i in Narrative.FACTIONS.size():
		var faction:Dictionary=Narrative.FACTIONS[i]
		if data.faction_reward_claimed[i]>0 and (unlocked<faction.region or Narrative.reputation(data,i)<faction.threshold or not data.frontier_sites.has(int(Frontier.ids(faction.region)[faction.site_local]))):return false
	if data.tracked_companion>=0:
		var i:int=int(data.tracked_companion)
		if not normalized_owned.has(i) or data.level<Narrative.COMPANIONS[i].level or unlocked<Narrative.COMPANIONS[i].region:return false
	if data.tracked_faction>=0:
		var i:int=int(data.tracked_faction);var f:Dictionary=Narrative.FACTIONS[i]
		if unlocked<f.region or Narrative.reputation(data,i)<f.threshold:return false
	if data.region>unlocked or data.discovered.any(func(i):return discovery_region(int(i))>unlocked):return false
	if old_map:
		# The previous whole 60x60 atlas was visible; keep that visibility in unlocked realms.
		for r in range(mini(unlocked+1,4)):
			for y in 6:
				for x in 6:data.explored_chunks.append(r*Frontier.CHUNKS*Frontier.CHUNKS+y*Frontier.CHUNKS+x)
	if data.explored_chunks.any(func(i):return Frontier.chunk_realm(int(i))>unlocked) or data.get("dungeon_seen",[]).any(func(i):return Dungeon.realm(floori(int(i)/49.0))>unlocked):return false
	for key in ["frontier_defeated","frontier_sites","frontier_caches"]:
		if data[key].any(func(i):return Frontier.realm(int(i))>unlocked):return false
	for realm_id in Frontier.REALMS:
		if realm_id>unlocked and data.rune_progress[realm_id]>0:return false
		for di in [realm_id,realm_id+Frontier.REALMS]:
			if di<4:continue
			var has_content:bool=Dungeon.enemy_ids(di).any(func(n):return data.dungeon_defeated.has(n)) or Dungeon.chest_ids(di).any(func(n):return data.dungeon_chests.has(n)) or Dungeon.trap_ids(di).any(func(n):return data.dungeon_traps.has(n))
			if has_content and (realm_id>unlocked or (di>=Frontier.REALMS and (data.rune_progress[realm_id]!=3 or not data.dungeon_defeated.has(Dungeon.entrance_boss(realm_id))))):return false
	if data.dungeon<0 and not Frontier.passable(Vector2i(point(data.pos).round()),int(data.region)):
		# Old edge positions (including zero) relocate to the nearest traversable cell.
		data.pos=[Frontier.nearest_walkable(point(data.pos),int(data.region)).x,Frontier.nearest_walkable(point(data.pos),int(data.region)).y]
	if data.dungeon>=0:
		if Dungeon.realm(int(data.dungeon))!=int(data.region) or not Dungeon.passable(int(data.dungeon),Vector2i(roundi(data.pos[0]),roundi(data.pos[1]))):return false
		var found:Array=data.discovered.map(func(n):return int(n))
		var realm_id:int=int(data.region)
		if realm_id<4 and not found.has(int(Dungeon.MAPS[realm_id].required)):return false
		if realm_id>=4 and not data.frontier_sites.has(Frontier.ids(realm_id)[2]):return false
		if int(data.dungeon)>=Frontier.REALMS and (data.rune_progress[realm_id]!=3 or not data.dungeon_defeated.has(Dungeon.entrance_boss(realm_id))):return false
	if not legacy:
		if not data.get("hp") is Array or data.hp.size()!=HEROES.size():return false
		for i in HEROES.size():
			var limit:int=int(HEROES[i].hp)+(int(data.level)-1)*12+int(data.gear[i])*7+int(data.vitality[i])*14+int(data.research[2])*10+12*int(data.attributes[i*6+2])+Classes.bonus(data.tree_ranks,i,"hp")
			limit+=Kit.stat(normalized_equipment,normalized_rolls,i,"hp")
			if not valid_int(data.hp[i],0,limit):return false
		if not data.party.any(func(i):return data.hp[int(i)]>0):return false
	for f in data.facilities:
		if f>data.building_levels[0]:return false
	for f in data.village_buildings:
		if f>data.building_levels[0]:return false
	if data.village_buildings[3]>0 and data.facilities[1]<=0:return false
	if data.workers[0]>2*data.building_levels[1] or data.workers[1]>2*data.building_levels[2] or data.workers[2]>2*data.facilities[0]:return false
	if data.caravan_route>=0 and Village.ROUTES[int(data.caravan_route)].region>unlocked:return false
	for job in data.orders:
		if Economy.ORDERS[int(job.id)].region>unlocked:return false
	village_buildings=data.village_buildings.map(func(v):return int(v))
	worker_total=int(data.worker_total);workers=data.workers.map(func(v):return int(v));potions=int(data.potions);brewed_total=int(data.brewed_total)
	caravan_route=int(data.caravan_route);caravan_remaining=float(data.caravan_remaining);caravan_completed=int(data.caravan_completed);tempered_total=int(data.tempered_total)
	village_contracts=data.village_contracts.map(func(v):return int(v));village_goals=data.village_goals.map(func(v):return int(v))
	facilities=data.facilities.map(func(v):return int(v))
	orders=[]
	for job in data.orders:orders.append({"id":int(job.id),"duration":int(job.duration),"remaining":float(job.remaining)})
	production=float(data.production)
	completed_orders=int(data.completed_orders)
	contracts=data.get("contracts",[0,0,0]).map(func(v):return int(v))
	order_goal=int(data.get("order_goal",0))
	gold=int(data.gold)
	wood=int(data.wood)
	stone=int(data.stone)
	level=int(data.level)
	xp=int(data.xp)
	quest=int(data.quest)
	points=int(data.points)
	region=int(data.region)
	building_levels=data.building_levels.map(func(n):return int(n))
	gear=data.gear.map(func(n):return int(n))
	talents=data.talents.map(func(n):return int(n))
	tree_ranks=data.tree_ranks.map(func(n):return int(n))
	vitality=data.vitality.map(func(n):return int(n))
	research=data.research.map(func(n):return int(n))
	party=data.party.map(func(n):return int(n))
	owned=data.owned.map(func(n):return int(n))
	defeated=data.defeated.map(func(n):return int(n))
	gathered=data.gathered.map(func(n):return int(n))
	discovered=data.discovered.map(func(n):return int(n))
	item_counts=data.item_counts.map(func(n):return int(n))
	equipment=normalized_equipment
	equipment_rolls=normalized_rolls
	item_variants=normalized_variants
	rune_progress=data.rune_progress.map(func(n):return int(n))
	dungeon=int(data.dungeon)
	world_return=point(data.world_return)
	dungeon_defeated=data.dungeon_defeated.map(func(n):return int(n))
	dungeon_chests=data.dungeon_chests.map(func(n):return int(n))
	dungeon_traps=data.dungeon_traps.map(func(n):return int(n))
	sidequests=data.sidequests.map(func(n):return int(n))
	act_choices=data.act_choices.map(func(n):return int(n))
	act_claimed=data.act_claimed.map(func(n):return int(n))
	late_act_choices=data.late_act_choices.map(func(n):return int(n))
	late_act_claimed=data.late_act_claimed.map(func(n):return int(n))
	companion_choices=data.companion_choices.map(func(n):return int(n))
	companion_claimed=data.companion_claimed.map(func(n):return int(n))
	faction_reward_claimed=data.faction_reward_claimed.map(func(n):return int(n))
	tracked_companion=int(data.tracked_companion)
	tracked_faction=int(data.tracked_faction)
	tale_choices=data.tale_choices.map(func(n):return int(n))
	daily_last_day=int(data.daily_last_day);daily_wins=int(data.daily_wins);expedition_best=int(data.expedition_best);ng_plus_tier=int(data.ng_plus_tier)
	active_daily_day=-1;active_expedition_tier=0
	difficulty=maxi(1,int(data.difficulty)) if ng_plus_tier>0 else int(data.difficulty)
	attributes=data.attributes.map(func(n):return int(n))
	tracked_task=int(data.get("tracked_task",0))
	frontier_defeated=data.frontier_defeated.map(func(n):return int(n))
	frontier_sites=data.frontier_sites.map(func(n):return int(n))
	frontier_caches=data.frontier_caches.map(func(n):return int(n))
	explored_chunks=data.explored_chunks.map(func(n):return int(n))
	explored_lookup={}
	for i in explored_chunks:explored_lookup[i]=true
	dungeon_seen=data.get("dungeon_seen",[]).map(func(n):return int(n))
	dungeon_seen_lookup={}
	for i in dungeon_seen:dungeon_seen_lookup[i]=true
	position=point(data.pos)
	battle=-1
	auto_skills=data.get("auto_skills",true)
	auto_battle=data.get("auto_battle",false)
	battle_fast=data.get("battle_fast",false)
	reset_combat()
	if legacy:heal()
	else:hp=data.hp.map(func(n):return int(n))
	return true
