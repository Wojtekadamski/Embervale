extends SceneTree
const C=preload("res://scripts/campaign.gd")
const F=preload("res://scripts/frontier_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:failures+=1;printerr("FAIL: "+msg)
func unlocked():
	var c=C.new()
	c.defeated=[3,7,11,15];c.quest=6;c.act_choices=[0,0,0,0];c.act_claimed=[1,1,1,1]
	return c
func _initialize():
	var c=unlocked()
	check(c.highest_region()==4 and not c.travel(5) and c.travel(4),"post-campaign unlock")
	c.dungeon_defeated.append(D.entrance_boss(4))
	check(c.highest_region()==5 and c.travel(5),"second region unlock")
	var all_ids:Dictionary={}
	for r in F.REALMS:
		var positions:Dictionary={}
		var nav=F.grid(r)
		check(F.ids(r).size()==98,"98 stable sites per realm")
		for id in F.ids(r):
			check(not all_ids.has(id) and F.realm(id)==r,"unique stable ID")
			all_ids[id]=true
			for entity in [F.group(id),F.site(id),F.cache(id)]:
				var p=Vector2i(C.point(entity.pos))
				check(F.passable(p,r),"walkable")
				check(not positions.has(p),"unique position "+str(r)+" "+str(p))
				positions[p]=true
		check(not nav.get_id_path(Vector2i(4,4),Vector2i(C.point(D.MAPS[r].entry))).is_empty(),"gate reachable")
	check(all_ids.size()==F.TOTAL,"all 588")
	for r in [4,5]:
		c.travel(r)
		check(not c.dungeon_unlocked(r),"gate locked by discovery")
		var id:int=F.ids(r)[2]
		c.position=C.point(F.site(id).pos)
		check(c.discover_frontier(id) and c.dungeon_unlocked(r),"discovery unlocks gate")
		var secret:int=F.ids(r)[4]
		c.position=C.point(F.site(secret).pos)
		var gold:int=c.gold
		check(not c.discover_frontier(secret) and not c.solve_frontier(secret,(F.riddle(secret).answer+1)%3) and c.gold==gold,"wrong riddle no reward")
		check(c.solve_frontier(secret,F.riddle(secret).answer) and c.gold>gold and not c.solve_frontier(secret,F.riddle(secret).answer),"one-time secret reward")
		var event:int=F.ids(r)[1]
		c.position=C.point(F.site(event).pos);c.gold=0;c.wood=0
		check(not c.assist_frontier(event),"event insufficient resources")
		c.gold=100;c.wood=100
		check(c.assist_frontier(event) and not c.assist_frontier(event),"event one-time assistance")
		c.reveal_world()
		var clone=C.new()
		check(clone.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and clone.snapshot()==c.snapshot(),"new region round trip")
	for di in D.MAPS.size():
		var nav=D.grid(di)
		for id in D.enemy_ids(di):check(not nav.get_id_path(Vector2i(3,3),Vector2i(C.point(D.ENEMIES[id].pos))).is_empty(),"enemy reachable "+str(di)+" "+str(id))
		for id in D.chest_ids(di):check(not nav.get_id_path(Vector2i(3,3),Vector2i(C.point(D.CHESTS[id].pos))).is_empty(),"chest reachable "+str(di)+" "+str(id))
		for id in D.trap_ids(di):check(not nav.get_id_path(Vector2i(3,3),Vector2i(C.point(D.TRAPS[id].pos))).is_empty(),"trap reachable "+str(di)+" "+str(id))
		if di<6:
			for p in D.RUNES+[D.STAIR]:check(not nav.get_id_path(Vector2i(3,3),Vector2i(p)).is_empty(),"rune and stair reachable "+str(di))
	for r in F.REALMS:
		c=unlocked()
		if r==5:c.dungeon_defeated.append(D.entrance_boss(4))
		c.travel(r)
		if r<4:c.discovered.append(D.MAPS[r].required)
		else:c.frontier_sites.append(F.ids(r)[2])
		c.position=C.point(D.MAPS[r].entry)
		check(c.enter_dungeon(r),"entrance "+str(r))
		check(not c.change_floor(),"stairs not unlocked")
		var first:int=D.RUNE_ORDER[r][0]
		c.position=D.RUNES[(first+1)%3]
		check(c.activate_rune((first+1)%3) and c.rune_progress[r]==0,"wrong rune")
		for i in D.RUNE_ORDER[r]:
			c.position=D.RUNES[i]
			check(c.activate_rune(i),"activate rune")
		check(c.rune_progress[r]==3 and not c.lower_unlocked(r),"needs boss")
		for id in D.enemy_ids(r):c.dungeon_defeated.append(id)
		c.position=D.STAIR
		check(c.lower_unlocked(r) and c.change_floor() and c.dungeon==r+6,"descend")
		c.reveal_world()
		var clone=C.new()
		check(clone.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and clone.snapshot()==c.snapshot(),"lower floor save")
		var chest:int=D.chest_ids(c.dungeon)[-1]
		c.position=C.point(D.CHESTS[chest].pos)
		check(not c.open_chest(chest),"boss chest locked")
		for id in D.enemy_ids(c.dungeon):
			c.position=C.point(D.ENEMIES[id].pos)
			check(c.begin_dungeon(id),"new foe battle")
			c.enemy_hp=1
			c.initiative_mode=false
			check(c.take_action(c.party[0],0) and c.battle<0,"new foe reward")
		c.position=C.point(D.CHESTS[chest].pos)
		check(c.open_chest(chest) and not c.open_chest(chest),"secret chest one-time")
		c.position=Vector2(3,3)
		check(c.change_floor() and c.dungeon==r and c.position==D.STAIR,"return upper")
		check(c.leave_dungeon() and c.position==C.point(D.MAPS[r].entry),"leave world")
		var copy=C.new()
		check(copy.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and copy.snapshot()==c.snapshot(),"completed lower floor save")
	var previous=C.new().snapshot();previous.version=16;previous.erase("rune_progress")
	check(C.new().restore(previous),"v16 migration")
	var corrupt=C.new().snapshot();corrupt.rune_progress[0]=4
	check(not C.new().restore(corrupt),"bad rune rejected")
	print("EMBER_EXPLORATION: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
