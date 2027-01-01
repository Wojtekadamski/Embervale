extends SceneTree
const C=preload("res://scripts/campaign.gd")
const E=preload("res://scripts/economy_data.gd")
const L=preload("res://scripts/loot_data.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func setup()->RefCounted:
	var c=C.new()
	c.gold=1500
	c.wood=700
	c.stone=700
	return c
func _initialize():
	var s=setup()
	check(not s.buy_item(0) and not s.enqueue_order(0) and not s.trade(0,true),"locked initially")
	check(not s.build_facility(-1) and not s.build_facility(3),"invalid building")
	var c:Array=s.facility_cost(0)
	var before:Array=[s.gold,s.wood,s.stone]
	check(s.build_facility(0) and s.facilities[0]==1,"build market")
	check([s.gold,s.wood,s.stone]==[before[0]-c[0],before[1]-c[1],before[2]-c[2]],"exact costs")
	check(not s.build_facility(0),"castle requirement")
	check(s.build_facility(1) and s.build_facility(2),"workshop & warehouse")
	check(s.queue_capacity()==2,"warehouse capacity")
	check(s.buy_item(0) and s.item_counts[0]==1,"buy common")
	check(not s.buy_item(3),"rare needs market level")
	check(s.equip_item(0,0,0),"equip purchased")
	check(not s.enqueue_order(0) and s.item_counts[0]==1,"equipped material protected")
	check(s.buy_item(0),"buy second copy")
	check(s.enqueue_order(0) and s.item_counts[0]==1 and s.equipment[0]==0,"consume free copy")
	check(s.orders.size()==1 and s.orders[0].remaining==20,"timed queue")
	var gold:int=s.gold
	var w:int=s.wood
	check(s.trade(0,true) and s.wood==w+10 and s.gold==gold-18,"buy wood")
	check(s.trade(0,false) and s.wood==w and s.gold==gold-12,"trade cannot arbitrage")
	gold=s.gold
	var stone:int=s.stone
	check(s.trade(1,true) and s.stone==stone+10 and s.gold==gold-20,"buy stone")
	check(s.trade(1,false) and s.stone==stone and s.gold==gold-13,"stone spread")
	check(s.enqueue_order(9) and s.orders.size()==2,"second resource order")
	check(not s.enqueue_order(10),"queue capacity")
	s.produce(7)
	check(s.orders[0].remaining==13 and s.orders[1].remaining==20 and s.item_counts[1]==0,"sequential time")
	var restored=C.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(s.snapshot()))),"queue save load")
	check(restored.snapshot()==s.snapshot(),"all economic state saved")
	restored.produce(13)
	check(restored.item_counts[1]==1 and restored.orders.size()==1 and restored.completed_orders==1,"first delivery")
	restored.produce(20)
	check(restored.item_counts[1]==1 and restored.orders.is_empty() and restored.completed_orders==2,"no duplicate")
	check(restored.equip_item(1,0,1),"crafted item usable")
	check(restored.upgrade(0) and restored.build_facility(0) and restored.build_facility(1),"level 2 industry")
	check(restored.shop_price(0)==32 and restored.buy_item(3),"discount and new stock")
	check(not restored.enqueue_order(4),"regional lock cannot skip")
	restored.defeated.append(3)
	check(restored.buy_item(4),"rare armor unlocked")
	check(restored.enqueue_order(4) and restored.orders[0].duration==32,"upgrade shortens craft")
	check(restored.build_facility(2) and restored.queue_capacity()==3,"warehouse expansion")
	var old=C.new()
	old.hp[0]-=13
	var legacy:Dictionary=old.snapshot()
	legacy.version=4
	for k in ["facilities","orders","completed_orders","production"]:legacy.erase(k)
	check(s.restore(legacy) and s.facilities==[0,0,0] and s.orders.is_empty() and s.hp[0]==old.hp[0],"v4 migration preserves wounds")
	var malformed:Dictionary=restored.snapshot()
	malformed.orders[0].remaining=999
	check(not s.restore(malformed),"invalid queue time")
	malformed=restored.snapshot()
	malformed.orders[0].id=999
	check(not s.restore(malformed),"invalid recipe")
	malformed=restored.snapshot()
	malformed.facilities=[3,3,3]
	check(not s.restore(malformed),"facility castle gate validated")
	malformed=restored.snapshot()
	malformed.orders[0].duration=1
	check(not s.restore(malformed),"duration validation")
	malformed=restored.snapshot()
	malformed.production=20
	check(not s.restore(malformed),"production clock validation")
	check(s.hp[0]==old.hp[0],"failed restore atomic")
	var cap=setup()
	cap.build_facility(1)
	cap.grant_item(0)
	check(cap.enqueue_order(0),"output cap order")
	cap.item_counts[1]=999
	cap.produce(20)
	check(cap.orders.size()==1 and cap.orders[0].remaining==0 and cap.item_counts[1]==999,"reserved output cannot be lost")
	check(cap.sell_item(1),"free output space")
	cap.produce(1)
	check(cap.orders.is_empty() and cap.item_counts[1]==999 and cap.completed_orders==1,"blocked job delivers once")
	var paused=setup()
	paused.build_facility(1)
	paused.enqueue_order(9)
	paused.position=C.point(C.ENEMIES[0].pos)
	paused.begin(0)
	paused.produce(100)
	check(paused.orders[0].remaining==20 and not paused.buy_item(0) and not paused.build_facility(2),"no production/trade/build during battle")
	var warehouse=setup()
	warehouse.build_facility(2)
	w=warehouse.wood
	stone=warehouse.stone
	warehouse.produce(20)
	check(warehouse.wood==w+5 and warehouse.stone==stone+3,"warehouse accelerates generation")
	for r in E.ORDERS:
		check(r.item<0 or L.ITEMS[r.item].rarity<3,"legendary boss loot exclusive")
	for offer in E.SHOP:
		check(offer.price-4>L.ITEMS[offer.id].value,"no item buy/sell arbitrage")
	var npc=setup()
	check(not npc.contract_interact(0),"distance gate for contracts")
	npc.position=C.point(E.VILLAGERS[2].pos)
	check(npc.contract_interact(0) and npc.contracts[0]==1,"accept supply quest")
	gold=npc.gold
	w=npc.wood
	stone=npc.stone
	check(npc.contract_interact(0) and npc.contracts[0]==2 and npc.wood==w-20 and npc.stone==stone-10 and npc.gold==gold+45,"deliver actual materials")
	check(not npc.contract_interact(0),"no repeat reward")
	check(npc.contract_interact(1) and not npc.contract_interact(1),"hunt not ready")
	npc.defeated.append_array([0,1])
	check(npc.contract_interact(1),"hunt completion")
	npc.completed_orders=5
	check(npc.contract_interact(2) and npc.order_goal==6 and not npc.contract_ready(2),"new work required")
	npc.build_facility(1)
	npc.enqueue_order(9)
	npc.produce(20)
	check(npc.contract_ready(2) and npc.contract_interact(2),"craft contract complete")
	check(s.restore(JSON.parse_string(JSON.stringify(npc.snapshot()))) and s.contracts==[2,2,2] and s.order_goal==6,"contract persistence")
	npc.region=1
	check(not npc.near_villager(2) and not npc.contract_interact(0),"NPC belongs to village")
	print("EMBER_ECONOMY: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
