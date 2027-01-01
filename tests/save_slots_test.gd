extends SceneTree
const C=preload("res://scripts/campaign.gd")
const S=preload("res://scripts/save_slots.gd")
const B=preload("res://scripts/save_backup.gd")
var checks:int=0
var failures:int=0
var directory:String
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func write_fixture(path:String,text:String):
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(text)
	f.close()
func _initialize():
	# Unique sandbox fixture: never read/write actual user:// campaign slots.
	directory="user://save-slots-test-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(directory)
	var legacy_path:String=directory.path_join("embervale-v1.json")
	var current_path:String=directory.path_join("embervale-slot-2.json")
	var third_path:String=directory.path_join("embervale-slot-3.json")
	var active_path:String=directory.path_join("embervale-active-slot.txt")

	var fresh_root=S.new(directory)
	var first=fresh_root.open_active()
	check(fresh_root.active_slot==0 and first.status=="new" and first.state!=null,"empty first slot")
	check(fresh_root.slot_info(0).status=="empty" and not FileAccess.file_exists(legacy_path),"fresh prologue leaves slot empty")
	var switched=fresh_root.switch_to(1,null)
	check(switched.status=="new" and switched.state!=null and fresh_root.active_slot==1,"switch empty slot before starting campaign")
	check(not FileAccess.file_exists(legacy_path) and not FileAccess.file_exists(current_path),"selection alone never materializes save")
	check(S.new(directory).active_slot==1,"selection persists immediately")
	check(fresh_root.switch_to(-1,switched.state).status=="error" and fresh_root.switch_to(3,switched.state).status=="error","invalid slot rejected")
	check(not fresh_root.save_active(first.state),"stale object cannot save into newly selected slot")

	var c:C=switched.state
	c.gold=824
	c.wood=156
	c.hp[0]-=5
	check(fresh_root.save_active(c) and FileAccess.file_exists(current_path),"first save materializes only active slot")
	var saved1:Dictionary=c.snapshot()
	var info:Dictionary=fresh_root.slot_info(1)
	check(info.status=="ready" and info.level==c.level and info.region==0 and info.dungeon==-1 and info.modified>0,"validated slot metadata")
	check(fresh_root.switch_to(0,null).status=="error","cannot discard bound committed save with null")
	c.gold=825
	var original_snapshot:Dictionary=c.snapshot()
	switched=fresh_root.switch_to(0,c)
	check(switched.status=="new" and fresh_root.active_slot==0,"save previous then start fresh")
	check(B.import_save(current_path).snapshot()==original_snapshot,"old slot saved before switch")
	check(switched.state.snapshot()==C.new().snapshot(),"independent fresh campaign")

	# Existing v17 snapshot is the exact legacy format at slot 0, even when the
	# model now migrates to a newer version. Only fields introduced in newer
	# versions are ignored by legacy restore; no separate envelope format.
	var legacy=C.new()
	legacy.gold=125
	legacy.wood=80
	legacy.hp[0]-=4
	var legacy_data:Dictionary=legacy.snapshot()
	var v17_keys:Array=["version", "rune_progress", "village_buildings", "worker_total", "workers", "potions", "brewed_total", "caravan_route", "caravan_remaining", "caravan_completed", "tempered_total", "village_contracts", "village_goals", "item_variants", "equipment_rolls", "tree_ranks", "auto_battle", "battle_fast", "dungeon_seen", "explored_chunks", "frontier_defeated", "frontier_sites", "frontier_caches", "tracked_task", "attributes", "difficulty", "tale_choices", "act_choices", "act_claimed", "facilities", "production", "orders", "completed_orders", "contracts", "order_goal", "auto_skills", "gold", "wood", "stone", "level", "xp", "building_levels", "party", "owned", "gear", "talents", "vitality", "points", "research", "defeated", "gathered", "discovered", "item_counts", "equipment", "dungeon", "world_return", "dungeon_defeated", "dungeon_chests", "dungeon_traps", "hp", "pos", "quest", "region", "sidequests"]
	for key in legacy_data.keys():
		if not v17_keys.has(key):legacy_data.erase(key)
	legacy_data.version=17
	write_fixture(legacy_path,JSON.stringify(legacy_data))
	var legacy_source:String=FileAccess.get_file_as_string(legacy_path)
	check(not fresh_root.save_active(switched.state),"external/occupied save never overwritten implicitly")
	check(FileAccess.get_file_as_string(legacy_path)==legacy_source,"occupied legacy bytes preserved")
	var reopened=S.new(directory)
	var old=reopened.open_active()
	check(old.status=="ready" and old.state.snapshot().version==C.VERSION and old.state.gold==125 and old.state.hp[0]==legacy.hp[0],"v17 slot 0 validated/migrated")
	check(FileAccess.get_file_as_string(legacy_path)==legacy_source,"migration does not mutate on read")
	check(reopened.open_active().state==old.state,"second open preserves active object")

	old.state.gold=126
	switched=reopened.switch_to(1,old.state)
	check(switched.status=="ready" and switched.state.snapshot()==original_snapshot,"existing slot loads its own state")
	check(B.import_save(legacy_path).gold==126,"slot zero updated after valid commit")
	check(not reopened.save_active(old.state),"old campaign reference cannot overwrite slot 1")
	check(S.new(directory).open_active().state.snapshot()==original_snapshot,"active slot restored across manager restart")
	check(B.export_save(directory.path_join("export.json"),switched.state),"backup export compatible")
	var copy:C=B.import_save(directory.path_join("export.json"))
	check(copy!=null and copy.snapshot()==original_snapshot,"export/import returns same active campaign")
	copy.gold=999
	check(reopened.replace_active(copy) and B.import_save(current_path).gold==999,"explicit replace in active slot")
	check(B.import_save(legacy_path).gold==126,"replace never changes another slot")
	check(not reopened.save_active(switched.state),"pre-import state cannot autosave")

	write_fixture(third_path,"this is not valid JSON")
	var corrupt_bytes:String=FileAccess.get_file_as_string(third_path)
	check(reopened.slot_info(2).status=="corrupt","invalid file distinguished from empty")
	check(reopened.switch_to(2,copy).status=="corrupt" and reopened.active_slot==1,"reject corrupt destination and preserve selection")
	check(FileAccess.get_file_as_string(third_path)==corrupt_bytes,"corrupt target unchanged")
	write_fixture(active_path,"2")
	var corrupt_start=S.new(directory)
	var bad=corrupt_start.open_active()
	check(bad.status=="corrupt" and bad.state==null,"corrupt active does not create replacement state")
	check(not corrupt_start.save_active(C.new()) and not corrupt_start.replace_active(C.new()),"corrupt slot cannot be overwritten with fresh/imported state")
	check(corrupt_start.switch_to(0,null).status=="ready" and corrupt_start.active_slot==0,"corrupt startup can recover to another existing slot")
	check(FileAccess.get_file_as_string(third_path)==corrupt_bytes,"corrupt slot preserved")
	var bound=corrupt_start.open_active().state
	write_fixture(legacy_path,"{}")
	var rejected_source:String=FileAccess.get_file_as_string(legacy_path)
	check(not corrupt_start.save_active(bound) and not corrupt_start.replace_active(C.new()),"disk corruption after load blocked")
	check(corrupt_start.switch_to(1,bound).status=="error" and corrupt_start.active_slot==0,"blocked switch does not discard unsaved campaign")
	check(FileAccess.get_file_as_string(legacy_path)==rejected_source,"no overwrite after disk corruption")

	# Excessively large file and orphaned first-write tmp are not empty.
	var f=FileAccess.open(third_path,FileAccess.WRITE)
	f.store_buffer(PackedByteArray(range(S.LIMIT+1)))
	f.close()
	check(corrupt_start.slot_info(2).status=="corrupt","oversized save rejected")
	DirAccess.remove_absolute(third_path)
	write_fixture(third_path+".tmp","incomplete")
	check(corrupt_start.slot_info(2).status=="corrupt","orphan temp is not an empty slot")
	DirAccess.remove_absolute(third_path+".tmp")
	check(corrupt_start.slot_info(2).status=="empty","truly absent save is empty")

	# Explicit import into an unmaterialized slot and persistence validation.
	write_fixture(active_path,"2")
	var empty_start=S.new(directory)
	check(empty_start.open_active().status=="new","open empty slot for import")
	var imported=C.new()
	imported.gold=234
	check(empty_start.replace_active(imported) and B.import_save(third_path).gold==234,"explicit import can initialize empty slot")
	imported.battle=0
	check(not empty_start.save_active(imported) and empty_start.switch_to(1,imported).status=="error","save and switch blocked in combat")
	imported.battle=-1
	# Selection write failure must not change active index or state.
	DirAccess.make_dir_absolute(active_path+".tmp")
	imported.gold=235
	check(empty_start.switch_to(1,imported).status=="error" and empty_start.active_slot==2,"failed atomic selection leaves active slot")
	check(FileAccess.get_file_as_string(active_path)=="2" and B.import_save(third_path).gold==235,"previous slot saved, active metadata unchanged on failure")
	DirAccess.remove_absolute(active_path+".tmp")
	# A different but valid payload externally replacing a previously loaded save
	# is also protected from overwrites by the bound-state digest.
	var external=C.new()
	external.gold=712
	write_fixture(third_path,JSON.stringify(external.snapshot()))
	check(not empty_start.save_active(imported) and not empty_start.replace_active(C.new()),"valid external disk change cannot be overwritten")
	check(B.import_save(third_path).gold==712,"external replacement remains intact")
	write_fixture(active_path,"broken")
	check(S.new(directory).active_slot==0,"corrupt active metadata falls back to original slot")
	for name in ["embervale-v1.json","embervale-slot-2.json","embervale-slot-3.json","embervale-active-slot.txt","export.json"]:
		DirAccess.remove_absolute(directory.path_join(name))
	DirAccess.remove_absolute(directory)
	print("EMBER_SAVE_SLOTS: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
