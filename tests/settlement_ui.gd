extends SceneTree
const V=preload("res://scripts/settlement_data.gd")
const E=preload("res://scripts/economy_data.gd")
const C=preload("res://scripts/campaign.gd")
const D=preload("res://scripts/dungeon_data.gd")
const F=preload("res://scripts/frontier_data.gd")
const Motion=preload("res://scripts/nav_motion.gd")
var game:Node
func _initialize():call_deferred("run")
func fail(msg:String):
	printerr("EMBER_SETTLEMENT_UI_FAIL: "+msg)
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
	game.state.gold=1500;game.state.wood=700;game.state.stone=700
	await tap(997,708);await tap(880,131)
	if game.modal!="village_hub":fail("open living settlement");return
	await tap(400,359)
	if game.state.village_buildings[0]!=1:fail("build housing by touch");return
	await tap(400,400)
	if game.modal!="workers":fail("worker service");return
	await tap(640,634);await tap(965,280);await tap(965,404)
	if game.state.worker_total!=3 or game.state.workers!=[1,1,0]:fail("hire and assign via touch");return
	await snap("village-workers")
	await tap(900,131);await tap(850,359);await tap(850,400)
	if game.modal!="infirmary" or game.state.village_buildings[1]!=1:fail("lazaret construction");return
	await tap(770,440)
	if game.state.potions!=1:fail("brew via touch");return
	await snap("village-lazaret")
	await tap(900,131);await tap(420,581);await tap(420,622)
	if game.modal!="caravan" or game.state.village_buildings[2]!=1:fail("caravan service");return
	await tap(400,431)
	if game.state.caravan_route!=0:fail("dispatch route");return
	await snap("village-caravan")
	game.state.produce(40)
	await process_frame;await process_frame
	await tap(880,240)
	if game.state.caravan_route!=-1 or game.state.caravan_completed!=1:fail("claim actual route");return
	await tap(900,131);await tap(850,581)
	if game.state.village_buildings[3]!=0:fail("locked forge");return
	await tap(900,131);await tap(850,667)
	if game.modal!="facilities":fail("old workshop menu");return
	await tap(880,425)
	if game.state.facilities[1]!=1:fail("workshop prerequisite");return
	await tap(900,131);await tap(880,131);await tap(850,581);await tap(850,622)
	if game.modal!="forge" or game.state.village_buildings[3]!=1:fail("forge construction");return
	game.state.grant_item(0)
	await tap(770,478)
	if game.modal!="inventory":fail("forge goes to equipment");return
	await tap(300,335);await tap(740,131)
	if game.modal!="temper":fail("select forge item");return
	await snap("village-temper")
	await tap(420,324)
	if game.modal!="item_detail" or game.selected_item_roll!=1 or game.state.variant_count(0,1)!=1:fail("temper exact variant by touch");return
	await tap(425,659)
	if game.state.equipment[0]!=0 or game.state.equipment_rolls[0]!=1:fail("use upgraded item");return
	await tap(1032,130);await tap(997,708);await tap(880,131);await tap(730,131)
	if game.modal!="village_contracts":fail("new contracts board");return
	await tap(410,324);await tap(410,324)
	if game.state.village_contracts[0]!=2:fail("staff contract accept/claim");return
	await snap("village-contracts")
	await tap(900,131);await snap("living-settlement")
	await tap(1032,130)
	# Visible new structures use the same pathfinding grid and don't block NPCs.
	game.ensure_world_nav()
	var nav:AStarGrid2D=game.world_nav
	for b in V.BUILDINGS:
		if Motion.clear_cell(nav,Vector2i(C.point(b.pos))):fail("constructed building must collide");return
	var seen:Dictionary={Vector2i(4,4):true};var queue:Array=[Vector2i(4,4)];var index:int=0
	while index<queue.size():
		var cell:Vector2i=queue[index];index+=1
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var next:Vector2i=cell+d
			if Motion.clear_cell(nav,next) and not seen.has(next):seen[next]=true;queue.append(next)
	for npc in E.VILLAGERS:
		if not seen.has(Vector2i(C.point(npc.pos).round())):fail("resident unreachable "+npc.name);return
	for i in F.ids(0):
		for p in [F.group(i).pos,F.cache(i).pos,F.site(i).pos]:
			if not seen.has(Vector2i(C.point(p))):fail("built settlement blocked goal");return
	for i in 8:
		if not seen.has(Vector2i(C.point(C.RESOURCES[i].pos))):fail("built settlement blocked old resource");return
	await snap("settlement-map-built")
	await tap(190,243);await tap(880,131)
	if game.modal!="village_list" or game.village_page!=1:fail("new resident page");return
	await tap(400,390)
	for i in 100:
		if game.modal=="villager":break
		game.move_world(.15)
		await process_frame
	if game.modal!="villager" or game.selected_villager!=3:fail("navigate to new NPC Mara");return
	await snap("resident-mara")
	await tap(740,360)
	if game.modal!="workers":fail("Mara opens workers");return
	await tap(1032,130)
	# Dungeon HUD potion (outside turn-based combat).
	game.state.discovered.append(int(D.MAPS[0].required));game.state.dungeon=0;game.state.position=Vector2(3,3);game.setup_dungeon();game.state.hp[0]=1
	await process_frame;await process_frame
	await tap(190,243)
	if game.state.potions!=0 or game.state.hp[0]<=1:fail("potion accessible in real dungeon HUD");return
	await snap("dungeon-potion")
	var save=JSON.parse_string(FileAccess.get_file_as_string(game.SAVE));var restored=C.new()
	if not restored.restore(save) or restored.village_buildings!=game.state.village_buildings or restored.workers!=game.state.workers or restored.equipment_rolls!=game.state.equipment_rolls:fail("actual UI save");return
	print("EMBER_SETTLEMENT_UI_PASS")
	quit(0)
