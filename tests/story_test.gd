extends SceneTree
const C=preload("res://scripts/campaign.gd")
const S=preload("res://scripts/story_data.gd")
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
		var selected:int=-1
		var best:float=-1
		for hero in c.party:
			if not c.can_act(hero):continue
			var score:float=c.attack(hero)
			if c.can_use_action(hero,1):score+=30 if hero in [0,2,5,6] else 20
			if c.can_use_action(hero,2):score+=25
			if score>best:
				best=score
				selected=hero
		if selected<0:break
		var kind:int=2 if c.can_use_action(selected,2) else 1 if c.can_use_action(selected,1) else 0
		c.take_action(selected,kind)
	return c.defeated.has(i)
func invest(c):
	for i in c.party:
		c.learn(i,0)
		c.equip(i)
		for slot in range(3):
			var items=preload("res://scripts/loot_data.gd").ITEMS
			for id in range(items.size()-1,-1,-1):
				if items[id].slot==slot and (c.equipment[i*3+slot]<0 or items[id].rarity>items[c.equipment[i*3+slot]].rarity) and c.equip_item(i,slot,id):break
	c.study(0)
func play_branch(branch:int):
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
		for i in range(3,10):
			c.recruit(i)
		if region==1 and c.owned.has(6) and c.party.has(4):
			c.toggle_party(4)
			c.toggle_party(6)
		if region==3:
			c.position=C.point(C.ENEMIES[15].pos)
			check(not c.begin(15),"boss gate needs guards")
			var queen:Dictionary=c.enemy_data(15)
			check(queen.armor==5 if branch==0 else queen.atk==136,"Act III choice changes final boss")
		for i in range(region*4,region*4+4):
			invest(c)
			check(fight(c,i),"real economy branch %d encounter %d"%[branch,i])
		c.position=C.NPC_POS
		check(c.act_ready(region),"quest ready "+str(region))
		var gold:int=c.gold
		check(c.claim_act(),"story reward "+str(region))
		check(c.gold==gold+S.ACTS[region].choices[branch].reward[0],"exact gold")
		check(not c.claim_act(),"no repeat reward")
	check(c.quest==6 and c.act_claimed==[1,1,1,1],"all acts completed")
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
func _initialize():
	play_branch(0)
	play_branch(1)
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
