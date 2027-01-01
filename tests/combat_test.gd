extends SceneTree
const C=preload("res://scripts/campaign.gd")
const S=preload("res://scripts/skill_data.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func setup(ids:Array)->RefCounted:
	var c=C.new()
	c.owned=ids.duplicate()
	c.party=ids.duplicate()
	c.position=C.point(C.ENEMIES[3].pos)
	c.begin(3)
	c.enemy_hp=100000
	c.auto_skills=false
	c.cooldowns.fill(0)
	return c
func _initialize():
	check(S.SKILLS.size()==C.HEROES.size(),"skill per class")
	var names:Array=[]
	for i in S.SKILLS.size():
		var s=setup([i])
		var before:int=s.enemy_hp
		names.append(S.SKILLS[i].name)
		check(s.can_cast(i),"ready %d"%i)
		check(s.queue_skill(i) and not s.queue_skill(i),"one queue per round %d"%i)
		s.fight_round()
		check(s.last_casts==[i],"manual cast %d"%i)
		check(s.cooldowns[i]==S.SKILLS[i].cd and not s.can_cast(i),"full cooldown %d"%i)
		check(s.enemy_hp<before,"attack occurs %d"%i)
		check(s.queued_skills.is_empty(),"consumed queue %d"%i)
		check(not s.queue_skill(-1) and not s.queue_skill(10),"invalid hero rejected")
	check(names.size()==10 and names.all(func(n):return names.count(n)==1),"unique names")
	var shield=setup([0,5])
	shield.queue_skill(0)
	shield.fight_round()
	check(shield.status("shield")==16 and shield.statuses.shield==1,"paladin boosts guard")
	var bare=setup([0])
	bare.fight_round()
	var protected=setup([0])
	protected.queue_skill(0)
	protected.fight_round()
	check(protected.last_hit==bare.last_hit-12,"shield reduces incoming damage")
	protected.fight_round()
	check(protected.status("shield")==0,"shield expires")
	# Use a high-HP hero with an artificially large enemy HP only for cooldown boundary.
	var timer=setup([0])
	timer.level=30
	timer.heal()
	timer.queue_skill(0)
	timer.fight_round()
	for remaining in range(3,-1,-1):
		timer.fight_round()
		check(timer.cooldowns[0]==remaining,"countdown %d"%remaining)
	check(timer.can_cast(0) and timer.queue_skill(0),"available again")
	timer.fight_round()
	check(timer.last_casts==[0],"recast")
	var synergy=setup([3,8])
	synergy.queue_skill(3)
	synergy.queue_skill(8)
	synergy.fight_round()
	check(synergy.last_casts==[8,3],"setup before spender")
	check(synergy.status("burn")==14 and synergy.status("poison")==7 and synergy.status("vulnerable")==4,"acid empowers burn")
	check(synergy.statuses.burn==2,"three rounds includes cast round")
	var marks=setup([1,4])
	marks.queue_skill(4)
	marks.queue_skill(1)
	marks.fight_round()
	var plain=setup([1,4])
	plain.queue_skill(1)
	plain.fight_round()
	check(marks.last_damage==plain.last_damage+9+7,"bleed empowers archer")
	var heal=setup([2,6])
	heal.hp[6]=35
	heal.queue_skill(2)
	heal.queue_skill(6)
	heal.fight_round()
	check(heal.hp[6]>35 and heal.status("slow")==12 and heal.status("renew")==8,"healing and roots")
	var bard=setup([0,9])
	bard.queue_skill(9)
	bard.fight_round()
	var no_bard=setup([0,9])
	no_bard.fight_round()
	check(bard.last_damage==no_bard.last_damage+6,"rally empowers both attacks")
	var rogue=setup([7,8])
	rogue.queue_skill(8)
	rogue.queue_skill(7)
	rogue.fight_round()
	check(rogue.status("vulnerable")>0 and rogue.last_casts==[8,7],"rogue combo")
	var auto=setup([0,1,2])
	auto.auto_skills=true
	auto.queue_skill(0)
	auto.fight_round()
	check(auto.last_casts.size()==3 and auto.last_casts.count(0)==1,"automatic plus queued cast without duplicates")
	var dead=setup([0,1])
	dead.queue_skill(1)
	dead.hp[1]=0
	dead.fight_round()
	check(not dead.last_casts.has(1) and not dead.can_cast(1),"dead queued hero cannot cast")
	dead.cooldowns[2]=0
	check(not dead.can_cast(2),"reserve cannot cast")
	var fresh=C.new()
	fresh.position=C.point(C.ENEMIES[0].pos)
	fresh.begin(0)
	check(fresh.cooldowns[0]==1 and fresh.cooldowns[1]==2 and fresh.statuses.is_empty(),"fresh battle resets")
	var saved=C.new()
	saved.hp[0]-=15
	saved.auto_skills=false
	check(fresh.restore(saved.snapshot()) and fresh.hp[0]==saved.hp[0],"v4 save retains wounds")
	check(not fresh.auto_skills,"manual preference retained")
	var old=saved.snapshot()
	old.erase("auto_skills")
	check(fresh.restore(old) and fresh.auto_skills,"old v4 defaults to auto")
	old.auto_skills="invalid"
	check(not fresh.restore(old),"reject invalid preference")
	print("EMBER_COMBAT: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
