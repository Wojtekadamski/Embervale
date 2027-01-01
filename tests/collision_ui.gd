extends SceneTree
const Motion=preload("res://scripts/nav_motion.gd")
const F=preload("res://scripts/frontier_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
const C=preload("res://scripts/campaign.gd")
var checks:int=0
var failures:int=0
var game:Node
func check(ok:bool,msg:String):
	checks+=1
	if not ok:failures+=1;printerr("FAIL: "+msg)
func _initialize():call_deferred("run")
func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	await process_frame
	game.modal=""
	# Actual terrain and scenery use the same collision map. Even a very large
	# frame delta cannot tunnel through a solid tile or a diagonal corner.
	var nav:AStarGrid2D=game.world_nav
	var solid:Vector2i=Vector2i(-1,-1)
	for cy in 3:
		for cx in 3:
			for p in game.make_chunk(cx,cy,0):
				if p.kind=="tree" and Motion.clear_cell(nav,Vector2i(p.p)+Vector2i.LEFT) and Motion.clear_cell(nav,Vector2i(p.p)+Vector2i.RIGHT):
					solid=Vector2i(p.p)
					break
			if solid.x>=0:break
		if solid.x>=0:break
	check(solid.x>=0,"test selected visible tree")
	var a=Vector2(solid+Vector2i.LEFT);var b=Vector2(solid+Vector2i.RIGHT)
	check(not Motion.clear_cell(nav,solid),"tree trunk solid")
	check(not Motion.segment_clear(nav,a,b) and Motion.step(nav,a,b,100.0)==a,"no direct tunnel")
	game.state.position=a;game.target=b
	check(not game.can_engage(nav,b,99),"no fight through obstacle")
	var prev:Vector2=a
	for j in 100:
		game.move_world(.15)
		check(Motion.segment_clear(nav,prev,game.state.position),"real world route collision-free")
		prev=game.state.position
		if prev.distance_to(b)<.001:break
	check(prev.distance_to(b)<.001,"route around tree")
	game.state.position=a
	check(Motion.segment_clear(nav,a,game.follower_position(b-a)),"follower stays on accessible ground")
	# Artificial disconnected map: never append a goal and walk straight through.
	var split=AStarGrid2D.new();split.region=Rect2i(0,0,6,6);split.update()
	for y in 6:split.set_point_solid(Vector2i(3,y),true)
	check(Motion.route(split,Vector2(1,2),Vector2(4,2)).is_empty(),"unreachable goal rejected")
	split.set_point_solid(Vector2i(2,1),true)
	split.set_point_solid(Vector2i(1,2),true)
	check(not Motion.segment_clear(split,Vector2(1,1),Vector2(2,2)),"diagonal corner blocked")
	# Map 200x200: flood fill the actual scenery-aware navigable grid, verify all
	# encounters, sites, resources, NPCs and gates remain reachable in each realm.
	for r in F.REALMS:
		var grid:AStarGrid2D=nav if r==0 else game.world_collision_grid(r)
		var seen:Dictionary={Vector2i(4,4):true};var queue:Array=[Vector2i(4,4)];var index:int=0
		while index<queue.size():
			var cell:Vector2i=queue[index];index+=1
			for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var next:Vector2i=cell+d
				if Motion.clear_cell(grid,next) and not seen.has(next):seen[next]=true;queue.append(next)
		for i in F.ids(r):
			for p in [F.group(i).pos,F.cache(i).pos,F.site(i).pos]:
				check(seen.has(Vector2i(C.point(p))),"reachable frontier objective "+str(r)+" "+str(i)+" "+str(p))
		for i in range(r*8,mini(r*8+8,C.RESOURCES.size())):check(seen.has(Vector2i(C.point(C.RESOURCES[i].pos))),"resource reachable")
		for i in range(r*4,mini(r*4+4,C.ENEMIES.size())):
			check(seen.has(Vector2i(C.point(C.ENEMIES[i].pos))),"enemy reachable")
			check(seen.has(Vector2i(C.point(C.DISCOVERIES[i].pos))),"landmark reachable")
		check(seen.has(Vector2i(C.point(D.MAPS[r].entry))),"dungeon entry reachable")
		check(seen.has(Vector2i(C.NPC_POS)),"NPC reachable")
	# Dungeon wall and mid-path retargeting on actual map.
	game.state.dungeon=0;game.state.position=Vector2(3,3);game.setup_dungeon()
	var dungeon:AStarGrid2D=game.dungeon_nav
	game.set_dungeon_target(Vector2(5,4))
	for j in 18:
		var before:Vector2=game.state.position
		game.move_dungeon(.18)
		check(Motion.segment_clear(dungeon,before,game.state.position),"dungeon movement collision-free")
		if j==2:game.set_dungeon_target(Vector2(3,3))
	check(game.state.position.distance_to(Vector2(3,3))<.001,"midpath retarget reaches destination")
	game.target=Vector2(0,0)
	var old:Vector2=game.state.position
	game.state.battle=D.battle_id(0)
	game.move_dungeon(100)
	check(game.state.position==old,"movement locked in combat")
	game.state.battle=-1;game.arena_anim={"duration":1.0}
	game.move_dungeon(100)
	check(game.state.position==old,"movement locked during final attack animation")
	game.arena_anim={}
	print("EMBER_COLLISION: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
