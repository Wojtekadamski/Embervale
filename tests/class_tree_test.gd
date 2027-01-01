extends SceneTree
const C=preload("res://scripts/campaign.gd")
const Classes=preload("res://scripts/class_tree.gd")
const F=preload("res://scripts/frontier_data.gd")
const AI=preload("res://scripts/tactical_ai.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:failures+=1;printerr("FAIL: "+msg)
func ready(hero:int,branch:int=-1):
	var c=C.new()
	c.level=8;c.points=40
	c.owned=Array(range(10));c.party=[0,1,2,5]
	if not c.party.has(hero):c.party[3]=hero
	if hero in [1,2,3,6,8,9] and c.front_rank(hero):c.swap_slots(c.party.find(hero),1)
	c.heal()
	if branch>=0:
		for k in 3:check(c.learn_tree(hero,branch),"unlock %d/%d/%d"%[hero,branch,k])
	return c
func encounter(c,hero:int,group:bool=false):
	if group:
		c.position=C.point(F.group(4).pos);c.begin_frontier(4)
		c.foe_hp.fill(99999);c.enemy_hp=99999
	else:
		var foe:int=9 if hero==8 else 2
		if foe==9:c.region=2;c.defeated=[3,7]
		c.position=C.point(C.ENEMIES[foe].pos);c.begin(foe);c.enemy_hp=99999
	c.simulation=true
	c.initiative_order=[hero,100]
	c.initiative_index=0
	c.cooldowns[hero]=0
func damage(c,hero:int,kind:int,flags:Array=[])->int:
	encounter(c,hero)
	for key in flags:c.apply_status(key,3,1)
	if flags.has("low"):c.hp[hero]=int(c.max_hp(hero)*.25)
	check(c.take_action(hero,kind),"legal model action")
	return c.last_damage
func hit(c,hero:int)->int:
	encounter(c,hero)
	c.turn=1
	c.enemy_response({"pattern":"normal","atk":70,"hp":99999},c.alive_heroes(),false)
	return c.last_hit
func _initialize():
	var c=C.new()
	c.points=20
	check(not c.learn_tree(0,0),"level gate 2")
	c.level=2
	check(not c.learn_tree(-1,0) and not c.learn_tree(0,-1) and not c.learn_tree(9,0),"invalid / locked hero")
	check(c.learn_tree(0,0) and c.points==19 and c.defense(0)==9,"actual defense node")
	check(not c.learn_tree(0,0),"level gate 5")
	c.level=5
	check(c.learn_tree(0,0) and c.points==18,"rank two")
	check(not c.learn_tree(0,0),"level gate 8")
	c.level=8;c.points=1
	check(not c.learn_tree(0,0),"capstone costs 2")
	c.points=20
	check(c.learn_tree(0,0) and c.points==18 and c.specialization(0)==Classes.PATHS[0][0].name,"mastery unlock")
	check(c.learn_tree(0,1) and c.learn_tree(0,1) and not c.learn_tree(0,1),"exclusive mastery, mixed lower ranks")
	check(c.tree_invested(0)==6,"investment cost")
	c.heal();var saved:Dictionary=c.snapshot();var loaded=C.new()
	check(loaded.restore(JSON.parse_string(JSON.stringify(saved))) and loaded.snapshot()==saved,"save roundtrip")
	var bad:Dictionary=saved.duplicate(true);bad.tree_ranks[1]=3
	check(not loaded.restore(bad),"reject two capstones")
	bad=saved.duplicate(true);bad.tree_ranks[0]=4
	check(not loaded.restore(bad),"reject invalid rank")
	bad=saved.duplicate(true);bad.tree_ranks[19]=1
	check(not loaded.restore(bad),"reject unowned tree")
	bad=saved.duplicate(true);bad.level=1
	check(not loaded.restore(bad),"reject mastery beyond level")
	bad=saved.duplicate(true);bad.erase("tree_ranks")
	check(not loaded.restore(bad),"reject missing v14 field")
	bad=saved.duplicate(true);bad.version=13;bad.erase("tree_ranks")
	check(loaded.restore(bad) and loaded.tree_ranks.all(func(k):return k==0) and loaded.points==saved.points and loaded.equipment==saved.equipment,"v13 migration preserves everything")
	c.position=Vector2(12,12)
	check(not c.reset_tree(0),"reset only settlement")
	c.position=Vector2(4,4)
	var points:int=c.points
	check(c.reset_tree(0) and c.points==points+6 and c.tree_invested(0)==0,"exact refund")
	check(not c.reset_tree(0),"no duplicate refund")
	var wounded=ready(2,0)
	wounded.hp[2]=wounded.max_hp(2)-30
	var old_max:int=wounded.max_hp(2)
	var old_attributes:Array=wounded.attributes.duplicate()
	var old_talents:Array=wounded.talents.duplicate()
	check(wounded.reset_tree(2) and wounded.max_hp(2)==old_max-18 and wounded.hp[2]==wounded.max_hp(2)-30,"reset preserves wounds")
	check(wounded.attributes==old_attributes and wounded.talents==old_talents,"reset preserves old development")
	wounded.hp[2]=0
	check(wounded.learn_tree(2,0) and wounded.hp[2]==0,"HP node cannot resurrect hero")
	check(wounded.reset_tree(2) and wounded.hp[2]==0,"reset cannot resurrect hero")
	# All sixty unique nodes, shared cost/gating, stat bonuses and isolated AI copies.
	for hero in 10:
		for branch in 2:
			var base=ready(hero);var full=ready(hero,branch)
			check(full.points==36 and full.tree_invested(hero)==4 and full.tree_rank(hero,branch)==3,"path exact cost")
			check(full.attack(hero)-base.attack(hero)==full.tree_bonus(hero,"attack"),"ATK applied")
			check(full.defense(hero)-base.defense(hero)==full.tree_bonus(hero,"defense"),"OBR applied")
			check(full.hero_speed(hero)-base.hero_speed(hero)==full.tree_bonus(hero,"speed"),"SPD applied")
			check(full.max_hp(hero)-base.max_hp(hero)==full.tree_bonus(hero,"hp") and full.hp[hero]==full.max_hp(hero),"HP applied")
			check(full.critical_chance(hero)-base.critical_chance(hero)==full.tree_bonus(hero,"crit"),"crit applied")
			var snapshot=full.snapshot();var restore=C.new()
			check(restore.restore(JSON.parse_string(JSON.stringify(snapshot))) and restore.snapshot()==snapshot,"each path save")
			var copy=full.tactical_copy()
			check(copy.tree_ranks==full.tree_ranks,"AI copies trees")
			copy.tree_ranks[hero*2+branch]=0
			check(full.tree_rank(hero,branch)==3,"isolated AI copy")
			encounter(full,hero)
			check(not full.learn_tree(hero,1-branch) and not full.reset_tree(hero),"no mutation during battle")
			var a:Dictionary=AI.choose(full)
			check(not a.is_empty() and a.hero==hero and full.can_use_action(hero,a.kind,a.target),"AI supports trained class")
	# Actual conditional effects, not only data values.
	var a=ready(0,0);var b=ready(0)
	check(hit(b,0)-hit(a,0)==5,"Alden defense + front mitigation")
	a.cast_skill(0,a.alive_heroes());b.cast_skill(0,b.alive_heroes())
	check(a.status("shield")-b.status("shield")==6,"Alden rear protection synergy")
	a=ready(0,1);encounter(a,0);var old_hp:int=a.enemy_hp;a.enemy_response({"pattern":"normal","atk":70,"hp":99999},a.alive_heroes(),false)
	check(old_hp-a.enemy_hp==5,"Alden thorns actual counter")
	check(damage(ready(0,1),0,0)>damage(ready(0),0,0)+10,"Alden melee mastery")
	check(damage(ready(1,0),1,0)>damage(ready(1),1,0)+10,"Liora rear sniper damage")
	a=ready(1,1);encounter(a,1);a.cast_skill(1,a.alive_heroes());check(a.status("vulnerable")==3,"Liora mark")
	check(damage(ready(1,1),1,0,["bleed"])>damage(ready(1,1),1,0),"Liora bleeding synergy")
	a=ready(2,0);b=ready(2);encounter(a,2);encounter(b,2);a.hp[0]=1;b.hp[0]=1;a.cast_skill(2,a.alive_heroes());b.cast_skill(2,b.alive_heroes())
	check(a.hp[0]-b.hp[0]==17,"Mira heal mastery actual HP")
	a=ready(2,1);encounter(a,2);a.cast_skill(2,a.alive_heroes());check(a.status("shield")==5,"Mira shield")
	check(damage(ready(2,1),2,1)>damage(ready(2),2,1)+6,"Mira skill damage")
	a=ready(3,0);encounter(a,3);a.apply_status("vulnerable",2,4);a.cast_skill(3,a.alive_heroes());check(a.status("burn")==24,"Vey fire synergy")
	a=ready(3,1);encounter(a,3);a.cast_skill(3,a.alive_heroes());check(a.status("slow")==8,"Vey frost")
	check(damage(ready(3,1),3,0,["slow"])>damage(ready(3,1),3,0),"shatter damage")
	a=ready(4,0);encounter(a,4);a.cast_skill(4,a.alive_heroes());check(a.status("bleed")==11,"Bram bleed")
	check(damage(ready(4,0),4,0,["low"])>damage(ready(4),4,0,["low"])+8,"Bram low HP damage")
	a=ready(4,1);a.party=[4,1,2,3];encounter(a,4);a.turn=1;old_hp=a.enemy_hp;a.enemy_response({"pattern":"normal","atk":70,"hp":99999},a.alive_heroes(),false);check(old_hp-a.enemy_hp==8,"Bram front reflect")
	a=ready(5,0);b=ready(5);check(hit(b,5)-hit(a,5)==3,"Sera protects Alden")
	a.cast_skill(5,a.alive_heroes());b.cast_skill(5,b.alive_heroes());check(a.status("shield")-b.status("shield")==4,"Sera shield bonus")
	a=ready(5,1);b=ready(5);encounter(a,5);encounter(b,5);a.hp[0]=1;b.hp[0]=1;a.cast_skill(5,a.alive_heroes());b.cast_skill(5,b.alive_heroes());check(a.hp[0]-b.hp[0]==13,"Sera Mira synergy")
	a=ready(6,0);encounter(a,6);a.cast_skill(6,a.alive_heroes());check(a.status("renew")==15,"Nym renew")
	a.hp[0]=1;a.turn=2;var pre:int=a.hp[0];a.party_round_passives(a.alive_heroes());check(a.hp[0]-pre>=27,"Nym passive heal bonus")
	a=ready(6,1);encounter(a,6);a.cast_skill(6,a.alive_heroes());check(a.status("slow")==17,"Nym slow")
	check(damage(ready(6,1),6,0,["slow"])>damage(ready(6,1),6,0),"Nym slowed damage")
	check(damage(ready(7,0),7,0)>damage(ready(7),7,0)+10,"Rook opening damage")
	a=ready(7,1);encounter(a,7,true);a.select_foe(1);check(AI.legal(a).any(func(move):return move.kind==1 and move.target==1),"AI can bypass guard with mastery");check(a.can_use_action(7,1,1) and not a.can_use_action(7,0,1) and a.take_action(7,1),"Rook class special penetrates guard")
	check(damage(ready(7,1),7,0,["vulnerable"])>damage(ready(7,1),7,0)+8,"Rook vulnerability synergy")
	a=ready(8,0);encounter(a,8);a.apply_status("burn",3,1);a.cast_skill(8,a.alive_heroes());check(a.status("poison")==17,"Iona fire poison synergy")
	a=ready(8,1);encounter(a,8);a.cast_skill(8,a.alive_heroes());check(a.status("vulnerable")==7,"Iona armor break")
	check(damage(ready(8,1),8,0,["vulnerable"])>damage(ready(8,1),8,0),"Iona penetration")
	a=ready(9,0);encounter(a,9);a.cast_skill(9,a.alive_heroes());check(not a.front_rank(9) and a.status("rally")==9,"Fenn rear rally")
	a=ready(9,1);encounter(a,9);a.cast_skill(9,a.alive_heroes());check(a.status("renew")==5 and a.status("shield")==5,"Fenn protection specialization")
	print("EMBER_CLASS_TREE: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
