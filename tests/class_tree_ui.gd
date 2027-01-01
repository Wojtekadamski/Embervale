extends SceneTree
var game:Node
func _initialize():call_deferred("run")
func fail(msg:String):
	printerr("EMBER_TREE_UI_FAIL: "+msg)
	quit(1)
func tap(x:float,y:float):
	var e=InputEventScreenTouch.new();e.position=Vector2(x,y);e.pressed=true
	game._input(e)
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
	await tap(834,708);await tap(894,131);await tap(414,320)
	if game.modal!="hero":fail("hero profile");return
	await tap(570,131)
	if game.modal!="skilltree":fail("reachable skill tree");return
	game.state.points=10
	await process_frame;await process_frame
	await tap(425,358)
	if game.state.tree_rank(0,0)!=0 or game.state.points!=10:fail("level lock");return
	await snap("tree-locked")
	game.state.level=8;game.state.heal()
	await process_frame;await process_frame
	await tap(425,358);await tap(425,482);await tap(425,606)
	if game.state.tree_rank(0,0)!=3 or game.state.points!=6:fail("three actual touch unlocks");return
	await tap(860,358);await tap(860,482);await tap(860,606)
	if game.state.tree_rank(0,1)!=2 or game.state.points!=4:fail("exclusive mastery locked");return
	await snap("tree-mastery")
	var save=JSON.parse_string(FileAccess.get_file_as_string(game.SAVE))
	if save.tree_ranks.map(func(n):return int(n))!=game.state.tree_ranks:fail("saved on touch");return
	await tap(728,131)
	if game.modal!="tree_reset":fail("reset confirmation");return
	await tap(840,469)
	if game.modal!="skilltree" or game.state.tree_rank(0,0)!=3:fail("cancel reset");return
	game.state.position=Vector2(12,12)
	await process_frame;await process_frame
	await tap(728,131)
	if game.modal!="skilltree":fail("reset outside settlement blocked");return
	game.state.position=Vector2(4,4)
	await process_frame;await process_frame
	await tap(728,131);await tap(430,469)
	if game.modal!="skilltree" or game.state.tree_invested(0)!=0 or game.state.points!=10:fail("exact refund through UI");return
	await tap(900,131)
	if game.modal!="hero":fail("back to hero");return
	print("EMBER_TREE_UI_PASS")
	quit(0)
