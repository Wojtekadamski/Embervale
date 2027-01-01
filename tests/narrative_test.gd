extends SceneTree
const C=preload("res://scripts/campaign.gd")
const N=preload("res://scripts/narrative_data.gd")
const F=preload("res://scripts/frontier_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
const E=preload("res://scripts/economy_data.gd")
const K=preload("res://scripts/gear_variants.gd")
const Loot=preload("res://scripts/loot_data.gd")
const AI=preload("res://scripts/tactical_ai.gd")
var checks:int=0
var failures:int=0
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
		if c.battle<0:return true
		if c.enemy_due():c.take_enemy_turn();continue
		var choice:Dictionary=AI.choose(c)
		if choice.is_empty():return false
		c.take_action(choice.hero,choice.kind)
	return c.battle<0

func invest(c):
	for i in c.party:
		c.learn_tree(i,0)
		c.learn(i,0)
		c.equip(i)
		for slot in 3:
			for id in range(Loot.ITEMS.size()-1,-1,-1):
				if Loot.ITEMS[id].slot==slot and (c.equipment[i*3+slot]<0 or Loot.ITEMS[id].rarity>Loot.ITEMS[c.equipment[i*3+slot]].rarity) and c.equip_item(i,slot,id):break
	c.study(0)

func earned_campaign(branch:int):
	var c=C.new()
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
		if r==2 and c.owned.has(8):c.swap_party(3,8)
		c.travel(r)
		for i in range(r*4,r*4+4):
			invest(c)
			c.position=C.point(C.ENEMIES[i].pos)
			if not c.begin(i) or not finish_real_fight(c) or not c.defeated.has(i):return null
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
			c.heal()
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

func exercise_late_campaign(branch:int):
	var c=earned_campaign(branch)
	check(c!=null,"real Act I-IV route before late campaign "+str(branch))
	if c==null:return
	for i in 2:
		var r:int=i+4
		check(c.travel(r),"new realm travel "+str(r))
		c.position=Vector2(45,45)
		check(not c.choose_late_act(branch),"late act location gate")
		c.position=C.NPC_POS
		check(c.choose_late_act(branch),"choose act "+str(r))
		check(not c.choose_late_act(1-branch) and not c.claim_late_act(),"immutable and gated")
		check(roundtrip(c),"chosen pending act roundtrip")
		var choice:Dictionary=N.ACTS[i].choices[branch]
		for objective in choice.objectives:
			var before_target:Dictionary=c.late_act_target(r)
			check(not before_target.done and before_target.region==r,"guidance includes correct realm")
			if not N.objective_met(c,objective):
				check(complete_objective(c,objective),"earned objective "+str(branch)+": "+str(objective)+" party="+str(c.party))
				if not N.objective_met(c,objective):return
		c.position=C.NPC_POS
		check(c.late_act_ready(r),"completed real objectives")
		var before_gold:int=c.gold
		check(c.claim_late_act() and c.gold==before_gold+choice.reward[0],"actual claim rewards")
		check(not c.claim_late_act(),"claim exactly once")
		check(c.faction_reputation(branch)==2*(i+1),"derived faction reputation")
		if i==0:
			var boss_id:int=D.entrance_boss(5)
			var actual:Dictionary=c.enemy_data(D.battle_id(boss_id))
			var original:Dictionary=D.ENEMIES[boss_id]
			check(actual.armor==maxi(0,original.armor-8) and actual.atk==original.atk if branch==0 else actual.armor==original.armor and actual.atk==maxi(1,original.atk-12),"Act V decision affects actual boss")
		check(roundtrip(c),"claimed late act roundtrip")
	check(c.late_ending()!="","late ending")
	check(c.task_target(0).done,"campaign complete after act VI")
	check(c.faction_accessible(branch),"earned vault access")
	var target:Dictionary=c.faction_target(branch)
	check(c.pin_faction(branch) and c.active_target()==target,"faction navigation pin")
	var site:int=c.faction_site_id(branch)
	c.travel(N.FACTIONS[branch].region)
	check(not c.can_claim_faction(branch),"vault must be physically nearby")
	c.position=C.point(F.site(site).pos)
	if not c.frontier_sites.has(site):check(c.solve_frontier(site,F.riddle(site).answer),"solve vault site")
	var old_gold:int=c.gold
	check(c.can_claim_faction(branch) and c.claim_faction(branch) and c.gold==old_gold+N.FACTIONS[branch].reward[0],"vault reward at site")
	check(not c.claim_faction(branch),"vault one time")
	check(roundtrip(c),"vault and pin persistence")
	check(c.task_pin(4) and c.tracked_companion==-1 and c.tracked_faction==-1,"regular pin replaces faction")

func companion_fixture():
	var c=C.new()
	c.level=12
	c.gold=3000
	c.defeated=Array(range(16));c.quest=6;c.act_choices=[0,0,0,0];c.act_claimed=[1,1,1,1]
	c.heal()
	for i in range(3,10):c.recruit(i)
	return c

func set_fixture_objective(c,objective:Array):
	var kind:String=objective[0];var id:int=N.objective_id(objective)
	var arr:Array
	match kind:
		"poi":arr=c.discovered
		"enemy":arr=c.defeated
		"resource":arr=c.gathered
		"frontier_site":arr=c.frontier_sites
		"frontier_enemy":arr=c.frontier_defeated
		"frontier_cache":arr=c.frontier_caches
		"gate":
			for j in D.enemy_ids(id):
				if not c.dungeon_defeated.has(j):c.dungeon_defeated.append(j)
			return
	if not arr.has(id):arr.append(id)

func hero_stat(c,i:int,stat:String)->int:
	if stat=="defense":return c.defense(i)
	if stat=="speed":return c.hero_speed(i)
	return c.attack(i)

func exercise_companions(branch:int):
	var c=companion_fixture()
	for hero in C.HEROES.size():
		var choice:Dictionary=N.COMPANIONS[hero].choices[branch]
		check(c.companion_unlocked(hero),"companion available "+str(hero))
		c.position=Vector2(80,80)
		check(not c.choose_companion(hero,branch),"location required")
		c.position=Vector2(4,4)
		check(c.choose_companion(hero,branch) and not c.choose_companion(hero,1-branch),"one choice")
		check(c.pin_companion(hero) and c.active_target()==c.companion_target(hero),"pin companion")
		for objective in choice.objectives:set_fixture_objective(c,objective)
		var prev:int=hero_stat(c,hero,choice.bonus_stat)
		var before_level:int=c.level
		check(c.companion_ready(hero) and c.can_claim_companion(hero) and c.claim_companion(hero),"companion actual claim")
		var bad:Dictionary=c.snapshot()
		bad.owned.erase(hero)
		check(not C.new().restore(bad),"reject companion claim for unowned hero")
		check(c.companion_bonus(hero,choice.bonus_stat)==choice.bonus_value,"exact bonus")
		check(hero_stat(c,hero,choice.bonus_stat)==prev+int(choice.bonus_value)+(3*(c.level-before_level) if choice.bonus_stat=="attack" else 0),"real combat stat")
		check(not c.claim_companion(hero),"companion one time")
		check(c.faction_reputation(branch)==hero+1,"earned reputation")
		check(roundtrip(c),"companion/save roundtrip")
	check(c.faction_discount()==4,"maximum bounded rebate")
	# Purchase and immediately resell every standard item, plus materials, at every
	# market level. Repeated loops can't produce gold even at maximum reputation.
	c.building_levels[0]=3
	c.gold=10000;c.wood=100;c.stone=100
	for lev in range(1,4):
		c.facilities[0]=lev
		for j in E.SHOP.size():
			var offer:Dictionary=E.SHOP[j]
			check(c.shop_price(j)>K.value(offer.id,0),"no item arbitrage")
			if lev>=offer.level:
				var prior:int=c.gold
				check(c.buy_item(j) and c.sell_variant(offer.id,0) and c.gold<prior,"buy/sell actual loss")
		for resource in 2:
			var prior:int=c.gold
			check(c.trade(resource,true) and c.trade(resource,false) and c.gold<prior,"no resource arbitrage")
	var clone=c.tactical_copy()
	check(clone.companion_claimed==c.companion_claimed and clone.faction_discount()==c.faction_discount(),"AI copies narrative effects")
	clone.companion_claimed[0]=0
	clone.late_act_choices[0]=1
	clone.faction_reward_claimed[0]=1
	check(c.companion_claimed[0]==1 and c.late_act_choices[0]==-1 and c.faction_reward_claimed[0]==0,"AI narrative arrays isolated")

func exercise_validation():
	var c=C.new();var old:Dictionary=c.snapshot()
	old.version=17
	for key in ["late_act_choices","late_act_claimed","companion_choices","companion_claimed","faction_reward_claimed","tracked_companion","tracked_faction"]:old.erase(key)
	var restored=C.new()
	check(restored.restore(old) and restored.snapshot()==c.snapshot(),"v17 migrates with legacy fields intact")
	check(not c.choose_companion(0,0),"minimum level gate")
	check(not c.choose_companion(8,0),"recruit gate")
	check(not c.choose_late_act(0),"realm gate")
	check(not c.claim_faction(0),"reputation gate")
	for key in ["late_act_choices","late_act_claimed","companion_choices","companion_claimed","faction_reward_claimed","tracked_companion","tracked_faction"]:
		var corrupt:Dictionary=c.snapshot();corrupt[key]="invalid"
		check(not restored.restore(corrupt),"reject corrupted "+key)
	var bad:Dictionary=c.snapshot();bad.late_act_choices=[0,-1]
	check(not restored.restore(bad),"reject inaccessible late act")
	bad=c.snapshot();bad.companion_claimed[0]=1
	check(not restored.restore(bad),"reject claim without choice")
	bad=c.snapshot();bad.faction_reward_claimed[0]=1
	check(not restored.restore(bad),"reject vault without reputation")
	bad=c.snapshot();bad.tracked_companion=0;bad.tracked_faction=0
	check(not restored.restore(bad),"reject conflicting pins")
	# Mixed endings preserve both dimensions and prior ending.
	var endings:Array=[]
	for a in 2:
		for b in 2:
			var mixed=companion_fixture();mixed.late_act_choices=[a,b];mixed.late_act_claimed=[1,1]
			check(not mixed.late_ending().is_empty() and mixed.ending()=="Wolne Królestwo","four resulting endings preserve original")
			var ending:String=mixed.late_ending()
			endings.append(ending)
			mixed.late_act_choices[0]=1-a
			check(ending!=mixed.late_ending(),"first choice affects ending")
			mixed.late_act_choices=[a,1-b]
			check(ending!=mixed.late_ending(),"second choice affects ending")
	check(endings.all(func(n):return endings.count(n)==1),"all four endings distinct")

func _initialize():
	exercise_validation()
	exercise_companions(0)
	exercise_companions(1)
	exercise_late_campaign(0)
	exercise_late_campaign(1)
	print("EMBER_NARRATIVE: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
