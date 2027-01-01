extends SceneTree
const C=preload("res://scripts/campaign.gd")
var game:Node
func _initialize():call_deferred("run")
func fail(m:String):
	printerr("EMBER_PROLOGUE_SLOTS_UI_FAIL: "+m)
	quit(1)
func tap(x:float,y:float):
	var e=InputEventScreenTouch.new()
	e.position=Vector2(x,y);e.pressed=true
	game._input(e)
	await process_frame;await process_frame
func snap(name:String):
	if DisplayServer.get_name()=="headless":return
	var path=OS.get_environment("EMBER_SCREENSHOT")
	if path.is_empty():return
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(path.get_base_dir().path_join("Embervale-"+name+".png"))!=OK:fail("screenshot")
func menu():
	await tap(1178,48)
	await tap(902,131)
func run():
	game=load("res://main.tscn").instantiate();root.add_child(game)
	await process_frame;await process_frame
	if game.modal!="prologue" or game.prologue_scene!=0:fail("fresh prologue");return
	if game.saves.slot_info(0).status!="empty":fail("fresh slot not yet saved");return
	await snap("prologue-1")
	await tap(900,607)
	if game.prologue_scene!=1:fail("next scene");return
	await snap("prologue-2")
	await tap(1120,607)
	if not game.prologue_paused:fail("pause");return
	var held:float=game.prologue_elapsed
	game._process(20)
	if game.prologue_elapsed!=held:fail("paused cutscene advanced");return
	await tap(1120,607)
	game._process(11)
	await process_frame;await process_frame
	if game.prologue_scene!=2:fail("timed continuation");return
	await snap("prologue-3")
	await tap(900,607)
	if game.prologue_scene!=3:fail("last scene");return
	await snap("prologue-4")
	await tap(660,607)
	if game.prologue_scene!=2:fail("previous scene");return
	await tap(400,601);await tap(400,601)
	if game.modal!="" or game.saves.slot_info(0).status!="ready":fail("start saved campaign");return
	game.state.gold=321
	await menu()
	if game.modal!="slots":fail("slot selector");return
	await tap(400,660)
	if game.slot_message.find("Zapisano")<0:fail("manual save");return
	await snap("save-slots")
	await tap(940,397)
	if game.saves.active_slot!=1 or game.modal!="prologue" or game.state.gold==321:fail("new isolated slot");return
	if game.saves.slot_info(1).status!="empty":fail("new slot written before tutorial");return
	await tap(400,601);await tap(400,601)
	game.state.gold=654
	await menu();await tap(940,282)
	if game.saves.active_slot!=0 or game.state.gold!=321 or game.modal!="":fail("switch preserves first");return
	await menu();await tap(940,397)
	if game.saves.active_slot!=1 or game.state.gold!=654 or game.modal!="":fail("switch preserves second");return
	await menu();await tap(940,512)
	if game.saves.active_slot!=2 or game.modal!="prologue":fail("third slot");return
	await tap(400,601);await tap(400,601)
	game.state.gold=789
	await menu();await tap(400,660)
	if game.saves.slot_info(2).status!="ready":fail("third save");return
	await tap(1032,131)
	await tap(1178,48);await tap(400,555)
	if game.modal!="prologue" or not game.prologue_replay:fail("replay from help");return
	await tap(400,601)
	if game.modal!="help" or game.state.gold!=789 or game.saves.active_slot!=2:fail("replay doesn't reset");return
	var candidate=C.new();candidate.gold=888
	game.backup_candidate=candidate;game.modal="backup";game.queue_redraw()
	await process_frame;await process_frame
	await tap(640,515)
	if game.state.gold!=888 or game.saves.slot_info(2).status!="ready":fail("explicit backup import");return
	# Restart in the same isolated user directory: active slot and contents persist.
	game.queue_free()
	await process_frame;await process_frame
	game=load("res://main.tscn").instantiate();root.add_child(game)
	await process_frame;await process_frame
	if game.saves.active_slot!=2 or game.state.gold!=888 or game.modal!="":fail("active slot resume");return
	await menu();await tap(940,282)
	if game.state.gold!=321 or game.saves.active_slot!=0:fail("import never changed slot 1");return
	print("EMBER_PROLOGUE_SLOTS_UI_PASS")
	quit()
