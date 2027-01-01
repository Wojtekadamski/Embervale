extends RefCounted
## Deterministic bounded two-action search. Preview only through the real combat engine;
## unknown critical rolls are expected damage, not oracle predictions.
const BEAM=4
const PREVIEW_BUDGET=72
const ENEMY_TURN_LIMIT=12

static func legal(c)->Array:
	var actions:Array=[]
	var targets:Array=c.live_foes() if c.frontier_active() else [0]
	for hero in c.party:
		if not c.can_act(hero):continue
		for kind in 4:
			for target in targets:
				if not c.can_use_action(hero,kind,target):continue
				actions.append({"hero":hero,"kind":kind,"target":target})
				# Guard affects the acting hero, not the selected opponent.
				if kind==3:break
	return actions

static func simulate(c,a:Dictionary):
	var result=c.tactical_copy()
	if result.frontier_active() and not result.select_foe(a.target):return null
	if not result.take_action(a.hero,a.kind):return null
	for j in ENEMY_TURN_LIMIT:
		if not result.enemy_due():break
		if not result.take_enemy_turn():break
	return result

static func foe_effect(c,j:int,key:String)->Array:
	# The current target's status map is authoritative; inspecting it must not write it back.
	if not c.frontier_active() or c.foe_target==j:
		return [c.statuses.get(key,0),c.status(key)]
	return c.foe_effects[j].get(key,[0,0])

static func threat(c,j:int,e:Dictionary,intent:Dictionary)->float:
	var role:String=c.foe_role(j) if c.has_method("foe_role") else {"heal":"support","flank":"assassin","guard":"defender","frost":"controller","blizzard":"controller","cleave":"brute"}.get(e.pattern,"brute")
	var score:float=45.0+float(e.atk)*.40
	score+=float({"support":58,"controller":38,"assassin":30,"defender":22,"boss":24,"brute":12}.get(role,0))
	if not intent.is_empty():
		var power:float=float(intent.get("power",0))
		var kind:String=intent.get("kind","")
		# Relief from an opponent's announced next action is valuable, especially if
		# an assassin targets a wounded healer or an area attack threatens several.
		if kind in ["area","heal","control","assassinate","drain"]:score+=minf(32.0,power*.20+9)
		var target:int=int(intent.get("target",-1))
		if target>=0 and target<c.hp.size() and c.hp[target]>0 and kind not in ["heal","buff","defend"]:
			if float(c.hp[target])<=power:score+=14
	return score

