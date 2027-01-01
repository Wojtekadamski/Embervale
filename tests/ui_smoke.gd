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
func wait_anim():
	for j in 35:
		if game.arena_anim.is_empty():return
		await create_timer(.05).timeout
	if not game.arena_anim.is_empty():fail("animation timed out")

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
	game.state.initiative_mode=false
	await process_frame
	await process_frame
	if game.modal!="prologue":
		fail("prologue missing on fresh save")
		return
	await tap(400,601)
	if game.modal!="intro":fail("tutorial missing after skip");return
	await tap(400,601)
	if game.modal!="":
		fail("touch did not close intro")
		return
	await tap(1178,48)
	await tap(540,131)
	if game.modal!="difficulty":
		fail("difficulty menu")
		return
	await tap(936,494)
	if game.state.difficulty!=2:
		fail("hard difficulty selected")
		return
	await tap(936,381)
	if game.state.difficulty!=1:
		fail("normal restored")
		return
	await snap("difficulty")
	await tap(1032,130)
	await tap(1178,48)
	await tap(735,130)
	if game.modal!="backup":
		fail("backup screen")
		return
	await snap("backup")
	await tap(1032,130)
	await tap(834,708)
	if game.modal!="formation":
		fail("formation overview")
		return
	await tap(894,131)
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
	game.state.points=2
	await tap(751,131)
	if game.modal!="attributes":
		fail("attribute menu")
		return
	var before_atk:int=game.state.attack(0)
	await tap(400,326)
	if game.state.attribute(0,0)!=1 or game.state.attack(0)!=before_atk+2:
		fail("real strength allocation")
		return
	await snap("attributes")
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
	game.state.gold=1000
	game.state.wood=500
	game.state.stone=500
	await tap(997,708)
	await tap(850,664)
	if game.modal!="facilities":
		fail("settlement expansion menu")
		return
	await tap(880,300)
	await tap(880,425)
	await tap(880,550)
	if game.state.facilities!=[1,1,1]:
		fail("build three facilities")
		return
	await snap("settlement")
	await tap(510,300)
	if game.modal!="market":
		fail("market menu")
		return
	await tap(550,242)
	if game.state.item_counts[0]!=1:
		fail("purchase through market")
		return
	await snap("market")
	await tap(884,131)
	await tap(510,425)
	if game.modal!="workshop":
		fail("workshop menu")
		return
	await tap(472,360)
	if game.state.orders.size()!=1 or game.state.item_counts[0]!=0:
		fail("queue craft through UI")
		return
	await snap("workshop")
	game.state.produce(20)
	if game.state.item_counts[1]!=1 or not game.state.orders.is_empty():
		fail("craft delivered")
		return
	await tap(1032,130)
	# Resident list is an accessible alternative to touching the NPC sprite.
	await tap(190,243)
	if game.modal!="village_list":
		fail("settlement residents")
		return
	await tap(480,601)
	var village=preload("res://scripts/economy_data.gd").VILLAGERS
	game.state.position=game.state.point(village[2].pos)
	game.camera=game.state.position
	await process_frame
	await process_frame
	if game.modal!="villager" or game.selected_villager!=2:
		fail("visit quest giver")
		return
	await tap(905,350)
	if game.state.contracts[0]!=1:
		fail("accept contract")
		return
	await snap("contracts")
	await tap(905,350)
	if game.state.contracts[0]!=2:
		fail("deliver contract")
		return
	await tap(1032,130)
	game.state.position=game.state.point(village[0].pos)
	game.target=game.state.position
	game.camera=game.state.position
	await process_frame
	await process_frame
	# Direct sprite interaction for merchant.
	var merchant=game.iso(game.state.point(village[0].pos))+Vector2(0,-50)
	await tap(merchant.x,merchant.y)
	if game.modal!="villager" or game.selected_villager!=0:
		fail("merchant sprite touch")
		return
	await tap(720,440)
	if game.modal!="vendor_sell":
		fail("merchant sell window")
		return
	var before:int=game.state.item_counts[1]
	await tap(980,275)
	if game.state.item_counts[1]!=before-1:
		fail("sell crafted bow through merchant")
		return
	await snap("merchant")
	await tap(1032,130)
	await tap(1170,294)
	if game.modal!="map":
		fail("world map button")
		return
	# Locked destination must not activate.
	await tap(529,583)
	if game.state.region!=0:
		fail("locked travel bypass")
		return
	game.state.defeated.append(3)
	await process_frame
	await process_frame
	await tap(529,583)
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
	await tap(885,131)
	if game.modal!="tasks":
		fail("quest journal")
		return
	await snap("tasks")
	await tap(935,442)
	if game.state.tracked_task!=2 or game.modal!="" or not game.approaching_npc:
		fail("pin and guide to actual NPC")
		return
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
	# New story: first encounter, journal navigation and linked second encounter.
	await tap(780,602)
	if game.modal!="tale":
		fail("discovery story button")
		return
	await snap("tale")
	await tap(725,450)
	if game.state.tale_choices[0]!=0:
		fail("first tale decision")
		return
	await tap(312,640)
	if game.modal!="tales":
		fail("regional tales")
		return
	await snap("tales")
	await tap(704,614)
	game.state.position=game.state.point(game.state.DISCOVERIES[1].pos)
	await process_frame
	await process_frame
	if game.modal!="discovery" or game.selected_discovery!=1:
		fail("navigate to linked tale")
		return
	await tap(780,520)
	await tap(780,602)
	if game.modal!="tale":
		fail("linked tale")
		return
	await snap("tale-followup")
	await tap(725,606)
	if game.state.tale_choices[1]!=1:
		fail("second tale decision")
		return
	# Gear detail UI, selecting a real available item and observing stats.
	await tap(1032,130)
	game.state.grant_item(0)
	game.state.grant_item(7)
	game.state.grant_item(12)
	game.state.grant_item(2)
	await process_frame
	await process_frame
	await tap(76,710)
	if game.modal!="hero":
		fail("direct hero card")
		return
	await tap(770,520)
	if game.modal!="inventory":
		fail("equipment menu")
		return
	await snap("equipment")
	var attack_before:int=game.state.attack(0)
	await tap(526,378)
	if game.state.equipment[0]!=0 or game.state.attack(0)!=attack_before+5:
		fail("equip weapon via UI")
		return
	await tap(1032,130)
	# Equip rare weapon for the arena integration check.
	game.state.equip_item(0,0,2)
	# Enter unlocked gate by real touch. First chest is reachable through actual pathfinding.
	game.state.position=game.state.point(preload("res://scripts/dungeon_data.gd").MAPS[0].entry)
	game.target=game.state.position
	game.camera=game.state.position
	await process_frame
	await process_frame
	await tap(640,365)
	if game.modal!="gate":
		fail("dungeon gate touch")
		return
	await tap(770,525)
	if game.state.dungeon!=0 or game.modal!="":
		fail("enter dungeon")
		return
	await snap("dungeon")
	# Test actual battle HUD and touch queues without waiting for wall-clock combat.
	game.state.position=game.state.point(preload("res://scripts/dungeon_data.gd").ENEMIES[0].pos)
	game.camera=game.state.position
	game.target=game.state.position
	if not game.state.begin_dungeon(0):
		fail("start dungeon combat")
		return
	await process_frame
	await process_frame
	game.state.enemy_hp=1000
	var enemy_before:int=game.state.enemy_hp
	await create_timer(1.2).timeout
	if game.state.enemy_hp!=enemy_before or game.state.action_count!=0:
		fail("combat must wait for input")
		return
	await tap(150,270)
	await snap("turn-arena")
	await tap(200,682)
	if game.state.last_actor!=0 or game.state.action_count!=1 or game.arena_anim.is_empty():
		fail("basic action through UI and animation")
		return
	await create_timer(.4).timeout
	await snap("melee-impact")
	await wait_anim()
	await tap(365,270)
	await tap(200,682)
	if game.state.last_actor!=1 or game.state.action_count!=2:
		fail("choose second hero")
		return
	await wait_anim()
	await tap(150,270)
	await tap(640,682)
	if game.state.last_casts!=[0]:
		fail("class special through UI")
		return
	await create_timer(.42).timeout
	await snap("combat")
	await wait_anim()
	await tap(365,270)
	await tap(200,682)
	await wait_anim()
	await tap(150,270)
	await tap(1053,682)
	if game.state.last_weapon!=2:
		fail("rare weapon special through UI")
		return
	await create_timer(.42).timeout
	await snap("weapon-special")
	await wait_anim()
	# Enable AUTO, then pause immediately after one legal action.
	var count_before:int=game.state.action_count
	await tap(410,50)
	await create_timer(.38).timeout
	if not game.state.auto_battle or game.state.action_count!=count_before+1:
		fail("AUTO executes legal action")
		return
	await tap(410,50)
	await wait_anim()
	await create_timer(.35).timeout
	if game.state.auto_battle or game.state.action_count!=count_before+1:
		fail("AUTO stops at user toggle")
		return
	game.state.enemy_hp=1
	await tap(200,682)
	await wait_anim()
	if game.state.battle>=0 or game.modal!="battle_result" or not game.state.dungeon_defeated.has(0):
		fail("victory screen after actual turn")
		return
	await snap("victory")
	await tap(640,610)
	if game.modal!="":
		fail("return from victory to dungeon")
		return
	game.arena_id=-1
	game.selected_fighter=-1
	game.state.position=Vector2(3,3)
	game.target=game.state.position
	game.camera=game.state.position
	await process_frame
	await process_frame
	if game.dungeon_nav==null or not game.dungeon_nav.is_point_solid(Vector2i(0,0)):
		fail("dungeon solid wall")
		return
	game.set_dungeon_target(Vector2(5,4))
	if game.dungeon_path.is_empty():
		fail("dungeon chest route")
		return
	for i in range(40):
		game.move_dungeon(.1)
		if game.state.dungeon_chests.has(0):break
	if not game.state.dungeon_chests.has(0):
		fail("dungeon path did not open chest")
		return
	await process_frame
	await process_frame
	# Expanded dungeon atlas and guide, including a reachable deep chamber.
	await tap(1170,294)
	if game.modal!="dungeon_atlas":
		fail("expanded dungeon map")
		return
	await snap("dungeon-atlas")
	await tap(884,460)
	if game.modal!="" or game.dungeon_path.is_empty():
		fail("dungeon guide")
		return
	var dd=preload("res://scripts/dungeon_data.gd")
	game.state.position=Vector2(20,5)
	game.target=game.state.position
	game.camera=game.state.position
	game.dungeon_path.clear()
	await process_frame
	await process_frame
	if not game.state.dungeon_chests.has(dd.chest_ids(0)[-1]):
		fail("deep side chamber treasure")
		return
	await snap("deep-dungeon")
	await tap(1164,704)
	if game.state.dungeon!=-1:
		fail("leave dungeon")
		return
	# Large map, pathfinding across natural barriers, new site and camp.
	game.state.position=Vector2(15,7)
	game.target=game.state.position
	game.camera=game.state.position
	game.state.reveal_world()
	await process_frame
	await process_frame
	await tap(1170,294)
	await tap(883,131)
	if game.modal!="atlas":
		fail("regional atlas")
		return
	await snap("atlas")
	var frontier=preload("res://scripts/frontier_data.gd")
	var site:Vector2=game.state.point(frontier.site(0).pos)
	var cell:float=game.ATLAS_RECT.size.x/game.atlas_size()
	var atlas_point:Vector2=game.atlas_p(site)+Vector2.ONE*cell*.5
	await tap(atlas_point.x,atlas_point.y)
	if game.approaching_frontier!=0:
		fail("atlas waypoint")
		return
	# Simulate ordinary movement along the generated path.
	for step in range(400):
		game.move_world(.15)
		if game.state.position.distance_to(site)<.5:break
		if not frontier.passable(Vector2i(game.state.position.round()),0):
			fail("walked into barrier")
			return
	await process_frame
	await process_frame
	if game.modal!="frontier_site":
		fail("arrival at new site")
		return
	await snap("frontier-site")
	await tap(778,502)
	if not game.state.frontier_sites.has(0):
		fail("unlock fast travel")
		return
	await tap(1032,130)
	# Exercise crossing and pathfinding independent of scripted combat.
	game.target=Vector2(49,44)
	for step in range(700):
		game.move_world(.12)
		if not frontier.passable(Vector2i(game.state.position.round()),0):
			fail("walked into river or ravine")
			return
		if game.state.position.distance_to(game.target)<.1:break
	if game.state.position.distance_to(Vector2(49,44))>.2:
		fail("large map destination unreachable")
		return
	game.camera=game.state.position
	await process_frame
	await process_frame
	await snap("frontier-world")
	await tap(1170,294)
	await tap(883,131)
	await tap(887,474)
	if game.state.position.distance_to(site)>.1 or game.modal!="":
		fail("camp travel action")
		return
	# Actual group UI: freely choose an enemy and defeat both before rewards.
	game.state.position=game.state.point(frontier.group(0).pos)
	game.camera=game.state.position
	game.target=game.state.position
	await process_frame
	await process_frame
	if not game.state.frontier_active() or game.state.foe_hp.size()!=2:
		fail("frontier group opens arena")
		return
	await snap("group-arena")
	await tap(1113,238)
	if game.state.foe_target!=1:
		fail("target selection")
		return
	game.state.foe_hp=[1,1]
	game.state.enemy_hp=1
	await tap(150,270)
	await tap(200,682)
	if not game.state.frontier_active() or game.state.foe_hp[1]!=0 or game.state.foe_target!=0:
		fail("only chosen foe defeated")
		return
	await wait_anim()
	await tap(600,50)
	if not game.state.battle_fast:
		fail("animation speed toggle")
		return
	await tap(410,50)
	await create_timer(1.0).timeout
	await wait_anim()
	if game.state.battle>=0 or game.modal!="battle_result" or not game.state.frontier_defeated.has(0):
		fail("group victory after both foes")
		return
	await tap(640,610)
	game.state.auto_battle=false
	game.state.battle_fast=false
	# Overview zooms to a far sector without revealing it. Travel loads bounded visual chunks.
	await tap(1170,294)
	await tap(883,131)
	await tap(884,238)
	if game.atlas_sector!=-1:
		fail("overview zoom")
		return
	await snap("world-overview")
	var far_id:int=frontier.sector_ids(0,15)[0]
	var far:Vector2=game.state.point(frontier.site(far_id).pos)
	if game.state.is_explored(0,far):
		fail("unexplored far sector exposed")
		return
	var far_sector_point:Vector2=game.atlas_p(far)
	await tap(far_sector_point.x,far_sector_point.y)
	if game.atlas_sector!=15:
		fail("overview selects sector")
		return
	far_sector_point=game.atlas_p(far)+Vector2(2,2)
	await tap(far_sector_point.x,far_sector_point.y)
	if game.modal!="" or game.target.distance_to(far)>2:
		fail("journey into fog")
		return
	game.target=far
	for step in range(2200):
		game.move_world(.2)
		game.state.reveal_world()
		if not frontier.passable(Vector2i(game.state.position.round()),0):
			fail("deep wilderness impassable terrain crossed")
			return
		if game.state.position.distance_to(far)<.06:break
	if game.state.position.distance_to(far)>.2 or not game.state.is_explored(0,far):
		fail("far camp route")
		return
	game.camera=game.state.position
	game.local_decorations()
	if game.chunk_cache.size()>25:
		fail("unbounded chunk cache")
		return
	await process_frame
	await process_frame
	await snap("far-world")
	await tap(1170,294)
	await tap(883,131)
	far_sector_point=game.atlas_p(far)+Vector2(2,2)
	await tap(far_sector_point.x,far_sector_point.y)
	if game.modal!="frontier_site":
		fail("far camp interaction")
		return
	await tap(778,502)
	if not game.state.frontier_sites.has(far_id):
		fail("far camp discovered")
		return
	await tap(1032,130)
	# Choose actual story branch through NPC dialogue, earn unlock and travel.
	game.state.defeated.append_array([7,10,11])
	game.state.quest=5
	await process_frame
	await process_frame
	await tap(1170,294)
	await tap(959,583)
	if game.state.region!=0:
		fail("locked final act")
		return
	await tap(744,583)
	if game.state.region!=2:
		fail("travel to Act III")
		return
	game.state.position=game.state.NPC_POS
	game.target=game.state.position
	game.camera=game.state.position
	await process_frame
	await process_frame
	await tap(107,157)
	await tap(407,615)
	if game.modal!="story":
		fail("story dialogue")
		return
	await snap("story")
	await tap(743,405)
	if game.state.act_choices[2]!=0:
		fail("story decision touch")
		return
	await tap(745,512)
	if game.state.act_claimed[2]!=1:
		fail("claim unlock")
		return
	await tap(1032,130)
	await tap(1170,294)
	await snap("acts")
	await tap(959,583)
	if game.state.region!=3:
		fail("new marsh travel")
		return
	await snap("marsh")
	game.state.position=game.state.NPC_POS
	game.target=game.state.position
	game.camera=game.state.position
	await process_frame
	await process_frame
	await tap(107,157)
	await tap(407,615)
	await tap(744,569)
	if game.state.act_choices[3]!=1:
		fail("final branch selected")
		return
	await tap(1032,130)
	game.state.position=game.state.point(game.state.ENEMIES[15].pos)
	game.camera=game.state.position
	game.target=game.state.position
	await process_frame
	await process_frame
	if game.state.battle>=0:
		fail("final boss guard gate")
		return
	game.state.defeated.append_array([12,13,14])
	await process_frame
	await process_frame
	if game.state.battle!=15:
		fail("final boss starts")
		return
	await snap("queen")
	game.state.turn=1
	game.state.actions_in_round=game.state.action_budget-1
	await tap(200,682)
	if game.arena_anim.is_empty() or not game.arena_anim.counter or game.arena_anim.counter_pattern!="tide":
		fail("boss counter animation")
		return
	await create_timer(.95).timeout
	await snap("boss-counter")
	await wait_anim()
	print("EMBER_UI_PASS")
	quit()
