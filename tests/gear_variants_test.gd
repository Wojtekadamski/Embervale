extends SceneTree
const C=preload("res://scripts/campaign.gd")
const Kit=preload("res://scripts/gear_variants.gd")
const Loot=preload("res://scripts/loot_data.gd")
const AI=preload("res://scripts/tactical_ai.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:failures+=1;printerr("FAIL: "+msg)
func add(c,id:int,roll:int,count:int=1):
	# Explicit valid persisted rolls for deterministic combat edge-case fixtures.
	c.item_counts[id]+=count
	if roll>0:c.item_variants[id][roll-1]+=count
func counter(c):
	c.enemy_response({"pattern":"normal","atk":100,"hp":99999},c.alive_heroes(),false)
func equip(c,hero:int,id:int,roll:int=0):
	add(c,id,roll)
	return c.equip_variant(hero,Loot.ITEMS[id].slot,id,roll)
func battle(c):
	c.position=C.point(C.ENEMIES[2].pos);c.begin(2);c.enemy_hp=99999;c.simulation=true
	c.turn=1;c.initiative_order=[0,100];c.initiative_index=0;c.cooldowns[0]=0
func _initialize():
	# Every possible rarity-bounded roll, distribution across all six traits.
	for id in Loot.ITEMS.size():
		var seen:Dictionary={}
		for entropy in range(24):
			var code:int=Kit.roll(id,entropy)
			check(Kit.valid(id,code) and code>0 and Kit.amount(code)>0,"rarity bounded roll")
			seen[Kit.trait_index(code)]=true
		check(seen.size()==6,"all six affixes occur")
	var c=C.new()
	seed(2027)
	for i in 12:c.grant_item(1,true)
	check(c.item_counts[1]==12 and c.variant_count(1,0)==0 and c.variants_for_slot(0).size()>1,"real random loot stored by variant")
	var sum:int=0
	for e in c.variants_for_slot(0):sum+=e.count
	check(sum==12,"no loss or duplication of copies")
	var a=c.tactical_copy();seed(240);var expected:int=randi();seed(240);a.grant_item(1,true)
	check(randi()==expected,"simulated loot does not consume live RNG")
	check(c.item_counts[1]==12 and a.item_counts[1]==13,"simulation independent counts")
	# Two copies of the same item, each with a different roll.
	c=C.new();add(c,0,1);add(c,0,5);c.grant_item(0)
	var atk:int=c.attack(0);var hp:int=c.max_hp(0)
	check(c.equip_variant(0,0,0,1) and c.attack(0)==atk+7,"exact sword ATK affix applied")
	check(c.available(0,1)==0 and c.available(0,5)==1 and c.available(0,0)==1,"per-variant free counts")
	check(not c.equip_variant(1,0,0,1) and not c.sell_variant(0,1),"cannot duplicate or sell equipped variant")
	check(c.equip_variant(1,0,0,5) and c.equipment_rolls[3]==5,"equip second variant on another hero")
	var gold:int=c.gold
	check(c.sell_variant(0,0) and c.gold==gold+12 and c.item_counts[0]==2,"sell only standard free copy")
	check(c.equip_variant(1,0,-1,0) and c.equip_variant(0,0,0,5) and c.max_hp(0)==hp+8 and c.attack(0)==atk+5,"swap exact variant, old variant freed")
	gold=c.gold;check(c.sell_variant(0,1) and c.gold==gold+15 and c.variant_count(0,1)==0,"sell correct affix value")
	check(not c.equip_variant(0,0,0,2),"invalid grade cannot equip")
	# Preview and set bonuses match actual stats. All five are non-overlapping.
	for j in Kit.SETS.size():
		c=C.new();var info:Dictionary=Kit.SETS[j];var ids:Array=info.ids
		check(equip(c,0,ids[0]),"equip first set item")
		var before:Dictionary=c.snapshot();var delta:Dictionary=c.preview_variant(0,1,ids[1],0)
		check(delta.set_before==1 and delta.set_after==2 and c.snapshot()==before,"preview is pure and includes set threshold")
		var old_atk:int=c.attack(0);var old_hp:int=c.max_hp(0);var old_def:int=c.defense(0);var old_speed:int=c.hero_speed(0);var old_crit:int=c.critical_chance(0)
		check(equip(c,0,ids[1]),"equip second set item")
		check(c.attack(0)-old_atk==delta.atk and c.max_hp(0)-old_hp==delta.hp and c.defense(0)-old_def==delta.def and c.hero_speed(0)-old_speed==delta.speed and c.critical_chance(0)-old_crit==delta.crit_chance,"predicted actual stat delta")
		check(Kit.set_count(c.equipment,0,j)==2,"two matching pieces")
		for key in info.two:check(Kit.set_bonus(c.equipment,0,key)==int(info.two[key]),"two piece bonus")
		check(equip(c,0,ids[2]) and Kit.set_count(c.equipment,0,j)==3,"third set piece")
		for key in info.three:
			check(Kit.set_bonus(c.equipment,0,key)==int(info.three[key]),"three-piece actual effect")
			if key in ["speed","crit_chance","def","hp","atk"]:check(c.item_stat(0,key)>=int(info.three[key]),"set reaches stat engine")
			else:check(c.effect_power(0,key)>=int(info.three[key]),"set reaches combat engine")
		check(Kit.set_count(c.equipment,1,j)==0,"per hero set")
		var snap:Dictionary=c.snapshot();var restored=C.new()
		check(restored.restore(JSON.parse_string(JSON.stringify(snap))) and restored.snapshot()==snap,"set save exact")
		check(c.equip_variant(0,2,-1,0) and Kit.set_count(c.equipment,0,j)==2,"set loses third bonus on remove")
	# Each of the six affixes reaches the corresponding model calculation.
	for kind in 6:
		c=C.new();var key:String=Kit.TRAITS[kind];var code:int=kind*4+1
		var before:int=c.effect_power(0,key) if key=="regen" else c.critical_chance(0) if key=="crit_chance" else c.hero_speed(0) if key=="speed" else c.item_stat(0,key)
		check(equip(c,0,0,code),"equip affix")
		var after:int=c.effect_power(0,key) if key=="regen" else c.critical_chance(0) if key=="crit_chance" else c.hero_speed(0) if key=="speed" else c.item_stat(0,key)
		var base:int=int(Loot.ITEMS[0].get(key,0))
		check(after-before==base+Kit.amount(code),"affix stat model "+key)
	# Exact old save migration, reject malicious counts and equipped references.
	c=C.new();add(c,1,2);add(c,1,6);c.grant_item(1);c.equip_variant(0,0,1,2)
	var saved:Dictionary=c.snapshot();var load=C.new()
	check(load.restore(JSON.parse_string(JSON.stringify(saved))) and load.snapshot()==saved,"variant save exact")
	var bad:Dictionary=saved.duplicate(true);bad.item_variants[1][1]=100
	check(not load.restore(bad),"roll counts not greater than total")
	bad=saved.duplicate(true);bad.item_variants[1][3]=1
	check(not load.restore(bad),"rarity mismatch in roll")
	bad=saved.duplicate(true);bad.equipment_rolls[0]=9
	check(not load.restore(bad),"unowned equipped variant rejected")
	bad=saved.duplicate(true);bad.equipment_rolls[1]=1
	check(not load.restore(bad),"empty slot cannot have affix")
	bad=saved.duplicate(true);bad.equipment[3]=1;bad.equipment_rolls[3]=2
	check(not load.restore(bad),"exact copy cannot be equipped twice")
	bad=saved.duplicate(true);bad.erase("item_variants")
	check(not load.restore(bad),"missing inventory data rejected")
	# Migrating actual old item (neutral, HP consistent, no new rolled effects).
	c=C.new();c.grant_item(7);c.equip_item(0,1,7);c.hp[0]-=13
	var legacy:Dictionary=c.snapshot();legacy.version=14;legacy.erase("item_variants");legacy.erase("equipment_rolls")
	check(load.restore(legacy) and load.equipment==c.equipment and load.hp==c.hp and load.item_counts==c.item_counts and load.equipment_rolls.all(func(n):return n==0),"v14 exact inventory migration")
	# Crafting consumes only the weakest FREE variant, output rolls exactly once.
	c=C.new();c.gold=10000;c.wood=10000;c.stone=10000;c.facilities=[1,1,1]
	add(c,0,1);add(c,0,5);c.grant_item(0);c.equip_variant(0,0,0,1)
	check(c.enqueue_order(0) and c.variant_count(0,0)==0 and c.variant_count(0,1)==1 and c.variant_count(0,5)==1,"craft consumes neutral, protects equipped")
	c.advance_orders(100)
	check(c.item_counts[1]==1 and c.variant_count(1,0)==0 and c.orders.is_empty(),"one rolled craft output")
	c.advance_orders(100);check(c.item_counts[1]==1,"no duplicate craft")
	# Legendary effects actually modify the shared engine, including once per round.
	c=C.new();equip(c,0,9);battle(c);counter(c);var first:int=c.last_hit
	check(c.status("slow")==8 and c.legendary_rounds[0]==1,"winter armor slows attacker")
	c.statuses.clear();c.status_power.clear();counter(c)
	check(c.last_hit-first==6 and c.status("slow")==0,"winter armor once per round")
	c.turn=2;counter(c);check(c.status("slow")==8,"winter armor recharges next round")
	c=C.new();equip(c,0,10);battle(c);counter(c)
	check(c.status("burn")==5,"ash armor burns attacker")
	c.statuses.clear();c.status_power.clear();counter(c);check(c.status("burn")==0,"ash once per round")
	c.turn=2;counter(c);check(c.status("burn")==5,"ash recharge")
	c=C.new();equip(c,0,15);battle(c);c.hp[1]=1;c.cast_skill(0,c.alive_heroes());check(c.hp[1]==9,"sun heals weakest even on tank skill")
	c=C.new();equip(c,0,5);battle(c);var full:int=c.cast_weapon(0);c.hp[0]=1;var low:int=c.cast_weapon(0)
	check(low==full+12 and c.hp[0]>1,"ash blade conditional damage and heal")
	var copy=c.tactical_copy();check(copy.equipment_rolls==c.equipment_rolls and copy.item_variants==c.item_variants and copy.legendary_rounds==c.legendary_rounds,"AI exact variant state copy")
	check(not AI.choose(c).is_empty(),"AI legal with legendary")
	var previous:Array=c.item_counts.duplicate();copy.grant_item(5,true);check(c.item_counts==previous,"AI loot no mutation")
	print("EMBER_GEAR_VARIANTS: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
