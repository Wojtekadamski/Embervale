extends SceneTree
const C=preload("res://scripts/campaign.gd")
const A=preload("res://scripts/tactical_ai.gd")
const F=preload("res://scripts/frontier_data.gd")
const FX=preload("res://scripts/arena_fx.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func run_auto(c,limit:int=300)->bool:
	for j in limit:
		if c.battle<0:break
		var choice:Dictionary=A.choose(c)
		check(not choice.is_empty(),"AI has legal move")
		if choice.is_empty():return false
		check(c.can_use_action(choice.hero,choice.kind),"legal hero and ability")
		if c.frontier_active():check(c.select_foe(choice.target),"legal target")
		var previous:int=c.last_actor
		var alive:int=c.alive_heroes().size()
		check(c.take_action(choice.hero,choice.kind),"execute through real engine")
		check(previous!=choice.hero or alive==1,"rotation rule")
	return c.battle<0 and c.result.begins_with("Zwycięstwo")
func _initialize():
	var c=C.new()
	c.initiative_mode=false
	c.position=C.point(C.ENEMIES[0].pos);c.begin(0)
	var snapshot=c.snapshot()
	var before_enemy:int=c.enemy_hp
	var before_cooldowns:Array=c.cooldowns.duplicate()
	seed(7819);var expected_random:int=randi();seed(7819)
	var choice:Dictionary=A.choose(c)
	check(randi()==expected_random,"preview does not consume actual RNG")
	check(c.snapshot()==snapshot and c.enemy_hp==before_enemy and c.cooldowns==before_cooldowns and c.action_count==0,"preview does not mutate live fight")
	check(c.can_use_action(choice.hero,choice.kind),"first action legal")
	check(run_auto(c),"default starter beats wolf")
	var group=C.new()
	group.initiative_mode=false
	group.position=C.point(F.group(2).pos);group.begin_frontier(2)
	group.foe_hp=[1,200];group.enemy_hp=1
	group.cooldowns.fill(0)
	choice=A.choose(group)
	check(choice.target==0,"prioritizes low-health healer")
	check(group.select_foe(choice.target) and group.take_action(choice.hero,choice.kind) and group.foe_hp[0]==0,"actually removes healer")
	check(not group.select_foe(0),"dead target rejected")
	for k in range(2):
		var s=C.new()
		s.initiative_mode=false
		s.owned=[0,1,2,3,5,8];s.party=s.owned.duplicate();s.level=12;s.heal()
		s.grant_item(2);s.equip_item(3,0,2)
		s.grant_item(4);s.equip_item(0,0,4)
		s.position=C.point(F.group(6+k).pos);s.begin_frontier(6+k)
		check(run_auto(s),"AI group and miniboss "+str(k))
	var heal=C.new()
	heal.initiative_mode=false
	heal.position=C.point(C.ENEMIES[3].pos);heal.begin(3);heal.enemy_hp=3000
	heal.cooldowns.fill(0)
	heal.hp[0]=30
	heal.actions_in_round=heal.action_budget-1
	var selection:Dictionary=A.choose(heal)
	var after=A.simulate(heal,selection)
	check(after!=null,"emergency defensive selection")
	var reckless=heal.tactical_copy()
	reckless.take_action(1,0)
	check(A.utility(after)>A.utility(reckless),"uses better survival tradeoff than reckless attack")
	var w=C.new()
	w.initiative_mode=false
	w.owned=[0];w.party=[0];w.grant_item(5);w.equip_item(0,0,5)
	w.position=C.point(C.ENEMIES[3].pos);w.begin(3);w.enemy_hp=600
	w.hp[0]=50;w.weapon_cooldowns[0]=0;w.cooldowns[0]=3
	choice=A.choose(w)
	check(choice.hero==0 and choice.kind==2,"rare weapon special chosen")
	check(w.take_action(choice.hero,choice.kind) and w.last_weapon==5,"weapon executed")
	var old=C.new().snapshot();old.version=11;old.erase("auto_battle");old.erase("battle_fast")
	var migrated=C.new()
	migrated.initiative_mode=false
	check(migrated.restore(old) and not migrated.auto_battle and not migrated.battle_fast,"old saves manual by default")
	migrated.auto_battle=true;migrated.battle_fast=true
	var copy=C.new()
	copy.initiative_mode=false
	check(copy.restore(migrated.snapshot()) and copy.auto_battle and copy.battle_fast,"preference saved")
	var bad=migrated.snapshot();bad.auto_battle=1
	check(not copy.restore(bad),"invalid preference rejected")
	for hero in 10:
		check(not FX.style(hero,0,-1).is_empty() and not FX.style(hero,1,-1).is_empty(),"animation style every class")
	for weapon in range(1,6):check(not FX.style(0,2,weapon).is_empty(),"weapon animation")
	print("EMBER_AI: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
