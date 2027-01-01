extends SceneTree
const C=preload("res://scripts/campaign.gd")
const D=preload("res://scripts/tactics_data.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func setup(ids:Array,diff:int=1):
	var c=C.new()
	c.initiative_mode=false
	c.owned=ids.duplicate()
	c.party=ids.duplicate()
	c.level=40
	c.heal()
	c.set_difficulty(diff)
	c.position=C.point(C.ENEMIES[3].pos)
	c.begin(3)
	c.enemy_hp=100000
	return c
func _initialize():
	var c=setup([0,1,2])
	check(c.action_budget==3 and c.turn==0,"normal gets three actions")
	check(not c.can_use_action(0,1),"class initial charge")
	check(not c.can_use_action(0,2),"no weapon")
	var hp_before:int=c.enemy_hp
	check(c.take_action(0,0) and c.enemy_hp<hp_before and c.last_actor==0,"only selected actor attacks")
	check(c.turn==0 and c.last_hit==0 and c.actions_in_round==1,"no premature counter")
	var enemy:int=c.enemy_hp
	check(not c.take_action(0,0) and c.enemy_hp==enemy,"consecutive basic rejected")
	check(not c.take_action(0,1),"consecutive special rejected")
	check(not c.take_action(9,0),"reserve rejected")
	check(c.take_action(1,0) and c.can_act(0),"different actor permits previous one")
	check(c.take_action(0,1) and c.turn==1 and c.last_counter,"special and enemy response")
	check(c.last_casts==[0] and c.cooldowns[0]==4,"class cooldown reset")
	check(c.action_budget==3 and c.actions_in_round==0,"next action window")
	check(not c.set_difficulty(3),"no difficulty change mid combat")
	c.hp[1]=0;c.hp[2]=0
	check(c.can_act(0) and c.take_action(0,0),"last survivor consecutive allowed")
	check(not c.can_act(1),"dead unavailable")
	check(c.can_act(0) and c.take_action(0,0),"survivor can continue")
	for w in D.WEAPON_SKILLS:
		var s=C.new()
		s.initiative_mode=false
		s.owned=[0,1];s.party=[0,1];s.level=50;s.heal()
		s.grant_item(w)
		check(s.equip_item(0,0,w),"equip rare weapon")
		s.position=C.point(C.ENEMIES[3].pos);s.begin(3);s.enemy_hp=100000
		check(not s.can_use_action(0,2),"weapon initially charging")
		s.take_action(0,0);s.take_action(1,0)
		var prev:int=s.enemy_hp
		check(s.can_use_action(0,2) and s.take_action(0,2),"weapon special %d"%w)
		check(s.last_weapon==w and s.enemy_hp<prev and s.weapon_cooldowns[0]==D.WEAPON_SKILLS[w].cd,"weapon actually used")
		match w:
			2:check(s.status("burn")>0,"burn")
			3:check(s.status("vulnerable")>0,"vulnerability")
			4:check(s.status("slow")>0,"slow")
		check(not s.take_action(0,2),"repeat rejected")
		s.take_action(1,0)
		check(s.weapon_cooldowns[0]==D.WEAPON_SKILLS[w].cd-1 and not s.can_use_action(0,2),"weapon cooldown tick")
	for diff in 4:
		var s=setup([0,1,2],diff)
		var base:Dictionary=C.ENEMIES[3]
		check(s.enemy_data(3).hp==roundi(base.hp*D.DIFFICULTIES[diff].hp),"hp difficulty")
		check(s.enemy_data(3).atk==roundi(base.atk*D.DIFFICULTIES[diff].atk),"atk difficulty")
		check(s.action_budget==maxi(1,3-D.DIFFICULTIES[diff].speed),"counter cadence")
		check(s.enemy_data(3).xp==roundi(base.xp*D.DIFFICULTIES[diff].reward),"XP difficulty")
	var a=C.new()
	a.initiative_mode=false
	a.points=70
	var atk:int=a.attack(0);var mh:int=a.max_hp(0);var df:int=a.defense(0)
	check(a.allocate_attribute(0,0) and a.attack(0)==atk+2,"strength ATK")
	check(a.allocate_attribute(0,1) and a.allocate_attribute(0,1) and a.defense(0)==df+1,"dex defense")
	check(a.allocate_attribute(0,2) and a.max_hp(0)==mh+12 and a.hp[0]==mh+12,"constitution HP")
	atk=a.attack(2)
	check(a.allocate_attribute(2,3) and a.attack(2)==atk+2,"INT magic ATK")
	check(a.allocate_attribute(0,4),"wisdom allocate")
	check(a.allocate_attribute(0,5) and a.critical_chance(0)==3,"luck actual odds")
	check(not a.allocate_attribute(8,3),"unowned cannot allocate")
	for j in 9:check(a.allocate_attribute(0,0),"increase to cap")
	check(not a.allocate_attribute(0,0),"attribute cap")
	check(a.points==54,"points spent exactly")
	a.set_difficulty(2)
	var migrated=C.new()
	migrated.initiative_mode=false
	check(migrated.restore(JSON.parse_string(JSON.stringify(a.snapshot()))) and migrated.snapshot()==a.snapshot(),"new save")
	var invalid=a.snapshot();invalid.attributes[0]=11
	check(not migrated.restore(invalid),"invalid stat")
	invalid=a.snapshot();invalid.difficulty=4
	check(not migrated.restore(invalid),"invalid difficulty")
	var old=C.new().snapshot();old.version=7;old.erase("attributes");old.erase("difficulty")
	check(migrated.restore(old) and migrated.attribute(0,0)==0 and migrated.difficulty==1,"migration to v9")
	a.position=C.point(C.ENEMIES[3].pos);a.begin(3);a.enemy_hp=100000;a.cooldowns[0]=0
	check(not a.allocate_attribute(0,4),"no level during battle")
	a.take_action(0,1)
	check(a.status("shield")==13,"wisdom modifies class protection")
	var q=C.new()
	q.initiative_mode=false
	check(q.task_target(0).kind=="resource" and q.task_target(0).id==0,"main target first resource")
	q.position=C.point(C.RESOURCES[0].pos);q.gather(0)
	check(q.task_target(0).id==1,"main target progresses")
	q.position=C.point(C.RESOURCES[1].pos);q.gather(1)
	check(q.task_target(0).kind=="enemy" and q.task_target(0).id==0,"new main target")
	check(q.task_target(2).kind=="npc","accept side quest")
	q.position=C.NPC_POS;q.interact_npc()
	check(q.task_target(2).kind=="resource","side quest advances")
	check(q.task_target(3).kind=="poi" and q.task_target(3).id==0,"first tale wayfinding")
	check(q.task_pin(2) and migrated.restore(q.snapshot()) and migrated.tracked_task==2,"pin persists")
	print("EMBER_TACTICS: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
