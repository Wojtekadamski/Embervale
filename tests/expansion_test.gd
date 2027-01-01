extends SceneTree
const C=preload("res://scripts/campaign.gd")
const F=preload("res://scripts/frontier_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func prepare(r:int):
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
		check(nav.region.size==Vector2i(200,200),"200x200 region")
		var seen:Dictionary={}
		var ids:Array=F.ids(r)
		check(ids.size()==98 and ids.all(func(i):return F.realm(i)==r),"stable old ids plus new ids")
		for i in ids:
			var group=F.group(i);var site=F.site(i);var cache=F.cache(i)
			for item in [group,site,cache]:
				var pos=Vector2i(C.point(item.pos))
				check(F.passable(pos,r),"walkable "+str(pos))
				check(not seen.has(pos),"unique content "+str(pos)+" realm "+str(r))
				seen[pos]=true
		for sector in range(1,16):
			var id:int=F.sector_ids(r,sector)[0]
			var pos=Vector2i(C.point(F.site(id).pos))
			var path=nav.get_id_path(Vector2i(4,4),pos)
			check(not path.is_empty() and path[-1]==pos,"sector reachable "+str(sector))
			check(F.is_camp(id),"waypoint every sector")
		var c=prepare(r)
		c.position=Vector2(4,4)
		check(not c.is_explored(r,Vector2(181,181)),"distant fog")
		c.reveal_world()
		check(c.is_explored(r,Vector2(6,6)) and not c.is_explored(r,Vector2(181,181)),"local reveal only")
		var id:int=F.sector_ids(r,15)[0]
		var far:Vector2=C.point(F.site(id).pos)
		c.position=far;c.reveal_world()
		check(c.is_explored(r,far) and c.is_explored(r,Vector2(4,4)),"reveal retained")
		check(c.discover_frontier(id) and c.frontier_camp_travel(id),"far camp unlock")
		c.position=C.point(F.group(id+1).pos)
		check(c.begin_frontier(id+1) and c.frontier_active(),"new group battle ID")
		c.foe_hp.fill(1);c.enemy_hp=1
		var reward_before:int=c.gold
		while c.frontier_active():
			for hero in c.party:
				if c.can_act(hero):
					c.take_action(hero,0)
					break
		check(c.frontier_defeated.has(id+1) and c.gold>reward_before,"new group rewards")
		var clone=C.new()
		clone.initiative_mode=false
		check(clone.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and clone.snapshot()==c.snapshot(),"far save and fog")
		check(clone.is_explored(r,far),"fog restored")
		var dnav=D.grid(r)
		check(dnav.region.size==Vector2i(35,35),"deep dungeon dimensions")
		for enemy in D.enemy_ids(r):
			var pos:Vector2i=Vector2i(C.point(D.ENEMIES[enemy].pos))
			check(D.passable(r,pos) and not dnav.get_id_path(Vector2i(3,3),pos).is_empty(),"reachable enemy "+str(enemy))
		for chest in D.chest_ids(r):
			var pos:Vector2i=Vector2i(C.point(D.CHESTS[chest].pos))
			check(D.passable(r,pos) and not dnav.get_id_path(Vector2i(3,3),pos).is_empty(),"reachable chest "+str(chest))
		for trap in D.trap_ids(r):check(D.passable(r,Vector2i(C.point(D.TRAPS[trap].pos))),"trap reachable "+str(trap))
		c=prepare(r)
		c.discovered.append(D.MAPS[r].required)
		c.position=C.point(D.MAPS[r].entry)
		check(c.enter_dungeon(r),"enter dungeon "+str(r))
		c.reveal_world()
		check(c.dungeon_explored(r,Vector2(3,3)) and not c.dungeon_explored(r,Vector2(29,24)),"dungeon fog")
		var boss:int=D.enemy_ids(r)[-1]
		c.position=C.point(D.ENEMIES[boss].pos)
		check(not c.begin_dungeon(boss),"deep boss locked until guardians")
		for enemy in D.enemy_ids(r):
			c.position=C.point(D.ENEMIES[enemy].pos)
			check(c.begin_dungeon(enemy) and not c.frontier_active() and D.from_battle(c.battle)==enemy,"correct dungeon battle id "+str(enemy))
			c.enemy_hp=1
			check(c.take_action(c.party[0],0) and c.battle<0 and c.dungeon_defeated.has(enemy),"deep foe defeated "+str(enemy))
		check(c.dungeon_cleared(r) and c.next_dungeon_enemy()==-1,"entire dungeon clear")
		var chest:int=D.chest_ids(r)[-1]
		c.position=C.point(D.CHESTS[chest].pos)
		check(c.open_chest(chest) and not c.open_chest(chest),"side chamber treasure only once")
		c.reveal_world()
		check(c.dungeon_explored(r,c.position),"deep dungeon discovered")
		check(clone.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and clone.snapshot()==c.snapshot(),"dungeon save and fog")
	var old=C.new().snapshot();old.version=10;old.erase("explored_chunks");old.erase("dungeon_seen")
	var copy=C.new()
	copy.initiative_mode=false
	check(copy.restore(old) and copy.is_explored(0,Vector2(59,59)) and not copy.is_explored(0,Vector2(61,61)),"v10 migration preserves starter atlas")
	var bad=copy.snapshot();bad.explored_chunks.append(400)
	check(not copy.restore(bad),"locked realm fog invalid")
	print("EMBER_EXPANSION: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
