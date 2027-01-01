extends SceneTree
const C=preload("res://scripts/campaign.gd")
const F=preload("res://scripts/frontier_data.gd")
const AI=preload("res://scripts/tactical_ai.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:failures+=1;printerr("FAIL: "+msg)
func _initialize():
	var c=C.new()
	c.gold=1000;c.recruit(4)
	check(c.party==[0,1,2,4] and c.living_front()==[0,4] and c.living_rear()==[1,2],"two rows")
	check(c.swap_slots(0,1) and c.front_rank(1) and not c.front_rank(0),"row swap")
	check(c.swap_slots(0,1),"restore frontline")
	check(c.rank_damage(4,0,100)==108 and c.rank_damage(1,0,100)==105,"actual rank damage")
	c.grant_item(0)
	check(c.equip_item(1,0,0),"sword on archer")
	check(not c.ranged_action(1,0) and c.rank_damage(1,0,100)==85,"weapon determines basic reach")
	check(c.equip_item(1,0,-1),"unequip")
	c.position=C.point(F.group(4).pos)
	check(not c.swap_slots(0,1) and c.begin_frontier(4),"no formation edits away")
	check(c.has_enemy_guard() and c.enemy_guard(0),"guard protects enemy rear")
	check(not c.can_reach(4,0,1) and c.can_reach(4,0,0),"melee restricted")
	check(c.can_reach(1,0,1) and c.can_reach(2,1,2),"ranged and support may reach rear")
	# Force each legitimate hero turn, but still execute actual model validation.
	c.initiative_order=[4,1,0,2,100,101,102];c.initiative_index=0;c.select_foe(1)
	var hp:Array=c.foe_hp.duplicate()
	check(not c.take_action(4,0) and c.foe_hp==hp,"unreachable action cannot inflict damage")
	var legal:Array=AI.legal(c)
	check(not legal.is_empty() and legal.all(func(a):return a.target==0),"AUTO respects interception")
	c.simulation=true
	c.select_foe(0)
	check(c.take_action(4,0) and c.foe_hp[0]<hp[0],"frontline attacks guard")
	c.select_foe(1)
	check(c.take_action(1,0) and c.foe_hp[1]<hp[1],"ranged attacks behind guard")
	check(c.choose_enemy_target({"pattern":"normal"},c.alive_heroes())==0,"tank protects front")
	c.hp[2]=1
	check(c.choose_enemy_target({"pattern":"flank"},c.alive_heroes())==2,"flank targets weakest rear")
	c.hp[0]=0;c.hp[4]=0
	check(c.living_front().is_empty() and c.choose_enemy_target({"pattern":"normal"},c.alive_heroes())==1,"rear exposed after front falls")
	c.foe_hp[0]=0
	check(not c.has_enemy_guard() and c.can_reach(4,0,1),"guard death exposes targets")
	var copy=c.tactical_copy()
	check(copy.party==c.party and copy.living_front()==c.living_front() and copy.has_enemy_guard()==c.has_enemy_guard(),"AI copies formation")
	print("EMBER_FORMATION: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
