extends SceneTree
var game:Node
func _initialize():
	call_deferred("run")
func fail(msg:String):
	printerr("EMBER_INIT_UI_FAIL: "+msg)
	quit(1)
func tap(x:float,y:float):
	var e=InputEventScreenTouch.new()
	e.position=Vector2(x,y)
	e.pressed=true
	game._input(e)
	await process_frame
	await process_frame
func snap(name:String):
	if DisplayServer.get_name()=="headless":return
	var path=OS.get_environment("EMBER_SCREENSHOT")
	if path.is_empty():return
	await RenderingServer.frame_post_draw
	var actual:String=path.get_base_dir().path_join("Embervale-"+name+".png")
	if root.get_texture().get_image().save_png(actual)!=OK:fail("screenshot")
func wait_anim():
	for j in 35:
		if game.arena_anim.is_empty():return
		await create_timer(.05).timeout
	if not game.arena_anim.is_empty():fail("animation timeout")
func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	await tap(400,601);await tap(400,601)
	game.state.gold=1000
	game.state.recruit(3);game.state.recruit(4)
	await process_frame
	await process_frame
	await tap(839,704)
	if game.modal!="formation" or game.state.party.size()!=4:
		fail("active formation overview")
		return
	await snap("four-heroes")
	# Tap two active places (rear left, front right) to change rank, then restore.
	var original:Array=game.state.party.duplicate()
	await tap(298,359)
	await tap(730,359)
	if game.state.party[0]!=original[1] or game.state.party[1]!=original[0]:
		fail("active rank swap touch")
		return
	await tap(298,359)
	await tap(730,359)
	if game.state.party!=original:
		fail("restore rank touch")
		return
	await tap(298,510)
	await tap(949,359)
	if not game.state.party.has(4) or game.state.party.has(3):
		fail("reserve swap touch")
		return
	await tap(1032,130)
	game.state.position=Vector2(12,12);game.camera=game.state.position;game.target=game.state.position
	await process_frame
	await process_frame
	await tap(839,704)
	await snap("formation-away")
	var before:Array=game.state.party.duplicate()
	await tap(298,510)
	await tap(949,359)
	await tap(298,359)
	await tap(730,359)
	if game.state.party!=before or game.selected_reserve>=0:
		fail("cannot swap outside settlement")
		return
	await tap(640,663)
	if not game.state.at_settlement() or game.modal!="":
		fail("return to settlement")
		return
	var f=preload("res://scripts/frontier_data.gd")
	game.state.position=game.state.point(f.group(4).pos)
	game.camera=game.state.position
	game.target=game.state.position
	await process_frame
	await process_frame
	if not game.state.frontier_active() or game.state.initiative_order.size()!=7:
		fail("seven-unit initiative encounter")
		return
	game.state.foe_hp.fill(1000)
	game.state.enemy_hp=1000
	# Wait if an opponent is due first; enemies are always automatic.
	for j in 120:
		if not game.state.enemy_due() and game.arena_anim.is_empty():break
		await create_timer(.05).timeout
	if game.state.enemy_due() or not game.arena_anim.is_empty():
		fail("enemy turn must yield to hero")
		return
	await snap("initiative-order")
	var first:int=game.state.current_unit()
	var count:int=game.state.action_count
	# Try selecting the wrong hero; initiative remains authoritative.
	var wrong:int=game.state.party[0] if game.state.party[0]!=first else game.state.party[1]
	var j:int=game.state.party.find(wrong)
	var card:Vector2=game.arena_card_origin(j)
	await tap(card.x+105,card.y+70)
	if game.selected_fighter!=first:
		fail("out of order selection")
		return
	await tap(200,682)
	if game.state.last_actor!=first or game.state.action_count!=count+1:
		fail("current hero attack")
		return
	await wait_anim()
	# Advance remaining first-round hero actions; watch at least one separate enemy animation.
	var enemy_anim:bool=false
	for step in 90:
		if not game.arena_anim.is_empty():
			if game.arena_anim.get("enemy_only",false):
				enemy_anim=true
				await create_timer(.3).timeout
				await snap("enemy-initiative-turn")
				break
			await create_timer(.08).timeout
		elif game.state.enemy_due():await create_timer(.12).timeout
		else:await tap(200,682)
	if not enemy_anim:
		fail("enemy acts independently")
		return
	await wait_anim()
	# Verify AUTO chooses the active hero and pauses by touch.
	for step in 120:
		if not game.state.enemy_due() and game.arena_anim.is_empty():break
		await create_timer(.05).timeout
	var count2:int=game.state.action_count
	await tap(410,50)
	await create_timer(.38).timeout
	if not game.state.auto_battle or game.state.action_count!=count2+1:
		fail("AUTO initiative action")
		return
	await tap(410,50)
	if game.state.auto_battle:
		fail("AUTO stopped")
		return
	# Production screen must disable a melee attack against a protected backline.
	await wait_anim()
	game.set_process(false)
	game.state.initiative_order=[0,1,2,4,100,101,102]
	game.state.initiative_index=0
	game.selected_fighter=0
	game.state.foe_hp=[1000,1000,1000]
	game.state.enemy_hp=1000
	game.state.select_foe(1)
	game.queue_redraw()
	await process_frame
	await process_frame
	if game.buttons.any(func(b):return b.id=="battle_basic"):
		fail("protected target must disable melee button")
		return
	var actions_before:int=game.state.action_count
	await tap(200,682)
	if game.state.action_count!=actions_before:
		fail("touch cannot attack protected target")
		return
	await tap(810,250)
	game.queue_redraw()
	await process_frame
	await process_frame
	if game.state.foe_target!=0 or not game.buttons.any(func(b):return b.id=="battle_basic"):
		fail("guard reachable by touch")
		return
	await snap("tactical-guard")
	await tap(200,682)
	if game.state.action_count!=actions_before+1:
		fail("legal melee action on guard")
		return
	print("EMBER_INIT_UI_PASS")
	quit(0)
