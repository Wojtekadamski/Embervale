extends SceneTree
const C=preload("res://scripts/campaign.gd")
const F=preload("res://scripts/frontier_data.gd")
const AI=preload("res://scripts/tactical_ai.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func _initialize():
	var c=C.new()
	check(c.initiative_mode and c.PARTY_CAP==4,"production initiative and cap")
	c.gold=1000
	check(c.recruit(3) and c.recruit(4) and c.recruit(5),"recruit to reserve")
	check(c.party==[0,1,2,3] and c.owned.has(4) and c.owned.has(5),"cap with preserved reserve")
	check(not c.toggle_party(4),"cap blocks fifth")
	c.position=Vector2(15,15)
	check(not c.swap_party(3,4) and not c.toggle_party(3) and not c.front(1) and not c.recruit(6),"expedition blocks lineup")
	c.travel(0)
	check(c.swap_party(3,4) and c.party==[0,1,2,4] and c.owned.has(3),"swap in settlement")
	check(c.front(4) and c.party[0]==4,"formation changes in settlement")
	check(c.front(0),"restore tank")
	var speed:int=c.hero_speed(0)
	c.points=10;c.allocate_attribute(0,1)
	check(c.hero_speed(0)==speed+3,"dexterity raises initiative")
	c.grant_item(3);c.equip_item(0,0,3)
	check(c.hero_speed(0)==speed+8,"light weapon changes initiative")
	c.grant_item(9);c.equip_item(0,1,9)
	check(c.hero_speed(0)==speed+1,"heavy armor slows initiative")
	# Group of three, ensure all four heroes and three opponents get exactly one turn.
	c.level=50;c.heal()
	c.position=C.point(F.group(4).pos)
	check(c.begin_frontier(4),"group encounter")
	c.foe_hp.fill(100000);c.enemy_hp=100000
	var order:Array=c.initiative_order.duplicate()
	check(order.size()==7,"seven independent turns")
	for j in range(1,order.size()):
		check(c.unit_speed(order[j-1])>=c.unit_speed(order[j]),"sorted SPD")
	var seen:Array=[]
	for j in 7:
		var actor:int=c.current_unit()
		seen.append(actor)
		if actor>=c.ENEMY_UNIT_OFFSET:
			check(not c.take_action(c.party[0],0),"no player control on enemy turn")
			check(c.take_enemy_turn(),"opponent executes own turn")
			check(c.last_counter and c.counter_foe_id==actor-c.ENEMY_UNIT_OFFSET,"counter actor matches queue")
		else:
			var other:int=c.party[1] if actor==c.party[0] else c.party[0]
			check(not c.take_action(other,0),"cannot select out-of-order hero")
			check(c.take_action(actor,0),"current hero action")
	check(seen==order and c.turn==1,"one complete initiative round")
	check(c.initiative_order.size()==7,"next round rebuilt")
	# A dead enemy is removed from its next turn and never acts.
	var dead=C.new()
	dead.position=C.point(F.group(0).pos);dead.begin_frontier(0)
	dead.foe_hp=[1,10000];dead.enemy_hp=1
	while dead.enemy_due():dead.take_enemy_turn()
	check(dead.select_foe(0) and dead.take_action(dead.current_unit(),0),"target kill")
	check(dead.foe_hp[0]==0,"enemy killed")
	var guard:int=0
	while dead.turn<1 and dead.battle>=0 and guard<10:
		check(dead.current_unit()!=dead.ENEMY_UNIT_OFFSET,"dead foe skipped")
		if dead.enemy_due():dead.take_enemy_turn()
		else:dead.take_action(dead.current_unit(),0)
		guard+=1
	check(dead.turn>=1,"round advances after skip")
	# Actual default-party initiative fight against real initial enemy and group.
	for j in 2:
		var real=C.new()
		if j==0:
			real.position=C.point(C.ENEMIES[0].pos);real.begin(0)
		else:
			real.position=C.point(F.group(0).pos);real.begin_frontier(0)
		for step in 250:
			if real.battle<0:break
			if real.enemy_due():real.take_enemy_turn()
			else:
				var a:Dictionary=AI.choose(real)
				if a.is_empty():break
				check(a.hero==real.current_unit(),"AUTO respects initiative")
				if real.frontier_active():real.select_foe(a.target)
				real.take_action(a.hero,a.kind)
		check(real.battle<0 and real.result.begins_with("Zwycięstwo"),"normal battle balanced "+str(j))
	# Existing six-member saves migrate to 4, reserve equipment and talents preserved.
	var old=C.new()
	old.owned=[0,1,2,3,4,5];old.party=old.owned.duplicate()
	old.points=2;old.allocate_attribute(5,2);old.learn(5,0)
	old.grant_item(5);old.equip_item(5,0,5)
	var save=old.snapshot();save.version=12
	var loaded=C.new()
	check(loaded.restore(save) and loaded.party==[0,1,2,3] and loaded.owned==old.owned,"six to four migration")
	check(loaded.equipment==old.equipment and loaded.attributes==old.attributes and loaded.talents==old.talents,"reserve preserved")
	var wounded=old.snapshot();wounded.version=12
	for i in [0,1,2,3]:wounded.hp[i]=0
	check(loaded.restore(wounded) and loaded.party.size()==4 and loaded.party.has(4) and loaded.alive_heroes().size()==1,"migration keeps one living hero")
	var invalid=loaded.snapshot();invalid.party=[0,1,2,3,4]
	check(not loaded.restore(invalid),"new oversize save rejected")
	print("EMBER_INITIATIVE: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
