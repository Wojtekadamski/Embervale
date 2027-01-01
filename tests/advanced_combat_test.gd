extends SceneTree
const C=preload("res://scripts/campaign.gd")
const F=preload("res://scripts/frontier_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
const AI=preload("res://scripts/tactical_ai.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)

func group(id:int):
	var c=C.new()
	c.region=F.realm(id)
	c.position=C.point(F.group(id,true).pos)
	check(c.begin_frontier(id),"start group "+str(id))
	return c

func foe_action(c,j:int):
	c.initiative_order=[c.ENEMY_UNIT_OFFSET+j]
	c.initiative_index=0
	return c.take_enemy_turn()

func run(c,max_steps:int=250)->bool:
	for step in max_steps:
		if c.battle<0:break
		if c.enemy_due():c.take_enemy_turn()
		else:
			var a:Dictionary=AI.choose(c)
			if a.is_empty():return false
			if c.frontier_active() and a.kind!=3:c.select_foe(a.target)
			if not c.take_action(a.hero,a.kind):return false
	return c.battle<0 and c.result.begins_with("Zwycięstwo")

func _initialize():
	# Stable IDs and encounter coordinates. Advanced formations remain bounded,
	# and all generated groups use recognized role labels.
	var seen:Dictionary={}
	var fours:int=0
	for id in F.TOTAL:
		var old:Dictionary=F.group(id)
		var fresh:Dictionary=F.group(id,true)
		check(old.pos==fresh.pos and old.loot==fresh.loot and old.xp==fresh.xp,"legacy data "+str(id))
		check(fresh.foes.size() in [2,3,4],"group cap "+str(id))
		if fresh.foes.size()==4:fours+=1
		for e in fresh.foes:seen[e.role]=true
	check(fours>50 and seen.size()==6,"many expanded encounters and all roles")
	var c=group(36)
	check(c.foe_hp.size()==4 and c.initiative_order.size()==7,"four foe seven-turn queue")
	# The encounter's four members all act; high HP is only a fixture so a whole
	# round can be observed independent of random critical strikes.
	c.foe_hp.fill(100000);c.enemy_hp=100000
	c.hp.fill(100000)
	var order:Array=c.initiative_order.duplicate()
	for actor in order:
		check(c.current_unit()==actor,"ordered actor")
		if c.enemy_due():check(c.take_enemy_turn(),"enemy role action")
		else:check(c.take_action(actor,0),"hero turn")
	check(c.turn==1,"one round, one act per unit")
	# Role forecast is used for both actual effect and tactical preview.
	var support=group(4)
	support.turn=1
	support.foe_hp[0]-=50;support.enemy_hp=support.foe_hp[0]
	check(support.foe_role(1)=="support" and support.foe_intent(1).kind=="heal" and support.foe_intent(1).ally_target==0,"support forecasts heal")
	var normal=support.tactical_copy()
	var poisoned=support.tactical_copy()
	poisoned.select_foe(0);poisoned.apply_status("poison",3,1)
	var before:int=support.foe_hp[0]
	foe_action(normal,1);foe_action(poisoned,1)
	check(normal.counter_healed_foe==0 and normal.foe_hp[0]>poisoned.foe_hp[0] and poisoned.foe_hp[0]>before,"poison actually reduces support heal")
	check(support.foe_hp[0]==before and support.foe_effect_summary(0).is_empty(),"copies are isolated")
	var buff=group(4)
	check(buff.foe_intent(1).kind=="buff","healthy squad gets rally")
	foe_action(buff,1)
	check(buff.foe_effect_summary(0).has("rally") and buff.foe_effect_summary(2).has("rally"),"rally applied to allies")
	var defend=group(4)
	defend.turn=2
	check(defend.foe_intent(0).kind=="defend","defender telegraphs")
	foe_action(defend,0)
	check(defend.foe_effect_summary(0).has("fortify"),"fortification applied")
	# Guard bypasses melee reach rules, is a real action, stays on the acting
	# hero, mitigates the next hit, and resists the controller.
	var ctrl=group(11)
	ctrl.turn=1
	check(ctrl.foe_role(0)=="controller" and ctrl.foe_intent(0).kind=="control","controller telegraphs")
	var hero:int=ctrl.foe_intent(0).target
	var unguarded=ctrl.tactical_copy()
	var guarded=ctrl.tactical_copy()
	guarded.initiative_order=[hero,guarded.ENEMY_UNIT_OFFSET]
	guarded.initiative_index=0
	var old_hp:int=guarded.enemy_hp
	check(guarded.can_use_action(hero,3) and guarded.take_action(hero,3),"guard legal")
	check(guarded.last_damage==0 and guarded.enemy_hp==old_hp and guarded.hero_effects(hero).has("guard"),"guard is not an attack")
	foe_action(unguarded,0)
	check(guarded.take_enemy_turn(),"guarded controller resolves")
	check(guarded.hp[hero]>unguarded.hp[hero] and unguarded.hero_effects(hero).has("chill") and not guarded.hero_effects(hero).has("chill"),"guard mitigates and resists")
	check(not guarded.hero_effects(hero).has("guard"),"single-hit guard consumed")
	check(unguarded.hero_speed(hero)<ctrl.hero_speed(hero),"chill lowers initiative")
	# Four distinct boss family profiles with HP boundaries and action changes.
	var signatures:Dictionary={}
	for id in [3,7,11,15]:
		var boss=C.new();boss.region=id/4
		boss.position=C.point(C.ENEMIES[id].pos)
		if id==15:boss.act_choices[3]=0;boss.defeated=[12,13,14]
		check(boss.begin(id),"begin boss")
		var full:int=boss.enemy_hp
		boss.turn=2 if id==15 else 1
		check(boss.foe_role(0)=="boss" and boss.foe_phase()==1,"phase one")
		var a:Dictionary=boss.foe_intent()
		boss.enemy_hp=roundi(full*.55)
		check(boss.foe_phase()==2,"phase two")
		var b:Dictionary=boss.foe_intent()
		boss.enemy_hp=roundi(full*.25)
		check(boss.foe_phase()==3,"phase three")
		var z:Dictionary=boss.foe_intent()
		check(a.label!=b.label and b.label!=z.label and a.kind!=b.kind or b.kind!=z.kind,"phase mechanic changes "+str(id))
		signatures[a.label]=true
		check(not z.detail.is_empty() and z.phase==3,"readable telegraph")
	check(signatures.size()==4,"unique boss telegraphs")
	# The two new kingdoms have distinct second-phase mechanics rather than
	# simply reusing the fire and frost bosses of the old regions.
	for realm in [4,5]:
		var late=C.new();late.region=realm;late.dungeon=realm
		var idx:int=D.entrance_boss(realm)
		late.dungeon_defeated=D.prerequisites(idx).duplicate()
		late.position=C.point(D.ENEMIES[idx].pos)
		check(late.begin_dungeon(idx),"late boss begins")
		late.enemy_hp=roundi(late.enemy_hp*.55)
		late.turn=0
		var intent:Dictionary=late.foe_intent()
		check(intent.phase==2 and intent.kind==("defend" if realm==4 else "drain"),"late boss unique mid-phase move")
		var before_hp:int=late.enemy_hp
		foe_action(late,0)
		if realm==4:check(late.foe_effect_summary(0).has("fortify"),"copper shell real armor buff")
		else:check(late.enemy_hp>before_hp,"eclipse leech actual HP")
	var ambush=group(1)
	check(ambush.foe_intent(1).kind=="assassinate" and ambush.foe_intent(1).target in ambush.living_rear(),"assassin targets rear rank")
	# Real starter group and expanded group using only the actual model.
	var real=group(0)
	check(run(real),"real starter threat is beatable")
	# A trained party can take a remote four-foe elite. No forced wins or
	# combat state overwrites in this representative test.
	var trained=C.new()
	trained.gold=1000
	trained.recruit(3)
	trained.level=8;trained.heal()
	trained.position=C.point(F.group(36,true).pos)
	check(trained.begin_frontier(36) and run(trained),"trained party wins actual remote group")
	# Encounter state never enters the persistent v18 schema.
	var save=trained.snapshot()
	check(save.version==C.VERSION and not save.has("hero_combat_effects") and not save.has("foe_combat_buffs"),"save schema excludes temporary combat state")
	var last_hp:int=0;var last_atk:int=0;var last_speed:int=0
	for difficulty in 4:
		var profile=C.new()
		profile.difficulty=difficulty
		var group_id:int=F.sector_ids(0,1)[4]
		profile.position=C.point(F.group(group_id,true).pos)
		check(profile.begin_frontier(group_id),"expanded group difficulty "+str(difficulty))
		var enemy:Dictionary=profile.group_foe(0)
		check(int(enemy.hp)>last_hp and int(enemy.atk)>last_atk,"difficulty scales group HP and ATK")
		check(profile.foe_speed(0)>=last_speed and profile.foe_hp.size()==4,"difficulty retains queue and scales SPD")
		last_hp=int(enemy.hp);last_atk=int(enemy.atk);last_speed=profile.foe_speed(0)
	print("EMBER_ADVANCED_COMBAT: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
