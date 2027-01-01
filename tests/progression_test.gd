extends SceneTree
const C=preload("res://scripts/campaign.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)

func fight(s,i:int)->bool:
	s.position=C.point(C.ENEMIES[i].pos)
	if not s.begin(i):return false
	var count=0
	while s.battle>=0 and count<100:
		s.fight_round()
		count+=1
	return s.defeated.has(i)

func gather_region(s,i:int):
	for j in range(i*8,(i+1)*8):
		s.position=C.point(C.RESOURCES[j].pos)
		check(s.gather(j),"resource %d"%j)

func npc(s):
	s.position=C.NPC_POS
	return s.interact_npc()

func invest(s):
	for i in s.party:
		if s.level>=2:
			s.learn(i,0)
		if s.level>=4:
			s.learn(i,1)
	for i in s.party:
		s.equip(i)
	# Research within real collected resources, keep some for recruitment when possible.
	s.study(0)

func _initialize():
	var s=C.new()
	check(not s.travel(1),"locked destination")
	check(not s.recruit(6),"locked new hero")
	check(not s.learn(0,1),"talent prerequisite")
	s.position=C.point(C.RESOURCES[8].pos)
	check(not s.gather(8),"resource isolation across regions")
	s.position=C.point(C.ENEMIES[4].pos)
	check(not s.begin(4),"encounter isolation across regions")
	check(s.interact_npc()==-1,"NPC distance enforced")
	check(npc(s)==1,"accept side quest")
	check(npc(s)==0,"claim before completion blocked")
	gather_region(s,0)
	var gold_before:int=s.gold
	check(npc(s)==2 and s.gold==gold_before+65 and s.points==1,"quest completed and reward received")
	check(npc(s)==0,"no duplicate reward")
	check(s.recruit(3),"mage recruited with collected resources")
	check(s.recruit(4),"berserker recruited")
	check(s.recruit(5),"paladin recruited")
	check(s.party.size()==4 and s.owned.size()==6,"four active heroes plus reserve")
	check(s.learn(0,0) and s.talents[0]==1,"class skill learned")
	check(not s.learn(0,1),"insufficient talent points")
	check(s.swap_party(3,5) and s.front(5) and s.party[0]==5,"formation front swaps")
	check(s.front(0) and s.swap_party(1,3),"restore tank and mage")
	for i in range(4):
		if i>0:invest(s)
		check(fight(s,i),"real economy victory %d"%i)
	check(s.highest_region()==1 and s.quest==3,"second region unlock")
	check(s.travel(1),"travel to snow")
	check(npc(s)==1,"accept second quest")
	gather_region(s,1)
	check(not s.recruit(6),"cannot recruit on expedition")
	s.travel(0)
	check(s.recruit(6) and s.owned.has(6) and not s.party.has(6),"full team recruits to reserve")
	check(s.swap_party(1,6) and s.party.has(6),"reserve swap")
	check(not s.toggle_party(4),"full formation limit")
	check(s.recruit(7),"recruit rogue")
	check(s.swap_party(1,7),"make rogue active")
	s.travel(1)
	for i in range(4,8):
		invest(s)
		check(fight(s,i),"real economy victory %d"%i)
		if i==5:check(npc(s)==2,"second quest reward")
	check(s.highest_region()==2 and s.quest==4,"third region unlock")
	check(s.travel(2),"travel to ruins")
	check(npc(s)==1,"accept final side quest")
	gather_region(s,2)
	s.travel(0)
	check(s.recruit(8),"recruit alchemist")
	check(s.recruit(9),"recruit bard")
	check(s.swap_party(2,8),"alchemist active")
	check(s.swap_party(1,9),"bard active")
	check(s.swap_party(1,7),"restore damage dealer")
	s.travel(2)
	for i in range(8,12):
		invest(s)
		check(fight(s,i),"real economy victory %d"%i)
		if i==9:check(npc(s)==2,"last quest reward")
	check(s.quest==5,"full campaign clear")
	check(s.level>=6 and s.points>=0,"leveling")
	var r=C.new()
	check(r.restore(JSON.parse_string(JSON.stringify(s.snapshot()))),"v2 saved campaign loads")
	check(r.snapshot()==s.snapshot(),"all talents, party, research, region and quests retained")
	var old={"version":1,"gold":80,"wood":42,"stone":22,"level":3,"xp":12,"building_levels":[1,1,1,1,1],"party":[0,1,2],"gear":[1,0,0,0,0,0],"defeated":[0],"gathered":[0,1],"pos":[6.3,7.2],"quest":2}
	check(r.restore(old),"v1 migration")
	check(r.gear.size()==10 and r.gear[0]==1 and r.owned==[0,1,2] and r.points==4 and r.gold==80 and r.quest==2,"migration preserves progress & grants talent points")
	var corrupt=r.snapshot()
	corrupt.talents[0]=99
	check(not r.restore(corrupt),"reject corrupted talent")
	corrupt=r.snapshot()
	corrupt.region=2
	check(not r.restore(corrupt),"reject locked region")
	var tech=C.new()
	tech.gold=1000
	tech.wood=1000
	tech.stone=1000
	var a:int=tech.attack(1)
	check(tech.study(0) and tech.attack(1)==a+4,"tactics is functional")
	check(not tech.study(0),"tech castle gate")
	check(tech.study(1),"economy")
	var prev:int=tech.wood
	tech.produce(20)
	check(tech.wood==prev+6,"economy production effect")
	var m:int=tech.max_hp(0)
	check(tech.study(2) and tech.max_hp(0)==m+10,"medicine actual HP")
	check(tech.upgrade(0) and tech.study(0),"castle unlocks research levels")
	print("EMBER_PROGRESSION: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
