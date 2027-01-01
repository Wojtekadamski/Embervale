extends SceneTree
const C=preload("res://scripts/campaign.gd")
const NG=preload("res://scripts/newgame_plus.gd")
const End=preload("res://scripts/endgame_data.gd")
const N=preload("res://scripts/narrative_data.gd")
const F=preload("res://scripts/frontier_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
const E=preload("res://scripts/economy_data.gd")
const K=preload("res://scripts/gear_variants.gd")
const Loot=preload("res://scripts/loot_data.gd")
const AI=preload("res://scripts/tactical_ai.gd")
var checks:int=0
var failures:int=0
var wins:int=0
var losses:int=0
var turns:int=0
var longest:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func roundtrip(c)->bool:
	var n=C.new()
	return n.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and n.snapshot()==c.snapshot()

func finish_real_fight(c)->bool:
	for j in 1000:
		if c.battle<0:
			var success:bool=c.result.begins_with("Zwycięstwo")
			if success:wins+=1
			else:losses+=1
			turns+=c.turn
			longest=maxi(longest,c.turn)
			return success
		if c.enemy_due():c.take_enemy_turn();continue
		var choice:Dictionary=AI.choose(c)
		if choice.is_empty():return false
		if c.frontier_active() and choice.kind!=3:c.select_foe(choice.target)
		if not c.take_action(choice.hero,choice.kind):return false
	return c.battle<0

func invest(c):
	if c.difficulty>=2:
		for attempt in 4:
			c.upgrade(0);c.upgrade(3);c.study(0);c.study(2)
		for hero in c.party:
			for attempt in 5:c.equip(hero)
			for attempt in 3:c.learn(hero,0)
		for hero in c.party:
			for attempt in 3:c.learn_tree(hero,0)
			c.learn_tree(hero,1)
		for k in 6:
			for hero in c.party:
				c.allocate_attribute(hero,4 if hero in [2,5,6] else 2)
	for i in c.party:
		c.learn_tree(i,0)
		c.learn(i,0)
		c.equip(i)
		for slot in 3:
			for id in range(Loot.ITEMS.size()-1,-1,-1):
				if Loot.ITEMS[id].slot==slot and (c.equipment[i*3+slot]<0 or Loot.ITEMS[id].rarity>Loot.ITEMS[c.equipment[i*3+slot]].rarity) and c.equip_item(i,slot,id):break
	c.study(0)

func explore(c,r:int,count:int):
	for id in F.ids(r).slice(0,8):
		if not c.frontier_caches.has(id):
			c.position=C.point(F.cache(id).pos)
			c.gather_frontier(id)
		if not c.frontier_sites.has(id):
			c.position=C.point(F.site(id).pos)
			if F.secret(id):c.solve_frontier(id,F.riddle(id).answer)
			else:c.discover_frontier(id)
	for id in F.ids(r).slice(0,count):
		if c.frontier_defeated.has(id):continue
		invest(c)
		c.travel(r)
		c.position=C.point(F.group(id).pos)
		if c.begin_frontier(id):finish_real_fight(c)
	invest(c)
	c.travel(r)

func earned_campaign(branch:int,difficulty:int):
	var c=C.new();c.set_difficulty(difficulty)
	for r in 4:
		if not c.travel(r):return null
		c.position=C.NPC_POS
		if not c.choose_act(branch):return null
		for i in range(r*8,r*8+8):
			c.position=C.point(C.RESOURCES[i].pos)
			if not c.gather(i):return null
		for i in range(r*4,r*4+4):
			c.position=C.point(C.DISCOVERIES[i].pos)
			if not c.discover(i):return null
		c.travel(0)
		for i in range(3,10):c.recruit(i)
		if r==1 and c.owned.has(7):c.swap_party(1,7)
		if r==2 and c.owned.has(8):c.swap_party(3,5 if difficulty>=2 and c.owned.has(5) else 8)
		c.travel(r)
		if difficulty>=2:explore(c,r,4)
		for i in range(r*4,r*4+4):
			invest(c)
			c.position=C.point(C.ENEMIES[i].pos)
			if not c.begin(i) or not finish_real_fight(c) or not c.defeated.has(i):
				print("LOSS world difficulty=",difficulty," id=",i," level=",c.level," atk=",c.party.map(func(h):return c.attack(h))," result=",c.result);return null
		c.position=C.NPC_POS
		if not c.claim_act():return null
	return c

func complete_objective(c,objective:Array)->bool:
	if N.objective_met(c,objective):return true
	var kind:String=objective[0];var realm:int=objective[1];var id:int=N.objective_id(objective)
	if c.region!=realm and not c.travel(realm):return false
	match kind:
		"poi":
			c.position=C.point(C.DISCOVERIES[id].pos)
			return c.discover(id)
		"resource":
			c.position=C.point(C.RESOURCES[id].pos)
			return c.gather(id)
		"enemy":
			c.position=C.point(C.ENEMIES[id].pos)
			return c.begin(id) and finish_real_fight(c) and c.defeated.has(id)
		"frontier_site":
			c.position=C.point(F.site(id).pos)
			return c.solve_frontier(id,F.riddle(id).answer) if F.secret(id) else c.discover_frontier(id)
		"frontier_cache":
			c.position=C.point(F.cache(id).pos)
			return c.gather_frontier(id)
		"frontier_enemy":
			invest(c)
			if not c.travel(realm):return false
			c.position=C.point(F.group(id).pos)
			return c.begin_frontier(id) and finish_real_fight(c) and c.frontier_defeated.has(id)
		"gate":
			c.position=C.point(D.MAPS[realm].entry)
			if not c.enter_dungeon(realm):return false
			# Preserve actual battle data and every prerequisite. Clearing each floor
			# permits the real rune staircase path to the next without injected wins.
			for floor_id in [realm,realm+6] if id>=6 else [realm]:
				for d in D.enemy_ids(floor_id):
					if c.dungeon_defeated.has(d):continue
					invest(c)
					c.position=C.point(D.ENEMIES[d].pos)
					if not c.begin_dungeon(d) or not finish_real_fight(c) or not c.dungeon_defeated.has(d):return false
				if floor_id==realm and id>=6:
					for k in range(c.rune_progress[realm],3):
						var rune:int=D.RUNE_ORDER[realm][k]
						c.position=D.RUNES[rune]
						if not c.activate_rune(rune):return false
					c.position=D.STAIR
					if not c.change_floor():return false
			return c.leave_dungeon() and c.dungeon_cleared(id)
	return false


func reward_cap_regression():
	# Valid near-cap saves previously became unloadable after ordinary actions.
	var original:C=C.new()
	var save:Dictionary=original.snapshot()
	save.gold=999990;save.wood=999990;save.stone=999990;save.points=1000000
	var c:C=C.new()
	check(c.restore(save),"valid near-cap snapshot")
	c.position=C.point(C.RESOURCES[4].pos)
	check(c.gather(4) and c.gold==1000000 and roundtrip(c),"world gathering never invalidates save")
	check(c.restore(save),"restore baseline")
	c.position=C.point(C.DISCOVERIES[0].pos)
	check(c.discover(0) and c.gold==1000000 and c.points==1000000 and roundtrip(c),"discovery reward saturates")
	check(c.restore(save),"restore baseline")
	c.position=C.point(C.ENEMIES[0].pos)
	check(c.begin(0) and finish_real_fight(c) and c.gold==1000000 and c.result.begins_with("Zwycięstwo! +10 złota") and roundtrip(c),"real battle capped reward and accurate credited amount")
	c=C.new();c.restore(save)
	c.position=C.point(F.cache(2).pos)
	check(c.gather_frontier(2) and c.gold==1000000 and roundtrip(c),"frontier cache saturation")
	c=C.new();c.restore(save)
	c.position=C.point(F.site(2).pos)
	check(c.discover_frontier(2) and c.gold==1000000 and c.points==1000000 and roundtrip(c),"frontier site saturation")
	c=C.new();c.restore(save)
	var old_level:int=c.level
	c.gain_xp(45)
	check(c.level==old_level+1 and c.points==1000000 and roundtrip(c),"level-up point cap")
	var maxed:Dictionary=c.snapshot();maxed.level=1000000;maxed.xp=999990
	check(c.restore(maxed),"valid max-level snapshot")
	check(c.gain_xp(100)==10 and c.level==1000000 and c.xp==1000000 and roundtrip(c),"maximum level/XP cap remains loadable")

func _initialize():
	reward_cap_regression()
	var normal:C
	for diff in 4:
		seed(452)
		wins=0;losses=0;turns=0;longest=0
		var c=earned_campaign(0,diff)
		check(c!=null,"real Act I-IV difficulty "+str(diff))
		if c==null:continue
		var ok:bool=true
		for i in 2:
			var r:int=i+4
			c.travel(r)
			if diff>=2:explore(c,r,4)
			c.position=C.NPC_POS
			if not c.choose_late_act(0):ok=false;break
			for objective in N.ACTS[i].choices[0].objectives:
				if not complete_objective(c,objective):
					printerr("LOSS late difficulty=",diff," objective=",objective," level=",c.level," result=",c.result);ok=false;break
			if not ok:break
			c.position=C.NPC_POS
			if not c.claim_late_act():ok=false;break
		check(ok and c.endgame_unlocked(),"real Act VI difficulty "+str(diff))
		check(c.difficulty==diff and c.level>=20 and roundtrip(c),"earned progress and save roundtrip")
		print("BALANCE difficulty=",diff," cleared=",ok," level=",c.level," wins=",wins," losses=",losses," rounds=",turns," longest=",longest," composition=",c.party)
		if diff==1 and ok:normal=c
	if normal!=null:
		check(normal.travel(0) and normal.ng_plus_available(),"earned NG+ source")
		var base:Dictionary=normal.snapshot()
		var ng:C=NG.fork(normal)
		check(ng!=null and ng.ng_plus_tier==1 and ng.difficulty==2,"legitimate NG+ fork")
		if ng!=null:
			check(ng.level==normal.level and ng.equipment==normal.equipment and ng.defeated.is_empty(),"carry build, reset campaign")
			check(ng.enemy_data(0).hp>normal.enemy_data(0).hp and ng.enemy_data(0).atk>normal.enemy_data(0).atk,"stronger real starting enemy")
			ng.position=C.NPC_POS
			check(ng.choose_act(0),"new act I")
			for i in range(8):
				ng.position=C.point(C.RESOURCES[i].pos)
				check(ng.gather(i),"NG+ gathered resource")
			for i in range(4):
				ng.position=C.point(C.DISCOVERIES[i].pos)
				check(ng.discover(i),"NG+ discovery")
			wins=0;losses=0;turns=0;longest=0
			for i in range(4):
				invest(ng)
				ng.position=C.point(C.ENEMIES[i].pos)
				check(ng.begin(i) and finish_real_fight(ng) and ng.defeated.has(i),"real NG+ opening "+str(i))
			ng.position=C.NPC_POS
			check(ng.claim_act() and ng.highest_region()>=1 and roundtrip(ng),"NG+ second realm unlocked")
			check(normal.snapshot()==base,"original completed campaign unchanged")
			print("BALANCE NG+ level=",ng.level," wins=",wins," losses=",losses," longest=",longest)
	print("EMBER_BALANCE: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
