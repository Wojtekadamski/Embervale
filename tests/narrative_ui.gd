extends SceneTree
const C=preload("res://scripts/campaign.gd")
const N=preload("res://scripts/narrative_data.gd")
const F=preload("res://scripts/frontier_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
var game:Node
func _initialize():call_deferred("run")
func fail(m:String):
	printerr("EMBER_NARRATIVE_UI_FAIL: "+m)
	quit(1)
func tap(x:float,y:float):
	var e=InputEventScreenTouch.new()
	e.position=Vector2(x,y);e.pressed=true
	game._input(e)
	game.queue_redraw()
	await process_frame;await process_frame
func refresh():
	game.queue_redraw()
	await process_frame;await process_frame
func snap(name:String):
	if DisplayServer.get_name()=="headless":return
	var path=OS.get_environment("EMBER_SCREENSHOT")
	if path.is_empty():return
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(path.get_base_dir().path_join("Embervale-"+name+".png"))!=OK:fail("screenshot")
func run():
	game=load("res://main.tscn").instantiate();root.add_child(game)
	await process_frame;await process_frame
	await tap(400,601);await tap(400,601)
	game.set_process(false)
	game.state.level=8;game.state.heal()
	await tap(160,160)
	await tap(400,667)
	if game.modal!="companions":fail("companion journal");return
	await snap("companion-list")
	await tap(430,361)
	if game.modal!="companion_detail":fail("companion detail");return
	await snap("companion-choices")
	await tap(730,453)
	if game.state.companion_choices[0]!=0:fail("choose Alden path");return
	await tap(585,575)
	if game.state.tracked_companion!=0 or game.approaching_discovery!=0:fail("companion guide");return
	game.state.position=C.point(C.DISCOVERIES[0].pos)
	if not game.state.discover(0):fail("fixture actual discovery");return
	game.state.travel(0);game.center_camera();game.state.position=Vector2(4,4)
	game.action("companion_detail:0");await refresh()
	await tap(900,575)
	if game.state.companion_claimed[0]!=1 or game.state.faction_reputation(0)!=1:fail("companion claim");return
	await snap("companion-completed")
	game.state.defeated=[3,7,11,15];game.state.quest=6;game.state.act_choices=[0,0,0,0];game.state.act_claimed=[1,1,1,1]
	game.state.travel(4);game.state.position=C.NPC_POS;game.center_camera();game.ensure_world_nav()
	game.modal="expedition";await refresh()
	await tap(700,131)
	if game.modal!="late_story":fail("act V menu");return
	await snap("act-v-choice")
	await tap(730,462)
	if game.state.late_act_choices[0]!=0:fail("act V choice");return
	await tap(575,502)
	if game.state.tracked_task!=1 or game.approaching_frontier!=F.ids(4)[2]:fail("act V guide");return
	for id in [F.ids(4)[2],F.ids(4)[3]]:
		game.state.position=C.point(F.site(id).pos)
		if not game.state.discover_frontier(id):fail("fixture discovery");return
	game.state.position=C.point(F.cache(F.ids(4)[5]).pos)
	if not game.state.gather_frontier(F.ids(4)[5]):fail("fixture cache");return
	game.state.dungeon_defeated.append_array(D.enemy_ids(4))
	game.state.position=C.NPC_POS;game.action("late_story");await refresh()
	await tap(905,502)
	if game.state.late_act_claimed[0]!=1 or game.state.faction_reputation(0)!=3:fail("act V claim");return
	game.action("factions");await refresh()
	await snap("faction-reputation")
	await tap(717,393)
	var id:int=game.state.faction_site_id(0)
	if game.state.tracked_faction!=0 or game.approaching_frontier!=id:fail("faction guide");return
	game.state.position=C.point(F.site(id).pos)
	game.navigate_frontier(id);await refresh()
	await tap(603+F.riddle(id).answer*176,545)
	if not game.state.frontier_sites.has(id):fail("faction riddle");return
	await tap(870,131)
	if game.modal!="factions":fail("vault via site");return
	await tap(940,393)
	if game.state.faction_reward_claimed[0]!=1:fail("faction claim");return
	game.state.travel(5);game.state.position=C.NPC_POS;game.center_camera();game.ensure_world_nav()
	game.action("late_story");await refresh()
	await snap("act-vi-choice")
	await tap(730,628)
	if game.state.late_act_choices[1]!=1:fail("act VI second path");return
	print("EMBER_NARRATIVE_UI_PASS")
	quit()
