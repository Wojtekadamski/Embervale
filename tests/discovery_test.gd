extends SceneTree
const C=preload("res://scripts/campaign.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func _initialize():
	var s=C.new()
	check(not s.discover(0),"discovery requires proximity")
	check(not s.discover(-1),"invalid discovery")
	s.position=C.point(C.DISCOVERIES[0].pos)
	check(not s.discover(4),"regional isolation")
	var before:Array=[s.gold,s.wood,s.stone,s.xp,s.points]
	check(s.discover(0),"explore first shrine")
	check(s.gold==before[0]+15 and s.xp==before[3]+15 and s.points==before[4]+1,"exact shrine rewards")
	check(not s.discover(0),"no duplicate reward")
	s.battle=0
	s.position=C.point(C.DISCOVERIES[1].pos)
	check(not s.discover(1),"no exploration in combat")
	s.battle=-1
	s.defeated=[3,7]
	for r in range(3):
		check(s.travel(r),"travel to region "+str(r))
		for i in range(r*4,r*4+4):
			s.position=C.point(C.DISCOVERIES[i].pos)
			if not s.discovered.has(i):
				check(s.discover(i),"discovery "+str(i))
				check(not s.discover(i),"one-time discovery "+str(i))
	check(s.discovered.size()==12 and s.level>1,"all discoveries and leveling")
	var t=C.new()
	check(t.restore(JSON.parse_string(JSON.stringify(s.snapshot()))),"v3 saved discoveries")
	check(t.snapshot()==s.snapshot(),"all fields preserved")
	var old=s.snapshot();old.version=2;old.erase("discovered")
	check(t.restore(old),"v2 migration")
	check(t.discovered.is_empty() and t.gold==old.gold and t.region==old.region,"additive migration")
	var corrupt=s.snapshot();corrupt.discovered=[99]
	check(not t.restore(corrupt),"reject corrupted discovery ID")
	corrupt=s.snapshot();corrupt.discovered=[0,0]
	check(not t.restore(corrupt),"reject repeated discovery ID")
	print("EMBER_DISCOVERY: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
