extends Node2D
const Village=preload("res://scripts/settlement_data.gd")
const DisplayPrefs=preload("res://scripts/display_settings.gd")
const Kit=preload("res://scripts/gear_variants.gd")
const Classes=preload("res://scripts/class_tree.gd")
const Campaign=preload("res://scripts/campaign.gd")
const Prologue=preload("res://scripts/prologue_data.gd")
const Slots=preload("res://scripts/save_slots.gd")
const Narrative=preload("res://scripts/narrative_data.gd")
const Backup=preload("res://scripts/save_backup.gd")
const Frontier=preload("res://scripts/frontier_data.gd")
const Brain=preload("res://scripts/tactical_ai.gd")
const Motion=preload("res://scripts/nav_motion.gd")
const Controller=preload("res://scripts/controller_input.gd")
const FX=preload("res://scripts/arena_fx.gd")
const Tactics=preload("res://scripts/tactics_data.gd")
const Chronicle=preload("res://scripts/chronicle_data.gd")
const Story=preload("res://scripts/story_data.gd")
const MARSH:Texture2D=preload("res://assets/story/marsh.png")
const MARSH_TERRAIN:Texture2D=preload("res://assets/story/terrain.png")
const Skills=preload("res://scripts/skill_data.gd")
const Economy=preload("res://scripts/economy_data.gd")
const Loot=preload("res://scripts/loot_data.gd")
const Dungeon=preload("res://scripts/dungeon_data.gd")
const ITEM_ART:Texture2D=preload("res://assets/loot/items.png")
const DUN_ENEMY_ART:Texture2D=preload("res://assets/loot/dungeon_enemies.png")
const ROLE_ART:Texture2D=preload("res://assets/combat/roles.png")
const DUN_HEIGHTS=[55,43,60,70,42,58,65,68,55,61,64,74]
const SAVE="user://embervale-v1.json" # compatibility: historical first slot

const INK=Color("#19161e")
const GOLD=Color("#daba79")
const PAPER=Color("#e4dbc9")
const HERO_ART:Texture2D=preload("res://assets/dark/heroes.png")
const ENEMY_ART:Texture2D=preload("res://assets/pixel/enemies.png")
const OBJECT_ART:Texture2D=preload("res://assets/dark/objects.png")
const TERRAIN_ART:Texture2D=preload("res://assets/dark/terrain.png")
const LIGHT_ART:Texture2D=preload("res://assets/dark/light.png")
const MIST_ART:Texture2D=preload("res://assets/dark/mist.png")
const VIGNETTE_ART:Texture2D=preload("res://assets/dark/vignette.png")
const LANDMARK_ART:Texture2D=preload("res://assets/world/landmarks.png")
const ICON_ART:Texture2D=preload("res://assets/world/icons.png")
const HEADING:Font=preload("res://assets/fonts/Cinzel.ttf")
const CELL=96
const ENEMY_HEIGHTS=[40,48,53,64,43,54,54,64,45,56,52,68,50,55,61,72]
const N=Frontier.SIZE
const TILE=Vector2(58,29)
const CENTER=Vector2(640,412)
var state=Campaign.new()
var camera=Vector2(4,4)
var target=Vector2(4,4)
var buttons:Array=[]
var controller=Controller.new()
var modal:String=""
var clock:float=0.0
var battle_timer:float=0.0
var save_timer:float=0.0
var toast:String=""
var toast_time:float=0.0
var font:Font=ThemeDB.fallback_font
var hero_font:Font=ThemeDB.fallback_font
var flash:float=0.0
var first_open:bool=true
var saves=Slots.new()
var slot_blocked:bool=false
var slot_message:String=""
var slot_infos:Array=[]
var prologue_scene:int=0
var prologue_elapsed:float=0.0
var prologue_paused:bool=false
var prologue_replay:bool=false
var companion_page:int=0
var selected_companion:int=0
var ng_target:int=-1
var ng_available:bool=false
var ng_message:String=""
var endgame_return:bool=false

var display_prefs=DisplayPrefs.new()
var style_cache:Dictionary={}
var text_fit_cache:Dictionary={}
var decor_window:Vector4i=Vector4i(-999,-999,-999,-999)
var decor_list:Array=[]
var update_checker:Node
var update_status:String=""
var update_url:String=""
var backup_status:String=""
var backup_candidate
var backup_dialog:FileDialog
var roster_page:int=0
var selected_hero:int=0
var selected_reserve:int=-1
var selected_active_slot:int=-1
var selected_fighter:int=-1
var arena_id:int=-1
var approaching_npc:bool=false
var hero_facing:float=1.0
var is_walking:bool=false
var world_labels:Array=[]
var actor_bounds:Array=[]
var decorations:Array=[[],[],[],[]]
var path_tiles:Array=[{}, {}, {}, {}]
var approaching_discovery:int=-1
var approaching_frontier:int=-1
var selected_frontier:int=-1
var world_nav:AStarGrid2D
var nav_realm:int=0
var nav_village_mask:int=-1
var frontier_outcome:String=""
var world_path:Array=[]
var world_path_goal:Vector2=Vector2(-1,-1)
var arena_hit_foe:int=0
var arena_anim:Dictionary={}
var arena_time:float=0.0
var auto_delay:float=0.0
const ATLAS_RECT=Rect2(235,209,456,456)
var atlas_sector:int=0
var chunk_cache:Dictionary={}
var chunk_realm:int=-1

var selected_discovery:int=-1
var selected_slot:int=0
var inventory_page:int=0
var selected_item_id:int=-1
var selected_item_roll:int=0
var recipe_page:int=0
var vendor_page:int=0
var approaching_villager:int=-1
var selected_villager:int=0
var village_page:int=0
var approaching_gate:int=-1
var selected_gate:int=0
var dungeon_nav:AStarGrid2D
var dungeon_path:Array=[]
var pending_rune:int=-1
var pending_stair:bool=false
var map_page:int=0

const ROUTES=[
	[Vector2(3,4),Vector2(6,4.3),Vector2(9,7),Vector2(11,10),Vector2(14,9.2),Vector2(16,12),Vector2(16,17),Vector2(22,17)],
	[Vector2(3,4),Vector2(6,4),Vector2(9,5),Vector2(10,10),Vector2(14,11),Vector2(15,14),Vector2(17,18),Vector2(22,17)],
	[Vector2(3,4),Vector2(6,4),Vector2(8,8),Vector2(10,10),Vector2(14,7),Vector2(17,13),Vector2(17,17),Vector2(22,20)],
	[Vector2(3,4),Vector2(6,4),Vector2(9,7),Vector2(11,11),Vector2(14,9),Vector2(17,15),Vector2(22,19)]
]

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	display_prefs.apply()
	build_decorations()
	update_checker=preload("res://scripts/update_check.gd").new()
	add_child(update_checker)
	update_checker.completed.connect(func(message:String,url:String):
		update_status=message
		update_url=url)
	var opened:Dictionary=saves.open_active()
	if opened.status in ["ready","new"] and opened.state!=null:
		state=opened.state
		first_open=opened.status=="new"
	else:
		slot_blocked=true
		first_open=false
		slot_message="Nie można odczytać tego zapisu. Nie zostanie nadpisany. Wybierz inny slot."
	camera=state.position
	target=state.position
	if state.dungeon>=0:setup_dungeon()
	else:
		nav_realm=state.region
		world_nav=world_collision_grid(nav_realm)
		nav_village_mask=village_mask()
	state.reveal_world()
	if slot_blocked:refresh_slots();modal="slots"
	elif first_open:start_prologue(false)
	else:print("EMBER_RESTORED_SLOT_%d_DEFEATED_%d"%[saves.active_slot+1,state.defeated.size()])
	print("EMBER_BOOT_READY")
	queue_redraw()

func choose_backup_file(writing:bool):
	if state.battle>=0:return
	if backup_dialog!=null and is_instance_valid(backup_dialog):backup_dialog.queue_free()
	backup_dialog=FileDialog.new()
	backup_dialog.use_native_dialog=true
	backup_dialog.access=FileDialog.ACCESS_FILESYSTEM
	backup_dialog.file_mode=FileDialog.FILE_MODE_SAVE_FILE if writing else FileDialog.FILE_MODE_OPEN_FILE
	backup_dialog.filters=PackedStringArray(["*.json;Zapis Embervale;application/json"])
	backup_dialog.title="Zapisz kopię gry" if writing else "Otwórz kopię gry"
	if writing:backup_dialog.current_file="Embervale-save.json"
	backup_dialog.file_selected.connect(func(path:String):
		if writing:
			backup_status="Kopia zapisana." if Backup.export_save(path,state) else "Nie udało się zapisać kopii."
		else:
			backup_candidate=Backup.import_save(path)
			backup_status="Przywrócenie zastąpi bieżący postęp. Potwierdź." if backup_candidate!=null else "Nieprawidłowy plik zapisu."
	)
	add_child(backup_dialog)
	backup_dialog.popup_centered_ratio(.8)

func save_game()->bool:
	if state.battle>=0 or first_open or slot_blocked:return false
	if not saves.save_active(state):
		push_warning("Nie udało się zapisać aktywnego slotu.")
		return false
	return true

func reset_session(candidate):
	state=candidate
	backup_candidate=null
	approaching_npc=false;approaching_gate=-1;approaching_villager=-1
	approaching_discovery=-1;approaching_frontier=-1
	selected_discovery=-1;selected_frontier=-1;selected_gate=0
	selected_hero=state.party[0];selected_reserve=-1;selected_active_slot=-1
	roster_page=0;inventory_page=0;recipe_page=0;selected_item_id=-1
	dungeon_nav=null;dungeon_path.clear();world_nav=null;nav_realm=-1
	pending_rune=-1;pending_stair=false
	arena_anim={};arena_id=-1;selected_fighter=-1
	target=state.position;center_camera();chunk_cache.clear();chunk_realm=-1
	if state.dungeon>=0:setup_dungeon()
	else:ensure_world_nav()
	state.reveal_world()
	save_timer=0
	slot_blocked=false
	endgame_return=false
	ng_target=-1

func refresh_slots():
	slot_infos=[]
	for i in 3:slot_infos.append(saves.slot_info(i))

func open_slot(i:int):
	if i<0 or i>=3 or i==saves.active_slot:return
	var opened:Dictionary=saves.switch_to(i,null if first_open or slot_blocked else state)
	if not opened.status in ["ready","new"] or opened.state==null:
		slot_message="Nie można otworzyć tego slotu. Bieżący zapis pozostaje nienaruszony."
		refresh_slots()
		return
	reset_session(opened.state)
	print("EMBER_SAVE_SLOT_"+str(saves.active_slot+1))
	first_open=opened.status=="new"
	if first_open:start_prologue(false)
	else:
		modal=""
		print("EMBER_RESTORED_SLOT_%d_DEFEATED_%d"%[saves.active_slot+1,state.defeated.size()])

func start_prologue(replay:bool):
	prologue_scene=0;prologue_elapsed=0;prologue_paused=false;prologue_replay=replay
	modal="prologue"
	print("EMBER_PROLOGUE_SCENE_1")

func finish_prologue():
	modal="help" if prologue_replay else "intro"
	prologue_paused=false
	print("EMBER_PROLOGUE_FINISHED")

func prologue_step(delta:int):
	var n:int=prologue_scene+delta
	if n>=Prologue.SCENES.size():
		finish_prologue();return
	prologue_scene=maxi(0,n);prologue_elapsed=0
	print("EMBER_PROLOGUE_SCENE_"+str(prologue_scene+1))

func draw_prologue():
	buttons=[]
	draw_rect(Rect2(0,0,1280,800),Color("#15121c"))
	var slide:Dictionary=Prologue.SCENES[prologue_scene]
	var tex:Texture2D=Prologue.ART[prologue_scene]
	var progress:float=clampf(prologue_elapsed/float(slide.duration),0,1)
	var size:Vector2=tex.get_size()
	var zoom:float=1.02 if display_prefs.values.reduced_motion else 1.02+progress*.10
	var crop:Vector2=size/zoom
	var offset:Vector2=(size-crop)*Vector2(.5 if display_prefs.values.reduced_motion else .20+progress*.55,.40)
	draw_texture_rect_region(tex,Rect2(0,0,1280,720),Rect2(offset,crop))
	for j in 32:
		draw_rect(Rect2(0,385+j*8,1280,9),Color(.035,.025,.055,float(j)/32*.96))
	draw_rect(Rect2(0,641,1280,159),Color("#15121c"))
	var fade:float=1.0 if display_prefs.values.reduced_motion else clampf(prologue_elapsed/.6,0,1)
	draw_rect(Rect2(0,0,1280,470),Color(0,0,0,(1-fade)*.35))
	heading_center(slide.title,Rect2(100,456,1080,52),29,GOLD)
	wrapped(slide.text,Vector2(132,528),1016,21,PAPER,28)
	button("prologue_skip",Rect2(234,575,330,66),"Pomiń prolog",true)
	button("prologue_prev",Rect2(582,575,168,66),"Wstecz",prologue_scene>0)
	button("prologue_next",Rect2(765,575,268,66),"Zakończ prolog" if prologue_scene==Prologue.SCENES.size()-1 else "Dalej",true,true)
	button("prologue_pause",Rect2(1045,575,177,66),"Wznów" if prologue_paused else "Pauza",true)
	centered("PROLOG  •  "+str(prologue_scene+1)+" / "+str(Prologue.SCENES.size()),Rect2(0,658,1280,32),17,GOLD)
	for i in Prologue.SCENES.size():
		var bar=Rect2(260+i*193,703,180,7)
		draw_rect(bar,Color("#4b3b41"))
		draw_rect(Rect2(bar.position,Vector2(bar.size.x*(1 if i<prologue_scene else progress if i==prologue_scene else 0),7)),GOLD)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

func tell(s:String):
	toast=s
	toast_time=4.0

func _process(dt):
	clock+=dt
	if modal=="prologue":
		if not prologue_paused:
			prologue_elapsed+=dt
			if prologue_elapsed>=float(Prologue.SCENES[prologue_scene].duration):prologue_step(1)
		queue_redraw()
		return
	if first_open or modal in ["slots","ng_plus","ng_confirm"]:
		queue_redraw()
		return
	toast_time=maxf(0,toast_time-dt)
	flash=maxf(0,flash-dt)
	if not arena_anim.is_empty():
		arena_time+=dt*(2.0 if state.battle_fast else 1.0)
		if arena_time>=float(arena_anim.duration):
			arena_anim={}
			arena_time=0
			auto_delay=.20
			if state.battle<0:finish_battle_animation()
		queue_redraw()
		return
	if state.battle>=0:
		is_walking=false
		if arena_id!=state.battle:
			arena_id=state.battle
			print("EMBER_BATTLE_READY")
			selected_fighter=-1
			modal=""
			flash=0
			auto_delay=.38
		if state.initiative_mode:
			var current:int=state.current_unit()
			selected_fighter=current if current>=0 and current<state.ENEMY_UNIT_OFFSET else -1
			if state.enemy_due():
				auto_delay-=dt
				if auto_delay<=0:
					perform_enemy_animation()
					auto_delay=.20
				queue_redraw()
				return
		elif not state.can_act(selected_fighter):
			for i in state.party:
				if state.can_act(i):
					selected_fighter=i
					break
		if state.auto_battle:
			auto_delay-=dt
			if auto_delay<=0:
				var a:Dictionary=Brain.choose(state)
				if not a.is_empty():
					selected_fighter=a.hero
					if state.frontier_active():state.select_foe(a.target)
					perform_battle_action(a.kind)
				auto_delay=.20
	elif modal=="" and state.battle<0 and state.dungeon>=0:
		move_dungeon(dt)
	elif modal=="" and state.battle<0:
		var stick=controller.movement()
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): stick.y-=1
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN): stick.y+=1
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): stick.x-=1
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): stick.x+=1
		if stick.length()>0.2:
			var v=Vector2(stick.x+stick.y,stick.y-stick.x).normalized()
			target=state.position+v*0.9
			approaching_npc=false
			approaching_discovery=-1
			approaching_gate=-1
			approaching_villager=-1
			approaching_frontier=-1
		var before:Vector2=state.position
		if stick.length()>0.2:
			ensure_world_nav()
			world_path.clear();world_path_goal=Vector2(-1,-1)
			state.position=Motion.step(world_nav,state.position,target,dt*3.7)
			target=state.position
		else:move_world(dt)
		is_walking=before.distance_to(state.position)>0.001
		if is_walking:
			var dir:Vector2=state.position-before
			if absf(dir.x-dir.y)>0.005:hero_facing=signf(dir.x-dir.y)
		if approaching_villager>=0 and state.near_villager(approaching_villager):
			selected_villager=approaching_villager
			approaching_villager=-1
			target=state.position
			modal="villager"
		if approaching_npc and state.position.distance_to(Campaign.NPC_POS)<1.15:
			approaching_npc=false
			target=state.position
			modal="expedition" if state.region>=4 else "npc"
		if approaching_discovery>=0 and state.position.distance_to(Campaign.point(Campaign.DISCOVERIES[approaching_discovery].pos))<1.20:
			selected_discovery=approaching_discovery
			approaching_discovery=-1
			target=state.position
			modal="discovery"
		if approaching_frontier>=0 and state.position.distance_to(Campaign.point(Frontier.site(approaching_frontier).pos))<1.20:
			selected_frontier=approaching_frontier
			frontier_outcome=""
			approaching_frontier=-1
			target=state.position
			modal="frontier_site"
		if approaching_gate>=0 and state.position.distance_to(Campaign.point(Dungeon.MAPS[approaching_gate].entry))<1.30:
			selected_gate=approaching_gate
			approaching_gate=-1
			target=state.position
			modal="gate"
		for i in Campaign.RESOURCES.size():
			if state.gather(i):
				var r:Dictionary=Campaign.RESOURCES[i]
				var names={"gold":"złota","wood":"drewna","stone":"kamienia"}
				tell("+%d %s"%[r.amount,names[r.type]])
				save_game()
		for i in Frontier.near_ids(state.region,state.position,2):
			if state.gather_frontier(i):
				var cache:Dictionary=Frontier.cache(i)
				tell("Zapasy pogranicza: +%d"%cache.amount)
				save_game()
		for i in Campaign.ENEMIES.size():
			if modal=="" and Campaign.enemy_region(i)==state.region and can_engage(world_nav,Campaign.point(Campaign.ENEMIES[i].pos),float(Campaign.ENEMIES[i].radius)+.4) and state.begin(i):
				battle_timer=0
				target=state.position
				break
		if modal=="" and state.battle<0:
			for i in Frontier.near_ids(state.region,state.position,2):
				if can_engage(world_nav,Campaign.point(Frontier.group(i).pos),1.3) and state.begin_frontier(i):
					target=state.position
					break
	if state.battle<0:
		state.reveal_world()
		var completed_before:int=state.completed_orders
		state.produce(dt)
		if state.completed_orders>completed_before:
			tell("Warsztat: ukończono zlecenie!")
			save_game()
		save_timer+=dt
		if save_timer>=10:
			save_timer=0
			save_game()
	camera=camera.lerp(state.position,1.0-exp(-dt*8.0))
	queue_redraw()

func can_engage(nav:AStarGrid2D,p:Vector2,radius:float)->bool:
	return nav!=null and state.position.distance_to(p)<=radius and Motion.segment_clear(nav,state.position,p)

func village_mask()->int:
	var mask:int=0
	for i in state.village_buildings.size():
		if state.village_buildings[i]>0:mask|=1<<i
	return mask

func world_collision_grid(r:int)->AStarGrid2D:
	var nav:AStarGrid2D=Frontier.grid(r)
	# Only solid scenery: tree trunks, boulders and large monuments. Roads and
	# doorway/crossing cells are kept clear by the same generator used to draw them.
	for cy in Frontier.CHUNKS:
		for cx in Frontier.CHUNKS:
			for prop in make_chunk(cx,cy,r):
				if prop.kind=="tree" or (prop.kind=="decor" and prop.i in [8,9,10]):
					var cell=Vector2i(prop.p)
					if nav.region.has_point(cell):nav.set_point_solid(cell,true)
	if r==0:
		for cell in [Vector2i(3,2),Vector2i(2,6),Vector2i(6,2),Vector2i(6,5),Vector2i(3,8)]:
			nav.set_point_solid(cell,true)
		for i in state.village_buildings.size():
			if state.village_buildings[i]>0:nav.set_point_solid(Vector2i(Campaign.point(Village.BUILDINGS[i].pos)),true)
	return nav

func ensure_world_nav():
	if world_nav==null or nav_realm!=state.region or (state.region==0 and nav_village_mask!=village_mask()):
		nav_realm=state.region
		world_nav=world_collision_grid(nav_realm)
		nav_village_mask=village_mask()
		world_path.clear()
		world_path_goal=Vector2(-1,-1)
	# Old saves may stand on scenery that was previously non-solid.
	if not Motion.clear_cell(world_nav,Vector2i(state.position.round())):
		state.position=Motion.nearest(world_nav,state.position)

func move_world(dt:float):
	if state.battle>=0 or not arena_anim.is_empty() or state.dungeon>=0:return
	ensure_world_nav()
	target=Motion.nearest(world_nav,target)
	if world_path_goal.distance_to(target)>.001 or (world_path.is_empty() and state.position.distance_to(target)>.001):
		world_path_goal=target
		world_path=Motion.route(world_nav,state.position,target)
	if world_path.is_empty():return
	var next:Vector2=world_path[0]
	var before:Vector2=state.position
	state.position=Motion.step(world_nav,state.position,next,dt*3.7)
	if state.position.distance_to(next)<.001:world_path.pop_front()
	elif state.position==before and dt>0:
		world_path.clear();world_path_goal=Vector2(-1,-1)

func frontier_group_visible(i:int)->bool:
	var tracked:Dictionary=state.active_target()
	return Frontier.local(i)!=3 or state.position.distance_to(Campaign.point(Frontier.group(i).pos))<=4.5 or (not tracked.done and tracked.kind=="frontier_enemy" and tracked.id==i)

func frontier_site_visible(i:int)->bool:
	var d:Dictionary=Frontier.site(i)
	var tracked:Dictionary=state.active_target()
	return not d.hidden or state.frontier_sites.has(i) or state.position.distance_to(Campaign.point(d.pos))<=6 or (not tracked.done and tracked.kind=="frontier_site" and tracked.id==i)

func navigate_frontier(i:int):
	frontier_outcome=""
	if i<0 or i>=Frontier.TOTAL or Frontier.realm(i)!=state.region or state.battle>=0 or state.dungeon>=0:return
	approaching_npc=false;approaching_gate=-1;approaching_villager=-1;approaching_discovery=-1
	selected_frontier=i
	var pos:Vector2=Campaign.point(Frontier.site(i).pos)
	if state.position.distance_to(pos)<=1.5:
		target=state.position
		approaching_frontier=-1
		modal="frontier_site"
	else:
		target=pos
		approaching_frontier=i
		modal=""

func setup_dungeon():
	pending_rune=-1;pending_stair=false
	dungeon_path.clear()
	dungeon_nav=Dungeon.grid(state.dungeon)
	target=state.position
	camera=state.position

func set_dungeon_target(p:Vector2):
	if state.dungeon<0 or state.battle>=0 or not arena_anim.is_empty():return
	pending_rune=-1;pending_stair=false
	if dungeon_nav==null:setup_dungeon()
	var goal=Vector2i(roundi(p.x),roundi(p.y))
	var start=Vector2i(roundi(state.position.x),roundi(state.position.y))
	if not Dungeon.passable(state.dungeon,goal) or not Dungeon.passable(state.dungeon,start):
		tell("Ściana — wybierz korytarz.")
		return
	var route:Array=Motion.route(dungeon_nav,state.position,Vector2(goal),false)
	if route.is_empty():
		tell("Brak drogi.")
		return
	dungeon_path=route
	target=Vector2(dungeon_path.pop_front())

func move_dungeon(dt:float):
	if state.dungeon<0 or state.battle>=0 or not arena_anim.is_empty():return
	if dungeon_nav==null:setup_dungeon()
	var stick=controller.movement()
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):stick.y-=1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):stick.y+=1
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):stick.x-=1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):stick.x+=1
	if stick.length()>.3 and state.position.distance_to(target)<.09 and dungeon_path.is_empty():
		var v=Vector2(stick.x+stick.y,stick.y-stick.x)
		var step=Vector2(signf(v.x),0.0) if absf(v.x)>=absf(v.y) else Vector2(0.0,signf(v.y))
		var goal=state.position.round()+step
		if Dungeon.passable(state.dungeon,Vector2i(goal)):set_dungeon_target(goal)
	if state.position.distance_to(target)<.001 and not dungeon_path.is_empty():target=Vector2(dungeon_path.pop_front())
	var before=state.position
	state.position=Motion.step(dungeon_nav,state.position,target,dt*2.7)
	is_walking=before.distance_to(state.position)>.001
	if is_walking:
		var v=state.position-before
		if absf(v.x-v.y)>.005:hero_facing=signf(v.x-v.y)
	if pending_rune>=0 and state.position.distance_to(Dungeon.RUNES[pending_rune])<=1.05:
		var old:int=state.rune_progress[state.dungeon]
		if state.activate_rune(pending_rune):
			tell("Klucz runiczny gotowy!" if state.rune_progress[state.dungeon]==3 else "Runa aktywowana." if state.rune_progress[state.dungeon]>old else "Runy zgasły — złe następstwo.")
			save_game()
		pending_rune=-1
		dungeon_path.clear();target=state.position
	if pending_stair and state.position.distance_to(Dungeon.STAIR if state.dungeon<Frontier.REALMS else Vector2(3,3))<=1.05:
		pending_stair=false
		if state.change_floor():
			setup_dungeon();save_game();tell("Piętro lochu zmienione.")
			return
	for i in Dungeon.trap_ids(state.dungeon):
		if state.trigger_trap(i):
			tell("Pułapka! Drużyna traci %d HP."%Dungeon.TRAPS[i].damage)
			save_game()
	for i in Dungeon.chest_ids(state.dungeon):
		if state.open_chest(i):
			tell("Skrzynia • Łup: "+Loot.ITEMS[state.last_loot].name+" ("+Kit.label(state.last_roll)+")" if state.last_loot>=0 else "Skrzynia • pełny stos łupu")
			save_game()
	for i in Dungeon.enemy_ids(state.dungeon):
		if can_engage(dungeon_nav,Campaign.point(Dungeon.ENEMIES[i].pos),float(Dungeon.ENEMIES[i].radius)+.4) and state.begin_dungeon(i):
			dungeon_path.clear()
			pending_rune=-1;pending_stair=false
			target=state.position
			battle_timer=0
			break

func iso(p:Vector2)->Vector2:
	var rel=p-camera
	return CENTER+Vector2((rel.x-rel.y)*TILE.x,(rel.x+rel.y)*TILE.y)

func uniso(p:Vector2)->Vector2:
	var v=p-CENTER
	return camera+Vector2(v.x/TILE.x+v.y/TILE.y,v.y/TILE.y-v.x/TILE.x)*0.5

func poly(points:Array,c:Color):
	draw_colored_polygon(PackedVector2Array(points),c)

func shape(p:Vector2,r:Vector2,c:Color):
	poly([p+Vector2(0,-r.y),p+Vector2(r.x,0),p+Vector2(0,r.y),p+Vector2(-r.x,0)],c)

func box(r:Rect2,c:Color,edge:Color=Color("#9a8668"),radius:int=16):
	# Reuse immutable style resources. Cache is bounded and size-independent
	# except for the effective corner radius and shadow switch.
	var rad:int=mini(radius,floori(r.size.y*.40))
	var contrast:bool=display_prefs.values.high_contrast
	var key:Array=[c,edge,rad,r.size.y>=38,contrast]
	var panel:StyleBoxFlat=style_cache.get(key)
	if panel==null:
		panel=StyleBoxFlat.new()
		panel.bg_color=c.lerp(Color("#120f18" if contrast else "#201b25"),.75 if contrast else .55)
		panel.border_color=edge.lerp(Color("#fff0b0" if contrast else "#b39a75"),.55 if contrast else .32)
		panel.set_border_width_all(3 if contrast else 2)
		panel.set_corner_radius_all(rad)
		if r.size.y>=38:
			panel.shadow_size=4
			panel.shadow_color=Color(0,0,0,.28)
			panel.shadow_offset=Vector2(0,3)
		if style_cache.size()>=256:style_cache.clear()
		style_cache[key]=panel
	draw_style_box(panel,r)
	if r.size.x>=180 and r.size.y>=85:
		# Engraved inset lines and four beveled brass corner lozenges.
		var e=panel.border_color.darkened(.22)
		draw_line(r.position+Vector2(24,7),r.position+Vector2(r.size.x-24,7),e,1,true)
		draw_line(r.end-Vector2(24,7),Vector2(r.position.x+24,r.end.y-7),e,1,true)
		for point in [r.position+Vector2(13,13),Vector2(r.end.x-13,r.position.y+13),Vector2(r.position.x+13,r.end.y-13),r.end-Vector2(13,13)]:
			shape(point,Vector2(5,5),GOLD.darkened(.20))
			shape(point,Vector2(2,2),INK)

func heading(s:String,p:Vector2,size:int=24,c:Color=GOLD):
	draw_string(HEADING,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,display_prefs.text_color(c))

func heading_center(s:String,r:Rect2,size:int=20,c:Color=GOLD):
	var w:float=HEADING.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	heading(s,Vector2(r.position.x+(r.size.x-w)/2,r.position.y+(r.size.y+size*.7)/2),size,c)

func frame_arch(r:Rect2,c:Color,edge:Color):
	var panel=StyleBoxFlat.new()
	panel.bg_color=c
	panel.border_color=edge
	panel.set_border_width_all(3)
	panel.corner_radius_top_left=floori(r.size.x/2)
	panel.corner_radius_top_right=floori(r.size.x/2)
	panel.corner_radius_bottom_left=22
	panel.corner_radius_bottom_right=22
	draw_style_box(panel,r)
	shape(Vector2(r.get_center().x,r.position.y+8),Vector2(8,8),GOLD)
	shape(Vector2(r.get_center().x,r.position.y+8),Vector2(3,3),INK)

