extends SceneTree
const C=preload("res://scripts/campaign.gd")
const D=preload("res://scripts/dungeon_data.gd")
const L=preload("res://scripts/loot_data.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)

func finish(s) -> bool:
	var n=0
	while s.battle>=0 and n<150:
		s.fight_round()
		n+=1
	return n<150
func world_fight(s,i:int)->bool:
	s.position=C.point(C.ENEMIES[i].pos)
	return s.begin(i) and finish(s) and s.defeated.has(i)
func dungeon_fight(s,i:int)->bool:
	s.position=C.point(D.ENEMIES[i].pos)
	return s.begin_dungeon(i) and finish(s) and s.dungeon_defeated.has(i)
func equip_best(s):
	for hero in s.party:
		for slot in range(3):
			var best:int=-1
			var score:int=-1
			for id in L.ITEMS.size():
				var h:Dictionary=L.ITEMS[id]
				if h.slot!=slot or s.available(id)<1:continue
				var a:int=h.atk*7+h.hp+int(h.def)*6+int(h.power)*2
				if a>score:
					best=id
					score=a
			var current:int=s.equipment[hero*3+slot]
			if current>=0:
				var h:Dictionary=L.ITEMS[current]
				if int(h.atk)*7+int(h.hp)+int(h.def)*6+int(h.power)*2>=score:continue
			if best>=0:s.equip_item(hero,slot,best)
func gather_region(s,r:int):
	for i in range(r*8,r*8+8):
		s.position=C.point(C.RESOURCES[i].pos)
		s.gather(i)
	for i in range(r*4,r*4+4):
		s.position=C.point(C.DISCOVERIES[i].pos)
		s.discover(i)
func invest(s):
	for i in s.party:
		s.learn(i,0)
		s.learn(i,1)
		s.equip(i)
	s.study(0)
	s.study(2)
	equip_best(s)
func _initialize():
	for dungeon in range(3):
		var grid=D.grid(dungeon)
		for p in [Vector2i(0,0),Vector2i(16,16)]:check(grid.is_point_solid(p),"walls blocked")
		for i in range(dungeon*4,dungeon*4+4):
			var pt=Vector2i(C.point(D.ENEMIES[i].pos))
			check(D.passable(dungeon,pt) and not grid.get_id_path(Vector2i(3,3),pt).is_empty(),"enemy reachable "+str(i))
		for i in range(dungeon*2,dungeon*2+2):
			var pt=Vector2i(C.point(D.CHESTS[i].pos))
			check(D.passable(dungeon,pt) and not grid.get_id_path(Vector2i(3,3),pt).is_empty(),"chest reachable "+str(i))
		for i in range(dungeon*3,dungeon*3+3):check(D.passable(dungeon,Vector2i(C.point(D.TRAPS[i].pos))),"trap on floor "+str(i))
	var s=C.new()
	check(not s.enter_dungeon(0),"gate locked")
	check(not s.equip_item(0,0,0),"cannot equip unowned")
	s.grant_item(0)
	var base:int=s.attack(0)
	check(not s.equip_item(0,1,0),"wrong slot blocked")
	check(s.equip_item(0,0,0) and s.attack(0)==base+5 and s.effect_power(0,"first")==5,"weapon actual stats and effect")
	check(not s.equip_item(1,0,0) and s.available(0)==0,"cannot equip same copy twice")
	check(not s.sell_item(0),"equipped item cannot be sold")
	check(s.equip_item(0,0,-1) and s.available(0)==1,"unequip")
	var gold:int=s.gold
	check(s.sell_item(0) and s.gold==gold+12 and s.item_counts[0]==0,"sell free item")
	s.grant_item(7)
	var max_before:int=s.max_hp(0)
	check(s.equip_item(0,1,7) and s.max_hp(0)==max_before+32 and s.item_stat(0,"def")==6,"armor actual stats")
	s.grant_item(12)
	check(s.equip_item(2,2,12) and s.effect_power(2,"healing")==5,"amulet actual effect")
	var migrated=s.snapshot();migrated.version=3
	migrated.defeated=[0,3]
	var r=C.new()
	check(r.restore(migrated) and r.item_counts[0]==1 and r.item_counts[8]==1,"legacy kills receive loot")
	# Real playthrough: gather, recruit, win world fights, equip/upgrade, then dungeon.
	s=C.new()
	for region in range(3):
		check(s.travel(region),"travel")
		gather_region(s,region)
		for i in range(3,10):
			if s.recruit(i):pass
		if region==1 and s.owned.has(6):
			s.toggle_party(4)
			s.toggle_party(6)
		if region==2 and s.owned.has(8):
			s.toggle_party(1)
			s.toggle_party(8)
		for i in range(region*4,region*4+4):
			invest(s)
			check(world_fight(s,i),"world victory "+str(i))
		s.position=C.point(D.MAPS[region].entry)
		check(s.enter_dungeon(region),"enter dungeon "+str(region))
		check(not s.travel(0) and not s.gather(0),"world action disabled in dungeon")
		s.position=C.point(D.ENEMIES[region*4+3].pos)
		check(not s.begin_dungeon(region*4+3),"boss locked")
		for i in range(region*2,region*2+2):
			s.position=C.point(D.CHESTS[i].pos)
			check(s.open_chest(i),"open chest "+str(i))
			check(not s.open_chest(i),"no duped chest "+str(i))
		s.position=C.point(D.TRAPS[region*3].pos)
		var hp_before:int=s.hp[s.party[0]]
		check(s.trigger_trap(region*3) and s.hp[s.party[0]]<hp_before,"trap actual damage")
		check(not s.trigger_trap(region*3),"trap one-time")
		var saved=C.new()
		check(saved.restore(JSON.parse_string(JSON.stringify(s.snapshot()))) and saved.snapshot()==s.snapshot(),"dungeon save with wounds")
		for i in range(region*4,region*4+4):
			invest(s)
			check(dungeon_fight(s,i),"dungeon victory "+str(i))
		check(s.dungeon_outer_cleared(region) and not s.dungeon_cleared(region),"outer boss finished; deep wing remains")
		check(s.leave_dungeon() and s.dungeon<0,"return from dungeon")
	for i in range(L.ITEMS.size()):
		check(s.item_counts[i]>0,"obtainable loot "+str(i))
	check(s.quest==5,"world campaign remains complete")
	var n=C.new()
	check(n.restore(JSON.parse_string(JSON.stringify(s.snapshot()))) and n.snapshot()==s.snapshot(),"all loot and clears preserved")
	var bad=s.snapshot();bad.equipment[0]=15
	check(not n.restore(bad),"invalid slot rejected from save")
	print("EMBER_LOOT_DUNGEON: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
