extends RefCounted
## New Game+ is a fork, never an in-place reset. Carry only the player's
## character build/inventory and non-repeatable endgame reward history.
const C=preload("res://scripts/campaign.gd")
const T=preload("res://scripts/tactics_data.gd")
const CARRY=["level","xp","points","party","owned","gear","talents","vitality","attributes","tree_ranks","item_counts","item_variants","equipment","equipment_rolls","auto_battle","battle_fast","auto_skills","daily_last_day","daily_wins","expedition_best"]
static func available(source:C)->bool:
	return source!=null and source.has_method("ng_plus_available") and source.ng_plus_available()

static func fork(source:C)->C:
	if not available(source):return null
	# Validate source before using its snapshot, including completed objectives.
	var original:Dictionary=source.snapshot()
	var checked=C.new()
	if not checked.restore(original) or not available(checked):return null
	var fresh=C.new()
	var data:Dictionary=fresh.snapshot()
	for key in CARRY:
		if not original.has(key):return null
		data[key]=original[key]
	data.ng_plus_tier=int(original.ng_plus_tier)+1
	data.difficulty=mini(int(original.difficulty)+1,T.DIFFICULTIES.size()-1)
	# Base fresh HP are safe with carried builds; then restore to full health using
	# the new stats without retaining settlement research or temporary wounds.
	if not fresh.restore(data):return null
	fresh.heal()
	return fresh