func medallion(p:Vector2,radius:float,selected:bool=false):
	draw_circle(p+Vector2(0,4),radius+4,Color(0,0,0,.4))
	draw_circle(p,radius+4,Color("#73604b") if not selected else Color("#bc9a56"))
	draw_circle(p,radius+2,Color("#352932"))
	draw_circle(p,radius,Color("#9c8060") if not selected else GOLD)
	draw_circle(p,radius-3,Color("#211c29"))
	draw_arc(p,radius-6,-PI,0,48,Color("#69523e"),1,true)
	for j in 4:
		var q=p+Vector2.from_angle(j*PI/2)*radius
		shape(q,Vector2(3,3),Color("#c4a779") if selected else Color("#846e57"))

func icon(id:int,p:Vector2,scale:float=1.0,tint:Color=Color.WHITE):
	# The 32px icons in this atlas are bottom-center anchored.
	art(ICON_ART,id,p+Vector2(0,16*scale),scale,1.0,tint)

func radial_button(id:String,p:Vector2,label:String,icon_i:int,active:bool=true,accent:bool=false):
	medallion(p,40,accent and active)
	icon(icon_i,p,1.18,Color.WHITE if active else Color("#777783"))
	heading_center(label,Rect2(p+Vector2(-70,44),Vector2(140,32)),17,PAPER if active else Color("#91898e"))
	if active:buttons.append({"id":id,"rect":Rect2(p-Vector2(67,47),Vector2(134,126))})

func txt(s:String,p:Vector2,size:int=20,c:Color=PAPER):
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,display_prefs.text_color(c))

func signed_stat(n:int)->String:
	return ("+" if n>0 else "")+str(n)

func wrapped(s:String,p:Vector2,width:int,size:int=18,c:Color=PAPER,line_height:int=26):
	var line:String=""
	for word in s.split(" "):
		var next:String=line+" "+word if not line.is_empty() else word
		if font.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width and not line.is_empty():
			txt(line,p,size,c)
			p.y+=line_height
			line=word
		else:line=next
	if not line.is_empty():txt(line,p,size,c)

func tale_pending(site:int)->bool:
	var i:int=Chronicle.at_site(site)
	return i>=0 and state.tale_unlocked(i) and state.tale_choices[i]<0

func centered(s:String,r:Rect2,size:int=20,c:Color=PAPER):
	var w:float=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	txt(s,Vector2(r.position.x+(r.size.x-w)/2,r.position.y+(r.size.y+size*0.7)/2),size,c)

func button(id:String,r:Rect2,label:String,active:bool=true,accent:bool=false):
	box(r,Color("#6c3437") if accent and active else Color("#373039") if active else Color("#252630"),GOLD if accent and active else Color("#9a8668") if active else Color("#4b4750"),mini(26,floori(r.size.y/2)))
	fitted(label,r,19,Color("#efe4cb") if active else Color("#9c98a0"))
	if active: buttons.append({"id":id,"rect":r})

func hpbar(p:Vector2,w:float,value:float,c:Color=Color("#8fd186")):
	var h:int=9 if display_prefs.values.high_contrast else 7
	draw_rect(Rect2(p,Vector2(w,h)),Color("#171a20"))
	draw_rect(Rect2(p,Vector2(w*clampf(value,0,1),h)),display_prefs.text_color(c))

var road_cells:Array=[{}, {}, {}, {}, {}, {}]

func add_road(nav:AStarGrid2D,r:int,a:Vector2,b:Vector2):
	var start:Vector2i=Vector2i(Frontier.nearest_walkable(a,r).round())
	var finish:Vector2i=Vector2i(Frontier.nearest_walkable(b,r).round())
	for cell in nav.get_id_path(start,finish):
		road_cells[r][cell]=true

func prepare_roads():
	for r in 4:
		var nav:AStarGrid2D=Frontier.grid(r,60)
		var route:Array=ROUTES[r]
		for j in range(route.size()-1):add_road(nav,r,route[j],route[j+1])
		var prev:Vector2=route[-1]
		for i in range(r*8,r*8+8):
			var group:Vector2=Campaign.point(Frontier.group(i).pos)
			add_road(nav,r,prev,group)
			add_road(nav,r,group,Campaign.point(Frontier.site(i).pos))
			add_road(nav,r,group,Campaign.point(Frontier.cache(i).pos))
			prev=group
		add_road(nav,r,prev,route[0])
		for i in range(r*4,r*4+4):
			var landmark:Vector2=Campaign.point(Campaign.DISCOVERIES[i].pos)
			var nearest:Vector2=route[0]
			for p in route:
				if p.distance_to(landmark)<nearest.distance_to(landmark):nearest=p
			add_road(nav,r,nearest,landmark)

func path_at(p:Vector2,r:int)->bool:
	if r<4 and p.x<60 and p.y<60:return road_cells[r].has(Vector2i(p.round()))
	# Sector roads are generated from local coordinates, not a pre-rendered giant map.
	var lane:int=19 if r==4 else 32 if r==5 else 25
	return absi(posmod(roundi(p.x),50)-lane)<=1 or absi(posmod(roundi(p.y),50)-lane)<=1

func terrain_kind(x:int,y:int,r:int)->int:
	var h:int=posmod(x*7919+y*6323+x*y*113,29)
	if x>=1 and y>=1 and x<N-1 and y<N-1 and not Frontier.passable(Vector2i(x,y),r):return 3
	if x<=0 or y<=0 or x>=N-1 or y>=N-1:return 2 if h%5==0 else 0
	if path_at(Vector2(x,y),r):return 1
	if (x>=18 and y>=14 and x<24 and y<24) or (x>=38 and y>=25 and h%4==0) or h%13==0:return 2
	return 0

func build_decorations():
	prepare_roads()
	chunk_cache.clear()
	chunk_realm=-1

func make_chunk(cx:int,cy:int,r:int)->Array:
	var props:Array=[]
	var middle:Vector2=Vector2(cx*Frontier.CHUNK+5,cy*Frontier.CHUNK+5)
	var reserved:Array=[Vector2(4,4),Campaign.NPC_POS,Vector2(3,2)]
	if r<Dungeon.MAPS.size():reserved.append(Campaign.point(Dungeon.MAPS[r].entry))
	if r==0:
		reserved.append_array([Vector2(3,2),Vector2(2,6),Vector2(6,2),Vector2(6,5),Vector2(3,8),Vector2(1.7,3.8),Vector2(4.5,1.6),Vector2(7.0,3.0)])
		for villager in Economy.VILLAGERS:reserved.append(Campaign.point(villager.pos))
		for building in Village.BUILDINGS:reserved.append(Campaign.point(building.pos))
		for job in Village.JOBS:reserved.append(Campaign.point(job.pos))
	for i in range(r*8,mini(r*8+8,Campaign.RESOURCES.size())):reserved.append(Campaign.point(Campaign.RESOURCES[i].pos))
	for i in range(r*4,mini(r*4+4,Campaign.ENEMIES.size())):
		reserved.append(Campaign.point(Campaign.ENEMIES[i].pos))
		reserved.append(Campaign.point(Campaign.DISCOVERIES[i].pos))
	for i in Frontier.near_ids(r,middle,12):
		reserved.append(Campaign.point(Frontier.site(i).pos))
		reserved.append(Campaign.point(Frontier.group(i).pos))
		reserved.append(Campaign.point(Frontier.cache(i).pos))
	for x in range(cx*Frontier.CHUNK,(cx+1)*Frontier.CHUNK):
		for y in range(cy*Frontier.CHUNK,(cy+1)*Frontier.CHUNK):
			var p=Vector2(x,y)
			var outside:bool=x<1 or y<1 or x>N-2 or y>N-2
			var kind:int=terrain_kind(x,y,r)
			if kind==3 or reserved.any(func(q):return p.distance_to(q)<2.05):continue
			var h:int=posmod(x*539+y*673+x*y*193+r*73,37)
			if outside and h<17:props.append({"p":p,"kind":"tree","i":h})
			elif kind!=1 and posmod(x,5)!=0 and posmod(y,5)!=0 and [-1,0,1].all(func(dx):return [-1,0,1].all(func(dy):return Frontier.passable(Vector2i(x+dx,y+dy),r))):
				if h<5 and p.distance_to(Vector2(4,4))>3.1:props.append({"p":p,"kind":"tree","i":h})
				elif h<10:props.append({"p":p,"kind":"decor","i":9 if h%2==0 else 10})
				elif h==13:props.append({"p":p,"kind":"decor","i":4 if r==2 else 8})
	return props

func local_decorations()->Array:
	var window=Vector4i(floori((camera.x-15)/Frontier.CHUNK),floori((camera.y-15)/Frontier.CHUNK),floori((camera.x+15)/Frontier.CHUNK),floori((camera.y+15)/Frontier.CHUNK))
	if chunk_realm!=state.region:
		chunk_realm=state.region
		chunk_cache.clear()
		decor_window=Vector4i(-999,-999,-999,-999)
	if window==decor_window and not chunk_cache.is_empty():return decor_list
	var current:Dictionary={}
	var result:Array=[]
	for cy in range(window.y,window.w+1):
		for cx in range(window.x,window.z+1):
			var key=Vector2i(cx,cy)
			var props:Array=chunk_cache.get(key,[])
			if not chunk_cache.has(key):props=make_chunk(cx,cy,state.region)
			current[key]=props
			result.append_array(props)
	chunk_cache=current
	decor_window=window
	decor_list=result
	return decor_list

func grass_cell(x:int,y:int):
	var p=iso(Vector2(x,y))
	if p.x<-65 or p.x>1345 or p.y<-90 or p.y>890:return
	var h:int=posmod(x*7919+y*6323+x*y*113,29)
	var kind:int=terrain_kind(x,y,state.region)
	var base:int=[0,1,2,0,2,1][state.region]
	var src=Rect2((h%4)*60,(base*4+kind)*30,60,30)
	var outside:bool=x<1 or y<1 or x>N-2 or y>N-2
	draw_texture_rect_region(MARSH_TERRAIN if state.region==3 else TERRAIN_ART,Rect2(p-Vector2(60,30),Vector2(120,60)),src,Color("#b7c1c6") if outside else Color("#ffc18b") if state.region==4 else Color("#a5a9e3") if state.region==5 else Color.WHITE)

func art(tex:Texture2D,id:int,p:Vector2,scale:float=1.5,flip:float=1.0,tint:Color=Color.WHITE):
	var src=Rect2((id%4)*CELL,floori(id/4.0)*CELL,CELL,CELL)
	# Atlas silhouettes are bottom-center anchored. Flip around that exact point.
	draw_set_transform(p.round(),0,Vector2(scale*flip,scale))
	draw_texture_rect_region(tex,Rect2(-CELL/2.0,-CELL,CELL,CELL),src,tint)
	draw_set_transform(Vector2.ZERO)

func shadow(p:Vector2,radius:float):
	draw_set_transform(p.round(),0,Vector2(1.0,0.37))
	draw_circle(Vector2.ZERO,radius,Color(0.05,0.08,0.09,0.33))
	draw_set_transform(Vector2.ZERO)

func ambient_color()->Color:
	return [Color("#f9e9d8"),Color("#d9e8fc"),Color("#f7d8cb"),Color("#c1d9ce"),Color("#e4a77b"),Color("#9a9ee9")][state.region]

func glow(p:Vector2,radius:float,color:Color):
	if display_prefs.values.reduced_motion:return
	var size=Vector2(radius*2,radius*0.88)
	draw_texture_rect(LIGHT_ART,Rect2(p-size/2,size),false,color)

func torch(p:Vector2):
	shadow(p,9)
	var q:Vector2=p.round()
	# Iron pole, brazier and flickering, pixel-aligned flame.
	draw_rect(Rect2(q+Vector2(-2,-30),Vector2(4,30)),Color("#342a29"))
	draw_rect(Rect2(q+Vector2(-1,-30),Vector2(1,28)),Color("#937052"))
	draw_rect(Rect2(q+Vector2(-6,-34),Vector2(12,5)),Color("#352a2a"))
	draw_rect(Rect2(q+Vector2(-4,-38),Vector2(8,7)),Color("#cb6b36"))
	var y:float=0.0 if display_prefs.values.reduced_motion else roundf(sin(clock*8+p.x)*2)
	draw_rect(Rect2(q+Vector2(-3,-43+y),Vector2(6,9-y)),Color("#f7af52"))
	draw_rect(Rect2(q+Vector2(-1,-45+y),Vector2(3,8-y)),Color("#ffdd90"))
	for k in range(0 if display_prefs.values.reduced_motion else 3):
		var life:float=fposmod(clock*0.75+k*0.31+p.x,1.0)
		var ember=q+Vector2(roundf(sin(life*7+k)*4),-43-roundf(life*18))
		draw_rect(Rect2(ember,Vector2(2,2)),Color(1.0,0.65,0.25,1.0-life))

func atmosphere(front:bool):
	if display_prefs.values.reduced_motion:
		if front:draw_texture_rect(VIGNETTE_ART,Rect2(0,0,1280,800),false)
		return
	# Fog remains translucent and behind UI, with region-specific tint.
	var fog:Color=[Color(0.65,0.78,0.82,0.62),Color(0.75,0.86,1.0,0.85),Color(0.88,0.55,0.48,0.42),Color(.52,.78,.70,.70),Color(.89,.59,.35,.55),Color(.48,.46,.91,.65)][state.region]
	if front:
		draw_texture_rect(MIST_ART,Rect2(-80+sin(clock*.18)*100,480,810,165),false,Color(fog,0.33))
		draw_texture_rect(MIST_ART,Rect2(490+cos(clock*.19)*90,350,760,140),false,Color(fog,0.28))
		draw_texture_rect(VIGNETTE_ART,Rect2(0,0,1280,800),false)
		# Drifting sparse snowflakes, embers or mist motes (not UI elements).
		for i in range(36):
			var x:float=fposmod(i*193.0+clock*(8 if state.region==1 else 4)+sin(i*4.0+clock*.45)*11,1280)
			var y:float=fposmod(i*97.0+clock*(12 if state.region==1 else -9),800)
			var c:Color=Color(.73,.85,.96,.46) if state.region==1 else Color(1.0,.48,.19,.43) if state.region==2 else Color(.70,.77,.71,.18)
			draw_rect(Rect2(Vector2(roundf(x),roundf(y)),Vector2(2,2)),c)
	else:
		draw_texture_rect(MIST_ART,Rect2(-210+sin(clock*.12)*100,120,1100,210),false,fog)
		draw_texture_rect(MIST_ART,Rect2(480+cos(clock*.16)*160,240,900,165),false,Color(fog,0.48))

func add_label(value:String,r:Rect2,bg:Color,edge:Color,size:int=13,avoid_actors:bool=false):
	world_labels.append({"value":value,"rect":r,"bg":bg,"edge":edge,"size":size,"avoid_actors":avoid_actors})

func draw_world_labels():
	# Labels are a separate final world pass: foreground roofs never obscure text.
	var placed:Array=[]
	for label in world_labels:
		var r:Rect2=label.rect
		if label.avoid_actors and actor_bounds.any(func(other):return other.intersects(r)):continue
		for attempt in range(3):
			if not placed.any(func(other):return other.intersects(r)):break
			r.position.y+=r.size.y+2
		if placed.any(func(other):return other.intersects(r)):continue
		if r.position.y<92 or r.end.y>650:continue
		placed.append(r)
		box(r,label.bg,label.edge,4)
		fitted(label.value,r,label.size)

func tree(p:Vector2,k:int=0):
	if state.region==4:
		shadow(p,28)
		# Angular, wind-bent thorn grove. The collision cell is the trunk.
		var q:Vector2=p.round()
		for branch in [-1,1]:
			var x:float=float(branch)
			poly([q+Vector2(-5*x,0),q+Vector2(7*x,-32),q+Vector2(35*x,-64),q+Vector2(17*x,-35),q+Vector2(9*x,0)],Color("#634031"))
			poly([q+Vector2(13*x,-28),q+Vector2(34*x,-46),q+Vector2(23*x,-50)],Color("#aa7750"))
		poly([q+Vector2(-8,0),q+Vector2(-11,-60),q+Vector2(2,-92),q+Vector2(9,-54),q+Vector2(6,0)],Color("#81553e"))
		draw_line(q+Vector2(-3,-8),q+Vector2(-3,-62),Color("#c28b56"),3)
		return
	if state.region==5:
		shadow(p,28)
		glow(p,64,Color(.42,.36,.95,.32))
		for pair in [[-16,50],[8,82],[25,32]]:
			var q:Vector2=p+Vector2(pair[0],0);var h:float=float(pair[1])
			poly([q+Vector2(-12,0),q+Vector2(-15,-h*.7),q+Vector2(0,-h),q+Vector2(14,-h*.64),q+Vector2(10,0)],Color("#38365c"))
			poly([q+Vector2(0,-h),q+Vector2(14,-h*.64),q+Vector2(10,0),q+Vector2(-3,-6)],Color("#8669c5"))
			draw_line(q+Vector2(0,-h),q+Vector2(-3,-6),Color("#bc9df3"),2)
		return
	shadow(p,28)
	art(MARSH if state.region==3 else OBJECT_ART,9 if state.region==3 else 8 if state.region==4 else 7 if state.region==5 else 6+state.region,p,1.52,1.0,ambient_color())

func rock(p:Vector2):
	shadow(p,19)
	art(MARSH if state.region==3 else OBJECT_ART,10 if state.region in [1,3] else 9,p,1.45,1.0,ambient_color())

func house(p:Vector2,i:int):
	var scale_f:float=1.65+0.07*float(state.building_levels[i]-1)
	shadow(p,44 if i==0 else 34)
	art(OBJECT_ART,i,p,scale_f,1.0,ambient_color())
	var r=Rect2(p+Vector2(-58,15),Vector2(116,28))
	add_label(str(Campaign.BUILDINGS[i].name)+" "+str(state.building_levels[i]),r,Color("#25232b"),Color("#b09a6b"),13,true)

func follower_position(offset:Vector2)->Vector2:
	# Followers narrow the formation at doors, bridges and solid props rather
	# than drawing on the other side of a wall. The leader controls movement.
	var nav:AStarGrid2D=dungeon_nav if state.dungeon>=0 else world_nav
	if nav==null or (state.dungeon<0 and nav_realm!=state.region):return state.position
	for scale_f in [1.0,.65,.35,.15]:
		var candidate:Vector2=state.position+offset*scale_f
		if Motion.segment_clear(nav,state.position,candidate):return candidate
	return state.position

func unit(p:Vector2,i:int,bob:float=0.0,enemy:bool=false,multiplier:float=1.0,flip:float=1.0):
	var scale_f:float=1.55*multiplier
	var pos:Vector2=p+Vector2(0,roundf(bob))
	shadow(p,22*multiplier if not enemy else 28*multiplier)
	var tint:Color=Color("#c1bec7") if enemy else ambient_color() if multiplier==1.0 else Color.WHITE
	art(MARSH if enemy and i>=12 else ENEMY_ART if enemy else HERO_ART,i-12 if enemy and i>=12 else i,pos,scale_f,flip,tint)

func npc_art(p:Vector2,r:int):
	shadow(p,18)
	art(MARSH if r==3 else HERO_ART,8 if r==3 else 10 if r==0 else 11 if r==1 else 2,p,1.6,1.0,ambient_color() if r!=2 else Color("#c9b9ee"))

func effect(p:Vector2,enemy_id:int):
	# A brief pixelated impact star, slash and orange/blue magical motes.
	var f:float=clampf(flash/0.42,0,1)
	var c:Color=Color("#bfe9ff") if state.region==1 else Color("#ffd487")
	if not state.last_casts.is_empty():c=Color(Skills.SKILLS[state.last_casts[-1]].color)
	var h:float=float(DUN_HEIGHTS[Dungeon.art_index(Dungeon.from_battle(enemy_id))] if Dungeon.is_battle(enemy_id) else ENEMY_HEIGHTS[clampi(enemy_id,0,ENEMY_HEIGHTS.size()-1)])
	var q:Vector2=p+Vector2(0,-h*0.75)
	for j in range(8):
		var angle:float=j*TAU/8.0
		var distance:float=9+(1-f)*37
		var point:Vector2=(q+Vector2(cos(angle),sin(angle))*distance).round()
		draw_rect(Rect2(point-Vector2(2,2),Vector2(4,4)),Color(c,f))
		draw_rect(Rect2(point+Vector2(2,-4),Vector2(2,2)),Color(c,f*.85))
	for j in range(7):
		var point:Vector2=(q+Vector2(j*6-18,roundf(-j*2+10))).round()
		draw_rect(Rect2(point,Vector2(7,4)),Color(Color("#fff2c4"),f))
	centered("−"+str(state.last_damage),Rect2(q+Vector2(-55,-35-(1-f)*42),Vector2(110,25)),23,c)
	for j in state.last_casts.size():
		var skill:Dictionary=Skills.SKILLS[state.last_casts[j]]
		var origin:Vector2=iso(state.position)+Vector2((j-2)*16,-65)
		var travel:Vector2=origin.lerp(q,1-f)
		var tint=Color(skill.color)
		draw_line(travel.lerp(origin,.25),travel,tint,3,true)
		draw_circle(travel,5,tint)
		draw_arc(q,23+(1-f)*22,0,TAU,32,Color(tint,f*.7),2,true)

func guide_task(i:int):
	if state.dungeon>=0 or state.battle>=0:return
	var t:Dictionary=state.task_target(i)
	if t.done:return
	state.task_pin(i)
	guide_target(t)

func guide_target(t:Dictionary):
	if state.dungeon>=0 or state.battle>=0 or t.done:return
	if t.region!=state.region:
		if not state.travel(t.region):return
		center_camera()
	approaching_frontier=-1
	approaching_npc=false;approaching_discovery=-1;approaching_gate=-1;approaching_villager=-1
	modal=""
	target=t.pos
	if t.kind=="npc":approaching_npc=true
	elif t.kind=="poi":approaching_discovery=t.id
	elif t.kind=="frontier_site":approaching_frontier=t.id
	elif t.kind=="gate":approaching_gate=t.id
	save_game()

func draw_task_marker():
	if state.dungeon>=0 or state.battle>=0:return
	var t:Dictionary=state.active_target()
	if t.done or t.region!=state.region:return
	var p:Vector2=iso(t.pos)
	var clamped:Vector2=p.clamp(Vector2(387,145),Vector2(1080,620))
	var is_far:bool=clamped.distance_to(p)>5
	draw_arc(clamped,20,0,TAU,32,Color("#eddb91"),3,true)
	draw_circle(clamped,5,Color("#eddb91"))
	if is_far:
		var v:Vector2=(p-clamped).normalized()
		poly([clamped+v*22,clamped-v*6+v.orthogonal()*9,clamped-v*6-v.orthogonal()*9],GOLD)

func arena_card_origin(j:int)->Vector2:
	if state.initiative_mode:
		return Vector2(410 if j in [0,3] else 110,200 if j in [0,1] else 368)
	return Vector2(45+(j%3)*214,200+floori(j/3.0)*168)

func arena_hero_pos(hero:int)->Vector2:
	return arena_card_origin(state.party.find(hero))+Vector2(45,59)

func arena_foe_pos(target:int,count:int)->Vector2:
	if count<=0:return Vector2(982,321)
	if count>=4:
		return Vector2(731+target%2*256.5+57,125+floori(target/2.0)*140+72)
	var w:float=513.0/count-7
	return Vector2(731+target*(513.0/count)+w/2,242)

func role_for_foe(f:Dictionary)->String:
	return f.get("role",{"guard":"defender","heal":"support","control":"controller","assassin":"assassin","flank":"assassin","buff":"support","hex":"controller"}.get(f.get("pattern",""),"brute"))

func role_name(role:String)->String:
	return {"controller":"Kontroler","support":"Wsparcie","defender":"Obrońca","assassin":"Zabójca","brute":"Szturm","boss":"Boss"}.get(role,"Wróg")

func role_color(role:String)->Color:
	return Color({"controller":"b8a5f2","support":"a3efbf","defender":"f4d18c","assassin":"f6a0ad","brute":"d8c6ae","boss":"ef976c"}.get(role,"d8c6ae"))

func draw_role_foe(f:Dictionary,p:Vector2,scale_factor:float,flip:float=-1.0):
	var role:String=role_for_foe(f)
	var index:int=["controller","support","defender","assassin"].find(role)
	if index<0:
		unit(p,int(f.art),0,true,scale_factor,flip)
		return
	shadow(p,28*scale_factor)
	var r:int=int(arena_anim.get("realm",state.region)) if not arena_anim.is_empty() else int(state.group_data().get("realm",state.region)) if state.endgame_active() else state.region
	var tint:Color=Color.WHITE if r<4 else Color("#edd2c2") if r==4 else Color("#bac0ed")
	art(ROLE_ART,index+(4 if r>=3 else 0),p,1.55*scale_factor,flip,tint)

func effect_text(effects:Dictionary,limit:int=3)->String:
	var short={"guard":"Blok","chill":"Mróz","mark":"Znak","burn":"Żar","bleed":"Krew","poison":"Trucizna","vulnerable":"Podatn.","shield":"Tarcza","slow":"Wolny","renew":"Odnowa","rally":"Hymn","fortify":"Fort.","ward":"Osłona","enrage":"Furia","focus":"Skup."}
	var out:Array=[]
	for key in effects:
		var value=effects[key]
		var rounds:int=int(value[0]) if value is Array and not value.is_empty() else int(value.get("duration",value.get("rounds",1))) if value is Dictionary else int(value) if typeof(value) in [TYPE_INT,TYPE_FLOAT,TYPE_BOOL] else 1
		if rounds<=0:continue
		out.append(str(short.get(key,key))+" "+str(rounds))
	if out.size()>limit:return " · ".join(out.slice(0,limit))+" +"+str(out.size()-limit)
	return " · ".join(out)

