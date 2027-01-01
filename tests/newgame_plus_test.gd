extends SceneTree
const C=preload("res://scripts/campaign.gd")
const S=preload("res://scripts/save_slots.gd")
const NG=preload("res://scripts/newgame_plus.gd")
const N=preload("res://scripts/narrative_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
const AI=preload("res://scripts/tactical_ai.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func write_text(path:String,value:String):
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(value)
	f.close()
func completed_fixture()->C:
	var c=C.new()
	c.level=25;c.gold=8200;c.points=40
	c.defeated=Array(range(16));c.quest=6;c.act_choices=[0,0,0,0];c.act_claimed=[1,1,1,1]
	c.heal()
	for i in [3,5,8]:c.recruit(i)
	c.party=[0,1,3,8]
	c.gear[0]=3;c.talents[1]=2;c.attributes[3*6+3]=4;c.tree_ranks[8*2]=1
	c.research[0]=2;c.research[2]=1;c.building_levels[0]=3;c.building_levels[3]=3
	c.grant_item(2);c.equip_item(3,0,2)
	for index in 2:
		var realm:int=index+4
		check(c.travel(realm),"completed fixture realm accessible")
		c.position=C.NPC_POS
		check(c.choose_late_act(0),"actual late choice")
		for objective in N.ACTS[index].choices[0].objectives:
			var id:int=N.objective_id(objective)
			match String(objective[0]):
				"frontier_site":c.frontier_sites.append(id)
				"frontier_cache":c.frontier_caches.append(id)
				"gate":c.dungeon_defeated.append_array(D.enemy_ids(id))
		check(c.claim_late_act(),"actual completed claim")
	check(c.travel(0),"return to settlement")
	c.heal();c.hp[0]-=30
	c.auto_battle=true
	return c

func _initialize():
	var dir:String="user://ngplus-test-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(dir)
	var p0:String=dir.path_join(S.FILES[0]);var p1:String=dir.path_join(S.FILES[1]);var p2:String=dir.path_join(S.FILES[2]);var meta:String=dir.path_join(S.ACTIVE_FILE)
	var slots=S.new(dir)
	var fresh:C=slots.open_active().state
	check(not NG.available(fresh) and NG.fork(fresh)==null,"fresh campaign not eligible")
	check(slots.fork_ng_plus(1,fresh).status=="incomplete","reject incomplete slot")
	var completed:C=completed_fixture()
	check(NG.available(completed),"completion gate")
	completed.position=Vector2(45,45)
	check(not NG.available(completed),"settlement gate")
	completed.position=Vector2(4,4)
	var old:Dictionary=completed.snapshot()
	# Exact v18 payload: v19 new fields absent, not merely a current snapshot with old version.
	old.version=18
	for key in ["ng_plus_tier","daily_last_day","daily_wins","expedition_best"]:old.erase(key)
	write_text(p0,JSON.stringify(old,"\t"))
	slots=S.new(dir)
	var source:C=slots.open_active().state
	check(source!=null and source.ng_plus_tier==0 and source.daily_last_day==-1,"completed v18 source migrates")
	if source==null:quit(1);return
	check(slots.ng_plus_available(source),"migrated completed source eligible without rewriting")
	var source_bytes:PackedByteArray=FileAccess.get_file_as_bytes(p0)
	var source_snapshot:Dictionary=source.snapshot()
	check(slots.fork_ng_plus(0,source).status=="error","cannot fork over source")
	write_text(p1,JSON.stringify(C.new().snapshot()))
	check(slots.fork_ng_plus(1,source).status=="occupied","occupied target rejected")
	var occupied:String=FileAccess.get_file_as_string(p1)
	write_text(p2,"not JSON")
	check(slots.fork_ng_plus(2,source).status=="corrupt","corrupt target rejected")
	check(FileAccess.get_file_as_string(p1)==occupied and FileAccess.get_file_as_string(p2)=="not JSON","rejected targets unchanged")
	DirAccess.remove_absolute(p2)
	# Unsaved state cannot fork unexpectedly; caller saves ordinarily first.
	source.gold+=1
	check(not slots.ng_plus_available(source) and slots.fork_ng_plus(2,source).status=="error","unsaved source state rejected")
	source.gold-=1
	check(FileAccess.get_file_as_bytes(p0)==source_bytes,"failed forks never edit source")
	# Fail selection after target write; transaction must remove only its own new file.
	DirAccess.make_dir_recursive_absolute(meta+".tmp")
	check(slots.fork_ng_plus(2,source).status=="error" and slots.active_slot==0 and not FileAccess.file_exists(p2),"selection failure rolls back created target")
	DirAccess.remove_absolute(meta+".tmp")
	var result:Dictionary=slots.fork_ng_plus(2,source)
	check(result.status=="ready" and slots.active_slot==2,"fork persisted and selected")
	if result.state==null:quit(1);return
	var fork:C=result.state
	check(source.snapshot()==source_snapshot and FileAccess.get_file_as_bytes(p0)==source_bytes,"source identity and legacy bytes preserved")
	check(fork.ng_plus_tier==1 and fork.difficulty==source.difficulty+1,"tier and difficulty escalation")
	for key in NG.CARRY:
		check(fork.snapshot()[key]==source_snapshot[key],"carry "+key)
	var defaults:Dictionary=C.new().snapshot()
	for key in ["quest","region","pos","dungeon","world_return","defeated","gathered","discovered","dungeon_defeated","dungeon_chests","dungeon_traps","dungeon_seen","explored_chunks","frontier_defeated","frontier_sites","frontier_caches","act_choices","act_claimed","late_act_choices","late_act_claimed","companion_choices","faction_reward_claimed","building_levels","research","gold","wood","stone","facilities","workers","item_counts","village_buildings","rune_progress"]:
		if key=="item_counts":continue
		check(fork.snapshot()[key]==defaults[key],"reset "+key)
	check(fork.hp[0]==fork.max_hp(0) and fork.highest_region()==0 and not fork.travel(1),"heal and lock undiscovered realms")
	check(fork.enemy_data(0).hp>source.enemy_data(0).hp and fork.enemy_data(0).atk>source.enemy_data(0).atk,"NG+ really scales enemies")
	check(not NG.available(fork),"NG+ cannot immediately fork again")
	check(slots.slot_info(2).ng_plus_tier==1,"slot badge metadata")
	var restarted=S.new(dir)
	var loaded:C=restarted.open_active().state
	check(restarted.active_slot==2 and loaded.snapshot()==fork.snapshot(),"restart restores selected NG+ slot")
	# The real opening quest must trigger in the new campaign again.
	for id in [0,1]:
		loaded.position=C.point(C.RESOURCES[id].pos)
		check(loaded.gather(id),"gather fresh quest resource")
	check(loaded.quest==1,"fresh quest progresses")
	loaded.position=C.point(C.ENEMIES[0].pos)
	check(loaded.begin(0),"first real combat in NG+")
	for step in 300:
		if loaded.battle<0:break
		if loaded.enemy_due():loaded.take_enemy_turn();continue
		var action:Dictionary=AI.choose(loaded)
		if action.is_empty():break
		loaded.take_action(action.hero,action.kind)
	check(loaded.defeated.has(0) and loaded.quest==2,"fresh wolf victory advances quest")
	check(restarted.save_active(loaded),"NG+ real progress saves")
	check(FileAccess.get_file_as_bytes(p0)==source_bytes,"playing fork still leaves original untouched")
	# Model history must carry forward even though story objectives reset.
	completed.daily_last_day=20000;completed.daily_wins=5;completed.expedition_best=3
	var with_history:C=NG.fork(completed)
	check(with_history!=null and with_history.daily_last_day==20000 and with_history.daily_wins==5 and with_history.expedition_best==3,"endgame record persists across fork")
	completed.ng_plus_tier=1;completed.difficulty=3
	var second:C=NG.fork(completed)
	check(second!=null and second.ng_plus_tier==2 and second.difficulty==3,"repeat completed cycle escalates tier at maximum difficulty")
	completed.ng_plus_tier=50
	check(not NG.available(completed) and NG.fork(completed)==null,"tier cap is enforced")
	for fname in [p0,p1,p2,meta]:DirAccess.remove_absolute(fname)
	DirAccess.remove_absolute(dir)
	print("EMBER_NGPLUS: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
