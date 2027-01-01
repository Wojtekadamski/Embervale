extends "res://tests/endgame_test.gd"
var game:Node
func _initialize():call_deferred("run")
func fail(m:String):
	printerr("EMBER_ENDGAME_UI_FAIL: "+m)
	quit(1)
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
	game.queue_redraw()
	await process_frame;await process_frame
func run():
	seed(452)
	game=load("res://main.tscn").instantiate();root.add_child(game)
	await process_frame;await process_frame
	await tap(400,601);await tap(400,601)
	game.set_process(false)
	await tap(1178,48)
	await tap(804,556)
	if game.modal!="endgame" or game.state.endgame_unlocked():fail("fresh menu locked");return
	if game.buttons.any(func(b):return b.id in ["daily_begin","expedition_begin"]):fail("no locked actions");return
	await snap("endgame-locked")
	# Fixture is earned through actual campaign combat, discoveries and choices.
	var c=earned_campaign(0)
	if c==null:fail("real I-IV campaign");return
	for i in 2:
		var r:int=i+4
		c.travel(r);c.position=C.NPC_POS
		if not c.choose_late_act(0):fail("act choice");return
		for objective in N.ACTS[i].choices[0].objectives:
			if not complete_objective(c,objective):fail("actual VI objective");return
		c.position=C.NPC_POS
		if not c.claim_late_act():fail("act claim");return
	c.travel(0);invest(c);c.heal()
	if not game.saves.replace_active(c):fail("seed earned save");return
	game.reset_session(c);game.first_open=false;game.modal="endgame";await refresh()
	if not c.endgame_unlocked() or not c.at_settlement():fail("unlocked fixture");return
	await snap("endgame-dashboard")
	await tap(900,131)
	if game.modal!="trophies":fail("trophy menu");return
	await snap("endgame-trophies")
	await tap(910,131)
	await tap(710,362)
	if not c.endgame_active() or c.endgame_kind()!="daily":fail("daily start touch");return
	game._process(.01);await refresh()
	await snap("endgame-arena")
	if not c.auto_battle:await tap(410,51)
	if not c.auto_battle:fail("AUTO touch");return
	for i in 1400:
		if c.battle<0:break
		game._process(2.0)
		if i%30==0:await process_frame
	if c.battle>=0 or c.daily_wins!=1 or not c.result.begins_with("Zwycięstwo"):fail("daily real UI fight "+c.result);return
	game._process(2.0);await refresh()
	if game.modal!="battle_result":fail("result shown");return
	await snap("endgame-reward")
	await tap(640,610)
	if game.modal!="endgame" or game.buttons.any(func(b):return b.id=="daily_begin"):fail("daily reward cannot repeat");return
	await tap(710,555)
	if not c.endgame_active() or c.endgame_kind()!="expedition":fail("expedition from menu");return
	for i in 1400:
		if c.battle<0:break
		game._process(2.0)
		if i%30==0:await process_frame
	if c.battle>=0 or c.expedition_best!=1:fail("expedition real UI fight");return
	game._process(2.0);await refresh()
	await tap(640,610)
	await tap(425,635)
	if game.modal!="ng_plus" or not game.ng_available:fail("NG+ menu");return
	await snap("ng-plus-slots")
	await tap(650,511)
	if game.modal!="ng_confirm" or game.ng_target!=1:fail("select empty slot");return
	await snap("ng-plus-confirm")
	# Confirmation does not edit the existing slot before or during fork.
	var bytes:PackedByteArray=FileAccess.get_file_as_bytes(game.saves._slot_path(0))
	await tap(800,607)
	if game.saves.active_slot!=1 or game.state.ng_plus_tier!=1 or game.state.region!=0 or game.state.quest!=0:fail("NG+ fork UI");return
	if game.state.level!=c.level or game.state.party!=c.party or game.state.daily_wins!=1 or game.state.expedition_best!=1:fail("carry actual earned progress");return
	if FileAccess.get_file_as_bytes(game.saves._slot_path(0))!=bytes:fail("source bytes changed");return
	await tap(1178,48);await tap(902,131)
	if game.modal!="slots" or game.slot_infos[1].ng_plus_tier!=1:fail("NG+ slot badge");return
	await snap("ng-plus-created")
	print("EMBER_ENDGAME_UI_PASS")
	quit(0)