func fitted(s:String,r:Rect2,size:int=18,c:Color=PAPER):
	size=clampi(display_prefs.label_size(size),10,maxi(10,int(r.size.y*.71)))
	var key:Array=[s,int(r.size.x),size]
	var value:Array=text_fit_cache.get(key,[])
	if value.is_empty():
		var label:String=s
		while size>10 and font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>r.size.x-6:size-=1
		if font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>r.size.x-6:
			while not label.is_empty() and font.get_string_size(label+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>r.size.x-6:label=label.left(-1)
			label+="…"
		value=[label,size]
		if text_fit_cache.size()>=512:text_fit_cache.clear()
		text_fit_cache[key]=value
	centered(value[0],r,value[1],c)

func arena_value(before:int,mid:int,after:int)->int:
	if arena_anim.is_empty():return after
	var t:float=arena_time+(.45 if arena_anim.get("enemy_only",false) else 0.0)
	if t<.36:return roundi(lerpf(before,mid,FX.smoothstep01((t-.24)/.12)))
	if t<.84:return mid
	return roundi(lerpf(mid,after,FX.smoothstep01((t-.84)/.18)))

func shown_hero_hp(i:int)->int:
	if arena_anim.is_empty():return state.hp[i]
	return arena_value(arena_anim.before_hp[i],arena_anim.action_hp[i],arena_anim.after_hp[i])

func shown_foe_hp(i:int)->int:
	if arena_anim.is_empty():return int(state.foe_hp[i]) if state.frontier_active() else state.enemy_hp
	return arena_value(arena_anim.before_foes[i],arena_anim.action_foes[i],arena_anim.after_foes[i])

func draw_actor_fx(group:bool,count:int):
	if arena_anim.is_empty():return
	var a:Dictionary=arena_anim
	if display_prefs.values.reduced_motion:
		if a.kind==3 and not a.get("enemy_only",false):
			centered("BLOK",Rect2(arena_hero_pos(a.actor)+Vector2(-58,-62),Vector2(116,28)),22,GOLD)
		elif not a.get("enemy_only",false) and int(a.damage)>0:
			centered("−"+str(a.damage),Rect2(arena_foe_pos(a.target,count if group else 0)+Vector2(-48,-65),Vector2(96,28)),20,GOLD)
		for hero in a.counter_damage:
			centered("−"+str(a.counter_damage[hero]),Rect2(arena_hero_pos(int(hero))+Vector2(-40,-43),Vector2(80,28)),19,Color("#ffad94"))
		return
	var origin:Vector2=arena_hero_pos(a.actor)
	var aim:Vector2=arena_foe_pos(a.target,count if group else 0)
	var style:String=a.style
	var color:Color=FX.color_for(style)
	var t:float=arena_time+(.45 if a.get("enemy_only",false) else 0.0)
	if a.kind==3 and not a.get("enemy_only",false):
		FX.aura(self,origin,"shield",clampf(t/.7,0,1))
		if t>=.16 and t<.65:
			centered("BLOK",Rect2(origin+Vector2(-58,-62),Vector2(116,28)),22,Color("#ffe0a2"))
	elif not a.get("enemy_only",false):
		if t<.24:
			FX.glow(self,origin,22,color,FX.smoothstep01(t/.24))
			FX.aura(self,origin,style,clampf(t/.24,0,1))
		if t>=.10 and t<.39:
			var progress:float=clampf((t-.10)/.29,0,1)
			if FX.melee(style):
				FX.slash(self,origin+Vector2(23,0),color,progress,a.kind!=0)
				FX.projectile(self,origin+Vector2(25,0),aim,style,progress)
			else:
				FX.projectile(self,origin,aim,style,progress)
		if t>=.36 and t<.72:
			var impact:float=(t-.36)/.36
			if FX.melee(style):FX.slash(self,aim,color,impact,a.kind!=0)
			else:FX.burst(self,aim,color,impact,53 if a.kind!=0 else 34)
			centered("−"+str(a.damage)+(" KRYT!" if a.critical else ""),Rect2(aim+Vector2(-88,-70-impact*37),Vector2(176,42)),25,color)
			for hero in state.party:
				var gain:int=int(a.action_hp[hero])-int(a.before_hp[hero])
				if gain>0:
					var hp_pos:Vector2=arena_hero_pos(hero)
					FX.aura(self,hp_pos,"heal",impact)
					centered("+"+str(gain),Rect2(hp_pos+Vector2(-40,-45-impact*20),Vector2(80,30)),18,Color("#a3efbf"))
			if style in ["shield","hymn","root"]:
				for hero in state.party:
					if a.before_hp[hero]>0:FX.aura(self,arena_hero_pos(hero),style,impact)
	if not a.counter:return
	var enemy_origin:Vector2=arena_foe_pos(maxi(0,a.counter_foe),count if group else 0)
	var counter_style:String=a.counter_pattern
	var energy:Color=FX.color_for(counter_style)
	if t>=.58 and t<.83:
		FX.glow(self,enemy_origin,36,energy,FX.smoothstep01((t-.58)/.25))
		FX.aura(self,enemy_origin,counter_style,(t-.58)/.25)
	if t>=.82 and t<1.10:
		var progress:float=clampf((t-.82)/.28,0,1)
		var targets:Array=[]
		for hero in a.counter_damage:targets.append(arena_hero_pos(int(hero)))
		if not targets.is_empty():
			if targets.size()>1 or counter_style in ["cleave","blizzard","inferno","tide"]:
				FX.shockwave(self,enemy_origin,targets,counter_style,progress)
			else:
				FX.projectile(self,enemy_origin,targets[0],counter_style,progress)
		elif a.counter_healed>=0:
			FX.aura(self,arena_foe_pos(a.counter_healed,count),"heal",progress)
		elif counter_style=="fortify":
			FX.aura(self,enemy_origin,"shield",progress)
		elif counter_style=="hymn":
			for j in count:
				if j!=a.counter_foe and a.after_foes[j]>0:FX.aura(self,arena_foe_pos(j,count),"hymn",progress)
	if t>=1.04 and t<1.30:
		var p:float=(t-1.04)/.26
		for hero in a.counter_damage:
			var target:Vector2=arena_hero_pos(int(hero))
			FX.burst(self,target,energy,p,38)
			centered("−"+str(a.counter_damage[hero]),Rect2(target+Vector2(-44,-42-p*17),Vector2(88,28)),19,Color("#ffad94"))

func draw_arena():
	var animating:bool=not arena_anim.is_empty()
	var visual_time:float=arena_time+(.45 if arena_anim.get("enemy_only",false) else 0.0)
	var display_battle:int=int(arena_anim.battle) if animating else state.battle
	var group:bool=bool(arena_anim.group) if animating else state.frontier_active()
	var e:Dictionary=arena_anim.enemy if animating else state.enemy_data(state.battle)
	var chosen_target:int=int(arena_anim.target) if animating else state.foe_target
	var display_hp:int=shown_foe_hp(chosen_target if group else 0)
	var can_input:bool=not animating and not state.auto_battle and state.battle>=0
	var arena_realm:int=int(arena_anim.get("realm",state.region)) if animating else int(state.group_data().get("realm",state.region)) if group else state.region
	var biome:Color=[Color("#34483c"),Color("#3a4659"),Color("#503033"),Color("#254c4b"),Color("#634731"),Color("#30345c")][arena_realm] if state.dungeon<0 else Color("#443a47")
	draw_rect(Rect2(0,0,1280,800),Color("#15151f"))
	for row in 14:
		for col in 18:
			var x:float=col*76-28+(row%2)*38
			var y:float=204+row*34
			draw_rect(Rect2(x,y,74,32),biome.darkened(.13+float((col*17+row*7)%7)*.035))
	for k in 9:
		var px:float=32+k*153
		draw_rect(Rect2(px,103,23,184),biome.darkened(.45))
		draw_rect(Rect2(px-7,112,37,14),biome.lightened(.13))
		draw_rect(Rect2(px-5,272,33,13),biome.lightened(.08))
	for px in [50,690,1214]:
		torch(Vector2(px,265))
	draw_rect(Rect2(0,0,1280,106),Color("#211b27"))
	draw_line(Vector2(24,105),Vector2(1256,105),GOLD,2,true)
	heading("Walka turowa",Vector2(32,38),29,GOLD)
	txt(Tactics.DIFFICULTIES[state.combat_difficulty()].name+(" • NG+"+str(state.ng_plus_tier) if state.ng_plus_tier>0 else "")+" • Runda "+str(state.turn+1),Vector2(34,75),19)
	button("battle_auto",Rect2(310,23,200,57),"AUTO: WŁ." if state.auto_battle else "AUTO: WYŁ.",state.battle>=0,true)
	button("battle_speed",Rect2(525,23,165,57),"Tempo ×2" if state.battle_fast else "Tempo ×1",state.battle>=0)
	fitted((arena_anim.group_name if animating else state.group_data().name) if group else e.name,Rect2(710,12,545,45),24,GOLD)
	var current_phase:int=int(arena_anim.get("boss_phase",0)) if animating else state.foe_phase(chosen_target if group else 0)
	var phase_text:String=" • FAZA "+str(current_phase)+"/3" if current_phase>0 else ""
	fitted((e.name+" • " if group else "")+"%d / %d HP"%[display_hp,e.hp]+phase_text,Rect2(730,57,515,30),18,GOLD if current_phase>0 else PAPER)
	hpbar(Vector2(731,91),510,float(display_hp)/e.hp,Color("#de736e"))
	box(Rect2(27,128,672,420),Color("#1d1b25e8"),GOLD,22)
	var current:int=state.current_unit()
	var heading_text:String="Taktyczne AUTO" if state.auto_battle else "Wybierz bohatera"
	if state.initiative_mode:
		heading_text="Tura: "+(state.unit_name(current) if current>=0 and state.battle>=0 else "starcie zakończone")
	heading(heading_text,Vector2(48,160),20,GOLD)
	if state.initiative_mode and state.battle>=0:
		var upcoming:Array=[]
		for j in range(state.initiative_index,mini(state.initiative_index+6,state.initiative_order.size())):
			var id:int=state.initiative_order[j]
			if state.unit_alive(id):upcoming.append((Campaign.HEROES[id].name if id<state.ENEMY_UNIT_OFFSET else "Wróg "+str(id-state.ENEMY_UNIT_OFFSET+1))+" "+str(state.unit_speed(id)))
		var unseen:int=maxi(0,state.initiative_order.size()-state.initiative_index-6)
		fitted("SPD: "+" → ".join(upcoming)+(" +%d"%unseen if unseen>0 else ""),Rect2(45,161,638,31),13)
	else:txt("Front przyjmuje ciosy • wybierz zdolność i cel",Vector2(48,184),14)
	for j in state.party.size():
		var i:int=state.party[j]
		var card:Vector2=arena_card_origin(j)
		var x:float=card.x
		var y:float=card.y
		var active:bool=state.can_act(i)
		var picked:bool=i==(int(arena_anim.actor) if animating else selected_fighter)
		var display_hero_hp:int=shown_hero_hp(i)
		box(Rect2(x,y,204,158),Color("#503a3c") if picked else Color("#2d2934"),GOLD if picked else Color("#58605f") if active else Color("#514650"),16)
		medallion(Vector2(x+45,y+59),34,picked)
		var recoil:float=0
		if animating and arena_anim.counter_damage.has(i) and arena_time+(.45 if arena_anim.get("enemy_only",false) else 0.0)>=1.04:recoil=sin((arena_time-1.04)*24)*5
		var lunge:float=sin(clampf((visual_time-.10)/.29,0,1)*PI)*18 if animating and picked and FX.melee(arena_anim.style) else 0.0
		unit(Vector2(x+45+(0.0 if display_prefs.values.reduced_motion else recoil+lunge),y+91),i,0,false,.76,1.0)
		txt(Campaign.HEROES[i].name,Vector2(x+86,y+30),18,GOLD if active else Color("#9c98a0"))
		txt(("FRONT" if state.front_rank(i) else "TYŁ")+" • ATK "+str(state.attack(i)),Vector2(x+78,y+54),13)
		txt("OBR "+str(state.defense(i))+"  SPD "+str(state.hero_speed(i)),Vector2(x+79,y+76),12)
		hpbar(Vector2(x+12,y+108),180,float(display_hero_hp)/state.max_hp(i))
		centered("%d / %d HP"%[display_hero_hp,state.max_hp(i)],Rect2(x+10,y+116,184,22),13)
		var hero_status:String=effect_text(state.hero_effects(i),2) if state.battle>=0 and state.initiative_mode else ""
		fitted("Poległ" if display_hero_hp<=0 else hero_status if not hero_status.is_empty() else "ATAKUJE" if animating and picked else "Odpoczywa" if not active else "WYBRANY" if picked else "Gotowy",Rect2(x+10,y+134,184,21),13,GOLD if active else Color("#b09da9"))
		if active and can_input:buttons.append({"id":"fighter:"+str(i),"rect":Rect2(x,y,204,158)})
	var enemy_pos:Vector2=Vector2(982,396)
	var foe_count:int=arena_anim.foes.size() if animating and group else state.foe_hp.size() if group else 0
	if group:
		var count:int=foe_count
		for n in count:
			var f:Dictionary=arena_anim.foes[n] if animating else state.group_foe(n)
			var compact:bool=count>=4
			var x:float=731+(n%2 if compact else n)*(256.5 if compact else 513.0/count)
			var y:float=125+floori(n/2.0)*140 if compact else 125.0
			var w:float=249.5 if compact else 513.0/count-7
			var h:float=134.0 if compact else 278.0
			var shown:int=shown_foe_hp(n)
			var alive:bool=shown>0
			var selected:bool=n==chosen_target and alive
			var role:String=role_for_foe(f)
			var role_label:String=role_name(role)
			box(Rect2(x,y,w,h),Color("#503334") if selected else Color("#29252f"),GOLD if selected else role_color(role).darkened(.35),16)
			var center_p:Vector2=Vector2(x+57,y+110) if compact else Vector2(x+w/2,305)
			var recoil:float=0.0
			if animating and n==chosen_target and arena_time>=.36 and arena_time<.62:recoil=sin((arena_time-.36)*20)*8
			if animating and n==arena_anim.counter_foe and visual_time>=.58 and visual_time<1.10:recoil-=sin((visual_time-.58)/.52*PI)*23
			draw_role_foe(f,center_p+Vector2(0.0 if display_prefs.values.reduced_motion else recoil,0),.74 if compact else 1.10,-1.0)
			if not alive:draw_rect(Rect2(x,y,w,h),Color(0,0,0,.62))
			var speed:String=" / SPD "+str(state.foe_speed(n)) if state.initiative_mode and state.battle>=0 and alive else ""
			var title:String=str(n+1)+" • "+("CEL" if selected else "ŻYJE" if alive else "POKONANY")+speed
			var summary:String=effect_text(state.foe_effect_summary(n),2) if state.battle>=0 and alive and state.initiative_mode else ""
			var phase:int=state.foe_phase(n) if state.battle>=0 and alive and state.initiative_mode else 0
			if phase>0:role_label+=" • Faza "+str(phase)
			var protection:String="STRAŻ" if state.battle>=0 and state.enemy_guard(n) else "ZA STRAŻĄ" if state.battle>=0 and state.has_enemy_guard() else ""
			if compact:
				fitted(title,Rect2(x+2,y+2,w-4,23),12,GOLD)
				fitted(role_label,Rect2(x+105,y+25,w-110,24),13,role_color(role))
				fitted(f.name,Rect2(x+102,y+49,w-110,22),13,PAPER)
				fitted(summary if not summary.is_empty() else protection,Rect2(x+102,y+72,w-110,21),11)
				hpbar(Vector2(x+107,y+97),w-118,float(shown)/f.hp,Color("#de736e"))
				fitted("%d/%d HP"%[shown,f.hp],Rect2(x+102,y+106,w-110,23),13)
			else:
				fitted(title,Rect2(x+2,130,w-4,28),12,GOLD)
				fitted(role_label,Rect2(x+3,159,w-6,23),13,role_color(role))
				fitted(summary if not summary.is_empty() else protection,Rect2(x+3,183,w-6,19),11)
				wrapped(f.name,Vector2(x+8,327),int(w-16),13)
				hpbar(Vector2(x+9,363),w-18,float(shown)/f.hp,Color("#de736e"))
				fitted("%d/%d HP"%[shown,f.hp],Rect2(x+2,373,w-4,25),14)
			if alive and can_input:buttons.append({"id":"foe:"+str(n),"rect":Rect2(x,y,w,h)})
			if n==chosen_target:enemy_pos=center_p+Vector2(0,25)

	else:
		shadow(enemy_pos,100)
		if not animating and state.battle>=0:
			var role:String=state.foe_role(0)
			fitted(role_name(role)+(" • faza "+str(current_phase) if current_phase>0 else ""),Rect2(752,113,480,32),18,role_color(role))
		var bob:float=0.0 if display_prefs.values.reduced_motion else roundf(sin(clock*2)*4)
		var recoil:float=0
		if animating and arena_time>=.36 and arena_time<.62:recoil=sin((arena_time-.36)*20)*14
		if animating and arena_anim.counter and visual_time>=.58 and visual_time<1.10:recoil-=sin((visual_time-.58)/.52*PI)*18
		var art_pos:Vector2=enemy_pos+Vector2(0.0 if display_prefs.values.reduced_motion else recoil,0)
		if current_phase>0 and not display_prefs.values.reduced_motion:
			FX.glow(self,art_pos-Vector2(0,50),95,Color("#f1a86c") if current_phase==1 else Color("#f07776") if current_phase==2 else Color("#cd82ff"),.55+.18*sin(clock*4))
			for j in current_phase:draw_arc(art_pos-Vector2(0,49),70+j*16,-PI,0,32,Color("#dca276"),2,true)
		if Dungeon.is_battle(display_battle):
			art(DUN_ENEMY_ART,Dungeon.art_index(Dungeon.from_battle(display_battle)),art_pos+Vector2(0,bob),3.7,-1.0)
		else:
			unit(art_pos,display_battle,bob,true,2.4,-1.0)
	var label:String=arena_anim.intent if animating else state.enemy_intent()
	var detail:String=""
	var next_enemy_waiting:bool=true
	if not animating and state.battle>=0 and state.initiative_mode:
		var upcoming_foe:int=-1
		for turn_id in range(state.initiative_index,state.initiative_order.size()):
			var unit_id:int=state.initiative_order[turn_id]
			if unit_id>=state.ENEMY_UNIT_OFFSET and state.unit_alive(unit_id):
				upcoming_foe=unit_id-state.ENEMY_UNIT_OFFSET;break
		next_enemy_waiting=upcoming_foe>=0
		if not next_enemy_waiting:
			label="Przed następną rundą statusy i inicjatywa zostaną przeliczone."
		else:
			var plan:Dictionary=state.foe_intent(upcoming_foe)
			if not plan.is_empty():
				label=str(plan.label)
				if int(plan.get("target",-1))>=0:label+=" • cel: "+Campaign.HEROES[int(plan.target)].name
				elif plan.kind=="area":label+=" • cała drużyna"
				elif plan.kind=="heal" and int(plan.ally_target)>=0 and group:label+=" • wróg "+str(int(plan.ally_target)+1)
				detail=str(plan.detail)
	box(Rect2(725,414,527,134),Color("#382a34f2"),Color("#b47e71"),19)
	var phase_label:String="Atak wroga!" if animating and arena_anim.get("enemy_only",false) else "Kontratak!" if animating and arena_anim.counter and arena_time>=.58 else "Akcja bohatera" if animating else ("Tura przeciwnika" if state.enemy_due() else "Nadchodząca akcja wroga" if next_enemy_waiting else "Ostatnie tury rundy") if state.initiative_mode else "Wróg odpowie za %d akcji"%maxi(1,state.action_budget-state.actions_in_round)
	centered(phase_label,Rect2(740,423,497,34),20,GOLD)
	if detail.is_empty():wrapped(label,Vector2(742,475),492,16,PAPER,21)
	else:
		fitted(label,Rect2(740,458,497,30),18,GOLD)
		wrapped(detail,Vector2(742,500),492,14,PAPER,18)
	var statuses_text:String=effect_text(state.statuses,4)
	if not statuses_text.is_empty() and detail.length()<95:fitted(statuses_text,Rect2(740,524,497,22),13)

	draw_actor_fx(group,foe_count)
	box(Rect2(20,564,1240,216),Color("#231e29"),GOLD,22)
	fitted(arena_anim.label if animating else state.result,Rect2(34,570,1212,34),18,PAPER)
	var i:int=int(arena_anim.actor) if animating else selected_fighter
	if i>=0:
		heading(Campaign.HEROES[i].name,Vector2(40,634),22,GOLD)
		var spec:String=state.specialization(i)
		if not spec.is_empty():txt(spec,Vector2(238,634),15,GOLD)
		var special:Dictionary=state.weapon_skill(i)
		var ready:bool=can_input and state.can_act(i)
		if state.initiative_mode:button("battle_guard",Rect2(1038,606,202,36),"Blok • obrona",ready and state.can_use_action(i,3),true)
		button("battle_basic",Rect2(38,646,384,74),"Atak podstawowy",ready and state.can_use_action(i,0),true)
		button("battle_class",Rect2(448,646,384,74),Skills.SKILLS[i].name+(" • "+str(state.cooldowns[i])+" akcji" if state.cooldowns[i]>0 else " • GOTOWA"),ready and state.can_use_action(i,1),true)
		button("battle_weapon",Rect2(858,646,384,74),"Brak specjalnej broni" if special.is_empty() else special.name+(" • "+str(state.weapon_cooldowns[i])+" akcji" if state.weapon_cooldowns[i]>0 else " • GOTOWA"),ready and state.can_use_action(i,2),true)
		wrapped(("Wróg osłonięty: wybierz obrońcę lub atak dystansowy." if not state.can_reach(i,0,state.foe_target) else "Dystans • tył +5%" if state.ranged_action(i,0) else "Wręcz • front +8%, tył −15%") if state.initiative_mode else "Podstawowy cios. Ładuje zdolności.",Vector2(49,743),360,14)
		wrapped(Skills.SKILLS[i].desc,Vector2(461,743),360,14)
		wrapped("Załóż rzadką broń poza walką." if special.is_empty() else special.desc,Vector2(871,743),360,14)
	fitted("AUTO przewiduje legalne tury i zagrożenia." if state.auto_battle else "Blok: −45% następnego ciosu i osłona przed klątwą." if state.initiative_mode else "Po każdej akcji zmienia się aktywny bohater.",Rect2(380,601,650,37),14,Color("#b0a7b3"))

func perform_battle_action(kind:int):
	if not arena_anim.is_empty() or not state.can_use_action(selected_fighter,kind):return
	var actor:int=selected_fighter
	var id:int=state.battle
	var group:bool=state.frontier_active()
	var foe:int=state.foe_target if group else 0
	var before_hp:Array=state.hp.duplicate()
	var before_foes:Array=state.foe_hp.duplicate() if group else [state.enemy_hp]
	var foes:Array=[]
	if group:
		for j in state.foe_hp.size():foes.append(state.group_foe(j))
	var e:Dictionary=state.enemy_data(id)
	var group_name:String=state.group_data().name if group else e.name
	var arena_realm:int=int(state.group_data().get("realm",state.region)) if group else state.region
	var intent:String=state.enemy_intent()
	var style:String=FX.style(actor,kind,int(state.equipment[actor*3]))
	var phase:int=state.foe_phase(foe)
	if not state.take_action(actor,kind):return
	if kind==3:print("EMBER_GUARD_PASS")
	arena_anim={"battle":id,"group":group,"group_name":group_name,"realm":arena_realm,"foes":foes,"target":foe,"actor":actor,"enemy":e,"style":style,"kind":kind,
		"before_hp":before_hp,"action_hp":state.last_action_hp.duplicate(),"after_hp":state.last_final_hp.duplicate() if not state.last_final_hp.is_empty() else state.hp.duplicate(),
		"before_foes":before_foes,"action_foes":state.last_foe_after_action.duplicate() if group else [state.last_single_after_action],
		"after_foes":state.foe_hp.duplicate() if group else [state.enemy_hp],"counter":state.last_counter,"counter_foe":state.counter_foe_id,"counter_pattern":state.counter_pattern,
		"counter_damage":state.counter_damage.duplicate(),"counter_healed":state.counter_healed_foe,"damage":state.last_damage,"critical":state.last_critical,
		"label":state.result,"intent":intent,"boss_phase":phase,"duration":1.30 if state.last_counter else .76}
	arena_time=0
	if state.battle>=0:
		selected_fighter=state.current_unit() if state.initiative_mode and not state.enemy_due() else -1
		if not state.initiative_mode:
			for i in state.party:
				if state.can_act(i):selected_fighter=i;break
	else:
		save_game()

func perform_enemy_animation():
	if not arena_anim.is_empty() or not state.enemy_due():return
	var id:int=state.battle
	var group:bool=state.frontier_active()
	var target_id:int=state.foe_target if group else 0
	var before_hp:Array=state.hp.duplicate()
	var before_foes:Array=state.foe_hp.duplicate() if group else [state.enemy_hp]
	var foes:Array=[]
	if group:
		for j in state.foe_hp.size():foes.append(state.group_foe(j))
	var e:Dictionary=state.enemy_data(id)
	var group_name:String=state.group_data().name if group else e.name
	var arena_realm:int=int(state.group_data().get("realm",state.region)) if group else state.region
	var intent:String=state.enemy_intent()
	var acting_foe:int=state.current_unit()-state.ENEMY_UNIT_OFFSET
	var forecast:Dictionary=state.foe_intent(acting_foe)
	var phase:int=state.foe_phase(target_id)
	var boss_style:String= "copper" if state.region==4 else "eclipse" if state.region==5 else ""
	var acting_boss:bool=state.foe_phase(acting_foe)>0
	if not state.take_enemy_turn():return
	var animation_style:String={"heal":"heal","buff":"hymn","defend":"fortify","assassinate":"assassin","control":"ice" if state.region in [1,5] else "mark"}.get(forecast.get("kind",""),boss_style if acting_boss and not boss_style.is_empty() else state.counter_pattern)
	arena_anim={"battle":id,"group":group,"group_name":group_name,"realm":arena_realm,"foes":foes,"target":target_id,"actor":-1,"enemy":e,
		"style":state.counter_pattern,"kind":0,"before_hp":before_hp,"action_hp":before_hp.duplicate(),
		"after_hp":state.last_final_hp.duplicate() if not state.last_final_hp.is_empty() else state.hp.duplicate(),
		"before_foes":before_foes,"action_foes":before_foes.duplicate(),"after_foes":state.foe_hp.duplicate() if group else [state.enemy_hp],
		"counter":true,"counter_foe":state.counter_foe_id,"counter_pattern":animation_style,"counter_damage":state.counter_damage.duplicate(),
		"counter_healed":state.counter_healed_foe,"damage":state.last_damage,"critical":false,"label":state.result,"intent":intent,"boss_phase":phase,"duration":.86,"enemy_only":true}
	arena_time=0
	if state.battle<0:save_game()

func finish_battle_animation():
	arena_id=-1
	selected_fighter=-1
	dungeon_path.clear()
	world_path.clear()
	world_path_goal=Vector2(-1,-1)
	approaching_frontier=-1
	approaching_npc=false
	approaching_discovery=-1
	approaching_villager=-1
	approaching_gate=-1
	if dungeon_nav!=null and state.dungeon<0:dungeon_nav=null
	target=state.position
	center_camera()
	modal="battle_result"
	if state.result.begins_with("Zwycięstwo"):print("EMBER_BATTLE_WON")
	save_game()

func _controller_context()->String:
	if modal=="prologue":return "prologue"
	if state.battle>=0 or not arena_anim.is_empty():return "combat:"+str(state.battle)
	return modal if not modal.is_empty() else "world"

func _draw():
	_draw_game()
	var context:String=_controller_context()
	controller.sync(buttons,context)
	if not controller.visible:return
	if not controller.focus_id.is_empty():
		var r:Rect2=controller.focus_rect.grow(3)
		draw_rect(r,Color("#101820"),false,7.0)
		draw_rect(r,Color("#93e7dc"),false,3.0)
		for corner in [r.position,r.end,Vector2(r.end.x,r.position.y),Vector2(r.position.x,r.end.y)]:
			draw_circle(corner,4.0,Color("#e8fff3"))
	var banner=Rect2(110,779,1060,20)
	draw_rect(banner,Color("#121a22ee"))
	fitted(controller.hint(context),banner,14,Color("#b5efde"))

func _draw_game():
	buttons=[]
	if modal=="prologue":
		draw_prologue();return
	if state.battle>=0 or not arena_anim.is_empty():
		draw_arena()
		return
	world_labels=[]
	actor_bounds=[]
	if state.dungeon>=0:
		draw_dungeon_world()
		return
	draw_rect(Rect2(0,0,1280,800),[Color("#1c2933"),Color("#2a3948"),Color("#332a32"),Color("#1a3030"),Color("#36271f"),Color("#1c203c")][state.region])
	var left:int=floori(camera.x)-13
	var top:int=floori(camera.y)-13
	for d in range(53):
		for x in range(left,left+27):
			var y:int=top+d-(x-left)
			if y>=top and y<top+27:grass_cell(x,y)
	atmosphere(false)
	var objects:Array=[]
	var torches=[Vector2(4,2),Vector2(4,6),Vector2(8,4),Vector2(11,4),Vector2(9,12),Vector2(15,17),Vector2(20,17)]
	for light_pos in torches:
		var q:Vector2=iso(light_pos)
		if q.x>-170 and q.x<1450 and q.y>-120 and q.y<920:
			glow(q,90+5*sin(clock*4+q.x),Color(1.0,.50,.20,.43))
			objects.append({"p":light_pos,"kind":"torch","i":0})
	for prop in local_decorations():
		if absf(prop.p.x-camera.x)>15 or absf(prop.p.y-camera.y)>15:continue
		var q:Vector2=iso(prop.p)
		if q.x>-140 and q.x<1420 and q.y>-100 and q.y<940:objects.append(prop)
	for i in range(state.region*4,mini(state.region*4+4,Campaign.ENEMIES.size())):
		objects.append({"p":Campaign.point(Campaign.DISCOVERIES[i].pos),"kind":"landmark","i":i})
	if state.region<Dungeon.MAPS.size():
		objects.append({"p":Campaign.point(Dungeon.MAPS[state.region].entry),"kind":"gate","i":state.region})
		glow(iso(Campaign.point(Dungeon.MAPS[state.region].entry)),64,Color(.55,.38,.95,.40))
	var houses=[Vector2(3,2),Vector2(2,6),Vector2(6,2),Vector2(6,5),Vector2(3,8)]
	if state.region==0:
		for i in Economy.VILLAGERS.size():objects.append({"p":Campaign.point(Economy.VILLAGERS[i].pos),"kind":"villager","i":i})
		for i in state.village_buildings.size():
			if state.village_buildings[i]>0:objects.append({"p":Campaign.point(Village.BUILDINGS[i].pos),"kind":"village_building","i":i})
		for job in Village.JOBS.size():
			for j in mini(3,int(state.workers[job])):
				var p:Vector2=Campaign.point(Village.JOBS[job].pos)+Vector2(j*.25,j*.11)
				objects.append({"p":p,"kind":"worker","i":job,"n":j})
		for i in houses.size():
			objects.append({"p":houses[i],"kind":"house","i":i})
			glow(iso(houses[i]),105 if i==0 else 76,Color(1.0,.53,.20,.32))
		var expansion=[Vector2(1.7,3.8),Vector2(4.5,1.6),Vector2(7.0,3.0)]
		for i in range(3):
			if state.facilities[i]>0:
				objects.append({"p":expansion[i],"kind":"facility","i":i})
				glow(iso(expansion[i]),78,Color(1.0,.48,.22,.35))
	else:
		objects.append({"p":Vector2(3,2),"kind":"camp","i":0})
		glow(iso(Vector2(3,2)),105,Color(1.0,.48,.22,.46))
	objects.append({"p":Campaign.NPC_POS,"kind":"npc","i":state.region})
	for i in Campaign.RESOURCES.size():
		if Campaign.resource_region(i)==state.region and not state.gathered.has(i):
			objects.append({"p":Campaign.point(Campaign.RESOURCES[i].pos),"kind":"resource","i":i})
	for i in Campaign.ENEMIES.size():
		if Campaign.enemy_region(i)==state.region and not state.defeated.has(i): objects.append({"p":Campaign.point(Campaign.ENEMIES[i].pos),"kind":"enemy","i":i})
	for i in Frontier.near_ids(state.region,camera,16):
		if not state.frontier_defeated.has(i) and frontier_group_visible(i):objects.append({"p":Campaign.point(Frontier.group(i).pos),"kind":"frontier_enemy","i":i})
		if frontier_site_visible(i):objects.append({"p":Campaign.point(Frontier.site(i).pos),"kind":"frontier_site","i":i})
		if not state.frontier_caches.has(i):objects.append({"p":Campaign.point(Frontier.cache(i).pos),"kind":"frontier_cache","i":i})
	var offsets=[Vector2(0,0),Vector2(-0.65,0.55),Vector2(0.6,-0.35),Vector2(0.1,1.25),Vector2(1.3,0.15),Vector2(0.9,0.9)]
	for j in state.party.size():
		var i:int=state.party[j]
		if state.hp[i]>0:
			objects.append({"p":follower_position(offsets[j]),"kind":"hero","i":i})
	objects.sort_custom(func(a,b):return a.p.x+a.p.y<b.p.x+b.p.y)
	var tp=iso(target)
	if target.distance_to(state.position)>0.2 and state.battle<0:
		shape(tp,Vector2(15,8),Color(1,0.88,0.56,0.7))
	for obj in objects:
		var p:Vector2=iso(obj.p)
		if p.x<-130 or p.x>1410 or p.y<-80 or p.y>930: continue
		var i:int=obj.i
		match obj.kind:
			"tree": tree(p)
			"decor":
				shadow(p,23)
				art(MARSH if state.region==3 else LANDMARK_ART,10 if state.region==3 else i,p,1.12,1.0,ambient_color())
			"gate":
				shadow(p,32)
				art(LANDMARK_ART,0,p,1.50,1.0,Color("#d4c2ed"))
				medallion(p+Vector2(0,-132),17,state.dungeon_unlocked(i))
				icon(10,p+Vector2(0,-132),.76)
				add_label(Dungeon.MAPS[i].name,Rect2(p+Vector2(-115,13),Vector2(230,25)),Color("#342a40"),Color("#c6a9ec"),13,true)
				if state.battle<0:buttons.append({"id":"gate:"+str(i),"rect":Rect2(p+Vector2(-48,-148),Vector2(96,155))})
			"landmark":
				var d:Dictionary=Campaign.DISCOVERIES[i]
				shadow(p,34)
				art(MARSH if state.region==3 else LANDMARK_ART,int(d.art),p,1.55)
				if not state.discovered.has(i) or tale_pending(i):
					var marker:Vector2=p+Vector2(0,-115+roundf(sin(clock*3)*3))
					medallion(marker,14,true)
					if state.discovered.has(i):centered("!",Rect2(marker-Vector2(12,12),Vector2(24,24)),20,GOLD)
					else:icon(11,marker,0.64)
					add_label(d.name,Rect2(p+Vector2(-100,14),Vector2(200,24)),Color("#342a32"),GOLD,12,true)
				if state.battle<0:buttons.append({"id":"poi:"+str(i),"rect":Rect2(p+Vector2(-54,-134),Vector2(108,150))})
			"frontier_enemy":
				var g:Dictionary=Frontier.group(i,state.initiative_mode)
				var tint:Color=Color("#dca96c") if g.tier>0 else Color.WHITE
				for j in g.foes.size():
					var offset:float=j-(g.foes.size()-1)*.5
					draw_role_foe(g.foes[j],p+Vector2(offset*32,absf(offset)*9),.93,-1.0)
				var badge:Vector2=p-Vector2(0,103)
				medallion(badge,16,g.tier>0)
				centered("★" if g.tier>0 else str(g.foes.size()),Rect2(badge-Vector2(13,13),Vector2(26,26)),18,tint)
				add_label(g.name,Rect2(p+Vector2(-115,14),Vector2(230,25)),Color("#482931"),tint,14,true)
				if state.battle<0:buttons.append({"id":"frontier_enemy:"+str(i),"rect":Rect2(p+Vector2(-85,-125),Vector2(170,142))})
			"frontier_site":
				var d:Dictionary=Frontier.site(i)
				art(MARSH if state.region==3 else LANDMARK_ART,d.art,p,1.58)
				var marker:Vector2=p-Vector2(0,112)
				if d.camp:glow(p,78,Color(.9,.65,.25,.30))
				if not state.frontier_sites.has(i) or d.camp:
					medallion(marker,14,d.camp)
					centered("✦" if d.camp else "?",Rect2(marker-Vector2(13,13),Vector2(26,26)),18,GOLD)
					add_label(d.name,Rect2(p+Vector2(-107,13),Vector2(214,25)),Color("#302933"),GOLD,13,true)
				buttons.append({"id":"frontier_site:"+str(i),"rect":Rect2(p+Vector2(-53,-133),Vector2(106,145))})
			"frontier_cache":
				var c:Dictionary=Frontier.cache(i)
				shadow(p,20)
				art(OBJECT_ART,11 if c.type=="gold" else 9 if c.type=="stone" else 6,p,1.35)
				shape(p-Vector2(0,90),Vector2(8,8),GOLD)
			"torch": torch(p)
			"rock": rock(p)
			"house": house(p,i)
			"villager":
				var v:Dictionary=Economy.VILLAGERS[i]
				shadow(p,18)
				art(HERO_ART,int(v.art),p,1.55,1.0,Color.WHITE)
				var badge:Vector2=p-Vector2(0,104)
				medallion(badge,14,true)
				centered(["G","R","!","M","+","K","⚒"][i],Rect2(badge-Vector2(12,12),Vector2(24,24)),16,GOLD)
				add_label(v.name,Rect2(p+Vector2(-83,12),Vector2(166,26)),Color("#382a32"),GOLD,12,true)
				if state.battle<0:buttons.append({"id":"villager:"+str(i),"rect":Rect2(p+Vector2(-35,-115),Vector2(70,133))})
			"village_building":
				var building:Dictionary=Village.BUILDINGS[i]
				shadow(p,35)
				art(LANDMARK_ART,building.art,p,1.53+.10*state.village_buildings[i],1.0,ambient_color())
				glow(p,64,Color(1.0,.62,.22,.28))
				add_label(building.name+" "+str(state.village_buildings[i]),Rect2(p+Vector2(-94,16),Vector2(188,24)),Color("#25232b"),GOLD,12,true)
				if state.battle<0:buttons.append({"id":"vservice:"+str(i),"rect":Rect2(p+Vector2(-44,-104),Vector2(88,121))})
			"worker":
				var work:Dictionary=Village.JOBS[i]
				unit(p,int(work.art),sin(clock*4+obj.n)*1.5,false,.62,1.0 if obj.n%2==0 else -1.0)
				if obj.n==0:
					var sign_pos:Vector2=p-Vector2(0,69)
					medallion(sign_pos,13,true)
					centered(str(state.workers[i]),Rect2(sign_pos-Vector2(11,11),Vector2(22,22)),13,GOLD)
					if sin(clock*3+i)>.1:draw_circle(p+Vector2(19,-28+sin(clock*5)*5),3,Color("#e5bd75"))
			"facility":
				shadow(p,32)
				art(LANDMARK_ART,Economy.FACILITIES[i].art,p,1.45+.06*state.facilities[i],1.0,ambient_color())
				add_label(Economy.FACILITIES[i].name+" "+str(state.facilities[i]),Rect2(p+Vector2(-80,15),Vector2(160,28)),Color("#25232b"),GOLD,13,true)
			"camp":
				shadow(p,38)
				art(MARSH if state.region==3 else OBJECT_ART,11 if state.region==3 else 5,p,1.65,1.0,ambient_color())
			"npc":
				npc_art(p,state.region)
				var mark=Rect2(p+Vector2(-80,-132),Vector2(160,28))
				add_label(Campaign.REGIONS[state.region].npc,mark,Color("#513a28"),GOLD,13)
				var marker:Vector2=p+Vector2(0,-101+roundf(sin(clock*3)*3))
				shape(marker,Vector2(11,11),GOLD)
				centered("!" if state.region>=4 or state.sidequests[state.region]<2 or state.act_claimed[state.region]==0 else "✓",Rect2(marker-Vector2(10,10),Vector2(20,20)),16,INK)
				if state.battle<0:buttons.append({"id":"npc","rect":Rect2(p+Vector2(-55,-108),Vector2(110,112))})
			"resource":
				var r:Dictionary=Campaign.RESOURCES[i]
				if r.type=="wood": tree(p)
				elif r.type=="stone": rock(p)
				else:
					shadow(p,18)
					art(OBJECT_ART,11,p,1.6,1.0,ambient_color())
				var marker=p+Vector2(0,-100+roundf(sin(clock*3)*3))
				shape(marker,Vector2(10,10),GOLD)
				centered("+",Rect2(marker-Vector2(10,10),Vector2(20,20)),16,INK)
			"hero":
				var walk_bob:float=roundf(absf(sin(clock*10+i))*3) if is_walking else 0
				var facing:float=hero_facing
				if state.battle>=0:
					facing=signf(iso(Campaign.point(Campaign.ENEMIES[state.battle].pos)).x-p.x)
					if facing==0:facing=1
					if flash>0:p.x+=roundf(facing*flash*18)
				unit(p,i,-walk_bob,false,1.0,facing)
				actor_bounds.append(Rect2(p+Vector2(-24,-94),Vector2(48,96)))
				hpbar(p+Vector2(-19,-96),38,float(state.hp[i])/state.max_hp(i))
				if is_walking:
					for dust in range(2):
						draw_rect(Rect2(p+Vector2(roundf(sin(clock*9+dust)*7),4+dust*2),Vector2(2,2)),Color(.85,.76,.61,.35))
			"enemy":
				var face:float=signf(iso(state.position).x-p.x)
				if face==0:face=1
				unit(p,i,-roundf(absf(sin(clock*3+i))*2),true,1.0,face)
				var e:Dictionary=Campaign.ENEMIES[i]
				var h:float=float(ENEMY_HEIGHTS[i])*1.55
				hpbar(p+Vector2(-30,-h-8),60,float(state.enemy_hp)/e.hp if state.battle==i else 1,Color("#e57c73"))
				var r=Rect2(p+Vector2(-88,-h-36),Vector2(176,23))
				var enemy_label:String=e.name
				if i==15 and (state.act_choices[3]<0 or not [12,13,14].all(func(n):return state.defeated.has(n))):
					enemy_label="Królowa • zamknięta"
					if state.position.distance_to(Campaign.point(e.pos))<2.0:
						add_label("Selene + 3 straże",Rect2(p+Vector2(-94,-h-60),Vector2(188,22)),Color("#342a40"),GOLD,12)
				add_label(enemy_label,r,Color("#482931"),Color("#c28b77"),13)
	atmosphere(true)
	draw_world_labels()
	draw_task_marker()
	draw_hud()
	if modal!="": draw_modal()

func draw_dungeon_world():
	draw_rect(Rect2(0,0,1280,800),Color("#15151f"))
	var di:int=state.dungeon
	var tint_base:int=[0,1,2,0,2,1][Dungeon.realm(di)]
	var objects:Array=[]
	for d in range(Dungeon.SIZE*2-1):
		for x in range(Dungeon.SIZE):
			var y:int=d-x
			if y<0 or y>=Dungeon.SIZE:continue
			var t=Vector2i(x,y)
			var p=iso(Vector2(t))
			if p.x<-100 or p.x>1380 or p.y<-100 or p.y>900:continue
			if Dungeon.passable(di,t):
				var art_idx:int=posmod(x*31+y*73,4)
				draw_texture_rect_region(MARSH_TERRAIN if state.region==3 else TERRAIN_ART,Rect2(p-Vector2(60,30),Vector2(120,60)),Rect2(art_idx*60,(tint_base*4+2)*30,60,30),Color("#cfbecf"))
				if (x+y)%7==0:
					glow(p,64,Color(.75,.46,.24,.14))
			else:
				var adjacent:bool=false
				for v in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
					if Dungeon.passable(di,t+v):adjacent=true
				if adjacent:
					objects.append({"p":Vector2(t),"kind":"wall","i":0})
	for i in Dungeon.trap_ids(di):
		var pos=Campaign.point(Dungeon.TRAPS[i].pos)
		var p=iso(pos)
		shape(p,Vector2(31,16),Color("#594449") if not state.dungeon_traps.has(i) else Color("#363139"))
		for j in range(5):
			var x:float=p.x+(j-2)*9
			var c:Color=Color("#b09d8f") if not state.dungeon_traps.has(i) else Color("#615258")
			poly([Vector2(x-3,p.y+5),Vector2(x,p.y-9),Vector2(x+3,p.y+5)],c)
		if not state.dungeon_traps.has(i):centered("!",Rect2(p+Vector2(-10,-35),Vector2(20,20)),16,Color("#e79b74"))
	if di<Frontier.REALMS:
		for i in 3:objects.append({"p":Dungeon.RUNES[i],"kind":"rune","i":i})
	objects.append({"p":Dungeon.STAIR if di<Frontier.REALMS else Vector2(3,3),"kind":"stairs","i":0})
	for i in Dungeon.chest_ids(di):
		if not state.dungeon_chests.has(i):objects.append({"p":Campaign.point(Dungeon.CHESTS[i].pos),"kind":"chest","i":i})
	for i in Dungeon.enemy_ids(di):
		if not state.dungeon_defeated.has(i):objects.append({"p":Campaign.point(Dungeon.ENEMIES[i].pos),"kind":"denemy","i":i})
	for t in [Vector2(2,2),Vector2(4,4),Vector2(11,3),Vector2(3,12),Vector2(13,13)]:
		if Dungeon.passable(di,Vector2i(t)):
			glow(iso(t),110,Color(1.0,.48,.18,.55))
			objects.append({"p":t,"kind":"torch","i":0})
	var offsets=[Vector2(0,0),Vector2(-.37,.32),Vector2(.35,-.3),Vector2(.1,.75),Vector2(.72,.1),Vector2(.55,.55)]
	for j in state.party.size():
		var pos:Vector2=follower_position(offsets[j])
		if state.hp[state.party[j]]>0:objects.append({"p":pos,"kind":"hero","i":state.party[j]})
	objects.sort_custom(func(a,b):return a.p.x+a.p.y<b.p.x+b.p.y)
	for obj in objects:
		var p:Vector2=iso(obj.p)
		var i:int=obj.i
		match obj.kind:
			"wall":
				# Isometric stone wall top and side panels. Pathfinding prevents crossing.
				var top=p-Vector2(0,27)
				poly([top+Vector2(-58,0),top+Vector2(0,29),p+Vector2(0,29),p+Vector2(-58,0)],Color("#272631"))
				poly([top+Vector2(0,29),top+Vector2(58,0),p+Vector2(58,0),p+Vector2(0,29)],Color("#1c202b"))
				shape(top,Vector2(58,29),Color("#45434d"))
				var tex:int=posmod(roundi(obj.p.x)*7+roundi(obj.p.y)*13,4)
				draw_texture_rect_region(MARSH_TERRAIN if state.region==3 else TERRAIN_ART,Rect2(top-Vector2(58,29),Vector2(116,58)),Rect2(tex*60,(tint_base*4+2)*30,60,30),Color("#87808b"))
				# Sloping mortar courses and staggered blocks, not flat monoliths.
				for row in range(1,3):
					var left:Vector2=top+Vector2(-58,row*9)
					var mid:Vector2=top+Vector2(0,29+row*9)
					var right:Vector2=top+Vector2(58,row*9)
					draw_line(left,mid,Color("#14151e"),2)
					draw_line(mid,right,Color("#14151e"),2)
					for k in range(1,4):
						var t:float=(k+(row%2)*.5)/4.5
						var a:Vector2=left.lerp(mid,t)
						var b:Vector2=mid.lerp(right,t)
						draw_line(a,a-Vector2(0,8),Color("#181921"),2)
						draw_line(b,b-Vector2(0,8),Color("#14151d"),2)
				draw_line(top+Vector2(-56,0),top+Vector2(0,-29),Color("#71665e"),2)
				for k in range(3):
					draw_line(p+Vector2(-47+k*16,3+k*8),p+Vector2(-47+k*16,-12+k*8),Color("#393642"),1)
			"torch":torch(p)
			"rune":
				shadow(p,23)
				art(LANDMARK_ART,5,p,1.3,1.0,Color("#d6c6ff"))
				add_label(Dungeon.RUNE_NAMES[i],Rect2(p+Vector2(-55,-86),Vector2(110,24)),Color("#342a40"),GOLD,14)
				buttons.append({"id":"rune:"+str(i),"rect":Rect2(p+Vector2(-45,-88),Vector2(90,95))})
			"stairs":
				shadow(p,30)
				art(LANDMARK_ART,0,p,1.3,1.0,Color("#dcc0ee"))
				add_label("Schody" if di>=Frontier.REALMS or state.lower_unlocked(di) else "Zamknięte schody",Rect2(p+Vector2(-76,-105),Vector2(152,25)),Color("#342a40"),GOLD,13)
				buttons.append({"id":"floor","rect":Rect2(p+Vector2(-45,-102),Vector2(90,112))})
			"chest":
				shadow(p,25)
				art(OBJECT_ART,11,p,1.7)
				var locked:bool=di>=Frontier.REALMS and i==Dungeon.chest_ids(di)[-1] and not state.dungeon_cleared(di)
				medallion(p-Vector2(0,60),13,not locked)
				if locked:add_label("Skarbiec • pokonaj bossa",Rect2(p+Vector2(-105,-83),Vector2(210,24)),Color("#342a40"),GOLD,13)
				icon(10,p-Vector2(0,60),.62)
				if state.battle<0:buttons.append({"id":"dchest:"+str(i),"rect":Rect2(p+Vector2(-39,-78),Vector2(78,90))})
			"hero":
				var facing:float=hero_facing
				if state.battle>=0:
					facing=signf(iso(Campaign.point(state.enemy_data(state.battle).pos)).x-p.x)
					if facing==0:facing=1
					if flash>0:p.x+=roundf(facing*flash*32)
				unit(p,i,-roundf(absf(sin(clock*10+i))*2) if is_walking else 0,false,.92,facing)
				hpbar(p-Vector2(19,87),38,float(state.hp[i])/state.max_hp(i))
			"denemy":
				var facing:float=signf(iso(state.position).x-p.x)
				if facing==0:facing=1
				art(DUN_ENEMY_ART,Dungeon.art_index(i),p,1.5,facing,Color("#dbcede"))
				var h:float=float(DUN_HEIGHTS[Dungeon.art_index(i)])*1.5
				var e:Dictionary=Dungeon.ENEMIES[i]
				var active:bool=state.battle==Dungeon.battle_id(i)
				hpbar(p+Vector2(-30,-h-9),60,float(state.enemy_hp)/e.hp if active else 1,Color("#e57c73"))
				add_label(e.name,Rect2(p+Vector2(-120,-h-38),Vector2(240,26)),Color("#482931"),Color("#d2a183"),13)
				if state.battle<0:buttons.append({"id":"denemy:"+str(i),"rect":Rect2(p+Vector2(-53,-h-6),Vector2(106,h+15))})
	if not dungeon_path.is_empty():shape(iso(Vector2(dungeon_path[-1])),Vector2(14,7),GOLD)
	atmosphere(true)
	draw_world_labels()
	draw_hud()
	if modal!="":draw_modal()

func map_point(pos:Vector2,center:Vector2)->Vector2:
	var rel:Vector2=pos-state.position
	var v:Vector2=Vector2(rel.x-rel.y,rel.x+rel.y)*1.5
	if v.length()>58:v=v.normalized()*58
	return center+v

func map_visible(pos:Vector2)->bool:
	return pos.distance_to(state.position)<=27 and state.is_explored(state.region,pos)

func atlas_origin()->Vector2:
	return Vector2.ZERO if atlas_sector<0 else Frontier.sector_origin(atlas_sector)

func atlas_size()->int:
	return Frontier.SIZE if atlas_sector<0 else 50

func atlas_p(pos:Vector2)->Vector2:
	return ATLAS_RECT.position+(pos-atlas_origin())*(ATLAS_RECT.size.x/atlas_size())

func atlas_contains(pos:Vector2)->bool:
	return Rect2(atlas_origin(),Vector2.ONE*atlas_size()).has_point(pos)

func draw_hud():
	# Separate sculpted crest, resources, experience and circular actions;
	# deliberately leave the landscape visible between elements.
	box(Rect2(18,16,294,76),Color("#30262b"),Color("#a88e66"),28)
	medallion(Vector2(51,53),29,true)
	icon(3,Vector2(51,53),1.25)
	heading("EMBER VALE",Vector2(85,46),25,GOLD)
	txt(Dungeon.MAPS[state.dungeon].name if state.dungeon>=0 else Campaign.REGIONS[state.region].name,Vector2(86,71),15,Color("#c7b9a3"))
	for k in range(3):
		var item=[["ZŁOTO",state.gold],["DREWNO",state.wood],["KAMIEŃ",state.stone]][k]
		var x:float=326+k*165
		box(Rect2(x,26,151,53),Color("#29242c"),Color("#aa9068"),24)
		icon(k,Vector2(x+27,52),0.94)
		txt(str(item[1]),Vector2(x+51,54),22)
		txt(item[0],Vector2(x+52,70),10,Color("#bca88c"))
	box(Rect2(830,20,238,68),Color("#30262d"),Color("#ad925e"),27)
	medallion(Vector2(859,53),24,true)
	heading_center(str(state.level),Rect2(837,31,44,44),20,PAPER)
	heading("POZIOM",Vector2(891,47),17,GOLD)
	hpbar(Vector2(890,62),151,float(state.xp)/(state.level*45),GOLD)
	medallion(Vector2(1178,48),27)
	icon(8,Vector2(1178,48),1.0)
	heading_center("Pomoc",Rect2(1115,74,126,21),13)
	buttons.append({"id":"help","rect":Rect2(1096,18,143,80)})
	# Journal tab styled as a leather page rather than an application card.
	var quest_rect=Rect2(22,108,352,107)
	box(quest_rect,Color("#352b2d"),Color("#a48a61"),22)
	icon(8,Vector2(52,142),1.0)
	heading("LOCH  "+str(state.dungeon_defeated.filter(func(n):return Dungeon.enemy_dungeon(n)==state.dungeon).size())+"/"+str(Dungeon.enemy_ids(state.dungeon).size()) if state.dungeon>=0 else "WYPRAWA" if state.region>=4 else "AKT  "+str(state.region+1)+"/4",Vector2(83,138),17,GOLD)
	var pinned:Dictionary=state.active_target()
	var objective:String=pinned.goal
	if not pinned.done and pinned.region!=state.region:objective="Cel: "+Campaign.REGIONS[pinned.region].name
	if state.dungeon>=0:objective="Loch ukończony!" if state.dungeon_cleared(state.dungeon) else "Pokonaj strażników i bossa."
	wrapped(objective,Vector2(42,160),312,15,PAPER,19)
	txt("Skrzynie "+str(state.dungeon_chests.filter(func(i):return Dungeon.chest_dungeon(i)==state.dungeon).size())+"/"+str(Dungeon.chest_ids(state.dungeon).size())+"  •  pułapki na planszy" if state.dungeon>=0 else "Dotknij: kronika i lista zadań",Vector2(42,201),14,Color("#c4b498"))
	if state.battle<0 and state.dungeon<0:buttons.append({"id":"journal","rect":quest_rect})
	if state.region==0 and state.dungeon<0 and state.battle<0:
		button("village_list",Rect2(22,222,352,42),"Mieszkańcy osady",true)
	if state.dungeon>=0 and state.battle<0 and state.potion_capacity()>0:
		button("use_potion",Rect2(22,222,352,42),"Mikstura • "+str(state.potions)+"/"+str(state.potion_capacity())+" • +"+str(state.potion_percent())+"% HP",state.can_use_potion(),true)
	# Circular compass minimap with an isometric projection.
	var center=Vector2(1179,183)
	medallion(center,71,true)
	draw_circle(center,61,Color("#202932"))
	draw_arc(center,60,0,TAU,64,Color("#665746"),1,true)
	poly([center+Vector2(0,-58),center+Vector2(58,0),center+Vector2(0,58),center+Vector2(-58,0)],Color("#3a433b"))
	for j in 4:
		var v=Vector2.from_angle(j*PI/2)
		draw_line(center+v*60,center+v*68,GOLD,2,true)
	if state.dungeon<0:
		for i in range(state.region*8,mini(state.region*8+8,Campaign.RESOURCES.size())):
			if map_visible(Campaign.point(Campaign.RESOURCES[i].pos)) and not state.gathered.has(i):draw_circle(map_point(Campaign.point(Campaign.RESOURCES[i].pos),center),2.6,GOLD)
		for i in range(state.region*4,mini(state.region*4+4,Campaign.ENEMIES.size())):
			if map_visible(Campaign.point(Campaign.ENEMIES[i].pos)) and not state.defeated.has(i):draw_circle(map_point(Campaign.point(Campaign.ENEMIES[i].pos),center),3.7,Color("#d87370"))
			if map_visible(Campaign.point(Campaign.DISCOVERIES[i].pos)) and (not state.discovered.has(i) or tale_pending(i)):shape(map_point(Campaign.point(Campaign.DISCOVERIES[i].pos),center),Vector2(3.5,3.5),Color("#c8b3ed"))
		for i in Frontier.near_ids(state.region,state.position,28):
			if map_visible(Campaign.point(Frontier.group(i).pos)) and not state.frontier_defeated.has(i) and frontier_group_visible(i):draw_circle(map_point(Campaign.point(Frontier.group(i).pos),center),2.6,Color("#e08876"))
			if map_visible(Campaign.point(Frontier.site(i).pos)) and frontier_site_visible(i) and (not state.frontier_sites.has(i) or Frontier.is_camp(i)):draw_circle(map_point(Campaign.point(Frontier.site(i).pos),center),2.2,GOLD if Frontier.is_camp(i) else Color("#c8b3ed"))
			if map_visible(Campaign.point(Frontier.cache(i).pos)) and not state.frontier_caches.has(i):draw_circle(map_point(Campaign.point(Frontier.cache(i).pos),center),1.6,Color("#e0c782"))
		if map_visible(Campaign.NPC_POS):draw_circle(map_point(Campaign.NPC_POS,center),3.0,Color("#e9d291"))
		if state.region<Dungeon.MAPS.size() and map_visible(Campaign.point(Dungeon.MAPS[state.region].entry)):shape(map_point(Campaign.point(Dungeon.MAPS[state.region].entry),center),Vector2(5,5),Color("#9a7ce8"))
		var track:Dictionary=state.active_target()
		if not track.done and track.region==state.region:
			draw_arc(map_point(track.pos,center),7,0,TAU,24,Color("#fff6a2"),2,true)
		draw_circle(map_point(state.position,center),4.5,Color("#b4ecd1"))
	else:
		var di:int=state.dungeon
		for x in range(Dungeon.SIZE):
			for y in range(Dungeon.SIZE):
				if Dungeon.passable(di,Vector2i(x,y)) and state.dungeon_explored(di,Vector2(x,y)):
					var q=center+Vector2((x-17)*3.25,(y-17)*3.25)
					draw_rect(Rect2(q-Vector2(2,2),Vector2(3,3)),Color("#80707a"))
		for i in Dungeon.enemy_ids(di):
			if not state.dungeon_defeated.has(i) and state.dungeon_explored(di,Campaign.point(Dungeon.ENEMIES[i].pos)):draw_circle(center+(Campaign.point(Dungeon.ENEMIES[i].pos)-Vector2(17,17))*3.25,3,Color("#d87370"))
		for i in Dungeon.chest_ids(di):
			if not state.dungeon_chests.has(i) and state.dungeon_explored(di,Campaign.point(Dungeon.CHESTS[i].pos)):draw_circle(center+(Campaign.point(Dungeon.CHESTS[i].pos)-Vector2(17,17))*3.25,3,GOLD)
		draw_circle(center+(state.position-Vector2(17,17))*3.25,4.5,Color("#b4ecd1"))
	heading_center("N",Rect2(center+Vector2(-9,-87),Vector2(18,19)),13)
	box(Rect2(1099,272,160,43),Color("#3b2b32"),GOLD,20)
	icon(7,Vector2(1121,293),0.83)
	heading("LOCH" if state.dungeon>=0 else "MAPA",Vector2(1140,299),17,PAPER)
	if state.battle<0:buttons.append({"id":"dungeon_atlas" if state.dungeon>=0 else "map","rect":Rect2(1099,272,160,43)})
	# Sculpted bottom ribbon with circular portraits. No full-width rectangular cards.
	poly([Vector2(14,654),Vector2(682,654),Vector2(744,689),Vector2(744,786),Vector2(14,786)],Color(.07,.06,.10,.80))
	draw_line(Vector2(21,655),Vector2(680,655),Color("#9d845a"),2,true)
	draw_line(Vector2(681,655),Vector2(742,689),Color("#9d845a"),2,true)
	for j in state.party.size():
		var i:int=state.party[j]
		var center_p=Vector2(76+j*114,710)
		medallion(center_p,40,j==0)
		unit(center_p+Vector2(0,28),i,0,false,0.69)
		var hp_ratio:float=float(state.hp[i])/state.max_hp(i)
		draw_arc(center_p,44,PI*.11,PI*.89,36,Color("#392a31"),5,true)
		draw_arc(center_p,44,PI*.11,PI*(.11+.78*hp_ratio),36,Color("#8dcc93"),4,true)
		heading_center(Campaign.HEROES[i].name,Rect2(center_p+Vector2(-54,45),Vector2(108,24)),14,PAPER)
		if state.battle>=0:
			var skill:Dictionary=Skills.SKILLS[i]
			var ready:bool=state.can_cast(i)
			var queued:bool=state.queued_skills.has(i)
			var cast_color:Color=Color(skill.color)
			draw_arc(center_p,48,-PI*.94,PI*.04,36,cast_color if ready or queued else Color("#675968"),4,true)
			if state.hp[i]<=0:
				centered("POLEGŁ",Rect2(center_p+Vector2(-52,66),Vector2(104,23)),13,Color("#a99da5"))
			else:
				centered(skill.short+" "+("✓" if queued else "!" if ready else str(state.cooldowns[i])),Rect2(center_p+Vector2(-53,65),Vector2(106,25)),12,cast_color)
			if ready:buttons.append({"id":"cast:"+str(i),"rect":Rect2(center_p-Vector2(50,45),Vector2(100,136))})
		else:txt(str(state.attack(i))+" ATK",center_p+Vector2(-22,81),11,GOLD)
		if j==0:icon(3,center_p+Vector2(-36,-31),0.50)
		if state.battle<0:buttons.append({"id":"detail:"+str(i),"rect":Rect2(center_p-Vector2(50,45),Vector2(100,116))})
	if state.battle>=0:
		box(Rect2(792,660,465,119),Color("#2b2530"),GOLD,20)
		button("auto_skills",Rect2(805,673,438,48),"Umiejętności: AUTO" if state.auto_skills else "Umiejętności: RĘCZNIE",true,true)
		centered("Dotknij gotowej postaci (!) • użyje zdolności w rundzie",Rect2(805,730,438,38),14,PAPER)
	else:
		radial_button("formation",Vector2(839,704),"Drużyna",4,true,true)
		radial_button("base",Vector2(1001,704),"Osada",5,state.dungeon<0)
		radial_button("home",Vector2(1164,704),"Wyjście" if state.dungeon>=0 else "Powrót",6,true)
	if toast_time>0:
		var r=Rect2(395,107,680,43)
		box(r,Color("#33282bf2"),GOLD,19)
		centered(toast,r,19,GOLD)
	if state.battle>=0:
		box(Rect2(367,500,546,143),Color("#422f39f4"),Color("#dc9c7d"),24)
		heading_center(state.enemy_data(state.battle).name,Rect2(379,503,522,30),19,GOLD)
		centered(state.result,Rect2(379,534,522,27),16)
		var names:Array=[]
		for i in state.last_casts:names.append(Skills.SKILLS[i].short)
		centered(" • ".join(names) if not names.is_empty() else "Ataki podstawowe",Rect2(379,562,522,27),15,GOLD)
		var labels:Array=[]
		var translated={"burn":"Żar","bleed":"Krew","poison":"Trucizna","vulnerable":"Podatność","shield":"Tarcza","slow":"Spowoln.","renew":"Odnowa","rally":"Hymn"}
		for k in state.statuses:
			labels.append(translated[k]+" "+str(state.statuses[k]))
		centered(" • ".join(labels.slice(0,4)),Rect2(379,592,522,22),13,Color("#d2baba"))
		centered(" • ".join(labels.slice(4)),Rect2(379,614,522,22),13,Color("#afe0bd"))
		if flash>0:effect(iso(Campaign.point(state.enemy_data(state.battle).pos)),state.battle)

func draw_endgame():
	heading("Próby po zakończeniu fabuły",Vector2(214,157),27,GOLD)
	button("trophies",Rect2(842,110,132,44),"Trofea")
	if not state.endgame_unlocked():
		frame_arch(Rect2(225,213,220,375),Color("#28232e"),Color("#a48a61"))
		art(LANDMARK_ART,5,Vector2(335,470),2.2)
		wrapped("Kraina Zaćmienia kryje ostatnią przysięgę. Dokończ Akt VI, aby odblokować wyprawy rosnącej trudności, wyzwania dzienne, trofea i Nową Grę+.",Vector2(475,244),565,22,GOLD,32)
		button("tasks",Rect2(475,464,565,59),"Otwórz dziennik zadań",true,true)
		return
	var near:bool=state.at_settlement()
	var daily:Dictionary=state.daily_info()
	var expedition:Dictionary=state.expedition_info()
	for i in 2:
		var info:Dictionary=daily if i==0 else expedition
		var y:float=205+i*193
		box(Rect2(214,y,852,185),Color("#302a34"),GOLD if info.available else Color("#887566"),14)
		var art_id:int=int(info.get("loot",-1))
		if art_id>=0:art(ITEM_ART,art_id,Vector2(282,y+110),1.2)
		else:icon(3,Vector2(282,y+77),1.3)
		heading(str(info.title),Vector2(344,y+29),21,GOLD)
		var suffix:String=str(info.get("date",""))+" UTC" if i==0 else "%d / 50"%state.expedition_best
		fitted(suffix,Rect2(863,y+7,180,28),14,GOLD)
		wrapped(str(info.description),Vector2(344,y+55),699,16,PAPER,21)
		var reward:Array=info.reward
		fitted("Nagroda: %d zł • %d dr • %d kam • %d EXP • %d pkt"%reward,Rect2(344,y+85,699,24),15,GOLD)
		if art_id>=0:fitted(str(info.get("loot_name",""))+" • "+Kit.label(int(info.get("loot_roll",0))),Rect2(344,y+111,699,24),15,PAPER)
		button("daily_begin" if i==0 else "expedition_begin",Rect2(344,y+139,699,36),"Ukończono" if info.completed else "Wróć do osady" if not near else "Rozpocznij próbę" if info.available else "Niedostępna • sprawdź zasoby",bool(info.available) and near,true)
	button("ng_plus",Rect2(214,605,423,59),"Nowa Gra+ • osobny zapis",true,true)
	button("home",Rect2(650,605,416,59),"Wróć do osady",not near and state.dungeon<0,true)
	fitted("Nagrody po zwycięstwie. Próba dzienna odnawia się o północy UTC; gra działa offline.",Rect2(214,667,852,23),14,GOLD)

func draw_modal():
	buttons=[]
	draw_rect(Rect2(0,0,1280,800),Color(0.025,0.06,0.08,0.77))
	box(Rect2(180,95,920,610),Color("#27232d"),Color("#bbac76"),34)
	if not slot_blocked:button("close",Rect2(990,110,90,44),"Zamknij")
	match modal:
		"slots":
			heading("Wybierz zapis gry",Vector2(234,167),29,GOLD)
			heading_center("3 niezależne kampanie • aktualny slot: "+str(saves.active_slot+1),Rect2(214,176,850,42),18,GOLD)
			for i in 3:
				var info:Dictionary=slot_infos[i] if slot_infos.size()==3 else {"status":"corrupt"}
				var y:float=227+i*115
				var active:bool=i==saves.active_slot and not slot_blocked
				box(Rect2(214,y,852,103),Color("#302a34"),GOLD if active else Color("#887566"),14)
				heading("Slot "+str(i+1)+(" • aktywny" if active else ""),Vector2(231,y+28),21,GOLD)
				var label:String="Pusty — rozpocznij od prologu" if info.status=="empty" else "Nieprawidłowy zapis • chroniony przed nadpisaniem" if info.status=="corrupt" else "Poziom "+str(info.level)+" • "+Campaign.REGIONS[int(info.region)].name
				txt(label+(" • NG+"+str(info.get("ng_plus_tier",0)) if info.status=="ready" and int(info.get("ng_plus_tier",0))>0 else ""),Vector2(231,y+62),17)
				if info.status=="ready" and int(info.dungeon)>=0:txt("Loch: "+Dungeon.MAPS[int(info.dungeon)].name,Vector2(231,y+88),14)
				button("slot_open:"+str(i),Rect2(832,y+23,215,59),"Aktywny" if active else "Nowa gra" if info.status=="empty" else "Wczytaj" if info.status=="ready" else "Niedostępny",not active and info.status!="corrupt" and i!=saves.active_slot,true)
			wrapped(slot_message if not slot_message.is_empty() else "Przy przełączeniu zapisuję poprzednią kampanię. Egzemplarze nigdy nie są automatycznie nadpisywane.",Vector2(231,596),825,16,GOLD,22)
			button("slot_save",Rect2(214,640,390,42),"Zapisz aktywny",not slot_blocked and not first_open,true)
			button("backup",Rect2(620,640,440,42),"Kopia aktywnego zapisu",not slot_blocked and not first_open)
		"intro":
			heading("Witaj w Embervale",Vector2(234,167),31,GOLD)
			txt("Ostatnia iskra",Vector2(234,224),25)
			for j in 5:
				txt(["Dolina zamilkła po pojawieniu się Strażnika Otchłani.","Odbuduj osadę i poprowadź drużynę przez lasy oraz ruiny.","Dotknij terenu, by przesunąć drużynę. Zasoby zbierasz z bliska.","Zbliż się do potwora — otworzy się osobna arena walki.","Szybkość ustala tury. Wybierz atak i cel lub włącz AUTO."][j],Vector2(234,278+j*45),20)
			button("close",Rect2(234,575,330,66),"Rozpocznij wyprawę",true,true)
		"party":
			heading("Drużyna • "+str(state.party.size())+"/4  ·  talenty "+str(state.points),Vector2(214,157),25,GOLD)
			button("formation",Rect2(710,110,264,44),"Podgląd drużyny",true,true)
			txt("Bohaterowie "+str(roster_page*6+1)+"–"+str(mini(roster_page*6+6,Campaign.HEROES.size())),Vector2(214,190),17)
			button("pageprev",Rect2(810,164,119,38),"Wstecz",roster_page>0)
			button("pagenext",Rect2(940,164,128,38),"Dalej",roster_page*6+6<Campaign.HEROES.size())
			for j in range(6):
				var i:int=roster_page*6+j
				if i>=Campaign.HEROES.size():break
				var h:Dictionary=Campaign.HEROES[i]
				var x:float=213+(j%2)*432
				var y:float=211+floori(j/2.0)*150
				box(Rect2(x,y,420,140),Color("#302a34"),Color(h.color),10)
				unit(Vector2(x+33,y+73),i,0,false,0.83)
				txt(h.name+" • "+h.role,Vector2(x+64,y+28),20,GOLD)
				txt("HP %d   ATK %d   Ekw. +%d"%[state.max_hp(i),state.attack(i),state.gear[i]],Vector2(x+64,y+51),14)
				if state.owned.has(i):
					var label:String="FRONT" if state.party[0]==i else "W DRUŻYNIE" if state.party.has(i) else "REZERWA"
					txt(label+" • "+h.talent+" "+str(state.talents[i]),Vector2(x+12,y+82),15,Color("#d4c2a4"))
					button("detail:"+str(i),Rect2(x+12,y+93,396,36),"Rozwój i formacja",true,true)
				else:
					var c:int=state.recruit_cost(i)
					var unlocked:bool=h.region<=state.highest_region()
					txt(h.skill,Vector2(x+12,y+82),14)
					button("recruit:"+str(i),Rect2(x+12,y+93,396,36),"Rekrutuj • %d złota"%c if unlocked and state.at_settlement() else "Wróć do osady" if unlocked else "Odblokuj "+Campaign.REGIONS[h.region].name,state.gold>=c and unlocked and state.at_settlement(),true)
		"formation":
			heading("Drużyna • "+str(state.party.size())+"/4",Vector2(214,157),27,GOLD)
			button("party",Rect2(815,110,159,44),"Bohaterowie")
			txt("Dotknij dwóch aktywnych miejsc, by zmienić szyk; rezerwa: podmień." if state.at_settlement() else "Drużyna jest zablokowana do powrotu do osady.",Vector2(214,193),17,GOLD)
			for col in state.PARTY_CAP:
				var j:int=[1,2,0,3][col]
				var x:float=213+col*214
				var i:int=state.party[j] if j<state.party.size() else -1
				box(Rect2(x,209,204,182),Color("#322933"),GOLD if j in [0,3] or selected_active_slot==j else Color("#887566"),16)
				if i>=0:
					unit(Vector2(x+49,309),i,0,false,.83)
					txt(Campaign.HEROES[i].name,Vector2(x+85,239),18,GOLD)
					txt("HP "+str(state.max_hp(i)),Vector2(x+85,265),14)
					txt("ATK "+str(state.attack(i)),Vector2(x+85,287),14)
					txt("SPD "+str(state.hero_speed(i)),Vector2(x+85,309),14)
					centered("FRONT • +2 OBR" if j in [0,3] else "TYŁ • dystans +5%",Rect2(x+5,312,194,24),13,GOLD)
				else:
					centered("Wolne miejsce",Rect2(x+8,236,190,89),17)
					centered("FRONT" if j in [0,3] else "TYŁ",Rect2(x+5,312,194,24),13)
				button("swap:"+str(j),Rect2(x+9,340,186,42),("Podmień" if i>=0 else "Dodaj") if selected_reserve>=0 else ("Wybrane" if selected_active_slot==j else "Przesuń" if selected_active_slot>=0 else "Wybierz") if i>=0 else "Wolne",state.at_settlement() and ((selected_reserve>=0 and j<=state.party.size()) or i>=0),true)
			heading("Rezerwa",Vector2(214,422),21,GOLD)
			var reserves:Array=state.owned.filter(func(n):return not state.party.has(n))
			if reserves.is_empty():txt("Brak rezerwy. Zrekrutuj bohaterów w osadzie.",Vector2(214,467),17)
			for j in reserves.size():
				var i:int=reserves[j]
				var x:float=214+(j%5)*172
				var y:float=435+floori(j/5.0)*100
				box(Rect2(x,y,164,92),Color("#503a3c") if selected_reserve==i else Color("#322933"),GOLD if selected_reserve==i else Color("#887566"),12)
				unit(Vector2(x+33,y+59),i,0,false,.51)
				txt(Campaign.HEROES[i].name,Vector2(x+62,y+26),15,GOLD)
				txt("SPD "+str(state.hero_speed(i)),Vector2(x+62,y+46),13)
				button("reserve_pick:"+str(i),Rect2(x+8,y+56,148,30),"Wybrany" if selected_reserve==i else "Wybierz",state.at_settlement(),true)
			if not state.at_settlement():button("home",Rect2(214,645,855,39),"Wróć do osady",true,true)
			else:txt("Front: ciosy wręcz +8%, OBR +2. Tył: dystans +5%, wręcz −15%; łucznicy omijają front.",Vector2(214,668),14)
		"hero":
			var i:int=selected_hero
			var h:Dictionary=Campaign.HEROES[i]
			heading(h.name+" • "+h.role,Vector2(214,157),28,GOLD)
			button("skilltree",Rect2(488,110,169,44),"Drzewko",true,true)
			button("attributes",Rect2(668,110,162,44),"Atrybuty",true,true)
			button("party",Rect2(842,110,132,44),"Drużyna")
			frame_arch(Rect2(213,200,234,420),Color("#29232e"),Color(h.color).lerp(GOLD,.40))
			unit(Vector2(330,430),i,0,false,2.4)
			centered(h.role,Rect2(220,450,220,36),21,GOLD)
			centered("HP "+str(state.max_hp(i))+"  ATK "+str(state.attack(i)),Rect2(220,490,220,34),19)
			centered("Ekwipunek +"+str(state.gear[i]),Rect2(220,530,220,34),17)
			txt(h.skill,Vector2(478,192),15)
			txt(Skills.SKILLS[i].name+" • "+str(Skills.SKILLS[i].cd)+" rund odpoczynku",Vector2(478,220),17,Color(Skills.SKILLS[i].color))
			txt(Skills.SKILLS[i].desc,Vector2(230,683),15,GOLD)
			txt("Punkty talentów: "+str(state.points),Vector2(478,245),22,GOLD)
			var master:String=state.specialization(i)
			centered(master if not master.is_empty() else "Drzewko • "+str(state.tree_rank(i,0)+state.tree_rank(i,1))+"/5 węzłów",Rect2(220,568,220,32),15,GOLD)
			button("companion_detail:"+str(i),Rect2(214,626,235,42),"Historia bohatera",true,true)
			box(Rect2(477,262,591,103),Color("#2f2933"),Color("#9d8769"),10)
			txt(h.talent+"  "+str(state.talents[i])+"/3",Vector2(493,291),22,GOLD)
			txt(h.passive,Vector2(493,320),17)
			button("talent:"+str(i),Rect2(869,276,184,70),"Rozwiń • 1 pkt",state.points>0 and state.talents[i]<3,true)
			box(Rect2(477,377,591,103),Color("#2f2933"),Color("#9d8769"),10)
			txt("Witalność  "+str(state.vitality[i])+"/3",Vector2(493,406),22,GOLD)
			txt("+14 maks. HP / poziom • wymaga talentu",Vector2(493,436),15)
			button("vital:"+str(i),Rect2(869,391,184,70),"Rozwiń • 1 pkt",state.points>0 and state.talents[i]>0 and state.vitality[i]<3,true)
			var c:int=20+int(state.gear[i])*20
			button("inventory",Rect2(477,494,591,52),"Ekwipunek • broń / pancerz / amulet",true,true)
			button("front:"+str(i),Rect2(477,558,284,58),"Ustaw na froncie",state.at_settlement() and state.party.has(i) and state.party[0]!=i)
			button("toggle:"+str(i),Rect2(773,558,295,58),"Do rezerwy" if state.party.has(i) else "Do drużyny",state.at_settlement() and (state.party.size()>1 if state.party.has(i) else state.party.size()<state.PARTY_CAP))
			txt("Zmiana szyku i wymiana tylko w osadzie.",Vector2(477,654),16,Color("#c3b6a2"))
		"skilltree":
			var hero:int=selected_hero
			var spec:String=state.specialization(hero)
			heading("Drzewko • "+Campaign.HEROES[hero].name,Vector2(214,157),26,GOLD)
			button("heroback",Rect2(842,110,132,44),"Bohater")
			button("tree_reset_prompt",Rect2(628,110,200,44),"Reset • "+str(state.tree_invested(hero))+" pkt",state.can_reset_tree(hero))
			txt("Poziom "+str(state.level)+" • Wolne punkty: "+str(state.points)+" • "+(spec if not spec.is_empty() else "Jedna specjalizacja na bohatera"),Vector2(214,195),18)
			for branch in 2:
				var path:Dictionary=Classes.PATHS[hero][branch]
				var color:Color=FX.color_for(path.icon)
				var x:float=214+branch*432
				var rank:int=state.tree_rank(hero,branch)
				box(Rect2(x,212,418,442),Color("#211d26"),GOLD if rank==3 else color,16)
				heading_center(path.name,Rect2(x+8,218,402,38),21,color)
				for n in 3:
					var node:Array=path.nodes[n]
					var y:float=269+n*124
					var learned:bool=n<rank
					var next:bool=n==rank
					var available:bool=next and state.can_learn_tree(hero,branch)
					if n>0:draw_line(Vector2(x+35,y-30),Vector2(x+35,y+18),color if n<=rank else Color("#5b515c"),4,true)
					box(Rect2(x+10,y,397,111),Color("#3d3a33") if learned else Color("#342b36"),GOLD if learned or available else Color("#635260"),12)
					medallion(Vector2(x+35,y+33),19,learned or available)
					centered("✓" if learned else str(n+1),Rect2(x+20,y+18,30,30),18,color)
					txt(String(node[0]),Vector2(x+61,y+23),19,GOLD if learned else PAPER)
					wrapped(String(node[1]),Vector2(x+61,y+47),330,14,PAPER,19)
					var label:String="Odblokowany" if learned else "Specjalizacja zajęta" if n==2 and state.tree_rank(hero,1-branch)==3 else "Najpierw poprzedni węzeł" if not next else "Wymaga poz. "+str(Classes.LEVELS[n]) if state.level<Classes.LEVELS[n] else "Odblokuj • "+str(Classes.COSTS[n])+" pkt" if state.points>=Classes.COSTS[n] else "Potrzeba "+str(Classes.COSTS[n])+" pkt"
					button("tree_learn:"+str(branch)+":"+str(n),Rect2(x+61,y+74,331,30),label,available,true)
			centered("Poziomy 2 / 5 / 8 • Wydajesz te same punkty co na atrybuty • Reset w osadzie",Rect2(214,662,848,26),14)
		"tree_reset":
			heading("Zresetować drzewko?",Vector2(214,157),26,GOLD)
			wrapped("Bohater: "+Campaign.HEROES[selected_hero].name+". Otrzymasz z powrotem "+str(state.tree_invested(selected_hero))+" pkt. Atrybuty, stary talent, przedmioty i postęp pozostaną bez zmian.",Vector2(238,247),796,22,PAPER,35)
			button("tree_reset_confirm",Rect2(238,437,386,64),"Resetuj i zwróć punkty",state.can_reset_tree(selected_hero),true)
			button("skilltree",Rect2(648,437,386,64),"Anuluj",true)

		"attributes":
			var hero:int=selected_hero
			heading("Atrybuty • "+Campaign.HEROES[hero].name,Vector2(214,157),26,GOLD)
			button("heroback",Rect2(842,110,132,44),"Bohater")
			txt("Wolne punkty: "+str(state.points)+" • HP "+str(state.max_hp(hero))+"   ATK "+str(state.attack(hero))+"   OBR "+str(state.defense(hero))+"   KRYT "+str(state.critical_chance(hero))+"%",Vector2(214,195),20)
			for i in 6:
				var attr:Dictionary=Tactics.ATTRIBUTES[i]
				var x:float=214+(i%2)*432
				var y:float=216+floori(i/2.0)*152
				box(Rect2(x,y,418,140),Color("#322933"),GOLD,16)
				heading(attr.name+"  "+str(10+state.attribute(hero,i)),Vector2(x+15,y+31),20,GOLD)
				wrapped(attr.desc,Vector2(x+15,y+60),385,15)
				button("attribute:"+str(i),Rect2(x+15,y+91,388,37),"+1 • "+str(state.attribute(hero,i))+"/10",state.points>0 and state.attribute(hero,i)<state.ATTRIBUTE_CAP,true)
		"inventory":
			var hero:int=selected_hero
			heading("Ekwipunek • "+Campaign.HEROES[hero].name,Vector2(214,157),26,GOLD)
			button("gear_sets",Rect2(665,110,158,44),"Zestawy")
			button("heroback",Rect2(835,110,143,44),"Bohater")
			for slot in 3:
				var x:float=213+slot*289
				var index:int=hero*3+slot
				var id:int=state.equipment[index]
				box(Rect2(x,198,276,106),Color("#352a36"),GOLD if selected_slot==slot else Color("#8d7a65"),16)
				heading(Loot.SLOTS[slot],Vector2(x+13,224),18)
				if id>=0:
					art(ITEM_ART,id,Vector2(x+34,279),.82)
					txt(Loot.ITEMS[id].name,Vector2(x+62,258),14,Color(Loot.COLORS[Loot.ITEMS[id].rarity]))
					txt(Kit.label(state.equipment_rolls[index]),Vector2(x+62,280),12)
				else:txt("Pusty slot",Vector2(x+13,271),16,Color("#aaa3a6"))
				buttons.append({"id":"slot:"+str(slot),"rect":Rect2(x,198,276,106)})
			var items:Array=state.variants_for_slot(selected_slot)
			var pages:int=maxi(1,ceili(items.size()/6.0))
			inventory_page=clampi(inventory_page,0,pages-1)
			if items.is_empty():centered("Brak przedmiotów tego typu. Pokonuj wrogów i otwieraj skrzynie.",Rect2(213,342,854,90),19)
			for j in mini(6,items.size()-inventory_page*6):
				var entry:Dictionary=items[inventory_page*6+j]
				var i:int=entry.id;var roll:int=entry.roll
				var h:Dictionary=Loot.ITEMS[i]
				var x:float=213+(j%2)*432
				var y:float=317+floori(j/2.0)*98
				var rarity:Color=Color(Loot.COLORS[h.rarity])
				box(Rect2(x,y,420,93),Color("#2b2630"),rarity,15)
				art(ITEM_ART,i,Vector2(x+38,y+66),.95)
				txt(h.name,Vector2(x+68,y+22),16,rarity)
				txt(Kit.label(roll)+" • "+str(entry.free)+"/"+str(entry.count)+" wolne",Vector2(x+68,y+39),12,PAPER)
				var delta:Dictionary=state.preview_variant(hero,selected_slot,i,roll)
				txt("Δ %s ATK  %s HP  %s OBR"%[signed_stat(delta.atk),signed_stat(delta.hp),signed_stat(delta.def)],Vector2(x+68,y+57),12,GOLD)
				txt(Kit.SETS[delta.set].name+" • "+str(delta.set_after)+"/3" if delta.set>=0 else "Stuknij nazwę: szczegóły",Vector2(x+68,y+76),12,PAPER)
				buttons.append({"id":"item_detail:"+str(i)+":"+str(roll),"rect":Rect2(x,y,270,93)})
				buttons.append({"id":"item_detail:"+str(i)+":"+str(roll),"rect":Rect2(x+270,y,150,42)})
				button("wear_variant:"+str(i)+":"+str(roll),Rect2(x+272,y+43,80,40),"Załóż",entry.free>0,true)
				button("sell_variant:"+str(i)+":"+str(roll),Rect2(x+356,y+43,58,40),"Sprz.",entry.free>0)
			button("inventory_prev",Rect2(214,612,150,24),"Wstecz",inventory_page>0)
			centered("Egzemplarze • "+str(inventory_page+1)+" / "+str(pages)+" • Δ względem założonego",Rect2(375,608,540,28),12)
			button("inventory_next",Rect2(915,612,150,24),"Dalej",inventory_page+1<pages)
			var c:int=20+int(state.gear[hero])*20
			button("removeitem",Rect2(214,641,300,42),"Zdejmij wybrany slot",state.equipment[hero*3+selected_slot]>=0)
			button("gear:"+str(hero),Rect2(526,641,539,42),"Wzmocnij bohatera +%d • %d złota + 5 kam."%[state.gear[hero],c],state.gold>=c and state.stone>=5 and state.gear[hero]<5,true)
		"item_detail":
			var hero:int=selected_hero;var id:int=selected_item_id;var roll:int=selected_item_roll
			if not Kit.valid(id,roll):return
			var h:Dictionary=Loot.ITEMS[id]
			var col:Color=Color(Loot.COLORS[h.rarity])
			var delta:Dictionary=state.preview_variant(hero,int(h.slot),id,roll)
			heading(h.name,Vector2(214,157),25,col)
			button("inventory_back",Rect2(835,110,143,44),"Ekwipunek")
			button("temper_open",Rect2(666,110,157,44),"Kuźnia",state.at_settlement() and state.village_buildings[3]>0 and state.available(id,roll)>0,true)
			frame_arch(Rect2(214,208,240,361),Color("#29232e"),col)
			art(ITEM_ART,id,Vector2(334,411),2.6)
			centered(Loot.RARITIES[h.rarity],Rect2(222,430,224,36),20,col)
			wrapped(Kit.label(roll),Vector2(234,497),206,16,GOLD,23)
			centered(str(state.available(id,roll))+"/"+str(state.variant_count(id,roll))+" wolne",Rect2(221,532,225,27),15)
			txt("Porównanie po założeniu (zestawy wliczone)",Vector2(478,208),19,GOLD)
			var keys:Array=["atk","hp","def","speed","crit_chance"]
			var names:Array=["ATK","HP","OBR","SPD","KRYT %"]
			for j in keys.size():
				var x:float=478+j*116
				box(Rect2(x,224,107,64),Color("#322933"),Color("#807061"),10)
				centered(names[j],Rect2(x,227,107,24),13)
				centered(signed_stat(delta[keys[j]]),Rect2(x,251,107,30),20,Color("#a8e1ae") if delta[keys[j]]>0 else Color("#ec998c") if delta[keys[j]]<0 else PAPER)
			var old:int=state.equipment[hero*3+int(h.slot)]
			wrapped("Aktualnie: "+(Loot.ITEMS[old].name+" • "+Kit.label(state.equipment_rolls[hero*3+int(h.slot)]) if old>=0 else "pusty slot"),Vector2(478,310),580,14,PAPER,19)
			wrapped(h.desc+ (" • "+Tactics.WEAPON_SKILLS[id].name+": "+Tactics.WEAPON_SKILLS[id].desc if Tactics.WEAPON_SKILLS.has(id) else ""),Vector2(478,351),580,15,PAPER,21)
			if Kit.LEGENDARY.has(id):wrapped(Kit.LEGENDARY[id],Vector2(478,403),580,16,col,21)
			if delta.set>=0:
				var set_info:Dictionary=Kit.SETS[delta.set]
				heading(set_info.name+" • "+str(delta.set_before)+" → "+str(delta.set_after)+"/3",Vector2(478,472),18,GOLD)
				txt("2 części: "+set_info.desc2+"    •    3 części: "+set_info.desc3,Vector2(478,500),14)
				var parts:Array=[]
				for item in set_info.ids:parts.append(("✓ " if state.equipment.slice(hero*3,hero*3+3).has(item) else "○ ")+Loot.ITEMS[item].name)
				wrapped(" · ".join(parts),Vector2(478,527),580,14,PAPER,20)
			var changes:Array=[]
			var effects={"first":"1. cios","crit":"co 3 rundy","burn":"żar","frost":"mróz","regen":"regeneracja","ward":"osłona","thorns":"odbicie","healing":"leczenie","leech":"wysysanie"}
			for key in effects:
				if delta[key]!=0:changes.append(effects[key]+" "+signed_stat(delta[key]))
			if not changes.is_empty():wrapped("Zmiana efektów: "+" · ".join(changes),Vector2(478,580),580,14,GOLD,19)
			button("wear_variant:"+str(id)+":"+str(roll),Rect2(214,635,422,48),"Załóż ten egzemplarz",state.available(id,roll)>0,true)
			button("sell_variant:"+str(id)+":"+str(roll),Rect2(648,635,420,48),"Sprzedaj • "+str(Kit.value(id,roll))+" zł",state.available(id,roll)>0)
		"gear_sets":
			heading("Zestawy • "+Campaign.HEROES[selected_hero].name,Vector2(214,157),26,GOLD)
			button("inventory_back",Rect2(835,110,143,44),"Ekwipunek")
			for j in Kit.SETS.size():
				var set_info:Dictionary=Kit.SETS[j];var count:int=Kit.set_count(state.equipment,selected_hero,j)
				var x:float=214+j%2*432;var y:float=202+floori(j/2.0)*156
				box(Rect2(x,y,418,146),Color("#332b33"),GOLD if count>=2 else Color("#75665d"),12)
				heading(set_info.name+"  "+str(count)+"/3",Vector2(x+14,y+27),18,GOLD)
				for k in 3:
					var item:int=set_info.ids[k];var equipped:bool=state.equipment.slice(selected_hero*3,selected_hero*3+3).has(item)
					art(ITEM_ART,item,Vector2(x+32+k*72,y+94),.65,1.0,Color.WHITE if equipped else Color("#777781"))
					if equipped:centered("✓",Rect2(x+14+k*72,y+94,36,23),15,GOLD)
				wrapped("2: "+set_info.desc2,Vector2(x+224,y+61),184,14,GOLD if count>=2 else PAPER,19)
				wrapped("3: "+set_info.desc3,Vector2(x+224,y+100),184,14,GOLD if count>=3 else PAPER,19)
			centered("Premie działają na konkretnym bohaterze, także w trybie AUTO.",Rect2(214,668,850,26),14)

		"gate":
			var d:Dictionary=Dungeon.MAPS[selected_gate]
			heading(d.name,Vector2(214,157),27,GOLD)
			frame_arch(Rect2(214,207,265,366),Color("#28232e"),Color("#ac93cd"))
			art(LANDMARK_ART,0,Vector2(347,489),2.65)
			heading_center("Wejście do lochu",Rect2(230,511,234,35),17)
			txt(d.desc,Vector2(518,246),18)
			txt("%d przeciwników • %d skrzyń • %d pułapek"%[Dungeon.enemy_ids(selected_gate).size(),Dungeon.chest_ids(selected_gate).size(),Dungeon.trap_ids(selected_gate).size()],Vector2(518,290),19,GOLD)
			txt("Pokonaj wszystkich strażników, by wyzwać bossa.",Vector2(518,332),17)
			txt("Łupy: broń, pancerz i rzadkie amulety.",Vector2(518,368),17)
			var unlocked:bool=state.dungeon_unlocked(selected_gate)
			if not unlocked:
				txt("Wymaga odkrycia: "+(Frontier.site(Frontier.ids(selected_gate)[2]).name if selected_gate>=4 else Campaign.DISCOVERIES[d.required].name),Vector2(518,415),16,Color("#e3b58a"))
			else:
				txt("Loch oczyszczony — możesz wrócić." if state.dungeon_cleared(selected_gate) else "Wstęp odblokowany",Vector2(518,415),18,GOLD)
			button("enter:"+str(selected_gate),Rect2(518,493,524,65),"Wejdź do lochu",unlocked,true)
			txt("W środku dotykaj podłogi: drużyna omija ściany.",Vector2(518,602),16)
		"base":
			heading("Osada • budowa i produkcja",Vector2(214,157),26,GOLD)
			button("village_hub",Rect2(788,110,186,44),"Żywa osada",true,true)
			button("endgame",Rect2(600,110,176,44),"Próby",true,state.endgame_unlocked())
			txt("Co 20 s otrzymujesz zasoby. Twierdza umożliwia wyższe poziomy.",Vector2(214,190),17)
			for i in Campaign.BUILDINGS.size():
				var b:Dictionary=Campaign.BUILDINGS[i]
				var y:float=211+i*84
				box(Rect2(211,y,858,78),Color("#2f2933"),Color("#9d8769"),10)
				txt(b.name+" • poziom "+str(state.building_levels[i]),Vector2(228,y+29),21,GOLD)
				txt(b.effect,Vector2(228,y+56),16)
				var c:Array=state.cost(i)
				button("upgrade:"+str(i),Rect2(709,y+14,343,54),"%d zł  /  %d dr  /  %d kam"%c,state.gold>=c[0] and state.wood>=c[1] and state.stone>=c[2] and state.building_levels[i]<5 and (i==0 or state.building_levels[i]<=state.building_levels[0]),true)
			button("research",Rect2(211,646,420,43),"Akademia i badania",true,true)
			button("facilities",Rect2(643,646,426,43),"Handel i warsztat",true,true)
		"village_list":
			heading("Mieszkańcy Embervale",Vector2(214,157),27,GOLD)
			button("village_page",Rect2(794,110,180,44),"Nowi mieszkańcy" if village_page==0 else "Poprzedni")
			txt("Wybierz postać, aby podejść i porozmawiać.",Vector2(214,190),17)
			if village_page==0:
				for i in 3:
					var v:Dictionary=Economy.VILLAGERS[i]
					var y:float=220+i*147
					box(Rect2(213,y,855,133),Color("#302831"),GOLD,18)
					art(HERO_ART,int(v.art),Vector2(275,y+110),1.25)
					txt(v.name+" • "+v.role,Vector2(348,y+36),22,GOLD)
					txt(v.desc,Vector2(348,y+64),16)
					button("villager:"+str(i),Rect2(348,y+81,350,42),"Podejdź / porozmawiaj",true,true)
			else:
				for j in 4:
					var i:int=j+3;var v:Dictionary=Economy.VILLAGERS[i]
					var x:float=214+j%2*432;var y:float=219+floori(j/2.0)*218
					box(Rect2(x,y,418,205),Color("#302831"),GOLD,18)
					art(HERO_ART,int(v.art),Vector2(x+67,y+139),1.42)
					txt(v.name,Vector2(x+130,y+36),20,GOLD)
					txt(v.role,Vector2(x+130,y+66),17)
					wrapped(v.desc,Vector2(x+130,y+96),265,15,PAPER,21)
					button("villager:"+str(i),Rect2(x+15,y+153,386,44),"Podejdź / porozmawiaj",true,true)
		"village_hub":
			heading("Embervale • żywa osada",Vector2(214,157),26,GOLD)
			button("base",Rect2(842,110,132,44),"Budynki")
			button("village_contracts",Rect2(644,110,185,44),"Zlecenia osady",true,true)
			txt("Pracownicy: "+str(state.workers_assigned())+"/"+str(state.worker_total)+" • Mikstury: "+str(state.potions)+" • "+("Karawana gotowa do odbioru" if state.caravan_ready() else "Osada rozwija się podczas gry"),Vector2(214,195),17)
			for i in 4:
				var b:Dictionary=Village.BUILDINGS[i];var x:float=214+i%2*432;var y:float=219+floori(i/2.0)*222
				var level_now:int=state.village_buildings[i]
				box(Rect2(x,y,418,207),Color("#302831"),GOLD if level_now>0 else Color("#76665d"),18)
				art(LANDMARK_ART,b.art,Vector2(x+58,y+115),1.18,1.0,Color.WHITE if level_now>0 else Color("#81818c"))
				txt(b.name+" • "+str(level_now)+"/3",Vector2(x+116,y+31),20,GOLD)
				wrapped(b.desc,Vector2(x+116,y+62),288,15,PAPER,20)
				var cost:Array=state.village_cost(i)
				var label:String="Maks. poziom" if level_now>=3 else "Wymaga warsztatu" if i==3 and state.facilities[1]<=0 else "Wymaga twierdzy "+str(level_now+1) if level_now>=state.building_levels[0] else ("Zbuduj" if level_now==0 else "Ulepsz")+" • %d zł / %d dr / %d kam"%cost
				button("vbuild:"+str(i),Rect2(x+14,y+122,390,36),label,state.can_build_village(i),true)
				button("vservice:"+str(i),Rect2(x+14,y+165,390,34),["Pracownicy","Mikstury","Karawany","Kuźnia"][i],true)
			if not state.at_settlement():button("home",Rect2(214,670,850,28),"Wróć do osady, aby zarządzać",true,true)
		"workers":
			heading("Pracownicy osady",Vector2(214,157),26,GOLD)
			button("village_hub",Rect2(842,110,132,44),"Osada")
			txt("Zatrudnieni "+str(state.worker_total)+"/"+str(state.worker_capacity())+" • Wolni: "+str(state.worker_total-state.workers_assigned())+" • Premie co 20 s gry",Vector2(214,192),18)
			var output:Array=state.worker_output()
			for i in 3:
				var job:Dictionary=Village.JOBS[i];var y:float=225+i*125
				box(Rect2(214,y,850,113),Color("#302831"),GOLD,15)
				unit(Vector2(276,y+91),int(job.art),0,false,1.05)
				heading(job.name+"  "+str(state.workers[i])+"/"+str(state.worker_limit(i)),Vector2(338,y+33),22,GOLD)
				txt("+"+str(state.workers[i]*job.rate)+" "+job.resource+" / 20 s",Vector2(338,y+69),17)
				button("worker_minus:"+str(i),Rect2(720,y+24,134,64),"−1",state.can_assign(i,-1))
				button("worker_plus:"+str(i),Rect2(869,y+24,179,64),"+1",state.can_assign(i,1),true)
			var payment:Array=state.worker_cost()
			button("hire_worker",Rect2(214,604,850,60),"Zatrudnij pracownika • %d zł / %d dr / %d kam"%payment,state.can_hire(),true)
			centered("Liczbę miejsc zwiększa Dom osadników; role zależą od tartaku, kopalni i targu.",Rect2(214,670,850,26),14)
		"infirmary":
			heading("Lazaret • zapasy na wyprawę",Vector2(214,157),26,GOLD)
			button("village_hub",Rect2(842,110,132,44),"Osada")
			frame_arch(Rect2(214,222,250,375),Color("#29232e"),Color("#96cda1"))
			art(LANDMARK_ART,Village.BUILDINGS[1].art,Vector2(340,438),2.65)
			centered("Mikstury",Rect2(224,451,230,41),22,GOLD)
			centered(str(state.potions)+" / "+str(state.potion_capacity()),Rect2(224,496,230,42),28)
			wrapped("Każda mikstura przywraca "+str(state.potion_percent())+"% maksymalnego HP wszystkim żywym bohaterom. Używaj przyciskiem Mikstura w lochu, poza walką. Nie wskrzesza poległych.",Vector2(489,245),557,20,PAPER,30)
			button("brew",Rect2(489,408,557,65),"Uwarz • 8 zł / 4 dr / 3 kam",state.can_brew(),true)
			centered("Uwarzono łącznie: "+str(state.brewed_total),Rect2(489,486,557,42),18)
			centered("Zbuduj Lazaret w osadzie." if state.village_buildings[1]==0 else "Ulepszenia zwiększają limit i leczenie.",Rect2(489,544,557,40),16,GOLD)
		"caravan":
			heading("Karawany handlowe",Vector2(214,157),26,GOLD)
			button("village_hub",Rect2(842,110,132,44),"Osada")
			var active:bool=state.caravan_route>=0
			box(Rect2(214,199,850,94),Color("#302831"),GOLD,14)
			if active:
				var route:Dictionary=Village.ROUTES[state.caravan_route]
				txt(route.name+" • "+("Gotowa do odbioru" if state.caravan_ready() else str(ceili(state.caravan_remaining))+" s do powrotu"),Vector2(232,225),18,GOLD)
				hpbar(Vector2(232,246),455,1.0-state.caravan_remaining/route.seconds)
				button("caravan_claim",Rect2(712,216,334,57),"Odbierz zapasy",state.can_claim_caravan(),true)
			else:txt("Brak aktywnej karawany • ukończone "+str(state.caravan_completed),Vector2(232,247),19,GOLD)
			for i in Village.ROUTES.size():
				var r:Dictionary=Village.ROUTES[i];var x:float=214+i%2*432;var y:float=306+floori(i/2.0)*172
				box(Rect2(x,y,418,161),Color("#302831"),GOLD,14)
				txt(r.name,Vector2(x+15,y+28),18,GOLD)
				txt("Koszt: %d zł / %d dr / %d kam"%r.cost,Vector2(x+15,y+55),15)
				txt("Zysk: %d zł / %d dr / %d kam"%r.reward,Vector2(x+15,y+81),15)
				var label:String="Karawanseraj "+str(r.level) if state.village_buildings[2]<r.level else "Wymaga krainy "+str(r.region+1) if state.highest_region()<r.region else "Wyślij • "+str(r.seconds)+" s"
				button("caravan_send:"+str(i),Rect2(x+15,y+109,388,42),label,state.can_send_caravan(i),true)
			centered("Czas płynie podczas gry poza walką. Nagrodę odbierz po powrocie do osady.",Rect2(214,660,850,26),14)
		"forge":
			heading("Kuźnia reliktów",Vector2(214,157),26,GOLD)
			button("village_hub",Rect2(842,110,132,44),"Osada")
			frame_arch(Rect2(214,222,250,375),Color("#29232e"),GOLD)
			art(LANDMARK_ART,Village.BUILDINGS[3].art,Vector2(340,438),2.65)
			centered("Poziom "+str(state.village_buildings[3])+"/3",Rect2(224,470,230,41),21,GOLD)
			wrapped("Wybierz wolny egzemplarz w ekwipunku. Nasyć standardowy przedmiot wybraną właściwością lub podnieś stopień istniejącej. Nie przekroczysz rzadkości i poziomu kuźni. Noszony przedmiot najpierw zdejmij.",Vector2(489,242),557,20,PAPER,29)
			button("inventory",Rect2(489,447,557,63),"Przejdź do ekwipunku",true,true)
			centered("Ulepszone egzemplarze: "+str(state.tempered_total),Rect2(489,523,557,42),18)
		"temper":
			var id:int=selected_item_id;var roll:int=selected_item_roll
			if not Kit.valid(id,roll):return
			heading("Kuźnia • "+Loot.ITEMS[id].name,Vector2(214,157),26,GOLD)
			button("item_detail_back",Rect2(842,110,132,44),"Przedmiot")
			txt("Aktualnie: "+Kit.label(roll)+" • Wolne: "+str(state.available(id,roll)),Vector2(214,195),18)
			var kinds:Array=Array(range(6)) if roll==0 else [Kit.trait_index(roll)]
			for n in kinds.size():
				var kind:int=kinds[n];var next:int=state.temper_target(id,roll,kind);var x:float=214+n%2*432;var y:float=219+floori(n/2.0)*148
				box(Rect2(x,y,418,138),Color("#302831"),GOLD,14)
				if next<0:
					centered("Maksymalny stopień rzadkości",Rect2(x+12,y+30,394,70),18);continue
				txt(Kit.label(next),Vector2(x+14,y+32),18,GOLD)
				txt("Koszt: %d zł / %d dr / %d kam"%state.temper_cost(id,roll),Vector2(x+14,y+61),15)
				button("temper_kind:"+str(kind),Rect2(x+14,y+82,390,46),"Nasyć" if roll==0 else "Wzmocnij",state.can_temper(id,roll,kind),true)
			centered("Kuźnia I: stopień I • II: stopień II • III: stopnie III–IV, przy odpowiedniej rzadkości",Rect2(214,665,850,25),14)
		"village_contracts":
			heading("Tablica zleceń osady",Vector2(214,157),26,GOLD)
			button("village_hub",Rect2(842,110,132,44),"Osada")
			for i in Village.CONTRACTS.size():
				var contract:Dictionary=Village.CONTRACTS[i];var x:float=214+i%2*432;var y:float=204+floori(i/2.0)*156
				var phase:int=state.village_contracts[i]
				box(Rect2(x,y,418,148),Color("#302831"),GOLD if phase==2 else Color("#786856"),14)
				txt(contract.name,Vector2(x+14,y+27),19,GOLD)
				wrapped(contract.desc,Vector2(x+14,y+52),389,15,PAPER,20)
				txt("Nagroda: %d zł • %d EXP"%contract.reward,Vector2(x+14,y+84),14)
				var ready:bool=state.village_contract_ready(i)
				button("vcontract:"+str(i),Rect2(x+14,y+99,390,42),"Przyjmij" if phase==0 else "Zakończono" if phase==2 else "Odbierz nagrodę" if ready else "W trakcie",state.at_settlement() and (phase==0 or ready),true)

		"villager":
			var v:Dictionary=Economy.VILLAGERS[selected_villager]
			heading(v.name+" • "+v.role,Vector2(214,157),27,GOLD)
			art(HERO_ART,int(v.art),Vector2(322,435),2.6)
			txt(v.desc,Vector2(446,223),16,GOLD)
			if selected_villager<2:
				var available_now:bool=state.facilities[selected_villager]>0
				txt("Wszystko gotowe do pracy." if available_now else "Zbuduj odpowiedni budynek, by rozpocząć.",Vector2(446,286),20)
				button("market" if selected_villager==0 else "workshop",Rect2(446,330,595,60),"Kup przedmioty i surowce" if selected_villager==0 else "Wytwarzaj przedmioty",available_now,true)
				if selected_villager==0:button("vendor_sell",Rect2(446,408,595,60),"Sprzedaj wolne przedmioty",available_now)
				button("facilities",Rect2(446,486,595,60),"Rozbuduj osadę",true,true)
			elif selected_villager==2:
				for i in range(3):
					var contract:Dictionary=Economy.CONTRACTS[i]
					var y:float=256+i*132
					box(Rect2(446,y,620,120),Color("#312a34"),GOLD,14)
					txt(contract.name,Vector2(461,y+25),18,GOLD)
					txt(contract.desc,Vector2(461,y+49),15)
					txt("Nagroda: %d zł • %d EXP"%contract.reward,Vector2(461,y+72),14)
					var phase:int=state.contracts[i]
					button("contract:"+str(i),Rect2(780,y+76,272,36),"Przyjmij" if phase==0 else "Zakończono" if phase==2 else "Odbierz" if state.contract_ready(i) else "W trakcie",phase==0 or state.contract_ready(i),true)
			else:
				var service:int=selected_villager-3
				button("vservice:"+str(service),Rect2(446,330,595,60),["Zarządzaj pracownikami","Przygotuj mikstury","Wyślij karawanę","Ulepszaj wyposażenie"][service],true,true)
				if selected_villager==3:button("village_contracts",Rect2(446,408,595,60),"Tablica zleceń",true,true)
				button("village_hub",Rect2(446,486,595,60),"Rozbuduj osadę",true,true)
		"vendor_sell":
			heading("Rowan • sprzedaż wyposażenia",Vector2(214,157),25,GOLD)
			button("market",Rect2(842,110,132,44),"Kupno")
			txt("Sprzedaje wolny egzemplarz o najniższym stopniu • złoto "+str(state.gold),Vector2(214,192),17)
			for j in range(8):
				var i:int=vendor_page*8+j
				if i>=Loot.ITEMS.size():break
				var item:Dictionary=Loot.ITEMS[i]
				var x:float=213+j%2*432
				var y:float=216+floori(j/2.0)*100
				box(Rect2(x,y,420,92),Color("#312a34"),Color(Loot.COLORS[item.rarity]),12)
				art(ITEM_ART,i,Vector2(x+34,y+65),.9)
				txt(item.name,Vector2(x+68,y+26),16)
				txt("Wolne: "+str(state.available(i)),Vector2(x+68,y+49),14)
				button("sell:"+str(i),Rect2(x+269,y+44,140,38),str(Kit.value(i,state.weakest_variant(i)))+" zł" if state.available(i)>0 else "Brak",state.available(i)>0,true)
			button("vendorprev",Rect2(213,636,200,45),"Wstecz",vendor_page>0)
			centered(str(vendor_page+1)+"/2",Rect2(426,636,433,45),17)
			button("vendornext",Rect2(869,636,200,45),"Dalej",vendor_page<1)
		"facilities":
			heading("Rozbudowa osady",Vector2(214,157),28,GOLD)
			button("base",Rect2(842,110,132,44),"Osada")
			txt("Nowe budynki • poziom Twierdzy ogranicza rozwój",Vector2(214,193),17)
			for i in range(3):
				var f:Dictionary=Economy.FACILITIES[i]
				var y:float=214+i*125
				box(Rect2(211,y,858,115),Color("#302932"),Color("#9d8769"),18)
				art(LANDMARK_ART,int(f.art),Vector2(270,y+98),1.0)
				txt(f.name+" • "+str(state.facilities[i])+"/3",Vector2(337,y+28),22,GOLD)
				txt(f.effect,Vector2(337,y+54),15,PAPER)
				var c:Array=state.facility_cost(i)
				button("facility:"+str(i),Rect2(716,y+65,337,40),("Zbuduj" if state.facilities[i]==0 else "Ulepsz")+"  %d zł / %d dr / %d kam"%c,state.facility_allowed(i) and state.can_pay(c),true)
				if i<2:button("market" if i==0 else "workshop",Rect2(337,y+65,365,40),"Otwórz targowisko" if i==0 else "Otwórz warsztat",state.facilities[i]>0)
				else:txt("+%d dr i +%d kam / cykl • kolejka %d"%[state.facilities[i]*2,state.facilities[i],state.queue_capacity()],Vector2(337,y+89),15)
			centered("Buduj, by odblokować handel, receptury i większą kolejkę.",Rect2(211,610,858,65),16,GOLD)
		"market":
			heading("Targowisko",Vector2(214,157),28,GOLD)
			button("vendor_sell",Rect2(653,110,154,44),"Sprzedaj")
			button("facilities",Rect2(820,110,154,44),"Budynki")
			txt("Złoto "+str(state.gold)+"    Drewno "+str(state.wood)+"    Kamień "+str(state.stone),Vector2(214,190),18,GOLD)
			for j in Economy.SHOP.size():
				var offer:Dictionary=Economy.SHOP[j]
				var item:Dictionary=Loot.ITEMS[offer.id]
				var x:float=213+(j%2)*432
				var y:float=205+floori(j/2.0)*80
				box(Rect2(x,y,420,73),Color("#312a34"),Color(Loot.COLORS[item.rarity]),14)
				art(ITEM_ART,int(offer.id),Vector2(x+35,y+57),.77)
				txt(item.name,Vector2(x+62,y+26),16)
				txt("Wolne: "+str(state.available(offer.id))+" • "+str(state.item_counts[offer.id])+" szt.",Vector2(x+62,y+49),13)
				button("buy:"+str(j),Rect2(x+272,y+15,135,44),str(state.shop_price(j))+" zł" if state.facilities[0]>=offer.level else "Targ "+str(offer.level),state.can_buy(j),true)
			for i in range(2):
				var x:float=213+i*432
				box(Rect2(x,538,420,125),Color("#352a36"),GOLD,16)
				txt("Handel • "+("10 drewna" if i==0 else "10 kamienia"),Vector2(x+15,563),17,GOLD)
				button("tradebuy:"+str(i),Rect2(x+13,577,190,67),"Kup • "+str(state.trade_cost(i))+" zł",state.can_trade(i,true),true)
				button("tradesell:"+str(i),Rect2(x+215,577,190,67),"Sprzedaj • "+str(6 if i==0 else 7)+" zł",state.can_trade(i,false))
		"workshop":
			heading("Warsztat run",Vector2(214,157),28,GOLD)
			button("facilities",Rect2(820,110,154,44),"Budynki")
			txt("Złoto "+str(state.gold)+"    Drewno "+str(state.wood)+"    Kamień "+str(state.stone),Vector2(214,190),17,GOLD)
			var max_page:int=floori((Economy.ORDERS.size()-1)/3.0)
			button("recipeprev",Rect2(213,204,120,42),"Wstecz",recipe_page>0)
			centered("Receptury "+str(recipe_page+1)+"/"+str(max_page+1),Rect2(338,204,227,42),16)
			button("recipenext",Rect2(570,204,120,42),"Dalej",recipe_page<max_page)
			for j in range(3):
				var i:int=recipe_page*3+j
				if i>=Economy.ORDERS.size():break
				var r:Dictionary=Economy.ORDERS[i]
				var y:float=260+j*137
				box(Rect2(213,y,477,128),Color("#312a34"),Color("#9d8769"),15)
				if r.item>=0:art(ITEM_ART,int(r.item),Vector2(252,y+92),.88)
				else:icon(1 if i==9 else 2,Vector2(252,y+57),1.15)
				txt(r.name,Vector2(290,y+27),18,GOLD)
				var ingredient:String=Loot.ITEMS[r.input].name+" • wolne "+str(state.available(r.input))+" (najniższy stopień)" if r.input>=0 else "Partia 18 jednostek"
				txt(ingredient,Vector2(290,y+51),14)
				txt("%d zł / %d dr / %d kam"%r.cost,Vector2(290,y+75),14)
				var label:String="Zleć • "+str(state.order_time(i))+" s"
				if state.facilities[1]<r.level:label="Warsztat "+str(r.level)
				elif state.highest_region()<r.region:label="Kraina "+str(r.region+1)
				button("order:"+str(i),Rect2(290,y+83,382,35),label,state.can_order(i),true)
			box(Rect2(710,204,359,462),Color("#302831"),GOLD,18)
			heading("Kolejka "+str(state.orders.size())+"/"+str(state.queue_capacity()),Vector2(729,239),20,GOLD)
			txt("Ukończone: "+str(state.completed_orders),Vector2(729,265),15)
			if state.orders.is_empty():
				centered("Brak zleceń",Rect2(727,297,321,58),19)
			for j in state.orders.size():
				var job:Dictionary=state.orders[j]
				var y:float=282+j*87
				var recipe:Dictionary=Economy.ORDERS[int(job.id)]
				box(Rect2(723,y,333,80),Color("#3a3038"),Color("#786755"),12)
				txt(recipe.name,Vector2(735,y+24),16)
				txt(("Oczekuje • " if j>0 else "Produkcja • ")+str(ceili(job.remaining))+" s",Vector2(735,y+47),14,GOLD)
				var fill:float=1.0-float(job.remaining)/job.duration
				hpbar(Vector2(735,y+58),306,clampf(fill,0,1),GOLD)
			centered("Czas płynie podczas gry poza walką.",Rect2(720,635,339,25),12,PAPER)
		"research":
			heading("Akademia",Vector2(214,157),28,GOLD)
			button("base",Rect2(842,110,132,44),"Osada")
			txt("Badania zużywają zasoby. Limit wyznacza poziom twierdzy.",Vector2(214,190),17)
			for i in Campaign.RESEARCH.size():
				var b:Dictionary=Campaign.RESEARCH[i]
				var y:float=221+i*136
				box(Rect2(213,y,854,118),Color("#2f2933"),Color("#9d8769"),10)
				txt(b.name+" • "+str(state.research[i])+"/4",Vector2(233,y+34),23,GOLD)
				txt(b.effect,Vector2(233,y+64),16)
				var c:Array=state.research_cost(i)
				button("study:"+str(i),Rect2(734,y+24,315,65),"%d zł / %d dr / %d kam"%c,state.gold>=c[0] and state.wood>=c[1] and state.stone>=c[2] and state.research[i]<4 and state.research[i]<state.building_levels[0],true)
		"map":
			heading("Mapa świata",Vector2(214,157),27,GOLD)
			button("atlas",Rect2(801,110,173,44),"Mapa krainy",true,true)
			txt("Kampania • cztery krainy" if map_page==0 else "Wyprawy po finale • dwa nowe królestwa",Vector2(214,190),17)
			button("map_page",Rect2(580,110,210,44),"Dalsze krainy →" if map_page==0 else "← Kampania",true,true)
			for i in range(map_page*4,mini(map_page*4+4,Campaign.REGIONS.size())):
				var r:Dictionary=Campaign.REGIONS[i]
				var x:float=212+i%4*215 if map_page==0 else 426+i%4*215
				var a:Color=[Color("#497b54"),Color("#6d9bb4"),Color("#b47159"),Color("#487970"),Color("#b48b50"),Color("#7677bd")][i]
				var unlocked:bool=i<=state.highest_region()
				box(Rect2(x,217,204,417),Color("#2f2931"),a,14)
				for k in range(5):
					shape(Vector2(x+102,353+k*13),Vector2(83-k*8,47),a.darkened(k*.08))
				for k in 3:
					var q=Vector2(x+48+k*55,325+(k%2)*26)
					poly([q+Vector2(-27,20),q+Vector2(0,-45),q+Vector2(26,20)],a.lightened(.3))
				centered(r.name,Rect2(x+3,412,198,44),15,GOLD)
				centered("Oddziały: %d/98"%state.frontier_defeated.filter(func(n):return Frontier.realm(n)==i).size() if i>=4 else "Pokonani: "+str(state.defeated.filter(func(n):return Campaign.enemy_region(n)==i).size())+"/4",Rect2(x+3,466,198,32),17)
				centered("Odblokowana" if unlocked else "Zablokowana",Rect2(x+3,500,198,32),17)
				button("travel:"+str(i),Rect2(x+9,558,186,58),"Podróżuj" if unlocked else "Ukończ świątynię" if i==5 else "Zakończ akt IV" if i==4 else "Zakończ akt III" if i==3 else "Pokonaj bossa",unlocked,true)
		"atlas":
			heading("Mapa • "+Campaign.REGIONS[state.region].name,Vector2(214,157),27,GOLD)
			button("map",Rect2(842,110,132,44),"Świat")
			txt("200 × 200 pól • "+("wybierz sektor" if atlas_sector<0 else Frontier.sector_name(atlas_sector,state.region)+" • dotknij odkrytego terenu"),Vector2(214,191),17)
			draw_rect(ATLAS_RECT,Color("#171720"))
			var cell:float=ATLAS_RECT.size.x/atlas_size()
			if atlas_sector<0:
				for x in Frontier.CHUNKS:
					for y in Frontier.CHUNKS:
						var p:Vector2=Vector2(x,y)*Frontier.CHUNK
						if state.is_explored(state.region,p):draw_rect(Rect2(atlas_p(p),Vector2.ONE*cell*Frontier.CHUNK),Color("#465647"))
				for k in 16:
					var r:Rect2=Rect2(atlas_p(Frontier.sector_origin(k)),Vector2.ONE*cell*50)
					draw_rect(r,Color("#a28a62"),false,1.0)
					centered(str(k+1),r,17,GOLD)
			else:
				var origin:Vector2i=Vector2i(atlas_origin())
				for x in range(origin.x,origin.x+50):
					for y in range(origin.y,origin.y+50):
						var p:Vector2=Vector2(x,y)
						if not state.is_explored(state.region,p):continue
						var k:int=terrain_kind(x,y,state.region)
						var tint:Color=[Color("#34483c"),Color("#7f7758"),Color("#55575b"),Color("#202333")][k]
						draw_rect(Rect2(atlas_p(p),Vector2.ONE*cell),tint)
				# Starter content extends to x/y=59: include it where it falls into neighbouring sectors.
				for i in Frontier.near_ids(state.region,atlas_origin()+Vector2(25,25),29):
					var g:Dictionary=Frontier.group(i,state.initiative_mode)
					var gp:Vector2=Campaign.point(g.pos)
					if atlas_contains(gp) and state.is_explored(state.region,gp) and not state.frontier_defeated.has(i) and frontier_group_visible(i):draw_circle(atlas_p(gp),5 if g.tier>0 else 4,Color("#e18a79"))
					var d:Dictionary=Frontier.site(i)
					var p:Vector2=Campaign.point(d.pos)
					if atlas_contains(p) and state.is_explored(state.region,p) and frontier_site_visible(i):draw_circle(atlas_p(p),5,GOLD if d.camp and state.frontier_sites.has(i) else Color("#b5a4ec") if not state.frontier_sites.has(i) else Color("#777d76"))
					var cp:Vector2=Campaign.point(Frontier.cache(i).pos)
					if atlas_contains(cp) and state.is_explored(state.region,cp) and not state.frontier_caches.has(i):draw_circle(atlas_p(cp),3,Color("#e4c867"))
				for i in range(state.region*4,mini(state.region*4+4,Campaign.ENEMIES.size())):
					var ep:Vector2=Campaign.point(Campaign.ENEMIES[i].pos)
					var dp:Vector2=Campaign.point(Campaign.DISCOVERIES[i].pos)
					if atlas_contains(ep) and state.is_explored(state.region,ep) and not state.defeated.has(i):draw_circle(atlas_p(ep),4,Color("#df7469"))
					if atlas_contains(dp) and state.is_explored(state.region,dp) and not state.discovered.has(i):draw_circle(atlas_p(dp),4,Color("#b5a4ec"))
			if atlas_contains(state.position):
				var q:Vector2=atlas_p(state.position)
				draw_circle(q,6,Color("#abf0cd"))
				draw_arc(q,10,0,TAU,24,Color("#abf0cd"),2,true)
			button("atlas_overview",Rect2(709,213,352,49),"Cała kraina" if atlas_sector>=0 else "Bieżący sektor",true,true)
			txt("Oddziały: %d / %d"%[state.frontier_defeated.filter(func(n):return Frontier.realm(n)==state.region).size(),Frontier.ids(state.region).size()],Vector2(714,295),17)
			txt("Odkrycia: %d / %d"%[state.frontier_sites.filter(func(n):return Frontier.realm(n)==state.region).size(),Frontier.ids(state.region).size()],Vector2(714,322),17)
			txt("Mgła zasłania nieodkryte miejsca.",Vector2(714,352),15)
			heading("Szybka podróż",Vector2(714,397),20,GOLD)
			var camp_ids:Array=[]
			if atlas_sector>=0:
				for i in Frontier.ids(state.region):
					if Frontier.is_camp(i) and atlas_contains(Campaign.point(Frontier.site(i).pos)):camp_ids.append(i)
			for j in mini(3,camp_ids.size()):
				var i:int=camp_ids[j]
				var d:Dictionary=Frontier.site(i)
				var unlocked:bool=state.frontier_sites.has(i)
				var label:String=Frontier.SITES[state.region][Frontier.local(i)]
				button("camptravel:"+str(i),Rect2(708,442+j*75,352,64),label if unlocked else label+" • zamk.",unlocked,true)
			if camp_ids.is_empty():wrapped("Wybierz sektor z odkrytym obozem.",Vector2(714,448),328,17)
		"dungeon_atlas":
			var di:int=state.dungeon
			if di<0:return
			heading(Dungeon.MAPS[di].name,Vector2(214,157),25,GOLD)
			txt("35 × 35 pól • piętro "+("I" if di<Frontier.REALMS else "II")+" • odkrywaj pomieszczenia",Vector2(214,191),17)
			var cell:float=ATLAS_RECT.size.x/Dungeon.SIZE
			draw_rect(ATLAS_RECT,Color("#171720"))
			for x in Dungeon.SIZE:
				for y in Dungeon.SIZE:
					if state.dungeon_explored(di,Vector2(x,y)):
						draw_rect(Rect2(ATLAS_RECT.position+Vector2(x,y)*cell,Vector2.ONE*cell),Color("#80707a") if Dungeon.passable(di,Vector2i(x,y)) else Color("#382e3b"))
			for i in Dungeon.enemy_ids(di):
				var pos:Vector2=Campaign.point(Dungeon.ENEMIES[i].pos)
				if not state.dungeon_defeated.has(i) and state.dungeon_explored(di,pos):
					draw_circle(ATLAS_RECT.position+pos*cell+Vector2.ONE*cell*.5,5 if Dungeon.is_boss(i) else 4,Color("#e17f79"))
			for i in Dungeon.chest_ids(di):
				var pos:Vector2=Campaign.point(Dungeon.CHESTS[i].pos)
				if not state.dungeon_chests.has(i) and state.dungeon_explored(di,pos):draw_circle(ATLAS_RECT.position+pos*cell+Vector2.ONE*cell*.5,4,GOLD)
			draw_circle(ATLAS_RECT.position+state.position*cell+Vector2.ONE*cell*.5,6,Color("#abf0cd"))
			heading("Postęp lochu",Vector2(714,242),23,GOLD)
			txt("Pokonani %d / %d"%[state.dungeon_defeated.filter(func(n):return Dungeon.enemy_dungeon(n)==di).size(),Dungeon.enemy_ids(di).size()],Vector2(714,280),19)
			txt("Skrzynie %d / %d"%[state.dungeon_chests.filter(func(n):return Dungeon.chest_dungeon(n)==di).size(),Dungeon.chest_ids(di).size()],Vector2(714,312),19)
			var enemy:int=state.next_dungeon_enemy()
			wrapped("Następny: "+Dungeon.ENEMIES[enemy].name if enemy>=0 else "Loch oczyszczony!",Vector2(714,365),340,18,GOLD)
			button("dungeon_next",Rect2(708,428,352,64),"Prowadź do następnego",enemy>=0,true)
			if di<Frontier.REALMS:
				var order:Array=Dungeon.RUNE_ORDER[di].map(func(n):return Dungeon.RUNE_NAMES[n])
				wrapped("Inskrypcja: "+" → ".join(order)+". Runy %d/3."%state.rune_progress[di],Vector2(714,510),340,15,GOLD)
				for k in 3:button("rune:"+str(k),Rect2(708+k*118,548,112,38),Dungeon.RUNE_NAMES[k],state.rune_progress[di]<3,true)
			button("floor",Rect2(708,593,352,42),"Zejdź na piętro II" if di<Frontier.REALMS else "Wróć na piętro I",di>=Frontier.REALMS or state.lower_unlocked(di),true)
			button("home",Rect2(708,642,352,40),"Wyjdź do świata",true)
		"frontier_site":
			var d:Dictionary=Frontier.site(selected_frontier)
			heading(d.name,Vector2(214,157),26,GOLD)
			for j in Narrative.FACTIONS.size():
				var faction:Dictionary=Narrative.FACTIONS[j]
				if selected_frontier==Frontier.ids(faction.region)[faction.site_local]:button("factions",Rect2(766,110,208,44),"Skarbiec frakcji",true,true)
			frame_arch(Rect2(214,207,265,366),Color("#28232e"),Color("#a48a61"))
			art(MARSH if state.region==3 else LANDMARK_ART,d.art,Vector2(347,490),2.65)
			heading_center("Obóz" if d.camp else "Odkrycie pogranicza",Rect2(230,511,234,35),19,GOLD)
			wrapped(d.lore,Vector2(518,252),524,20)
			txt("Nagroda: %d zł • %d dr • %d kam • %d EXP • %d pkt"%d.reward,Vector2(518,395),16,GOLD)
			var done:bool=state.frontier_sites.has(selected_frontier)
			if Frontier.secret(selected_frontier):
				var puzzle:Dictionary=Frontier.riddle(selected_frontier)
				wrapped("Ukryty skarb • "+puzzle.clue,Vector2(518,431),524,17,GOLD)
				for k in 3:
					button("secret_answer:"+str(k),Rect2(518+k*176,520,170,54),puzzle.answers[k],not done,true)
				wrapped("Zagadka rozwiązana." if done else frontier_outcome,Vector2(518,625),524,17)
				return
			if Frontier.event(selected_frontier):
				var event:Dictionary=Frontier.event_data(selected_frontier)
				wrapped(event.text,Vector2(518,429),524,17,GOLD)
				button("frontier_claim:"+str(selected_frontier),Rect2(518,505,524,52),"Już odkryto" if done else "Zbadaj bez pomocy",not done,true)
				button("frontier_assist:"+str(selected_frontier),Rect2(518,566,524,52),"Pomóż • %d zł / %d dr"%[event.cost[0],event.cost[1]],not done and state.can_pay(event.cost),true)
				wrapped(frontier_outcome if done else "+%d EXP i rzadki przedmiot"%event.xp,Vector2(518,649),524,15)
				return
			button("frontier_claim:"+str(selected_frontier),Rect2(518,473,524,58),"Już odkryto" if done else "Rozpal sygnał" if d.camp else "Zbadaj ostrożnie",not done,true)
			if not d.camp:
				button("frontier_risk:"+str(selected_frontier),Rect2(518,541,524,58),"Zaryzykuj: skrytka (50%)",not done,true)
				wrapped(frontier_outcome if not frontier_outcome.is_empty() else "Szansa na podwójne złoto i +20 EXP; w przeciwnym razie pułapka (-15% HP).",Vector2(518,630),524,15)
			if d.camp:wrapped("Po odkryciu ten obóz umożliwia szybką podróż z mapy krainy i odpoczynek.",Vector2(518,605),520,16)
		"expedition":
			heading("Wyprawa • "+Campaign.REGIONS[state.region].name,Vector2(214,157),26,GOLD)
			button("late_story",Rect2(602,110,198,44),"Akt "+("V" if state.region==4 else "VI"),true,true)
			button("tasks",Rect2(810,110,164,44),"Lista zadań",true,true)
			wrapped(Campaign.REGIONS[state.region].subtitle,Vector2(230,216),800,22,GOLD)
			wrapped("Po upadku Korony na wschodzie otworzyły się dawne trakty. "+Campaign.REGIONS[state.region].npc+" prosi, by odczytać znaki dawnego zakonu i zbadać podziemia.",Vector2(230,268),790,22)
			for i in range(1,4):
				var t:Dictionary=state.task_target(i)
				box(Rect2(215,350+(i-1)*90,850,82),Color("#322933"),Color("#887566"),14)
				wrapped(t.goal,Vector2(233,382+(i-1)*90),570,17,GOLD)
				button("guide:"+str(i),Rect2(827,362+(i-1)*90,220,56),"Ukończono" if t.done else "Idź do celu",not t.done,true)
			button("atlas",Rect2(214,635,400,48),"Mapa krainy",true,true)
			button("map",Rect2(645,635,418,48),"Mapa świata",true,true)
		"late_story":
			if state.region<4:return
			var idx:int=state.region-4
			var act:Dictionary=Narrative.ACTS[idx]
			heading(act.name,Vector2(214,157),28,GOLD)
			button("journal",Rect2(812,110,162,44),"Kronika")
			frame_arch(Rect2(214,205,192,365),Color("#28232e"),Color("#a48a61"))
			npc_art(Vector2(313,490),state.region)
			heading_center(Campaign.REGIONS[state.region].npc,Rect2(224,512,174,44),16,GOLD)
			var near:bool=state.near_story_npc()
			if state.late_act_choices[idx]<0:
				wrapped(" ".join(act.intro),Vector2(424,218),635,17,PAPER,22)
				for k in 2:
					var pick:Dictionary=act.choices[k]
					var y:float=333+k*165
					box(Rect2(418,y,648,154),Color("#302a34"),Color("#8c785f"),14)
					txt(pick.label,Vector2(434,y+29),21,GOLD)
					wrapped(pick.goal,Vector2(434,y+54),620,16,PAPER,20)
					wrapped(pick.consequence,Vector2(434,y+95),620,15,Color("#a5c9b5"),18)
					button("late_choice:"+str(k),Rect2(433,y+112,617,35),"Wybierz" if state.can_choose_late_act(k) else "Podejdź do NPC" if not near else "Dokończ poprzedni akt",state.can_choose_late_act(k),true)
				if not near:button("npc",Rect2(214,586,192,66),"Idź do NPC",true,true)
				elif idx==1 and state.late_act_claimed[0]==0:button("guide:1",Rect2(214,586,192,66),"Idź do Aktu V",true,true)
			else:
				var chosen:Dictionary=act.choices[state.late_act_choices[idx]]
				heading(chosen.label,Vector2(424,225),24,GOLD)
				wrapped(chosen.goal,Vector2(424,265),635,20,PAPER,26)
				wrapped(chosen.consequence,Vector2(424,337),635,18,Color("#a5c9b5"),23)
				var completed:bool=state.late_act_claimed[idx]>0
				var ready:bool=state.late_act_ready(state.region)
				var t:Dictionary=state.late_act_target(state.region)
				wrapped(t.goal,Vector2(424,413),635,20,GOLD,25)
				button("guide:1",Rect2(424,476,310,55),"Idź do celu",not t.done,true)
				button("late_claim",Rect2(747,476,315,55),"Ukończono" if completed else "Odbierz nagrodę",state.can_claim_late_act(),true)
				var reward:Array=chosen.reward
				txt("Nagroda: %d zł • %d dr • %d kam • %d EXP • %d pkt"%reward,Vector2(424,571),17,GOLD)
				if not state.late_ending().is_empty():wrapped("Zakończenie: "+state.late_ending(),Vector2(424,615),635,20,GOLD)
		"factions":
			heading("Frakcje i reputacja",Vector2(214,157),29,GOLD)
			button("tasks",Rect2(812,110,162,44),"Dziennik")
			txt("Wybory w aktach i historiach bohaterów budują zaufanie. Rabat handlowy: "+str(state.faction_discount())+" zł.",Vector2(214,194),17)
			for i in Narrative.FACTIONS.size():
				var faction:Dictionary=Narrative.FACTIONS[i]
				var y:float=221+i*224
				var rep:int=state.faction_reputation(i)
				var done:bool=state.faction_reward_claimed[i]>0
				box(Rect2(214,y,852,211),Color("#302a34"),Color("#a48a61"),15)
				heading(faction.name,Vector2(230,y+31),24,GOLD)
				txt("Reputacja: "+str(rep)+" / "+str(faction.threshold)+" wymagane",Vector2(230,y+62),18)
				draw_rect(Rect2(230,y+72,380,7),Color("#55424a"))
				draw_rect(Rect2(230,y+72,380*clampf(float(rep)/faction.threshold,0,1),7),Color("#8fc6a1"))
				wrapped(faction.desc,Vector2(230,y+106),806,17,PAPER,22)
				txt(faction.vault+" • "+("Odebrano" if done else "Dostępny" if state.faction_accessible(i) else "Zablokowany"),Vector2(230,y+163),16,GOLD)
				button("faction_guide:"+str(i),Rect2(619,y+150,204,44),"Idź do skarbca",not done and state.faction_accessible(i),true)
				button("faction_claim:"+str(i),Rect2(833,y+150,215,44),"Odebrano" if done else "Odbierz",not done and state.can_claim_faction(i),true)
		"companions":
			heading("Historie bohaterów",Vector2(214,157),28,GOLD)
			button("tasks",Rect2(812,110,162,44),"Dziennik")
			txt("Wybór jest trwały. Rozpoczynaj i kończ historie z rekrutowanym bohaterem w osadzie.",Vector2(214,194),17)
			button("companion_prev",Rect2(810,205,118,36),"Wstecz",companion_page>0)
			button("companion_next",Rect2(940,205,128,36),"Dalej",companion_page==0)
			for j in 6:
				var i:int=companion_page*6+j
				if i>=Narrative.COMPANIONS.size():break
				var d:Dictionary=Narrative.COMPANIONS[i]
				var x:float=214+j%2*432;var y:float=252+floori(j/2.0)*143
				var unlocked:bool=state.companion_unlocked(i)
				box(Rect2(x,y,420,134),Color("#302a34"),Color("#a48a61"),14)
				unit(Vector2(x+46,y+85),i,0,false,.85)
				txt(d.title,Vector2(x+82,y+32),19,GOLD)
				var status:String="Ukończono" if state.companion_claimed[i]>0 else "W trakcie" if state.companion_choices[i]>=0 else "Dostępna" if unlocked else "Wymaga rekrutacji • poziom %d"%d.level
				txt(status,Vector2(x+82,y+62),16)
				button("companion_detail:"+str(i),Rect2(x+14,y+88,392,38),"Otwórz historię",true,true)
		"companion_detail":
			var i:int=selected_companion
			var d:Dictionary=Narrative.COMPANIONS[i]
			heading(d.title,Vector2(214,157),27,GOLD)
			button("companions",Rect2(792,110,182,44),"Historie")
			frame_arch(Rect2(214,207,190,365),Color("#28232e"),Color("#a48a61"))
			unit(Vector2(310,461),i,0,false,2.1)
			heading_center(Campaign.HEROES[i].name,Rect2(222,511,174,45),20,GOLD)
			wrapped(d.intro,Vector2(424,224),631,19,PAPER,25)
			var chosen:int=state.companion_choices[i]
			if chosen<0:
				for k in 2:
					var pick:Dictionary=d.choices[k]
					var y:float=324+k*165
					box(Rect2(418,y,648,154),Color("#302a34"),Color("#8c785f"),14)
					txt(pick.label,Vector2(434,y+29),21,GOLD)
					wrapped(pick.goal,Vector2(434,y+57),620,17,PAPER,21)
					wrapped(pick.consequence,Vector2(434,y+95),620,16,Color("#a5c9b5"),20)
					button("companion_choice:"+str(k),Rect2(433,y+112,617,35),"Wybierz wątek",state.can_choose_companion(i,k),true)
				wrapped("Wymaga rekrutacji, poziomu %d i obecności w osadzie."%d.level,Vector2(214,607),190,15,GOLD,21)
				if not state.at_settlement():button("home",Rect2(214,652,190,35),"Wróć do osady",state.dungeon<0,true)
			else:
				var pick:Dictionary=d.choices[chosen]
				heading(pick.label,Vector2(424,331),23,GOLD)
				wrapped(pick.goal,Vector2(424,365),630,19)
				wrapped(pick.consequence,Vector2(424,421),630,18,Color("#a5c9b5"),24)
				var t:Dictionary=state.companion_target(i)
				wrapped(t.goal,Vector2(424,490),630,17,GOLD,21)
				button("companion_guide:"+str(i),Rect2(424,547,312,58),"Prowadź do celu",not t.done,true)
				button("companion_claim:"+str(i),Rect2(747,547,315,58),"Ukończono" if state.companion_claimed[i]>0 else "Odbierz w osadzie",state.can_claim_companion(i),true)
				txt("Nagroda: %d zł • %d dr • %d kam • %d EXP • %d pkt"%pick.reward,Vector2(424,647),16,GOLD)
		"journal","npc":
			var r:Dictionary=Campaign.REGIONS[state.region]
			heading("Kronika • "+r.name,Vector2(214,157),26,GOLD)
			button("tasks",Rect2(810,110,164,44),"Lista zadań",true,true)
			button("factions",Rect2(650,110,150,44),"Frakcje",true,true)
			box(Rect2(213,200,850,122),Color("#302a34"),Color("#a88d62"),10)
			txt("Główna historia",Vector2(232,230),20,GOLD)
			var story=["Elara potrzebuje materiałów na odbudowę domów.","Ślady wilka prowadzą w głąb doliny.","Strażnik Otchłani blokuje drogę na północ.","Król Zimy więzi posłańców z przełęczy.","Nyra odkryła źródło klątwy w popielnych ruinach.","Nyra wie, jak odnaleźć zatopione królestwo.","Ostatnia bitwa dobiegła końca. Wróć do Selene."]
			txt(story[state.quest],Vector2(232,266),19)
			txt("Ukończono: "+str(state.quest+state.late_act_claimed.count(1))+"/8 etapów",Vector2(232,297),17)
			box(Rect2(213,342,850,239),Color("#302a34"),Color("#a88d62"),10)
			npc_art(Vector2(272,467),state.region)
			txt(r.npc+" • "+r.task,Vector2(340,383),23,GOLD)
			txt(r.desc,Vector2(340,417),18)
			txt("Nagroda: "+str(r.reward)+" złota + 1 punkt talentu",Vector2(340,449),17,Color("#c3b6a2"))
			var status:String="Ukończone" if state.sidequests[state.region]==2 else "Odbierz nagrodę" if state.sidequests[state.region]==1 and state.side_ready(state.region) else "W trakcie" if state.sidequests[state.region]==1 else "Dostępne"
			txt(status,Vector2(340,481),18,GOLD)
			var near:bool=state.position.distance_to(Campaign.NPC_POS)<=1.45
			if near:
				button("questnpc",Rect2(340,505,485,55),"Przyjmij zadanie" if state.sidequests[state.region]==0 else "Odbierz nagrodę" if state.side_ready(state.region) else "Wróć po wykonaniu",state.sidequests[state.region]==0 or (state.sidequests[state.region]==1 and state.side_ready(state.region)),true)
			else:
				button("npc",Rect2(340,505,485,55),"Idź do NPC",state.battle<0,true)
			button("story",Rect2(213,592,420,48),"Fabuła • "+Story.ACTS[state.region].name,true,true)
			button("tales",Rect2(645,592,418,48),"Opowieści krainy • %d/2"%([state.tale_choices[state.region*2],state.tale_choices[state.region*2+1]].filter(func(n):return n>=0).size()),true,true)
			button("companions",Rect2(214,648,420,39),"Historie bohaterów",true,true)
			button("factions",Rect2(645,648,418,39),"Frakcje i reputacja",true)
		"tasks":
			heading("Dziennik zadań",Vector2(214,157),28,GOLD)
			button("companions",Rect2(425,110,220,44),"Historie bohaterów",true,true)
			button("factions",Rect2(657,110,175,44),"Frakcje",true)
			button("journal",Rect2(842,110,132,44),"Kronika")
			txt("Wybierz śledzenie. Kolejny cel zmienia się wraz z postępem.",Vector2(214,193),17)
			var titles:Array=["Główna kampania • "+str(state.quest+state.late_act_claimed.count(1))+"/8","Wyprawa • "+Campaign.REGIONS[state.region].task,"Elita krainy","Sekret krainy","Eksploracja pogranicza"] if state.region>=4 else ["Główna kampania • "+str(state.quest+state.late_act_claimed.count(1))+"/8","Akt • "+Story.ACTS[state.region].name,"Zadanie poboczne • "+Campaign.REGIONS[state.region].task,"Opowieści krainy","Eksploracja pogranicza"]
			for i in 5:
				var t:Dictionary=state.task_target(i)
				var y:float=210+i*94
				box(Rect2(213,y,855,88),Color("#322933"),GOLD if state.tracked_task==i and state.tracked_companion<0 and state.tracked_faction<0 else Color("#887566"),14)
				txt(titles[i],Vector2(229,y+28),20,GOLD)
				wrapped(t.goal,Vector2(229,y+51),570,15)
				if not t.done:txt(Campaign.REGIONS[t.region].name,Vector2(229,y+75),13)
				button("guide:"+str(i),Rect2(827,y+16,225,56),"Ukończono" if t.done else "Idź do celu" if t.region==state.region else "Podróżuj do celu",not t.done,true)
		"story":
			var act:Dictionary=Story.ACTS[state.region]
			heading("Kampania • "+act.name,Vector2(214,157),26,GOLD)
			npc_art(Vector2(315,433),state.region)
			txt(act.intro[0],Vector2(423,218),19,GOLD)
			txt(act.intro[1],Vector2(423,251),18)
			var near:bool=state.near_story_npc()
			if state.act_choices[state.region]<0:
				for i in range(2):
					var choice:Dictionary=act.choices[i]
					var y:float=288+i*164
					box(Rect2(423,y,643,152),Color("#322933"),GOLD,16)
					txt(choice.label,Vector2(440,y+30),21,GOLD)
					txt(choice.goal,Vector2(440,y+57),15)
					txt(choice.consequence,Vector2(440,y+80),15,Color("#c3b6a2"))
					button("actchoice:"+str(i),Rect2(440,y+98,610,44),"Wybierz" if near else "Podejdź do NPC",near,true)
				if not near:button("npc",Rect2(214,622,194,61),"Idź do NPC",true,true)
				centered("Wybór jest trwały. Obie ścieżki prowadzą dalej.",Rect2(423,626,643,48),16)
			else:
				var chosen:Dictionary=act.choices[state.act_choices[state.region]]
				box(Rect2(423,285,643,275),Color("#322933"),GOLD,16)
				heading(chosen.label,Vector2(445,323),23,GOLD)
				txt(chosen.goal,Vector2(445,357),16)
				txt(chosen.consequence,Vector2(445,400),16,Color("#c3b6a2"))
				txt("Nagroda: %d zł • %d dr • %d kam • %d EXP • %d pkt"%chosen.reward,Vector2(445,446),15)
				var done:bool=state.act_claimed[state.region]>0
				button("actclaim",Rect2(445,483,599,56),"Zadanie ukończone" if done else "Odbierz nagrodę" if state.act_ready(state.region) and near else "Podejdź do NPC" if not near else "Wykonaj cel",not done and near and state.act_ready(state.region),true)
				if not near:button("npc",Rect2(214,622,194,61),"Idź do NPC",true,true)
				if state.region==3 and done:heading_center("Zakończenie: "+state.ending(),Rect2(423,588,643,55),19,GOLD)
				elif state.region==2 and done:centered("Droga do Zatopionego Królestwa jest otwarta.",Rect2(423,588,643,55),18,GOLD)
		"tales":
			heading("Opowieści • "+Campaign.REGIONS[state.region].name,Vector2(214,157),26,GOLD)
			button("journal",Rect2(842,110,132,44),"Kronika")
			txt("Dwa powiązane wydarzenia. Każda decyzja jest trwała.",Vector2(214,190),17)
			for j in 2:
				var i:int=state.region*2+j
				var t:Dictionary=Chronicle.TALES[i]
				var d:Dictionary=Campaign.DISCOVERIES[t.site]
				var y:float=210+j*226
				box(Rect2(213,y,855,213),Color("#322933"),GOLD,16)
				art(MARSH if state.region==3 else LANDMARK_ART,d.art,Vector2(302,y+149),1.42)
				heading(t.title,Vector2(402,y+35),22,GOLD)
				txt(d.name,Vector2(402,y+63),17)
				var choice:int=state.tale_choices[i]
				var ready:bool=state.tale_unlocked(i)
				wrapped(t.choices[choice].outcome if choice>=0 else t.intro if ready else "Najpierw rozstrzygnij poprzednią opowieść.",Vector2(402,y+96),632,17)
				button("poi:"+str(t.site),Rect2(402,y+153,646,46),"Wróć do miejsca" if choice>=0 else "Idź do miejsca" if ready else "Najpierw poprzednie wydarzenie",ready,true)
		"tale":
			var i:int=Chronicle.at_site(selected_discovery)
			if i<0:return
			var t:Dictionary=Chronicle.TALES[i]
			var d:Dictionary=Campaign.DISCOVERIES[t.site]
			heading(t.title,Vector2(214,157),27,GOLD)
			button("discoveryback",Rect2(842,110,132,44),"Odkrycie")
			frame_arch(Rect2(213,204,205,391),Color("#28232e"),GOLD)
			art(MARSH if state.region==3 else LANDMARK_ART,d.art,Vector2(315,472),1.95)
			heading_center("Opowieść",Rect2(223,520,185,44),20)
			wrapped(t.intro,Vector2(438,215),615,17)
			if not state.tale_unlocked(i):
				wrapped("Najpierw odwiedź: "+Campaign.DISCOVERIES[Chronicle.TALES[i-1].site].name,Vector2(438,330),615,19,GOLD)
				button("tales",Rect2(438,460,620,60),"Zobacz opowieści krainy",true,true)
			else:
				if i%2==1:wrapped(t.follow[state.tale_choices[i-1]],Vector2(438,289),615,16,Color("#c8b3ed"))
				for j in 2:
					var pick:Dictionary=t.choices[j]
					var reward:Array=state.tale_reward(i,j)
					var y:float=330+j*156
					var chosen:bool=state.tale_choices[i]==j
					box(Rect2(438,y,628,146),Color("#322933"),GOLD if chosen else Color("#887566"),14)
					txt(pick.label,Vector2(453,y+25),19,GOLD)
					txt("Koszt: %d zł • %d dr • %d kam"%pick.cost,Vector2(453,y+48),14)
					txt("Nagroda: %d zł • %d dr • %d kam • %d EXP • %d pkt"%reward,Vector2(453,y+70),14)
					txt(pick.outcome,Vector2(453,y+93),14,Color("#c4b8a4"))
					button("talechoice:"+str(j),Rect2(453,y+101,597,38),"Wybrano ✓" if chosen else "Zdecyduj" if state.tale_choices[i]<0 else "Inna decyzja",state.can_resolve_tale(i,j),true)
			button("tales",Rect2(214,612,205,58),"Opowieści",true,true)
		"discovery":
			var d:Dictionary=Campaign.DISCOVERIES[selected_discovery]
			heading(d.name,Vector2(214,161),26,GOLD)
			frame_arch(Rect2(214,207,265,366),Color("#28232e"),Color("#a48a61"))
			art(MARSH if state.region==3 else LANDMARK_ART,int(d.art),Vector2(347,490),2.65)
			heading_center("Odkrycie",Rect2(230,511,234,35),19,GOLD)
			txt("Ślady dawnego królestwa",Vector2(518,239),20,GOLD)
			# Wrap at words manually for all screen sizes.
			var line:String=""
			var y:float=289
			for word in String(d.lore).split(" "):
				var next=line+" "+word if not line.is_empty() else word
				if font.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x>520:
					txt(line,Vector2(518,y),19)
					y+=31
					line=word
				else:line=next
			if not line.is_empty():txt(line,Vector2(518,y),19)
			heading("Nagroda",Vector2(518,407),21,GOLD)
			var reward:Array=d.reward
			var detail:Array=[]
			for k in 5:
				if reward[k]>0:detail.append(str(reward[k])+" "+["złota","drewna","kamienia","EXP","pkt talentu"][k])
			txt(" · ".join(detail),Vector2(518,441),16,PAPER)
			button("claim:"+str(selected_discovery),Rect2(518,493,524,65),"Już zbadano" if state.discovered.has(selected_discovery) else "Zbadaj miejsce",not state.discovered.has(selected_discovery),true)
			var tale:int=Chronicle.at_site(selected_discovery)
			if tale>=0:
				button("tale",Rect2(518,572,524,64),"Opowieść • "+("ukończona" if state.tale_choices[tale]>=0 else "podejmij decyzję" if state.tale_unlocked(tale) else "poznaj warunek"),state.discovered.has(selected_discovery),true)
			else:txt("Odkrycia są jednorazowe i zapisują się w kronice.",Vector2(518,602),16,Color("#c2b49d"))
		"backup":
			heading("Kopia zapisu • slot "+str(saves.active_slot+1),Vector2(234,167),27,GOLD)
			txt("Wyeksportuj zapis do wybranego pliku JSON poza pamięcią aplikacji.",Vector2(234,235),19)
			txt("Przywracanie pliku wymaga potwierdzenia. Przed zmianą zachowaj kopię.",Vector2(234,275),18)
			button("backup_export",Rect2(234,326,390,69),"Eksportuj zapis",state.battle<0,true)
			button("backup_import",Rect2(642,326,390,69),"Wybierz zapis do importu",state.battle<0)
			txt(backup_status,Vector2(234,454),18,GOLD)
			if backup_candidate!=null:button("backup_confirm",Rect2(234,490,798,65),"Potwierdź zastąpienie bieżącego zapisu",state.battle<0,true)
			button("help",Rect2(234,588,285,62),"Wróć do pomocy")
			button("slots",Rect2(535,588,285,62),"Sloty zapisu")
		"endgame":
			draw_endgame()
		"trophies":
			heading("Sala trofeów",Vector2(214,157),29,GOLD)
			button("endgame",Rect2(842,110,132,44),"Próby")
			var medals:Array=state.endgame_trophies()
			for i in medals.size():
				var medal:Dictionary=medals[i]
				var y:float=209+i*93
				box(Rect2(214,y,852,85),Color("#302a34"),GOLD if medal.earned else Color("#675e67"),14)
				medallion(Vector2(257,y+42),28,medal.earned)
				icon(3,Vector2(257,y+42),.85)
				heading(medal.name,Vector2(306,y+29),21,GOLD if medal.earned else PAPER)
				wrapped(medal.description,Vector2(306,y+55),550,15)
				fitted("ZDOBYTO" if medal.earned else "ZABLOKOWANE",Rect2(868,y+19,180,48),16,GOLD if medal.earned else Color("#9e949e"))
		"ng_plus":
			heading("Nowa Gra+",Vector2(214,157),29,GOLD)
			button("endgame",Rect2(842,110,132,44),"Próby")
			wrapped("Twoja drużyna powraca do Doliny Żaru. Zachowuje poziom, doświadczenie, bohaterów, umiejętności, atrybuty i wyposażenie. Świat, fabuła, osada, surowce oraz zadania zaczynają się od nowa.",Vector2(230,213),815,18,PAPER,25)
			wrapped("Wrogowie będą silniejsi. Wybierz pusty slot: oryginalna kampania pozostanie nienaruszona. Żaden zajęty lub uszkodzony zapis nie zostanie zastąpiony.",Vector2(230,315),815,18,GOLD,25)
			for i in 3:
				var available:bool=slot_infos.size()==3 and slot_infos[i].status=="empty" and i!=saves.active_slot and ng_available
				var label:String="Slot "+str(i+1)+" • "+("PUSTY" if slot_infos.size()==3 and slot_infos[i].status=="empty" else "ZAJĘTY / NIEDOSTĘPNY")
				button("ng_pick:"+str(i),Rect2(230,408+i*74,815,59),label,available,true)
			wrapped(ng_message if not ng_message.is_empty() else "Wróć do osady po ukończeniu Aktu VI. Wymagany pusty slot.",Vector2(230,661),815,15,GOLD,20)
		"ng_confirm":
			heading("Potwierdź Nową Grę+",Vector2(214,157),29,GOLD)
			wrapped("Rozpoczniesz nową kampanię w slocie "+str(ng_target+1)+". Dotychczasowy slot "+str(saves.active_slot+1)+" pozostanie bez zmian. Nowy cykl zachowa rozwój bohaterów i sprzęt, lecz nie wcześniejsze zadania, mapę ani osadę.",Vector2(234,252),810,22,PAPER,33)
			wrapped("To osobny zapis. W każdej chwili możesz wczytać poprzednią kampanię przez Pomoc → Zapisy.",Vector2(234,414),810,19,GOLD,27)
			button("ng_plus",Rect2(234,570,390,74),"Anuluj")
			button("ng_confirm",Rect2(648,570,390,74),"Utwórz Nową Grę+",ng_target>=0 and ng_available,true)
		"battle_result":
			heading_center("Zakończenie starcia",Rect2(235,151,810,58),33,GOLD)
			wrapped(state.result,Vector2(240,270),790,24,GOLD,38)
			if state.last_loot>=0:
				art(ITEM_ART,state.last_loot,Vector2(640,494),2.1)
				centered(Loot.ITEMS[state.last_loot].name,Rect2(240,498,800,45),21,GOLD)
				centered(Kit.label(state.last_roll),Rect2(240,543,800,26),16,GOLD)
			button("endgame" if endgame_return else "close",Rect2(350,578,580,80),"Wróć do prób" if endgame_return else "Wróć do mapy",true,true)
		"difficulty":
			heading("Poziom trudności",Vector2(234,167),29,GOLD)
			txt("NG+: minimum Normalny. Poziom cyklu wzmacnia wrogów." if state.ng_plus_tier>0 else "Wybór działa od następnego starcia. Nie resetuje postępu.",Vector2(234,200),17)
			for i in 4:
				var d:Dictionary=Tactics.DIFFICULTIES[i]
				var y:float=220+i*112
				box(Rect2(214,y,852,103),Color("#322933"),GOLD if state.difficulty==i else Color("#867466"),18)
				heading(d.name+(" ✓" if state.difficulty==i else ""),Vector2(231,y+30),22,GOLD)
				txt(d.desc,Vector2(231,y+57),16)
				txt("HP %d%% • ATK %d%% • łupy zł/EXP %d%%"%[roundi(d.hp*100),roundi(d.atk*100),roundi(d.reward*100)],Vector2(231,y+82),15)
				button("difficulty:"+str(i),Rect2(837,y+20,211,61),"Wybrany" if state.difficulty==i else "Wybierz",state.difficulty!=i and (i>=1 or state.ng_plus_tier==0),true)
		"display_settings":
			heading("Ekran i dostępność",Vector2(214,157),29,GOLD)
			button("help",Rect2(842,110,132,44),"Pomoc")
			var settings:Array=[
				["fps","Płynność","30 FPS oszczędza energię; 60 FPS zapewnia płynniejszy ruch.","%d FPS"%display_prefs.values.fps],
				["motion","Ograniczone efekty","Mniej mgły, błysków, ruchu kamery i animacji ciosów; bez zmian walki.","WŁ." if display_prefs.values.reduced_motion else "WYŁ."],
				["contrast","Wysoki kontrast","Jaśniejsze napisy, wyraźniejsze obramowania i paski HP.","WŁ." if display_prefs.values.high_contrast else "WYŁ."],
				["labels","Większe etykiety","Powiększa napisy przycisków i dopasowuje je do miejsca.","WŁ." if display_prefs.values.large_labels else "WYŁ."]]
			for i in settings.size():
				var entry:Array=settings[i]
				var y:float=207+i*109
				box(Rect2(214,y,852,100),Color("#302a34"),GOLD,12)
				heading(entry[1],Vector2(232,y+29),21,GOLD)
				wrapped(entry[2],Vector2(232,y+56),570,16,PAPER,21)
				button("display_"+entry[0],Rect2(830,y+18,212,64),entry[3],true,true)
			fitted("Ustawienia urządzenia są niezależne od wszystkich slotów kampanii.",Rect2(214,649,852,32),16,GOLD)
		"help":
			heading("Jak grać",Vector2(234,167),29,GOLD)
			button("slots",Rect2(842,110,132,44),"Zapisy")
			button("difficulty",Rect2(445,110,190,44),"Trudność",state.battle<0,true)
			button("backup",Rect2(650,110,174,44),"Kopia zapisu",state.battle<0)
			for j in 7:
				txt(["Dotyk: wędruj. Pad: lewy drążek, D-pad i A. PC: WASD.","Złote znaczniki wskazują złoża; czerwone punkty — wrogów.","Podejdź do zasobu, by go zebrać. Walka rozpoczyna się z bliska.","Walka: SPD ustala tury. Pad: X atak, Y zdolność, RB blok.","Po wygranej zdobywasz EXP. Zbadaj technologie w osadzie.","LB: zdolność broni. START: pomoc lub zatrzymanie AUTO.","Wersja 2.5.0-alpha • Podpisane aktualizacje"][j],Vector2(234,235+j*47),20)
			button("prologue_replay",Rect2(234,535,220,42),"Obejrzyj prolog")
			button("display_settings",Rect2(466,535,234,42),"Ekran i efekty")
			button("endgame",Rect2(712,535,351,42),"Próby i Nowa Gra+",true,state.endgame_unlocked())
			button("close",Rect2(234,585,270,62),"Wróć do gry",true,true)
			button("updates",Rect2(516,585,310,62),"Sprawdź aktualizacje",not update_checker.checking and not update_checker.downloading)
			if update_checker.downloading:
				button("cancel_update",Rect2(838,585,225,62),"Anuluj "+str(roundi(update_checker.progress()*100))+"%",true,true)
			elif update_checker.ready_to_install:
				button("install_update",Rect2(838,585,225,62),"Zainstaluj",true,true)
			elif update_checker.can_download():
				button("download_update",Rect2(838,585,225,62),"Pobierz APK",true,true)
			elif not update_url.is_empty():
				button("open_update",Rect2(838,585,225,62),"Otwórz wydanie",true,true)
			txt(update_status,Vector2(234,674),15,GOLD)

func _input(event):
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		var command:String=controller.handle(event,buttons,_controller_context(),state.auto_battle)
		if not command.is_empty():action(command)
		queue_redraw()
		return
	var p:Vector2
	if event is InputEventScreenTouch:
		if not event.pressed:return
		p=event.position
	elif event is InputEventMouseButton:
		if not event.pressed or event.button_index!=MOUSE_BUTTON_LEFT:return
		p=event.position
	elif event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		if slot_blocked:return
		if modal=="prologue":finish_prologue();return
		if modal=="intro":action("close");return
		if state.battle<0 and arena_anim.is_empty():modal="" if modal!="" else "help"
		return
	else: return
	controller.reset_focus()
	for j in range(buttons.size()-1,-1,-1):
		var b:Dictionary=buttons[j]
		if b.rect.has_point(p):
			action(b.id)
			return
	if modal=="dungeon_atlas" and ATLAS_RECT.has_point(p):
		var pos:Vector2=(p-ATLAS_RECT.position)/ATLAS_RECT.size*Dungeon.SIZE
		var cell:Vector2=pos.floor()
		if Dungeon.passable(state.dungeon,Vector2i(cell)):
			modal=""
			set_dungeon_target(cell)
		return
	if modal=="atlas" and ATLAS_RECT.has_point(p):
		var pos:Vector2=atlas_origin()+(p-ATLAS_RECT.position)/ATLAS_RECT.size*float(atlas_size())
		if atlas_sector<0:
			atlas_sector=clampi(floori(pos.y/50),0,3)*4+clampi(floori(pos.x/50),0,3)
			return
		if not state.is_explored(state.region,pos):
			approaching_npc=false;approaching_discovery=-1;approaching_gate=-1;approaching_villager=-1;approaching_frontier=-1
			target=Frontier.nearest_walkable(pos,state.region)
			modal=""
			return
		for i in Frontier.near_ids(state.region,pos,3):
			if frontier_site_visible(i) and pos.distance_to(Campaign.point(Frontier.site(i).pos))<1.5:
				navigate_frontier(i)
				return
		approaching_npc=false;approaching_discovery=-1;approaching_gate=-1;approaching_villager=-1;approaching_frontier=-1
		target=Frontier.nearest_walkable(pos,state.region)
		modal=""
		return
	if modal!="" or state.battle>=0 or not arena_anim.is_empty() or p.y<90 or p.y>640:return
	if Rect2(22,108,352,107).has_point(p) or Rect2(1100,105,158,158).has_point(p): return
	approaching_npc=false
	approaching_discovery=-1
	approaching_gate=-1
	approaching_villager=-1
	approaching_frontier=-1
	if state.dungeon>=0:set_dungeon_target(uniso(p))
	else:target=uniso(p).clamp(Vector2.ONE,Vector2(N-2,N-2))

func action(id:String):
	if state.battle>=0 or not arena_anim.is_empty():
		if id=="battle_auto" and state.battle>=0:
			state.auto_battle=not state.auto_battle
			auto_delay=.24
			return
		elif id=="battle_speed" and state.battle>=0:
			state.battle_fast=not state.battle_fast
			return
		if state.auto_battle or not arena_anim.is_empty():return
		if id.begins_with("fighter:"):
			var i:int=int(id.get_slice(":",1))
			if state.can_act(i):selected_fighter=i
		elif id.begins_with("foe:"):
			state.select_foe(int(id.get_slice(":",1)))
		elif id=="battle_basic":perform_battle_action(0)
		elif id=="battle_class":perform_battle_action(1)
		elif id=="battle_weapon":perform_battle_action(2)
		elif id=="battle_guard":perform_battle_action(3)
		return
	if id in ["npc","home","guide","map","tasks"] or id.begins_with("poi:") or id.begins_with("villager:") or id.begins_with("gate:") or id.begins_with("travel:"):
		approaching_frontier=-1
	match id:
		"prologue_skip":finish_prologue()
		"prologue_prev":prologue_step(-1)
		"prologue_next":prologue_step(1)
		"prologue_pause":prologue_paused=not prologue_paused
		"prologue_replay":start_prologue(true)
		"slots":
			slot_message=""
			refresh_slots()
			modal="slots"
		"slot_save":
			slot_message="Zapisano slot "+str(saves.active_slot+1)+"." if save_game() else "Nie udało się zapisać."
			refresh_slots()
		"endgame":
			endgame_return=false
			modal="endgame"
			print("EMBER_ENDGAME_MENU")
		"trophies":modal="trophies"
		"daily_begin","expedition_begin":
			if modal!="endgame" or first_open or slot_blocked:return
			var started:bool=state.begin_daily() if id=="daily_begin" else state.begin_expedition()
			if started:
				endgame_return=true
				world_path.clear();world_path_goal=Vector2(-1,-1)
				target=state.position
				modal=""
				print("EMBER_ENDGAME_BATTLE")
			else:tell("Próba nie jest teraz dostępna.")
		"ng_plus":
			if slot_blocked or first_open:return
			save_game()
			refresh_slots()
			ng_message=""
			ng_available=saves.ng_plus_available(state)
			ng_target=-1
			modal="ng_plus"
		"ng_confirm":
			if modal!="ng_confirm" or slot_blocked or first_open or ng_target<0:return
			var fork:Dictionary=saves.fork_ng_plus(ng_target,state)
			if fork.status=="ready" and fork.state!=null:
				reset_session(fork.state)
				first_open=false
				modal=""
				tell("Rozpoczęto Nową Grę+")
				print("EMBER_NG_PLUS_SLOT_"+str(saves.active_slot+1))
			else:
				ng_message="Nie utworzono zapisu. Dotychczasowa kampania jest bezpieczna."
				refresh_slots()
				ng_available=saves.ng_plus_available(state)
				modal="ng_plus"
		"close":
			if slot_blocked:return
			if modal=="intro":print("EMBER_INTRO_DISMISSED")
			endgame_return=false
			modal=""
			first_open=false
			save_game()
		"display_settings":modal="display_settings"
		"display_fps","display_motion","display_contrast","display_labels":
			if modal!="display_settings":return
			var key:String={"display_fps":"fps","display_motion":"reduced_motion","display_contrast":"high_contrast","display_labels":"large_labels"}[id]
			var value=(30 if display_prefs.values.fps==60 else 60) if key=="fps" else not display_prefs.values[key]
			if display_prefs.set_value(key,value):
				display_prefs.apply()
				style_cache.clear();text_fit_cache.clear()
				print("EMBER_DISPLAY_SETTING_"+key+"_"+str(value))
			else:tell("Nie udało się zapisać ustawienia.")
		"help": modal="help"
		"difficulty":modal="difficulty"
		"attributes":modal="attributes"
		"skilltree":modal="skilltree"
		"tree_reset_prompt":
			if state.can_reset_tree(selected_hero):modal="tree_reset"
		"tree_reset_confirm":
			if state.reset_tree(selected_hero):save_game();modal="skilltree"
		"backup":
			backup_status=""
			backup_candidate=null
			modal="backup"
		"backup_export":choose_backup_file(true)
		"backup_import":
			backup_candidate=null
			choose_backup_file(false)
		"backup_confirm":
			if backup_candidate!=null and state.battle<0:
				if not saves.replace_active(backup_candidate):
					backup_status="Nie udało się przywrócić zapisu. Bieżący slot pozostaje nienaruszony."
					return
				reset_session(backup_candidate)
				first_open=false
				backup_status="Zapis przywrócony w slocie "+str(saves.active_slot+1)+"."
		"updates":
			update_status="Sprawdzanie…"
			update_url=""
			update_checker.check()
		"open_update":
			if not update_url.is_empty(): OS.shell_open(update_url)
		"download_update":update_checker.download()
		"cancel_update":update_checker.cancel()
		"install_update":
			save_game()
			update_checker.install()
		"auto_skills": state.auto_skills=not state.auto_skills
		"village_list":village_page=0;modal="village_list"
		"village_page":village_page=1-village_page
		"village_hub":modal="village_hub"
		"village_contracts":modal="village_contracts"
		"hire_worker":
			if state.hire_worker():save_game();tell("Nowy pracownik w osadzie")
		"brew":
			if state.brew():save_game();tell("Mikstura gotowa")
		"use_potion":
			if state.use_potion():save_game();tell("Drużyna uleczona")
		"caravan_claim":
			if state.claim_caravan():save_game();tell("Odebrano zasoby karawany")
		"temper_open":
			if state.at_settlement() and state.village_buildings[3]>0:modal="temper"
		"item_detail_back":modal="item_detail"
		"vendor_sell":
			vendor_page=0
			modal="vendor_sell"
		"vendorprev":vendor_page=maxi(0,vendor_page-1)
		"vendornext":vendor_page=mini(1,vendor_page+1)
		"party": modal="party"
		"formation":
			selected_reserve=-1
			selected_active_slot=-1
			modal="formation"
		"inventory":
			selected_slot=0
			inventory_page=0
			modal="inventory"
		"inventory_back":modal="inventory"
		"inventory_prev":inventory_page=maxi(0,inventory_page-1)
		"inventory_next":inventory_page+=1
		"gear_sets":modal="gear_sets"
		"heroback": modal="hero"
		"removeitem":
			if state.equip_item(selected_hero,selected_slot,-1):save_game()
		"base": modal="base"
		"research": modal="research"
		"facilities": modal="facilities"
		"market":
			if state.facilities[0]>0:modal="market"
		"workshop":
			if state.facilities[1]>0:modal="workshop"
		"recipeprev":recipe_page=maxi(0,recipe_page-1)
		"recipenext":recipe_page=mini(floori((Economy.ORDERS.size()-1)/3.0),recipe_page+1)
		"map": modal="map";map_page=1 if state.region>=4 else 0
		"map_page":
			map_page=1-map_page
			print("EMBER_WORLD_MAP_PAGE_"+str(map_page))
		"atlas":
			if state.dungeon<0:
				atlas_sector=clampi(floori(state.position.y/50),0,3)*4+clampi(floori(state.position.x/50),0,3)
				modal="atlas"
		"dungeon_atlas":
			if state.dungeon>=0:modal="dungeon_atlas"
		"floor":
			if state.dungeon<0:return
			if state.dungeon<Frontier.REALMS and not state.lower_unlocked(state.dungeon):
				tell("Najpierw rozwiąż runy i pokonaj bossa piętra.");return
			modal=""
			set_dungeon_target(Dungeon.STAIR if state.dungeon<Frontier.REALMS else Vector2(3,3))
			pending_stair=true
		"dungeon_next":
			var next:int=state.next_dungeon_enemy()
			if next>=0:
				modal=""
				set_dungeon_target(Campaign.point(Dungeon.ENEMIES[next].pos))
		"atlas_overview":
			atlas_sector=-1 if atlas_sector>=0 else clampi(floori(state.position.y/50),0,3)*4+clampi(floori(state.position.x/50),0,3)
		"journal": modal="expedition" if state.region>=4 else "journal"
		"tasks":modal="tasks"
		"late_story":
			if state.region>=4:modal="late_story"
		"late_claim":
			if state.claim_late_act():save_game();tell("Akt ukończony. Reputacja wzrosła.")
		"factions":modal="factions"
		"companions":modal="companions"
		"companion_prev":companion_page=0
		"companion_next":companion_page=1
		"tales": modal="tales"
		"discoveryback":modal="discovery"
		"tale":
			if Chronicle.at_site(selected_discovery)>=0 and state.discovered.has(selected_discovery):modal="tale"
		"story":modal="story"
		"actclaim":
			if state.claim_act():
				tell("Zadanie fabularne ukończone!")
				save_game()
		"pageprev": roster_page=maxi(0,roster_page-1)
		"pagenext": roster_page=mini(floori((Campaign.HEROES.size()-1)/6.0),roster_page+1)
		"npc":
			approaching_villager=-1
			approaching_gate=-1
			approaching_discovery=-1
			if state.position.distance_to(Campaign.NPC_POS)<=1.45:
				modal="expedition" if state.region>=4 else "npc"
			else:
				modal=""
				approaching_npc=true
				target=Campaign.NPC_POS
		"questnpc":
			var q:int=state.interact_npc()
			if q==1:tell("Zadanie przyjęte!")
			if q==2:tell("Zadanie ukończone: nagroda przyznana.")
			save_game()
		"home":
			modal=""
			approaching_villager=-1
			if state.dungeon>=0:
				state.leave_dungeon()
				dungeon_nav=null
				dungeon_path.clear()
			else:state.travel(0)
			approaching_gate=-1
			approaching_npc=false
			approaching_discovery=-1
			target=state.position
			center_camera()
			save_game()
		_:
			var words=id.split(":")
			if words.size()==3 and words[0] in ["item_detail","wear_variant","sell_variant"]:
				var item:int=int(words[1]);var roll:int=int(words[2])
				if not Kit.valid(item,roll):return
				if words[0]=="item_detail" and state.variant_count(item,roll)>0:
					selected_item_id=item;selected_item_roll=roll;modal="item_detail"
				elif words[0]=="wear_variant":
					if state.equip_variant(selected_hero,selected_slot,item,roll):save_game()
				elif words[0]=="sell_variant":
					if state.sell_variant(item,roll):
						save_game()
						if state.variant_count(item,roll)==0:modal="inventory"
				return
			if words.size()==3 and words[0]=="tree_learn":
				var branch:int=int(words[1]);var node:int=int(words[2])
				if branch in [0,1] and state.tree_rank(selected_hero,branch)==node and state.learn_tree(selected_hero,branch):save_game()
				return
			if words.size()!=2:return
			var i:int=int(words[1])
			var ok:bool=false
			match words[0]:
				"reserve_pick":
					if state.at_settlement() and state.owned.has(i) and not state.party.has(i):
						selected_reserve=i
						selected_active_slot=-1
					return
				"swap":
					if selected_reserve>=0:
						ok=state.toggle_party(selected_reserve) if i==state.party.size() else state.swap_party(i,selected_reserve)
						if ok:selected_reserve=-1
					elif state.at_settlement() and i<state.party.size():
						if selected_active_slot<0:selected_active_slot=i;return
						if selected_active_slot==i:selected_active_slot=-1;return
						ok=state.swap_slots(selected_active_slot,i)
						selected_active_slot=-1
				"frontier_site":
					navigate_frontier(i)
					return
				"frontier_enemy":
					if i>=0 and i<Frontier.TOTAL and Frontier.realm(i)==state.region and state.dungeon<0:
						approaching_npc=false;approaching_discovery=-1;approaching_frontier=-1;approaching_gate=-1;approaching_villager=-1
						target=Campaign.point(Frontier.group(i).pos)
						modal=""
					return
				"secret_answer":
					ok=state.solve_frontier(selected_frontier,i)
					frontier_outcome=state.frontier_event
					if ok:save_game()
					return
				"frontier_assist":
					ok=state.assist_frontier(i)
					if ok:frontier_outcome=state.frontier_event
				"frontier_claim","frontier_risk":
					ok=state.discover_frontier(i,words[0]=="frontier_risk")
					if ok:frontier_outcome=state.frontier_event
				"camptravel":
					ok=state.frontier_camp_travel(i)
					if ok:
						target=state.position
						world_path.clear()
						world_path_goal=Vector2(-1,-1)
						approaching_frontier=-1;approaching_npc=false;approaching_discovery=-1;approaching_gate=-1;approaching_villager=-1
						center_camera()
						modal=""
				"villager":
					if i<0 or i>=Economy.VILLAGERS.size() or state.region!=0 or state.dungeon>=0 or state.battle>=0:return
					selected_villager=i
					approaching_npc=false
					approaching_discovery=-1
					approaching_gate=-1
					if state.near_villager(i):
						target=state.position
						modal="villager"
					else:
						modal=""
						approaching_villager=i
						target=Campaign.point(Economy.VILLAGERS[i].pos)
					return
				"vservice":
					if i in [0,1,2,3]:modal=Village.BUILDINGS[i].service
					return
				"vbuild":
					ok=state.build_village(i)
					if ok:tell("Rozbudowano: "+Village.BUILDINGS[i].name)
				"worker_plus":ok=state.assign_worker(i,1)
				"worker_minus":ok=state.assign_worker(i,-1)
				"vcontract":ok=state.village_contract_interact(i)
				"caravan_send":ok=state.send_caravan(i)
				"temper_kind":
					var next:int=state.temper_variant(selected_item_id,selected_item_roll,i)
					if next>=0:
						selected_item_roll=next;modal="item_detail";ok=true
				"contract":ok=state.contract_interact(i)
				"actchoice":ok=state.choose_act(i)
				"late_choice":ok=state.choose_late_act(i)
				"companion_detail":
					if i>=0 and i<Narrative.COMPANIONS.size():selected_companion=i;modal="companion_detail"
					return
				"companion_choice":ok=state.choose_companion(selected_companion,i)
				"companion_claim":
					ok=state.claim_companion(i)
					if ok:tell("Historia ukończona: trwała premia bohatera.")
				"companion_guide":
					if state.pin_companion(i):guide_target(state.companion_target(i))
					return
				"faction_guide":
					if state.pin_faction(i):guide_target(state.faction_target(i))
					return
				"faction_claim":
					ok=state.claim_faction(i)
					if ok:tell("Nagroda frakcji odebrana.")
				"difficulty":ok=state.set_difficulty(i)
				"attribute":ok=state.allocate_attribute(selected_hero,i)
				"guide":
					guide_task(i)
					return
				"talechoice":
					ok=state.resolve_tale(Chronicle.at_site(selected_discovery),i)
					if ok:tell("Decyzja zapisana w kronice.")
				"cast":
					state.queue_skill(i)
					return
				"recruit": ok=state.recruit(i)
				"slot":
					selected_slot=i
					inventory_page=0
					return
				"wear":
					ok=state.equip_item(selected_hero,selected_slot,i)
				"sell":ok=state.sell_item(i)
				"ng_pick":
					if modal=="ng_plus" and i>=0 and i<3 and i!=saves.active_slot and saves.slot_info(i).status=="empty" and saves.ng_plus_available(state):
						ng_target=i;modal="ng_confirm"
					return
				"slot_open":
					open_slot(i)
					return
				"rune":
					if state.dungeon<0 or state.dungeon>=Frontier.REALMS or i<0 or i>=3 or state.rune_progress[state.dungeon]>=3:return
					modal=""
					set_dungeon_target(Dungeon.RUNES[i])
					pending_rune=i
					return
				"dchest":
					if state.dungeon>=0 and Dungeon.chest_dungeon(i)==state.dungeon:set_dungeon_target(Campaign.point(Dungeon.CHESTS[i].pos))
					return
				"denemy":
					if state.dungeon>=0 and Dungeon.enemy_dungeon(i)==state.dungeon:
						if not Dungeon.prerequisites(i).all(func(n):return state.dungeon_defeated.has(n)):
							tell("Pokonaj wymaganych strażników przed bossem.")
						else:set_dungeon_target(Campaign.point(Dungeon.ENEMIES[i].pos))
					return
				"gate":
					approaching_villager=-1
					if i<0 or i>=Dungeon.MAPS.size() or i!=state.region or state.dungeon>=0 or state.battle>=0:return
					selected_gate=i
					approaching_npc=false
					approaching_discovery=-1
					var pos:Vector2=Campaign.point(Dungeon.MAPS[i].entry)
					if state.position.distance_to(pos)<=1.55:
						target=state.position
						modal="gate"
					else:
						modal=""
						approaching_gate=i
						target=pos
					return
				"enter":
					ok=state.enter_dungeon(i)
					if ok:
						modal=""
						approaching_gate=-1
						setup_dungeon()
				"gear": ok=state.equip(i)
				"upgrade": ok=state.upgrade(i)
				"facility":ok=state.build_facility(i)
				"buy":ok=state.buy_item(i)
				"tradebuy":ok=state.trade(i,true)
				"tradesell":ok=state.trade(i,false)
				"order":ok=state.enqueue_order(i)
				"talent": ok=state.learn(i,0)
				"vital": ok=state.learn(i,1)
				"front": ok=state.front(i)
				"toggle": ok=state.toggle_party(i)
				"study": ok=state.study(i)
				"travel":
					approaching_villager=-1
					ok=state.travel(i)
					if ok:
						modal=""
						approaching_npc=false
						approaching_discovery=-1
						target=state.position
						center_camera()
				"poi":
					approaching_villager=-1
					if i<0 or i>=Campaign.DISCOVERIES.size() or Campaign.discovery_region(i)!=state.region or state.battle>=0:return
					selected_discovery=i
					approaching_gate=-1
					approaching_npc=false
					var pos:Vector2=Campaign.point(Campaign.DISCOVERIES[i].pos)
					if state.position.distance_to(pos)<=1.5:
						modal="discovery"
						target=state.position
					else:
						modal=""
						approaching_discovery=i
						target=pos
					return
				"claim":
					ok=state.discover(i)
					if ok:tell("Odkryto: "+Campaign.DISCOVERIES[i].name)
				"detail":
					selected_hero=i
					modal="hero"
					return
			if ok: save_game()
			else: tell("Brak zasobów lub osiągnięto limit.")

func center_camera():
	camera=state.position
	world_path.clear()
	world_path_goal=Vector2(-1,-1)
