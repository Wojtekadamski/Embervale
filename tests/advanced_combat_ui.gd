extends SceneTree
const C=preload("res://scripts/campaign.gd")
const F=preload("res://scripts/frontier_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
var game:Node
func _initialize():call_deferred("run")
func fail(m:String):
	printerr("EMBER_ADV_COMBAT_UI_FAIL: "+m)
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
	game=load("res://main.tscn").instantiate();root.add_child(game)
	await process_frame;await process_frame
	await tap(400,601);await tap(400,601)
	game.set_process(false)
	var c=game.state
	# Same touch route as Android smoke: no direct positioning or injected stats.
	await tap(1178,292)
	if game.modal!="map":fail("emulator route world map");return
	await tap(880,131)
	if game.modal!="atlas":fail("emulator route region map");return
	await tap(322,277)
	for step in 300:
		if c.battle>=0:break
		game._process(.13)
		if step%10==0:await process_frame
	if c.battle!=0:fail("emulator route first wolf");return
	game._process(.01);await refresh()
	if c.enemy_due():fail("first wolf player turn");return
	await tap(1138,622)
	if game.arena_anim.get("kind",-1)!=3:fail("first wolf guard");return
	game._process(2.0);await refresh()
	await tap(410,51)
	for step in 180:
		if c.battle<0:break
		game._process(1.0)
		if step%10==0:await process_frame
	if not c.defeated.has(0):fail("first wolf AUTO victory");return
	game._process(2.0);await refresh()
	await tap(640,610)
	c.auto_battle=false
	# Fixture with sufficient XP/gear for the remote area, but normal battle rules.
	c.level=12;c.owned.append(3);c.party.append(3);c.attributes[1*6+1]=4;c.heal()
	var id:int=F.sector_ids(0,1)[4];var g:Dictionary=F.group(id,true)
	if g.foes.size()!=4:fail("expected a four-foe encounter");return
	c.position=C.point(g.pos);game.camera=c.position;game.target=c.position
	if not c.begin_frontier(id) or c.initiative_order.size()!=8:fail("four-foe battle");return
	game._process(.01)
	await refresh()
	if c.enemy_due():fail("expected fast player");return
	await snap("four-enemy-arena")
	# Four compact cards are clickable individually.
	await tap(1090,330)
	if c.foe_target!=3:fail("fourth compact target touch");return
	var actor:int=c.current_unit()
	var count:int=c.action_count
	await tap(1138,622)
	if c.last_actor!=actor or c.action_count!=count+1 or not c.hero_effects(actor).has("guard") or game.arena_anim.get("kind",-1)!=3:fail("guard touch executed");return
	await snap("defending-hero")
	# Finish animation, enable AUTO from the same real button, play through.
	game._process(2.0);await refresh()
	await tap(410,51)
	if not c.auto_battle:fail("AUTO touch");return
	for step in range(300):
		if c.battle<0:break
		game._process(1.0)
		if step%10==0:await process_frame
	if c.battle>=0 or not c.frontier_defeated.has(id):fail("AUTO four foes victory");return
	game._process(2.0);await refresh()
	if game.modal!="battle_result":fail("reward result");return
	await snap("advanced-battle-victory")
	await tap(640,610)
	# Real boss identity: fixture HP only traverses phases to verify rendered UI.
	c.auto_battle=false;c.position=C.point(C.ENEMIES[3].pos);game.target=c.position;game.camera=c.position
	if not c.begin(3):fail("boss start");return
	game._process(.01);await refresh()
	if c.foe_phase()!=1:fail("boss phase 1");return
	await snap("boss-phase-one")
	c.enemy_hp=roundi(c.enemy_data(c.battle).hp*.5)
	await refresh()
	if c.foe_phase()!=2:fail("boss phase 2");return
	await snap("boss-phase-two")
	c.enemy_hp=roundi(c.enemy_data(c.battle).hp*.25)
	await refresh()
	if c.foe_phase()!=3:fail("boss phase 3");return
	await snap("boss-phase-three")
	await tap(410,51)
	for step in range(300):
		if c.battle<0:break
		game._process(1.0)
		if step%10==0:await process_frame
	if not c.defeated.has(3):fail("boss phase combat completion");return
	print("EMBER_ADV_COMBAT_UI_PASS")
	quit()
