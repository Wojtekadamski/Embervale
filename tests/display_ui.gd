extends SceneTree
const C=preload("res://scripts/campaign.gd")
var game:Node
func _initialize():call_deferred("run")
func fail(m:String):printerr("EMBER_DISPLAY_UI_FAIL: "+m);quit(1)
func tap(x:float,y:float):
	var e=InputEventScreenTouch.new()
	e.position=Vector2(x,y);e.pressed=true
	game._input(e);game.queue_redraw()
	await process_frame;await process_frame
func snap(name:String):
	if DisplayServer.get_name()=="headless":return
	var path=OS.get_environment("EMBER_SCREENSHOT")
	if path.is_empty():return
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(path.get_base_dir().path_join("Embervale-"+name+".png"))!=OK:fail("screenshot")
func refresh():
	game.queue_redraw();await process_frame;await process_frame
func run():
	game=load("res://main.tscn").instantiate();root.add_child(game)
	await process_frame;await process_frame
	await tap(400,601);await tap(400,601)
	game.set_process(false)
	var before:Dictionary=game.state.snapshot()
	await tap(1178,48);await tap(580,556)
	if game.modal!="display_settings":fail("settings entry");return
	await tap(930,257);await tap(930,367);await tap(930,476);await tap(930,585)
	var pref:Dictionary=game.display_prefs.values
	if pref.fps!=30 or not pref.reduced_motion or not pref.high_contrast or not pref.large_labels or Engine.max_fps!=30:fail("actual preference toggles");return
	if game.state.snapshot()!=before:fail("campaign preference isolation");return
	await snap("display-options")
	await tap(1032,131)
	# Test bounded cache, local range unchanged and no duplication.
	var props:Array=game.local_decorations()
	if game.local_decorations()!=props or game.chunk_cache.size()>25:fail("cached decor");return
	game.camera=Vector2(145,145);var far:Array=game.local_decorations()
	if far==props or game.chunk_cache.size()>25:fail("culling and cache refresh");return
	game.camera=game.state.position
	await refresh();await snap("high-contrast-world")
	game.state.position=C.point(C.ENEMIES[0].pos);game.target=game.state.position;game.camera=game.state.position
	if not game.state.begin(0):fail("real battle");return
	game._process(.01);await refresh()
	await tap(230,683)
	if game.arena_anim.is_empty():fail("reduced motion did not take action");return
	await snap("reduced-motion-combat")
	# Let the same engine finish the encounter (no skip of combat rules).
	game._process(2.0);await refresh()
	if not game.state.auto_battle:await tap(410,51)
	for step in 250:
		if game.state.battle<0:break
		game._process(1.0)
		if step%20==0:await process_frame
	if not game.state.defeated.has(0):fail("battle victory");return
	game._process(2.0);await refresh()
	game.queue_free();await process_frame
	game=load("res://main.tscn").instantiate();root.add_child(game)
	await process_frame;await process_frame
	if game.display_prefs.values!=pref or not game.state.defeated.has(0) or game.first_open:fail("restart preferences and campaign");return
	print("EMBER_DISPLAY_UI_PASS")
	quit(0)
