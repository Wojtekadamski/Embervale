extends SceneTree
const C=preload("res://scripts/campaign.gd")
const F=preload("res://scripts/frontier_data.gd")
const Pad=preload("res://scripts/controller_input.gd")
const P=preload("res://scripts/prologue_data.gd")
var game:Node
var checks:int=0
var failures:int=0
func _initialize():call_deferred("run")
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func refresh():
	game.queue_redraw()
	await process_frame;await process_frame
func snap(name:String):
	if DisplayServer.get_name()=="headless":return
	var path=OS.get_environment("EMBER_SCREENSHOT")
	if path.is_empty():return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(path.get_base_dir().path_join("Embervale-"+name+".png"))==OK,"controller screenshot")
func event(index:int,down:bool=true,device:int=7):
	var e=InputEventJoypadButton.new()
	e.device=device;e.button_index=index;e.pressed=down
	game._input(e)
func press(index:int):
	event(index);event(index,false)
	await refresh()
func axis(index:int,value:float):
	var e=InputEventJoypadMotion.new()
	e.device=7;e.axis=index;e.axis_value=value
	game._input(e)
	await refresh()
func focus_enabled()->bool:
	return game.buttons.any(func(b):return b.id==game.controller.focus_id)
func run():
	game=load("res://main.tscn").instantiate();root.add_child(game)
	await refresh()
	game.set_process(false)
	check(game.modal=="prologue","fresh actual prologue")
	await press(JOY_BUTTON_START)
	check(game.prologue_paused,"START pauses cutscene")
	var first:int=game.prologue_scene
	event(JOY_BUTTON_A);event(JOY_BUTTON_A)
	await refresh()
	check(game.prologue_scene==first+1,"held A advances only once")
	event(JOY_BUTTON_A,false)
	await press(JOY_BUTTON_B)
	check(game.prologue_scene==first,"B returns to previous scene")
	await press(JOY_BUTTON_DPAD_LEFT)
	check(game.controller.focus_id=="prologue_skip","D-pad spatial to skip")
	await axis(JOY_AXIS_LEFT_X,0.9)
	check(game.controller.focus_id=="prologue_next","axis moves menu focus")
	await axis(JOY_AXIS_LEFT_X,0.95)
	check(game.controller.focus_id=="prologue_next","held axis does not jump twice")
	await axis(JOY_AXIS_LEFT_X,0.0)
	await press(JOY_BUTTON_DPAD_LEFT)
	await press(JOY_BUTTON_A)
	check(game.modal=="intro","A executes selected skip")
	await press(JOY_BUTTON_A)
	check(game.modal=="" and not game.first_open,"A dismisses startup intro")
	await press(JOY_BUTTON_START)
	check(game.modal=="help" and focus_enabled(),"START opens real help")
	var focus:String=game.controller.focus_id
	await press(JOY_BUTTON_DPAD_DOWN)
	check(focus_enabled() and game.controller.focus_id!=focus,"spatial focus changes in help")
	await snap("controller-menu")
	await press(JOY_BUTTON_B)
	check(game.modal=="","B closes help without hidden click")
	# Actual controller index selection and dead-zone with injectable reader.
	var observed:Array=[]
	var reader:Callable=func(device:int,index:int):
		observed.append(device)
		return .8 if index==JOY_AXIS_LEFT_X else .0
	check(game.controller.movement([2,7],reader).x>.7 and observed==[7,7],"active connected pad ID 7, not fixed 0")
	observed.clear()
	check(game.controller.movement([2],reader).x>.7 and observed==[2,2],"fallback connected device after disconnect")
	check(game.controller.movement([],reader)==Vector2.ZERO,"no movement with no controllers")
	check(game.controller.movement([7],func(_d,_i):return .05)==Vector2.ZERO,"stick drift deadzone")
	# Real battle state and synthetic buttons; normal combat engine, no action calls.
	var c=game.state
	c.level=12;c.owned.append(3);c.party.append(3);c.attributes[1*6+1]=4;c.heal()
	var id:int=F.sector_ids(0,1)[4];var g:Dictionary=F.group(id,true)
	c.position=C.point(g.pos);game.camera=c.position;game.target=c.position
	check(c.begin_frontier(id),"actual four enemy fight")
	game._process(.01);await refresh()
	check(not c.enemy_due() and game.controller.visible and focus_enabled(),"controller focus in real combat")
	# Initial front target is behind guard for certain heroes; selecting a live
	# enemy is distinct from launching an attack, via arena's same foe rectangles.
	var original:int=c.foe_target
	var directions:Array=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT]
	for d in directions:
		if game.controller.focus_id.begins_with("foe:") and int(game.controller.focus_id.get_slice(":",1))!=original:break
		await press(d)
	check(game.controller.focus_id.begins_with("foe:"),"D-pad can reach foe cards")
	await snap("controller-target")
	var selected:String=game.controller.focus_id
	await press(JOY_BUTTON_A)
	check(c.foe_target==int(selected.get_slice(":",1)) and c.foe_target!=original,"A selects different foe")
	var before:int=c.action_count
	c.cooldowns[c.current_unit()]=3
	c.weapon_cooldowns[c.current_unit()]=3
	await refresh()
	await press(JOY_BUTTON_Y);await press(JOY_BUTTON_LEFT_SHOULDER)
	check(c.action_count==before,"unready combat skills cannot be invoked")
	event(JOY_BUTTON_RIGHT_SHOULDER);event(JOY_BUTTON_RIGHT_SHOULDER)
	await refresh()
	check(c.action_count==before+1 and game.arena_anim.get("kind",-1)==3,"RB uses guard once through legal UI")
	event(JOY_BUTTON_RIGHT_SHOULDER,false)
	await press(JOY_BUTTON_X)
	check(c.action_count==before+1,"animation disables further combat input")
	game._process(2.0);await refresh()
	for step in 12:
		if c.battle<0 or (not c.enemy_due() and game.arena_anim.is_empty()):break
		game._process(2.0);await refresh()
	game._process(.01);await refresh()
	# Select a currently reachable target via the model, then exercise X through
	# the exact arena input path; previous UI test selected via D-pad.
	if c.can_act(c.current_unit()):
		for j in c.live_foes():
			if c.can_use_action(c.current_unit(),0,j):c.select_foe(j);break
	await refresh()
	before=c.action_count
	await press(JOY_BUTTON_X)
	check(c.action_count==before+1 and game.arena_anim.get("kind",-1)==0,"X performs basic attack")
	# A touch must still dismiss controller highlighting, not block touch controls.
	var e=InputEventScreenTouch.new();e.position=Vector2(410,51);e.pressed=true
	game._input(e);await refresh()
	check(c.auto_battle and not game.controller.visible,"touch AUTO still works and switches UI mode")
	await press(JOY_BUTTON_START)
	check(not c.auto_battle,"START pauses AUTO in battle")
	print("EMBER_CONTROLLER_UI: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
