extends "res://tests/endgame_test.gd"
## Optional long regression: real Acts I–VI and every expedition, no injected stats.
func _initialize():
	seed(452)
	var new=C.new()
	check(not new.endgame_unlocked() and not new.ng_plus_available(),"starter lock")
	check(not new.begin_daily(20000) and not new.begin_expedition(),"no pre-campaign reward")
	var c=earned_campaign(0)
	check(c!=null,"real I–IV campaign")
	if c==null:quit(1);return
	for i in 2:
		var r:int=i+4
		c.travel(r);c.position=C.NPC_POS
		check(c.choose_late_act(0),"choose real late act")
		for objective in N.ACTS[i].choices[0].objectives:
			check(complete_objective(c,objective),"earned objective "+str(objective))
		c.position=C.NPC_POS
		check(c.claim_late_act(),"claim late act")
	check(c.endgame_unlocked() and not c.ng_plus_available(),"finish unlock, settlement gate")
	check(not c.begin_daily(20000),"daily settlement gate")
	c.travel(0)
	check(c.ng_plus_available(),"NG+ gate")
	print("Endgame real party level ",c.level," stats ",c.party.map(func(h):return c.attack(h)))
	invest(c)
	c.heal()
	# deterministic generation over a whole calendar, no engine RNG dependence.
	for day in range(20000,20365):
		var a:Dictionary=c.daily_info(day)
		var b:Dictionary=End.group(day,1,true)
		check(a.group==b and a.loot_roll==b.loot_roll and K.valid(a.loot,a.loot_roll),"daily seed and loot "+str(day))
		check(a.group.foes.size() in [3,4],"role group size")
	var day:int=20000
	var before:Dictionary=c.snapshot()
	var info:Dictionary=c.daily_info(day)
	check(info.available and c.begin_daily(day),"daily starts actual tactical encounter")
	check(c.endgame_active() and c.frontier_active() and c.group_data()==info.group and c.endgame_kind()=="daily","same combat engine")
	check(not c.begin_daily(day) and not c.begin_expedition(),"concurrent run blocked")
	check(c._win_endgame()=="" and c.daily_wins==0,"cannot claim while enemies alive")
	var preview=c.tactical_copy()
	check(preview.active_daily_day==day and preview.group_data()==c.group_data(),"simulation preserves deterministic encounter")
	preview.foe_hp[0]-=15
	check(preview.foe_hp[0]!=c.foe_hp[0],"simulation isolation")
	check(finish_real_fight(c) and c.result.begins_with("Zwycięstwo"),"real daily victory")
	check(c.daily_wins==1 and c.daily_last_day==day and c.gold==before.gold+info.reward[0] and c.wood==before.wood+info.reward[1] and c.stone==before.stone+info.reward[2],"daily reward exactly once")
	check(c.last_loot==info.loot and c.last_roll==info.loot_roll,"exact advertised loot")
	check(not c.begin_daily(day) and not c.begin_daily(day-1) and c.daily_info(day+1).available,"date replay and rollback blocked")
	check(c.endgame_trophies()[0].earned and not c.endgame_trophies()[1].earned,"earned trophy")
	check(roundtrip(c),"persist daily history")
	# Defeat must not advance history or award resources, retry remains possible.
	var lost=c.tactical_copy()
	check(lost.begin_daily(day+1),"new day")
	var prev_gold:int=lost.gold
	for h in lost.party:lost.hp[h]=1
	for step in 500:
		if lost.battle<0:break
		if lost.enemy_due():lost.take_enemy_turn()
		else:lost.take_action(lost.current_unit(),3)
	check(lost.battle<0 and lost.result.begins_with("Odwrót") and lost.daily_wins==1 and lost.gold==prev_gold and lost.daily_info(day+1).available,"battle defeat no rewards; retry")
	check(not c.begin_expedition(2) and not c.begin_expedition(-2) and not c.begin_daily(-2),"no skipped tier or invalid date")
	if c.owned.has(5):c.swap_party(3,5)
	for tier in range(1,51):
		invest(c)
		for attempt in 4:
			c.upgrade(0);c.upgrade(3);c.study(0);c.study(2)
		for hero in c.party:
			for attempt in 3:c.learn(hero,0)
			for attempt in 3:c.learn(hero,1)
			for attempt in 3:c.learn_tree(hero,1 if hero==5 else 0)
			c.learn_tree(hero,0 if hero==5 else 1)
			for attempt in 2:c.allocate_attribute(hero,4 if hero in [2,5,6] else 2)
			if c.attribute(hero,4 if hero in [2,5,6] else 2)>=C.ATTRIBUTE_CAP:c.allocate_attribute(hero,1 if hero==7 else 0)
		print("Rank ",tier," level ",c.level," attack ",c.party.map(func(h):return c.attack(h)))
		if tier==50:
			for hero in [2,5]:
				for i in 10:c.allocate_attribute(hero,2)
			for hero in [0,5,7,2]:
				for i in 10:c.allocate_attribute(hero,1)
			for hero in [0,5,7,2]:
				for i in 10:c.allocate_attribute(hero,4 if hero==0 else 5)
			seed(452)

		info=c.expedition_info(tier)
		var gold:int=c.gold
		check(info.available and c.begin_expedition(tier) and c.endgame_kind()=="expedition","start rank "+str(tier))
		check(finish_real_fight(c) and c.result.begins_with("Zwycięstwo"),"real rank "+str(tier))
		if not c.result.begins_with("Zwycięstwo"):print("RANK FAILED ",tier," ",c.result);quit(1);return
		check(c.expedition_best==tier and c.gold==gold+info.reward[0] and not c.begin_expedition(tier),"rank reward once")
		check(roundtrip(c),"persist rank")
	check(c.endgame_trophies()[2].earned and c.endgame_trophies()[3].earned and c.endgame_trophies()[4].earned,"expedition trophy milestones")
	for tier in range(1,End.MAX_TIER+1):
		var data:Dictionary=c.expedition_info(tier)
		check(data.group.foes.size() in [3,4] and data.loot_roll>=0,"bounded expedition "+str(tier))
		if tier>6:
			var prior:Dictionary=c.expedition_info(tier-6)
			check(data.group.foes[0].hp>prior.group.foes[0].hp or tier%5==0 or (tier-6)%5==0,"rank scales within formation")
	# Caps blocked at entry, and malformed/inconsistent histories rejected.
	var loaded=C.new()
	var save:Dictionary=c.snapshot()
	var broken:Dictionary=save.duplicate(true);broken.daily_last_day=-1
	check(not loaded.restore(broken),"invalid date/wins")
	broken=save.duplicate(true);broken.expedition_best=51
	check(not loaded.restore(broken),"invalid rank")
	broken=new.snapshot();broken.daily_last_day=day;broken.daily_wins=1
	check(not loaded.restore(broken),"unearned endgame history")
	broken=save.duplicate(true);broken.ng_plus_tier=51
	check(not loaded.restore(broken),"NG+ cap")
	broken=save.duplicate(true);broken.version=18
	for key in ["daily_last_day","daily_wins","expedition_best","ng_plus_tier"]:broken.erase(key)
	check(loaded.restore(broken) and loaded.daily_last_day==-1 and loaded.daily_wins==0 and loaded.expedition_best==0 and loaded.ng_plus_tier==0,"v18 neutral migration")
	check(loaded.late_act_claimed==c.late_act_claimed and loaded.item_counts==c.item_counts and loaded.party==c.party,"migration preserves originals")
	var poor=c.tactical_copy();poor.gold=1000000
	check(not poor.daily_info(day+1).available and not poor.expedition_info().available,"no currency overflow")
	poor=c.tactical_copy()
	var loot:int=poor.daily_info(day+1).loot
	poor.item_counts[loot]=999
	check(not poor.begin_daily(day+1),"loot capacity gate")
	var ng=C.new();ng.ng_plus_tier=1
	check(ng.set_difficulty(0) and ng.difficulty==1 and ng.enemy_data(0).hp>new.enemy_data(0).hp,"NG+ combat floor")
	check(ng.enemy_data(0).atk>new.enemy_data(0).atk and ng.ng_plus_scale(0)>ng.ng_plus_scale(5),"NG+ early realm challenge")
	print("EMBER_LADDER: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