static func utility(c)->float:
	var score:float=0
	# The engine heals everyone on some victories; pre-reward HP distinguishes
	# finishing safely from taking avoidable casualties before the reward screen.
	var terminal:bool=c.battle<0
	if terminal and not c.result.begins_with("Zwycięstwo"):return -100000.0
	var health:Array=c.last_final_hp if terminal and c.last_final_hp.size()==c.hp.size() else c.hp
	for i in c.party:
		var maximum:float=c.max_hp(i)
		if health[i]<=0:
			score-=350+maximum*.7
		else:
			var ratio:float=clampf(float(health[i])/maximum,0,1)
			score+=float(health[i])*.82+ratio*45
			if ratio<.30:score-=90*(.30-ratio)/.30
		if terminal:continue
		if c.has_method("hero_effects"):
			var effects:Dictionary=c.hero_effects(i)
			if health[i]>0:
				score-=minf(3,float(effects.get("chill",0)))*7
				score-=minf(3,float(effects.get("mark",0)))*8
		# Cooldown cost prevents spending a strong ability for no real gain.
		score-=float(c.cooldowns[i])*.8+float(c.weapon_cooldowns[i])*.6
	if terminal:return 100000.0+score
	var incoming:float=0.0
	var forecasts:Dictionary={}
	var targets:Array=c.live_foes() if c.frontier_active() else [0]
	for j in targets:
		var e:Dictionary=c.group_foe(j) if c.frontier_active() else c.enemy_data(c.battle)
		var hp:float=c.foe_hp[j] if c.frontier_active() else c.enemy_hp
		var remaining:float=hp
		var intent:Dictionary=c.foe_intent(j) if c.has_method("foe_intent") else {}
		forecasts[j]=intent
		score-=threat(c,j,e,intent)
		incoming+=float(e.atk)
		# Damage over time is capped by remaining health. Avoid stacking poison,
		# bleed and burn on a target already condemned by existing effects.
		for key in ["burn","bleed","poison"]:
			var item:Array=foe_effect(c,j,key)
			var pending:float=minf(remaining,maxf(0,float(item[1])*minf(2,float(item[0]))))
			remaining-=pending
			score+=pending*.63
		for key in ["slow","vulnerable"]:
			var item:Array=foe_effect(c,j,key)
			if remaining>0:score+=float(item[1])*minf(2,float(item[0]))*(.65 if key=="slow" else .55)
		if c.has_method("foe_effect_summary"):
			var effects:Dictionary=c.foe_effect_summary(j)
			if effects.has("rally"):score-=minf(2,float(effects.rally[0]))*float(e.atk)*.08
			if effects.has("fortify") and not effects.has("vulnerable"):score-=10.0
			if intent.get("kind","")=="drain" and effects.has("poison"):score+=minf(remaining,float(intent.power)*.17)*.7
		score-=hp
	# Poison suppresses enemy support's forecast heal, even when placed on an ally.
	for intent in forecasts.values():
		if intent.get("kind","")=="heal":
			var target:int=int(intent.get("ally_target",-1))
			if target in targets and foe_effect(c,target,"poison")[0]>0:score+=minf(18,float(intent.get("power",0))*.3)
	# Shields and regeneration are useful only if future damage or injuries can
	# actually consume them; no reward for repeatedly refreshing a full party.
	var missing:float=0
	var alive_count:int=0
	for i in c.party:
		if c.hp[i]<=0:continue
		alive_count+=1
		missing+=maxf(0,c.max_hp(i)-c.hp[i])
	var shield:float=c.status("shield")*minf(2,float(c.statuses.get("shield",0)))
	var regen:float=c.status("renew")*minf(2,float(c.statuses.get("renew",0)))
	score+=minf(shield,incoming)*.78
	score+=minf(regen,missing)*.65
	score+=float(c.status("rally"))*minf(2,float(c.statuses.get("rally",0)))*minf(2,float(alive_count))*.50
	if c.has_method("foe_intent") and c.has_method("hero_effects"):
		# Remaining guards matter only if that particular hero is in the line of fire.
		for i in c.party:
			if c.hp[i]<=0 or int(c.hero_effects(i).get("guard",0))<=0:continue
			var guard_value:float=0
			for intent in forecasts.values():
				var kind:String=intent.get("kind","")
				if kind in ["heal","buff","defend"]:continue
				if int(intent.get("target",-2))==i or kind=="area":
					var power:float=float(intent.get("power",0))*(.5 if kind=="area" else 1.0)
					guard_value=maxf(guard_value,minf(float(c.hp[i]),power*.45)*.55)
			score+=guard_value
	return score

static func scored(c,limit:int=PREVIEW_BUDGET)->Array:
	var out:Array=[]
	var actions:Array=legal(c)
	# Legacy fallback can offer dozens of moves. Sample by stride when the
	# preview budget is tight, rather than starving the last hero completely.
	var count:int=mini(limit,actions.size())
	for i in count:
		var a:Dictionary=actions[floori(float(i)*actions.size()/count)]
		var preview=simulate(c,a)
		if preview==null:continue
		out.append({"action":a,"state":preview,"score":utility(preview),"order":i})
	out.sort_custom(func(a,b):return a.order<b.order if is_equal_approx(a.score,b.score) else a.score>b.score)
	return out

static func choose(c)->Dictionary:
	if c.battle<0:return {}
	var budget:int=PREVIEW_BUDGET
	var first_limit:int=mini(legal(c).size(),budget-4)
	var first:Array=scored(c,first_limit)
	budget-=first_limit
	if first.is_empty():return {}
	var best:Dictionary=first[0].action
	var best_score:float=-INF
	# Immediate victory is preferred, but compare pre-reward health among lethal moves.
	if first[0].state.battle<0 and first[0].state.result.begins_with("Zwycięstwo"):return best
	var beam:int=mini(BEAM,first.size())
	for i in beam:
		var candidate:Dictionary=first[i]
		var preview=candidate.state
		var second:float=candidate.score
		if preview.battle>=0:
			var allowance:int=floori(float(budget)/(beam-i))
			var next_limit:int=mini(allowance,legal(preview).size())
			var next:Array=scored(preview,next_limit)
			budget-=next_limit
			if not next.is_empty():second=next[0].score
		var score:float=float(candidate.score)*.42+second*.58
		if score>best_score:
			best_score=score
			best=candidate.action
	return best
