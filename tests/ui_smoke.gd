extends SceneTree
var game:Node
func _initialize():
	call_deferred("run")
func fail(msg:String):
	printerr("EMBER_UI_FAIL: "+msg)
	quit(1)
func tap(x:float,y:float):
	var event=InputEventScreenTouch.new()
	event.position=Vector2(x,y)
	event.pressed=true
	game._input(event)
	await process_frame
	await process_frame
func snap(name:String):
	if DisplayServer.get_name()=="headless":return
	var path=OS.get_environment("EMBER_SCREENSHOT")
	if path.is_empty():return
	await RenderingServer.frame_post_draw
	var actual:String=path if name=="world" else path.get_base_dir().path_join("Embervale-"+name+".png")
	var err=root.get_texture().get_image().save_png(actual)
	if err!=OK:fail("screenshot save error")
func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	if game.modal!="intro":
		fail("tutorial missing on fresh save")
		return
	await tap(400,601)
	if game.modal!="":
		fail("touch did not close intro")
		return
	await tap(834,708)
	if game.modal!="party":
		fail("party button did not open")
		return
	await tap(414,320)
	if game.modal!="hero":
		fail("hero development card")
		return
	game.state.points=2
	await process_frame
	await process_frame
	await tap(950,312)
	if game.state.talents[0]!=1:
		fail("talent button")
		return
	await tap(950,433)
	if game.state.vitality[0]!=1:
		fail("vitality button")
		return
	await snap("hero")
	await tap(1032,130)
	await tap(997,708)
	if game.modal!="base":
		fail("base panel did not open")
		return
	await tap(600,664)
	if game.modal!="research":
		fail("research panel")
		return
	game.state.gold=150
	game.state.wood=50
	game.state.stone=50
	await process_frame
	await process_frame
	await tap(860,272)
	if game.state.research[0]!=1:
		fail("research purchase")
		return
	await tap(1032,130)
	await tap(1170,294)
	if game.modal!="map":
		fail("world map button")
		return
	# Locked destination must not activate.
	await tap(643,583)
	if game.state.region!=0:
		fail("locked travel bypass")
		return
	game.state.defeated.append(3)
	await process_frame
	await process_frame
	await tap(643,583)
	if game.state.region!=1 or game.modal!="":
		fail("unlocked travel")
		return
	await snap("snow")
	game.state.position=Vector2(7,7)
	game.target=game.state.position
	await process_frame
	await process_frame
	await tap(107,157)
	if game.modal!="journal":
		fail("journal button")
		return
	await tap(600,533)
	if game.modal!="" or not game.approaching_npc:
		fail("journal path to NPC")
		return
	game.state.position=game.state.NPC_POS
	await process_frame
	await process_frame
	if game.modal!="npc":
		fail("NPC interaction")
		return
	await tap(600,533)
	if game.state.sidequests[1]!=1:
		fail("accept NPC quest")
		return
	await tap(1032,130)
	await tap(1160,708)
	var previous:Vector2=game.state.position
	await tap(825,390)
	if game.target==previous:
		fail("world touch did not set movement target")
		return
	game.state.position=Vector2(4,4)
	game.target=game.state.position
	game.camera=game.state.position
	await process_frame
	await process_frame
	await snap("world")
	var p=game.iso(game.state.point(game.state.DISCOVERIES[0].pos))+Vector2(0,-40)
	await tap(p.x,p.y)
	if game.approaching_discovery!=0:
		fail("discovery landmark click")
		return
	game.state.position=game.state.point(game.state.DISCOVERIES[0].pos)
	await process_frame
	await process_frame
	if game.modal!="discovery":
		fail("arrival did not open discovery")
		return
	await snap("discovery")
	var gold_before:int=game.state.gold
	await tap(800,520)
	if not game.state.discovered.has(0) or game.state.gold!=gold_before+15:
		fail("discovery reward button")
		return
	print("EMBER_UI_PASS")
	quit()
