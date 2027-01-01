extends SceneTree
const C=preload("res://scripts/campaign.gd")
const F=preload("res://scripts/frontier_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
var game:Node
func _initialize():call_deferred("run")
func fail(m:String):
	printerr("EMBER_EXPLORATION_UI_FAIL: "+m)
	quit(1)
func tap(x:float,y:float):
	var e=InputEventScreenTouch.new()
	e.position=Vector2(x,y);e.pressed=true
	game._input(e)
	game.queue_redraw()
	await process_frame;await process_frame
func snap(name:String):
	if DisplayServer.get_name()=="headless":return
	var path=OS.get_environment("EMBER_SCREENSHOT")
	if path.is_empty():return
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(path.get_base_dir().path_join("Embervale-"+name+".png"))!=OK:fail("screenshot")
func refresh():
	game.queue_redraw()
	await process_frame;await process_frame
func walk():
	for i in 1500:
		if game.state.battle>=0:break
		if game.dungeon_path.is_empty() and game.pending_rune<0 and not game.pending_stair and game.state.position.distance_to(game.target)<.001:break
		game.move_dungeon(.12)
	await refresh()
func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame;await process_frame
	await tap(400,601);await tap(400,601)
	game.set_process(false)
	game.state.defeated=[3,7,11,15];game.state.quest=6
	game.state.act_choices=[0,0,0,0];game.state.act_claimed=[1,1,1,1]
	await tap(1178,292)
	if game.modal!="map":fail("world map");return
	await tap(680,131)
	if game.map_page!=1:fail("second page");return
	await snap("expedition-world-map")
	await tap(525,588)
	if game.state.region!=4:fail("travel new realm");return
	game.ensure_world_nav()
	await refresh()
	await snap("copper-wilderness")
	game.state.late_act_choices[0]=0
	await tap(160,160)
	if game.modal!="expedition":fail("expedition journal");return
	await snap("expedition-journal")
	await tap(900,388)
	if game.approaching_frontier!=F.ids(4)[2]:fail("guide new key");return
	game.state.position=C.point(F.site(F.ids(4)[2]).pos);game.target=game.state.position
	game.set_process(true)
	await process_frame;await process_frame
	game.set_process(false)
	if game.modal!="frontier_site":fail("site approach");return
	await tap(770,503)
	if not game.state.dungeon_unlocked(4):fail("unlock upper floor");return
	await tap(1032,131)
	var secret:int=F.ids(4)[4]
	game.state.position=C.point(F.site(secret).pos);game.camera=game.state.position;game.target=game.state.position
	game.navigate_frontier(secret)
	await refresh()
	await snap("expedition-riddle")
	var answer:int=F.riddle(secret).answer
	await tap(603+answer*176,545)
	if not game.state.frontier_sites.has(secret):fail("riddle touch");return
	await tap(1032,131)
	var event:int=F.ids(4)[1]
	game.state.gold=100;game.state.wood=100
	game.state.position=C.point(F.site(event).pos);game.camera=game.state.position;game.target=game.state.position
	game.navigate_frontier(event)
	await refresh()
	await snap("expedition-event")
	await tap(770,590)
	if not game.state.frontier_sites.has(event):fail("assist event");return
	await tap(1032,131)
	game.state.position=C.point(D.MAPS[4].entry);game.target=game.state.position;game.camera=game.state.position
	game.action("gate:4")
	await refresh()
	await tap(770,525)
	if game.state.dungeon!=4:fail("enter upper floor");return
	game.state.dungeon_defeated.append_array(D.enemy_ids(4))
	game.state.dungeon_traps.append_array(D.trap_ids(4))
	game.state.dungeon_chests.append_array(D.chest_ids(4))
	for i in D.RUNE_ORDER[4]:
		game.action("dungeon_atlas");await refresh()
		await snap("dungeon-rune-atlas")
		await tap(764+i*118,566)
		await walk()
		if game.pending_rune>=0:fail("rune walk incomplete");return
	if not game.state.lower_unlocked(4):fail("rune key solved");return
	game.action("dungeon_atlas");await refresh()
	await tap(880,614);await walk()
	if game.state.dungeon!=10:fail("descend stairs");return
	await snap("dungeon-floor-two")
	game.action("dungeon_atlas");await refresh();await tap(880,614);await walk()
	if game.state.dungeon!=4:fail("return first floor");return
	game.state.leave_dungeon();game.state.travel(5);game.center_camera();game.ensure_world_nav()
	await refresh();await snap("eclipse-kingdom")
	print("EMBER_EXPLORATION_UI_PASS")
	quit()
