extends SceneTree
const C=preload("res://scripts/campaign.gd")
const S=preload("res://scripts/story_data.gd")
const D=preload("res://scripts/dungeon_data.gd")
const F=preload("res://scripts/frontier_data.gd")
const AI=preload("res://scripts/tactical_ai.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func fight(c,i:int)->bool:
	c.position=C.point(C.ENEMIES[i].pos)
	if not c.begin(i):return false
	for j in range(600):
		if c.battle<0:break
		if c.enemy_due():c.take_enemy_turn();continue
		var choice:Dictionary=AI.choose(c)
		if choice.is_empty():break
		c.take_action(choice.hero,choice.kind)
	return c.defeated.has(i)
func invest(c,trained:bool=false):
	if trained:
		for i in c.party:
			c.learn_tree(i,0)
	for i in c.party:
		c.learn(i,0)
		c.equip(i)
		for slot in range(3):
			var items=preload("res://scripts/loot_data.gd").ITEMS
			for id in range(items.size()-1,-1,-1):
				if items[id].slot==slot and (c.equipment[i*3+slot]<0 or items[id].rarity>items[c.equipment[i*3+slot]].rarity) and c.equip_item(i,slot,id):break
	c.study(0)
func play_branch(branch:int,trained:bool=false):
	var c=C.new()
	c.position=Vector2(12,12)
	check(not c.choose_act(branch),"distance gate")
	check(not c.travel(3),"fourth realm locked")
	for region in range(4):
		check(c.travel(region),"travel "+str(region))
		c.position=C.NPC_POS
		check(c.choose_act(branch),"dialog choice act "+str(region))
		check(not c.choose_act(1-branch),"decision immutable")
		check(not c.claim_act(),"no claim before actual objective")
		for i in range(region*8,region*8+8):
			c.position=C.point(C.RESOURCES[i].pos)
			check(c.gather(i),"gather "+str(i))
		for i in range(region*4,region*4+4):
			c.position=C.point(C.DISCOVERIES[i].pos)
			check(c.discover(i),"discover "+str(i))
		c.travel(0)
		for i in range(3,10):
			c.recruit(i)
		if region==1 and c.owned.has(7):c.swap_party(1,7)
		if region==2 and c.owned.has(8):c.swap_party(3,8)
		c.travel(region)
		if region==3:
			c.position=C.point(C.ENEMIES[15].pos)
			check(not c.begin(15),"boss gate needs guards")
			var queen:Dictionary=c.enemy_data(15)
			check(queen.armor==5 if branch==0 else queen.atk==136,"Act III choice changes final boss")
		for i in range(region*4,region*4+4):
			invest(c,trained)
			check(fight(c,i),"real economy branch %d encounter %d"%[branch,i])
		c.position=C.NPC_POS
		check(c.act_ready(region),"quest ready "+str(region))
		var gold:int=c.gold
		check(c.claim_act(),"story reward "+str(region))
		check(c.gold==gold+S.ACTS[region].choices[branch].reward[0],"exact gold")
		check(not c.claim_act(),"no repeat reward")
	check(c.quest==6 and c.act_claimed==[1,1,1,1],"all acts completed")
	if trained:check(c.tree_ranks.has(3),"campaign earned a specialization with actual points")
	check(c.ending()==("Wolne Królestwo" if branch==0 else "Odnowione Przymierze"),"different ending")
	var saved=C.new()
	check(saved.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and saved.snapshot()==c.snapshot(),"entire new campaign save")
	check(saved.dungeon_unlocked(3),"fourth dungeon unlocks after coronation discovery")
	var bad=c.snapshot()
	bad.act_choices[3]=-1
	check(not saved.restore(bad),"reject claimed without choice")
	bad=c.snapshot()
	bad.act_claimed[2]=0
	check(not saved.restore(bad),"reject region bypass")
	if trained and branch==0:
		# Actual endgame, no modified HP, attack, level, or foe values. Player can
		# return to their settlement between floors; gear and XP are earned.
		for r in [4,5]:
			check(c.travel(r),"new campaign expedition "+str(r))
			var marker:int=F.ids(r)[2]
			c.position=C.point(F.site(marker).pos)
			check(c.discover_frontier(marker),"new gate key")
			var secret:int=F.ids(r)[4]
			c.position=C.point(F.site(secret).pos)
			check(c.solve_frontier(secret,F.riddle(secret).answer),"earned secret")
			c.travel(0);invest(c,true);c.travel(r)
			c.position=C.point(D.MAPS[r].entry)
			check(c.enter_dungeon(r),"expedition dungeon")
			for floor_id in [r,r+6]:
				for id in D.enemy_ids(floor_id):
					c.position=C.point(D.ENEMIES[id].pos)
					check(c.begin_dungeon(id),"new floor fight "+str(id))
					for j in 800:
						if c.battle<0:break
						if c.enemy_due():c.take_enemy_turn();continue
						var choice:Dictionary=AI.choose(c)
						if choice.is_empty():break
						c.take_action(choice.hero,choice.kind)
					check(c.dungeon_defeated.has(id),"earned victory "+str(id))
					if not c.dungeon_defeated.has(id):return
				if floor_id==r:
					for k in D.RUNE_ORDER[r]:
						c.position=D.RUNES[k];check(c.activate_rune(k),"earned key")
					c.position=D.STAIR
					check(c.change_floor(),"earned lower floor access")
				else:
					c.position=C.point(D.CHESTS[D.chest_ids(floor_id)[-1]].pos)
					check(c.open_chest(D.chest_ids(floor_id)[-1]),"earned lower vault")
			check(c.leave_dungeon(),"leave expedition")
		check(c.highest_region()==5 and c.dungeon_cleared(11),"both expeditions completed")
func _initialize():
	play_branch(0)
	play_branch(1)
	play_branch(0,true)
	play_branch(1,true)
	var old=C.new()
	old.defeated=[3,7,11]
	old.region=2
	old.quest=5
	old.hp[0]-=20
	var old_save=old.snapshot()
	old_save.version=5
	old_save.sidequests=[1,2,1]
	old_save.erase("act_choices")
	old_save.erase("act_claimed")
	var migrated=C.new()
	check(migrated.restore(old_save),"old v5 migration")
	check(migrated.act_choices==[-1,-1,-1,-1] and migrated.sidequests==[1,2,1,0] and migrated.hp[0]==old.hp[0],"retain old progress & wounds")
	check(migrated.highest_region()==2 and migrated.quest==5,"old final awaits new dialogue")
	migrated.position=C.NPC_POS
	migrated.choose_act(1)
	check(not migrated.claim_act(),"Act III side objective required")
	for i in [10,11]:
		migrated.position=C.point(C.DISCOVERIES[i].pos)
		migrated.discover(i)
	migrated.position=C.NPC_POS
	check(migrated.claim_act() and migrated.highest_region()==3,"old campaign can continue")
	# Alternating boss pattern observable without inflated stats or repeated rewards.
	migrated.travel(3)
	migrated.position=C.NPC_POS
	migrated.choose_act(1)
	migrated.defeated.append_array([12,13,14])
	migrated.position=C.point(C.ENEMIES[15].pos)
	check(migrated.begin(15),"queen begins")
	migrated.enemy_hp=100000
	migrated.level=50
	migrated.heal()
	migrated.fight_round()
	check(migrated.fight_round().contains("topiel"),"drain telegraph")
	migrated.fight_round()
	check(migrated.fight_round().contains("przypływ"),"area wave telegraph")
	print("EMBER_STORY: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
