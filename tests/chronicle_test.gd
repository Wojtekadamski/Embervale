extends SceneTree
const C=preload("res://scripts/campaign.gd")
const N=preload("res://scripts/chronicle_data.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func prepare(region:int):
	var c=C.new()
	c.defeated=[3,7,11] if region>=3 else [3,7] if region==2 else [3] if region==1 else []
	if region==3:
		c.act_choices[2]=0
		c.act_claimed[2]=1
	c.travel(region)
	c.gold=500;c.wood=500;c.stone=500
	return c
func visit(c,i:int):
	var site:int=N.TALES[i].site
	c.position=C.point(C.DISCOVERIES[site].pos)
	check(c.discover(site),"discover site "+str(site))
func _initialize():
	for realm in 4:
		for first in 2:
			for second in 2:
				var c=prepare(realm)
				var a:int=realm*2
				var b:int=a+1
				visit(c,b)
				check(not c.resolve_tale(b,second),"chain lock")
				visit(c,a)
				c.position=Vector2(23,23)
				check(not c.resolve_tale(a,first),"distance gate")
				c.position=C.point(C.DISCOVERIES[N.TALES[a].site].pos)
				c.battle=0
				check(not c.resolve_tale(a,first),"battle gate")
				c.battle=-1
				var cost:Array=N.TALES[a].choices[first].cost
				var reward:Array=N.TALES[a].choices[first].reward
				var resources:Array=[c.gold,c.wood,c.stone]
				check(c.resolve_tale(a,first),"first decision")
				check([c.gold,c.wood,c.stone]==[resources[0]-cost[0]+reward[0],resources[1]-cost[1]+reward[1],resources[2]-cost[2]+reward[2]],"exact first payout")
				check(not c.resolve_tale(a,1-first),"cannot reverse decision")
				c.position=C.point(C.DISCOVERIES[N.TALES[b].site].pos)
				var expected:Array=N.TALES[b].choices[second].reward.duplicate()
				for k in 3:expected[k]+=N.TALES[b].bonus[first][k]
				check(c.tale_reward(b,second)==expected,"prior choice changes actual reward")
				resources=[c.gold,c.wood,c.stone]
				check(c.resolve_tale(b,second),"second decision")
				check([c.gold,c.wood,c.stone]==[resources[0]+expected[0],resources[1]+expected[1],resources[2]+expected[2]],"exact second payout")
				check(not c.resolve_tale(b,second),"no duplicate payout")
				var copy=C.new()
				check(copy.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and copy.snapshot()==c.snapshot(),"roundtrip")
				var bad=c.snapshot()
				bad.tale_choices[a]=-1
				check(not copy.restore(bad),"reject missing prerequisite")
				bad=c.snapshot()
				bad.discovered.erase(N.TALES[b].site)
				check(not copy.restore(bad),"reject missing discovery")
	var c=C.new()
	visit(c,0)
	c.wood=0
	var before=c.snapshot()
	check(not c.resolve_tale(0,0) and c.snapshot()==before,"insufficient resources atomic")
	check(not c.resolve_tale(-1,0) and not c.resolve_tale(8,0) and not c.resolve_tale(0,2),"invalid ids")
	var old=c.snapshot()
	old.version=6
	old.erase("tale_choices")
	old.hp[0]-=5
	var migrated=C.new()
	check(migrated.restore(old),"v6 migration")
	check(migrated.discovered.has(0) and migrated.hp[0]==old.hp[0] and migrated.tale_choices==[-1,-1,-1,-1,-1,-1,-1,-1],"retain discoveries and hp")
	check(migrated.can_resolve_tale(0,1),"old discovered site can resolve")
	print("EMBER_CHRONICLE: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
