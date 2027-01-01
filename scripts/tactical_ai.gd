extends RefCounted
## Deterministic two-action lookahead using the exact legal combat engine on private copies.
## Score favors survival, eliminating dangerous enemies, useful healing and status effects;
## no extra turns, hidden damage modifiers, or use of unrecharged skills.
const BEAM=4
static func legal(c)->Array:
	var actions:Array=[]
	var targets:Array=c.live_foes() if c.frontier_active() else [0]
	for hero in c.party:
		for kind in 3:
			if not c.can_use_action(hero,kind):continue
			for target in targets:actions.append({"hero":hero,"kind":kind,"target":target})
	return actions

static func simulate(c,a:Dictionary):
	var result=c.tactical_copy()
	if result.frontier_active() and not result.select_foe(a.target):return null
	if not result.take_action(a.hero,a.kind):return null
	# In initiative mode preview intervening legal enemy turns before the next player decision.
	for j in 8:
		if not result.enemy_due():break
		if not result.take_enemy_turn():break
	return result

static func utility(c)->float:
	if c.battle<0:return 100000.0 if c.result.begins_with("Zwycięstwo") else -100000.0
	var score:float=0
	for i in c.party:
		if c.hp[i]<=0:
			score-=350+float(c.max_hp(i))*.7
		else:
			var ratio:float=float(c.hp[i])/c.max_hp(i)
			# Nonlinear cost of being close to death; meaningful healing matters.
			score+=float(c.hp[i])*.82+ratio*45
			if ratio<.30:score-=90*(.30-ratio)/.30
		# Ready abilities have future value, so do not spend a special on an unnecessary overkill.
		score-=float(c.cooldowns[i])*.8+float(c.weapon_cooldowns[i])*.6
	if c.frontier_active():
		c.save_foe_effects()
		for j in c.foe_hp.size():
			var e:Dictionary=c.group_foe(j)
			if c.foe_hp[j]>0:
				score-=float(c.foe_hp[j]) + 55.0 + .40*float(e.atk)
				if e.pattern=="heal":score-=48
				if e.pattern=="flank":score-=24
				for key in c.foe_effects[j]:
					var item:Array=c.foe_effects[j][key]
					var duration:float=minf(2.0,float(item[0]))
					score+=float(item[1])*duration*(.63 if key in ["burn","bleed","poison"] else .45)
	else:
		score-=float(c.enemy_hp)
		for key in ["burn","bleed","poison","vulnerable","slow"]:
			score+=float(c.status(key))*minf(2,float(c.statuses.get(key,0)))*(.63 if key in ["burn","bleed","poison"] else .45)
	for key in ["shield","renew","rally"]:
		score+=float(c.status(key))*minf(2,float(c.statuses.get(key,0)))*(.7 if key=="shield" else .62)
	return score

static func scored(c)->Array:
	var out:Array=[]
	for a in legal(c):
		var preview=simulate(c,a)
		if preview==null:continue
		out.append({"action":a,"state":preview,"score":utility(preview)})
	out.sort_custom(func(a,b):return a.score>b.score)
	return out

static func choose(c)->Dictionary:
	if c.battle<0:return {}
	var first:Array=scored(c)
	if first.is_empty():return {}
	# Immediate certain victory is always the best move.
	if first[0].score>=100000:return first[0].action
	var best:Dictionary=first[0].action
	var best_score:float=-INF
	for i in mini(BEAM,first.size()):
		var candidate:Dictionary=first[i]
		var preview=candidate.state
		var second:float=candidate.score
		if preview.battle>=0:
			var next:Array=scored(preview)
			if not next.is_empty():second=next[0].score
		# Prefer a strong current action, with bounded lookahead to exploit combos and avoid counters.
		var score:float=float(candidate.score)*.42+second*.58
		if score>best_score:
			best_score=score
			best=candidate.action
	return best
