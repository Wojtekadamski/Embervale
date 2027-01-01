extends SceneTree
const C=preload("res://scripts/campaign.gd")
const U=preload("res://scripts/update_check.gd")
var checks:int=0
var failures:int=0
func check(ok:bool, message:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+message)

func _initialize():
	check(U.version_build("v0.2.0-alpha-build2")==2,"valid update tag")
	check(U.version_build("v0.2.0-build15")==15,"stable update tag")
	check(U.version_build("v0.2.0-alpha-build2/other")==-1,"reject invalid update tag")
	var s=C.new()
	check(s.party.size()==3,"starter party")
	check(not s.gather(0),"distance gate")
	s.position=C.point(C.RESOURCES[0].pos)
	check(s.gather(0),"gather wood")
	check(not s.gather(0),"no resource duplication")
	s.position=C.point(C.RESOURCES[2].pos)
	check(s.gather(2) and s.quest==1,"quest advances with resources")
	s.travel(0)
	var old:int=s.gold
	check(s.recruit(3),"recruit mage")
	check(s.gold<old and not s.recruit(3),"recruit charges and no duplicate")
	s.position=C.point(C.ENEMIES[0].pos)
	check(s.begin(0),"fight starts")
	check(not s.recruit(4),"no recruit in battle")
	var rounds=0
	while s.battle>=0 and rounds<50:
		s.fight_round()
		rounds+=1
	check(s.defeated.has(0) and s.quest==2,"wolf & story")
	check(not s.begin(0),"defeated enemy stays defeated")
	s.gold=1000
	s.wood=1000
	s.stone=1000
	check(s.upgrade(3),"forge upgrade")
	check(not s.upgrade(3),"castle gate")
	check(s.upgrade(0) and s.upgrade(3),"castle unlocks forge")
	check(s.equip(3) and s.gear[3]==1,"equipment")
	s.travel(0)
	check(s.recruit(4) and s.recruit(5) and s.party.size()==4 and s.owned.size()==6,"reserve recruitment with full party")
	var before:Array=[s.gold,s.wood,s.stone]
	s.produce(20)
	check(s.gold>before[0] and s.wood>before[1] and s.stone>before[2],"production")
	for i in [1,2,3]:
		s.position=C.point(C.ENEMIES[i].pos)
		check(s.begin(i),"start encounter %d"%i)
		var count=0
		while s.battle>=0 and count<100:
			s.fight_round()
			count+=1
		check(s.defeated.has(i),"balanced victory %d"%i)
	check(s.quest==3 and s.level>1,"campaign completed & level gained")
	var restored=C.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(s.snapshot()))),"JSON round trip")
	check(restored.snapshot()==s.snapshot(),"all progress preserved")
	var bad=s.snapshot()
	bad.party=[99]
	check(not restored.restore(bad),"invalid save rejected")
	check(restored.party==s.party,"invalid save atomic")
	var weak=C.new()
	weak.position=C.point(C.ENEMIES[3].pos)
	weak.party=[1]
	check(weak.begin(3),"boss battle")
	var n=0
	while weak.battle>=0 and n<100:
		weak.fight_round()
		n+=1
	check(not weak.defeated.has(3) and weak.position==Vector2(4,4),"underpowered player retreats")
	print("EMBER_TESTS: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
