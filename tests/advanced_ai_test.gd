extends SceneTree
const C=preload("res://scripts/campaign.gd")
const A=preload("res://scripts/tactical_ai.gd")
const F=preload("res://scripts/frontier_data.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)

func setup(id:int,initiative:bool=true):
	var c=C.new()
	c.initiative_mode=initiative
	c.owned=[0,1,2,3,5,8]
	c.party=[0,1,2,3]
	c.level=12
	c.heal()
	c.position=C.point(F.group(id).pos)
	check(c.begin_frontier(id),"begin actual frontier fight")
	for k in A.ENEMY_TURN_LIMIT:
		if not c.enemy_due():break
		c.take_enemy_turn()
	return c

func fingerprint(c)->Array:
	var parts:Array=[]
	for k in ["hp","foe_hp","foe_effects","statuses","status_power","cooldowns","weapon_cooldowns","initiative_order"]:
		parts.append(c.get(k).duplicate(true))
	parts.append_array([c.battle,c.turn,c.initiative_index,c.action_count,c.foe_target,c.enemy_hp,c.result])
	if c.has_method("hero_effects"):
		for i in c.party:parts.append(c.hero_effects(i).duplicate(true))
	return parts

func _initialize():
	var c=setup(6)
	var before:Array=fingerprint(c)
	seed(12345);var expected:int=randi();seed(12345)
	var first:Dictionary=A.choose(c)
	check(not first.is_empty() and c.can_use_action(first.hero,first.kind,first.target),"legal initiative action")
	check(A.choose(c)==first,"stable repeated choice")
	check(randi()==expected,"real RNG unchanged by decision")
	check(fingerprint(c)==before,"battle fields untouched by decision")
	A.utility(c)
	check(fingerprint(c)==before,"utility alone is pure")
	var low=setup(2,false)
	low.foe_hp[0]=1;low.enemy_hp=1;low.foe_hp[1]=170
	low.cooldowns.fill(0)
	var choice:Dictionary=A.choose(low)
	check(choice.target==0,"removes vulnerable support instead of spreading damage")
	check(low.select_foe(choice.target) and low.take_action(choice.hero,choice.kind) and low.foe_hp[0]==0,"support actually eliminated by legal action")
	var dots=setup(0,false)
	dots.foe_hp[0]=5;dots.enemy_hp=5
	var plain:float=A.utility(dots)
	dots.apply_status("burn",3,100)
	var burn:float=A.utility(dots)
	dots.apply_status("poison",3,100)
	check(is_equal_approx(A.utility(dots),burn),"no utility for damage-over-time overkill")
	check(burn>plain,"useful damage-over-time valued")
	var counter=setup(2,false)
	counter.foe_hp[1]=100
	check(counter.select_foe(1),"select wounded ally of support")
	counter.enemy_hp=100
	var forecast:Dictionary=counter.foe_intent(0)
	check(counter.foe_role(0)=="support" and forecast.kind=="heal" and forecast.ally_target==1,"support forecast identifies wounded ally")
	counter.apply_status("burn",3,100)
	var before_poison:float=A.utility(counter)
	counter.apply_status("poison",3,100)
	check(A.utility(counter)>before_poison,"forecast anti-healing adds utility even on saturated DOT")
	var heal=setup(6,false)
	heal.cooldowns.fill(0);heal.hp[0]=20
	var vulnerable:float=A.utility(heal)
	heal.hp[0]+=20
	check(A.utility(heal)>vulnerable,"low-health survival improvement valued")
	var full=setup(6,false)
	full.heal()
	var baseline:float=A.utility(full)
	full.apply_status("renew",2,500)
	check(is_equal_approx(A.utility(full),baseline),"no utility for overhealing full HP")
	var boss=C.new()
	boss.owned=[0];boss.party=[0];boss.attributes[1]=5;boss.heal()
	boss.position=C.point(C.ENEMIES[3].pos)
	check(boss.begin(3),"begin actual boss guard test")
	boss.initiative_order=[0,100];boss.initiative_index=0
	boss.cooldowns.fill(3);boss.weapon_cooldowns.fill(3)
	boss.hp[0]=34
	var attack:Dictionary={"hero":0,"kind":0,"target":0}
	var defend:Dictionary={"hero":0,"kind":3,"target":0}
	var attack_preview=A.simulate(boss,attack)
	var guard_preview=A.simulate(boss,defend)
	check(attack_preview!=null and guard_preview!=null and guard_preview.battle>=0 and attack_preview.battle<0,"guard can survive announced otherwise lethal strike")
	choice=A.choose(boss)
	check(choice.kind==3,"AUTO guards instead of immediate lethal attack")
	boss.enemy_hp=100
	check(boss.foe_role()=="boss" and boss.foe_phase()==3 and boss.foe_intent().phase==3,"phase-aware boss forecast")
	var large=setup(7)
	var elapsed:int=0
	var decisions:int=0
	for step in 180:
		if large.battle<0:break
		if large.enemy_due():
			check(large.take_enemy_turn(),"enemy legal turn")
			continue
		var ts:int=Time.get_ticks_usec()
		choice=A.choose(large)
		elapsed+=Time.get_ticks_usec()-ts
		decisions+=1
		check(not choice.is_empty() and large.can_use_action(choice.hero,choice.kind,choice.target),"legal boss decision")
		if choice.is_empty():break
		check(large.select_foe(choice.target) and large.take_action(choice.hero,choice.kind),"execute boss decision")
	check(large.battle<0 and large.result.begins_with("Zwycięstwo"),"four heroes defeat three-foe miniboss")
	check(decisions>0,"benchmark exercised AI")
	print("EMBER_ADVANCED_AI: %d checks, %d failed; %d decisions, %.2f ms mean in headless harness"%[checks,failures,decisions,float(elapsed)/maxi(1,decisions)/1000.0])
	quit(1 if failures>0 else 0)
