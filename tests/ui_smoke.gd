extends SceneTree
var game:Node
func _initialize():
	call_deferred("run")
func fail(msg:String):
	printerr("EMBER_UI_FAIL: "+msg)
	quit(1)
func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	if game.modal!="intro":
		fail("tutorial missing on fresh save")
		return
	var touch=InputEventScreenTouch.new()
	touch.position=Vector2(400,601)
	touch.pressed=true
	game._input(touch)
	await process_frame
	await process_frame
	if game.modal!="":
		fail("touch did not close intro")
		return
	touch.position=Vector2(834,708)
	game._input(touch)
	await process_frame
	await process_frame
	if game.modal!="party":
		fail("party button did not open")
		return
	game.action("close")
	game.action("base")
	await process_frame
	await process_frame
	if game.modal!="base":
		fail("base panel did not open")
		return
	game.action("close")
	var previous:Vector2=game.state.position
	touch.position=Vector2(825,390)
	game._input(touch)
	for i in 12:
		await process_frame
	if game.target==previous:
		fail("world touch did not set movement target")
		return
	game.state.position=Vector2(4,4)
	game.target=game.state.position
	game.camera=game.state.position
	await process_frame
	await process_frame
	if DisplayServer.get_name()!="headless":
		var path=OS.get_environment("EMBER_SCREENSHOT")
		if not path.is_empty():
			await RenderingServer.frame_post_draw
			var err=root.get_texture().get_image().save_png(path)
			if err!=OK:
				fail("screenshot save error")
				return
	print("EMBER_UI_PASS")
	quit()
