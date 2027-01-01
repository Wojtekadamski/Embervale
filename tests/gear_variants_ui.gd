extends SceneTree
var game:Node
func _initialize():call_deferred("run")
func fail(msg:String):
	printerr("EMBER_GEAR_UI_FAIL: "+msg)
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
func add(id:int,roll:int):
	game.state.item_counts[id]+=1
	if roll>0:game.state.item_variants[id][roll-1]+=1
func run():
	game=load("res://main.tscn").instantiate();root.add_child(game)
	await process_frame;await process_frame
	await tap(400,601);await tap(400,601);await tap(834,708);await tap(894,131);await tap(414,320)
	if game.modal!="hero":fail("hero profile");return
	add(0,0);add(0,1);add(0,5)
	for roll in [1,2,5,6,9,10,13]:add(1,roll)
	await tap(770,520)
	if game.modal!="inventory":fail("open inventory");return
	await snap("variants-list")
	await tap(750,335)
	if game.modal!="item_detail" or game.selected_item_id!=0 or game.selected_item_roll!=1:fail("select exact attack roll");return
	await snap("variant-comparison")
	var old:int=game.state.attack(0)
	await tap(425,659)
	if game.state.equipment[0]!=0 or game.state.equipment_rolls[0]!=1 or game.state.attack(0)!=old+7:fail("equip exact attack roll");return
	await tap(850,659)
	if game.state.item_counts[0]!=3:fail("equipped variant sales blocked");return
	await tap(908,131)
	await tap(315,433)
	if game.modal!="item_detail" or game.selected_item_roll!=5:fail("second roll details");return
	var gold:int=game.state.gold
	await tap(850,659)
	if game.modal!="inventory" or game.state.variant_count(0,5)!=0 or game.state.variant_count(0,1)!=1 or game.state.gold!=gold+15:fail("sell exact free copy");return
	await tap(985,623)
	if game.inventory_page!=1:fail("variant pagination");return
	await snap("variants-page2")
	await tap(285,623)
	if game.inventory_page!=0:fail("previous page");return
	# Equip another item from the Rune set via real armor selection.
	add(8,0)
	await tap(640,241)
	await tap(526,378)
	if game.state.equipment[1]!=8:fail("equip armor");return
	await tap(744,131)
	if game.modal!="gear_sets" or game.state.item_stat(0,"def")!=11:fail("active 2 piece rune set");return
	await snap("gear-sets")
	await tap(900,131)
	if game.modal!="inventory":fail("return to variants");return
	var save=JSON.parse_string(FileAccess.get_file_as_string(game.SAVE))
	var restored=preload("res://scripts/campaign.gd").new()
	if not restored.restore(save) or restored.equipment_rolls!=game.state.equipment_rolls or restored.item_variants!=game.state.item_variants:fail("persist exact variants after UI");return
	print("EMBER_GEAR_UI_PASS")
	quit(0)
