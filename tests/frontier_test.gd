extends SceneTree
const C=preload("res://scripts/campaign.gd")
const F=preload("res://scripts/frontier_data.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func prepare(r:int=0):
	var c=C.new()
	c.initiative_mode=false
	if r>=1:c.defeated.append(3)
	if r>=2:c.defeated.append(7)
	if r>=3:
		c.defeated.append(11)
		c.act_choices[2]=0
		c.act_claimed[2]=1
	c.travel(r)
	return c
func _initialize():
	for r in 4:
		var nav=F.grid(r)
		check(nav.region.size==Vector2i(200,200),"large map")
		var seen:Array=[]
		for i in range(r*8,r*8+8):
			var g=F.group(i);var d=F.site(i);var cache=F.cache(i)
			for item in [g,d,cache]:
				var p=Vector2i(C.point(item.pos))
				check(F.passable(p,r),"walkable content "+str(p))
				check(not nav.get_id_path(Vector2i(4,4),p).is_empty(),"reachable content "+str(p))
				check(not seen.has(p),"unique position "+str(p)+" region "+str(r))
				seen.append(p)
			check(g.foes.size() in [2,3] and g.foes.all(func(v):return v.hp>0),"multiple foes")
			check(g.tier==2 if i%8==7 else g.tier==1 if i%8==6 else g.tier==0,"elite and miniboss")
		var c=prepare(r)
		var first:int=r*8
		check(not c.frontier_camp_travel(first),"unvisited camp blocked")
		c.position=C.point(F.site(first).pos)
		check(c.discover_frontier(first),"discover camp")
		check(not c.discover_frontier(first),"once only")
		c.position=Vector2(4,4)
		check(c.frontier_camp_travel(first) and c.position==C.point(F.site(first).pos),"fast travel")
		c.position=C.point(F.cache(first).pos)
		check(c.gather_frontier(first) and not c.gather_frontier(first),"once-only cache")
		c.position=C.point(F.site(first+1).pos)
		check(c.discover_frontier(first+1,true) and not c.discover_frontier(first+1,true),"risk event only once")
		var copy=C.new()
		copy.initiative_mode=false
		check(copy.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and copy.snapshot()==c.snapshot(),"roundtrip realm "+str(r))
		check(not c.begin_frontier((first+8)%F.TOTAL),"wrong region blocked")
	var c=C.new()
	c.initiative_mode=false
	c.position=C.point(F.group(0).pos)
	check(c.begin_frontier(0) and c.foe_hp.size()==2,"group starts")
	var prev:int=c.enemy_hp
	c.apply_status("burn",3,13)
	check(c.select_foe(1) and c.status("burn")==0,"target-specific status")
	c.apply_status("poison",3,9)
	check(c.select_foe(0) and c.status("burn")==13 and c.status("poison")==0,"restore target effect")
	var other:int=c.foe_hp[1]
	c.group_dots()
	check(c.foe_hp[0]==prev-13 and c.foe_hp[1]==other-9,"both targets take own DOT")
	c.foe_hp=[1,1];c.enemy_hp=1
	var gold:int=c.gold
	check(c.take_action(0,0) and c.frontier_active() and c.foe_hp[0]==0 and c.foe_target==1,"first kill does not win")
	check(c.gold==gold and not c.select_foe(0),"no early payout or dead target")
	check(c.take_action(1,0) and c.battle<0 and c.frontier_defeated.has(0),"win only after both")
	check(c.gold==gold+F.group(0).gold and not c.begin_frontier(0),"single reward")
	var archer=C.new()
	archer.initiative_mode=false
	archer.party=[0,1];archer.position=C.point(F.group(1).pos);archer.begin_frontier(1)
	archer.turn=2
	var front:int=archer.hp[0];var rear:int=archer.hp[1]
	archer.group_counter(archer.alive_heroes())
	check(archer.hp[0]==front and archer.hp[1]<rear,"archer attacks rear")
	var healer=C.new()
	healer.initiative_mode=false
	healer.position=C.point(F.group(2).pos);healer.begin_frontier(2);healer.turn=1
	healer.foe_hp[1]=maxi(1,healer.foe_hp[1]-40)
	var wound:int=healer.foe_hp[1]
	healer.group_counter(healer.alive_heroes())
	check(healer.foe_hp[1]>wound and healer.last_hit==0,"healer restores another foe")
	var old=C.new().snapshot();old.version=9;old.erase("frontier_sites");old.erase("frontier_defeated");old.erase("frontier_caches")
	check(c.restore(old) and c.frontier_sites.is_empty() and c.frontier_defeated.is_empty(),"v9 migration")
	var bad=c.snapshot();bad.frontier_sites=[8]
	check(not c.restore(bad),"locked realm save check")
	check(c.task_pin(4) and not c.task_target(4).done,"frontier task pin")
	# Actual balanced early group using the default party, not boosted health.
	var real=C.new()
	real.initiative_mode=false
	real.position=C.point(F.group(0).pos);real.begin_frontier(0)
	for j in range(120):
		if real.battle<0:break
		for i in [1,0,2]:
			if real.can_act(i):
				real.take_action(i,1 if real.can_use_action(i,1) else 0)
				break
	check(real.frontier_defeated.has(0),"normal frontier first group playable")
	print("EMBER_FRONTIER: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
