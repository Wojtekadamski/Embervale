extends RefCounted
## High-contrast, code-native pixel-fantasy effects; no borrowed animation assets.
static func smoothstep01(t:float)->float:
	t=clampf(t,0.0,1.0)
	return t*t*(3.0-2.0*t)

static func style(hero:int,kind:int,weapon:int)->String:
	if kind==3:return "shield"
	if kind==2:
		return {1:"arrow",2:"fire",3:"shadow",4:"ice",5:"drain"}.get(weapon,"slash")
	if kind==1:
		return ["shield","arrow","heal","fire","bleed","shield","root","shadow","poison","hymn"][hero]
	if weapon>=0:return {0:"slash",1:"arrow",2:"fire",3:"shadow",4:"ice",5:"drain"}.get(weapon,"slash")
	return ["slash","arrow","light","fire","slash","slash","root","shadow","poison","hymn"][hero]

static func color_for(kind:String)->Color:
	return Color({"slash":"ffe0a2","arrow":"cae8a4","light":"a9eedb","fire":"ff9750","bleed":"f46e7a","shield":"ffdaa0","heal":"97f2c8","root":"a4de83","shadow":"b8a5f2","poison":"b8d969","hymn":"e5b3e8","ice":"8de5fa","drain":"f0aa76","wave":"ff9f91","tide":"8fe1de","blizzard":"9edbff","inferno":"ff8245","flank":"e9c28d","guard":"edcf9f","controller":"b8a4ff","hex":"b69cf0","chill":"8de5fa","mark":"f29dba","assassin":"e284a0","support":"a5e8b3","buff":"a5e8b3","fortify":"f5d894","focus":"f5cc8d","enrage":"ff8265","copper":"d99a63","eclipse":"b5a0ff"}.get(kind,"f2bd84"))

static func melee(kind:String)->bool:return kind in ["slash","bleed","shadow","drain","assassin"]

static func glow(node:CanvasItem,p:Vector2,r:float,c:Color,a:float):
	if a<=0:return
	for j in range(3,0,-1):
		node.draw_circle(p,r*float(j)/3.0,Color(c,a*.10*float(4-j)))
	node.draw_circle(p,r*.35,Color(c,a*.80))

static func burst(node:CanvasItem,p:Vector2,c:Color,t:float,radius:float=43.0):
	t=clampf(t,0,1)
	var a:float=1.0-t
	if a<=0:return
	node.draw_arc(p,10+t*radius,0,TAU,32,Color(c,a*.85),3,true)
	for j in 12:
		var angle:float=j*TAU/12+float(j%3)*.14
		var point:Vector2=p+Vector2.from_angle(angle)*(10+t*radius*(.6+float(j%4)*.1))
		node.draw_rect(Rect2(point.round()-Vector2(2,2),Vector2(4,4)),Color(c,a))
		node.draw_line(point,point-Vector2.from_angle(angle)*7,Color(c,a*.55),2,true)

static func slash(node:CanvasItem,p:Vector2,c:Color,t:float,large:bool=false):
	var alpha:float=sin(clampf(t,0,1)*PI)
	var r:float=61 if large else 40
	var a:float=-PI*.82+t*.9
	node.draw_arc(p,r,a,a+PI*.92,28,Color(c,alpha),8 if large else 5,true)
	node.draw_arc(p+Vector2(4,-4),r*.86,a,a+PI*.92,26,Color(1,1,.92,alpha*.8),2,true)
	burst(node,p,c,t,52 if large else 35)

static func projectile(node:CanvasItem,origin:Vector2,target:Vector2,kind:String,t:float):
	var c:Color=color_for(kind)
	var f:float=smoothstep01(t)
	var p:Vector2=origin.lerp(target,f)+Vector2(0,-sin(f*PI)*46)
	var dir:Vector2=(target-origin).normalized()
	if kind in ["arrow","flank","assassin"]:
		node.draw_line(p-dir*41,p,Color("#d4c2a8"),4,true)
		var points=PackedVector2Array([p+dir*11,p-dir*6+dir.orthogonal()*6,p-dir*6-dir.orthogonal()*6])
		node.draw_colored_polygon(points,c)
	else:
		glow(node,p,25,c,1)
		for j in 6:
			var trail:Vector2=origin.lerp(target,maxf(0,f-float(j)*.04))+Vector2(0,-sin(maxf(0,f-float(j)*.04)*PI)*46)
			node.draw_circle(trail,maxf(2,9-j),Color(c,.7-j*.09))
		if kind=="ice":
			for j in 5:node.draw_line(p,p+Vector2.from_angle(j*TAU/5)*17,Color(c,.8),2,true)
		elif kind=="fire" or kind=="inferno":
			for j in 4:
				node.draw_rect(Rect2(p-Vector2(4+j*5,sin(f*9+j)*8),Vector2(5,5)),Color("#ffd27c"))
		elif kind in ["copper","eclipse"]:
			for j in 6:node.draw_line(p,p+Vector2.from_angle(j*TAU/6+f*3)*22,Color(c,.85),2,true)
		elif kind=="poison":
			for j in 5:node.draw_circle(p+Vector2.from_angle(j*TAU/5+f*4)*17,3,Color(c,.7))

static func aura(node:CanvasItem,p:Vector2,kind:String,t:float):
	var c:Color=color_for(kind)
	var a:float=sin(clampf(t,0,1)*PI)
	node.draw_arc(p,24+t*35,0,TAU,40,Color(c,a),3,true)
	node.draw_arc(p,36+t*30,0,TAU,40,Color(c,a*.4),2,true)
	if kind=="heal":
		for j in 4:
			var q:Vector2=p+Vector2.from_angle(j*TAU/4)*24+Vector2(0,-20*t)
			node.draw_line(q-Vector2(5,0),q+Vector2(5,0),Color(c,a),3,true)
			node.draw_line(q-Vector2(0,5),q+Vector2(0,5),Color(c,a),3,true)
	elif kind in ["shield","guard","fortify"]:
		var poly=PackedVector2Array([p+Vector2(0,-31),p+Vector2(24,-20),p+Vector2(19,13),p+Vector2(0,33),p+Vector2(-19,13),p+Vector2(-24,-20),p+Vector2(0,-31)])
		node.draw_polyline(poly,Color(c,a),4,true)
	elif kind in ["hymn","support","buff"]:
		for j in 3:node.draw_arc(p,18+float(j)*13+t*20,-PI,0,24,Color(c,a),2,true)

static func shockwave(node:CanvasItem,origin:Vector2,targets:Array,kind:String,t:float):
	var c:Color=color_for(kind)
	var f:float=smoothstep01(t)
	for target in targets:
		var p:Vector2=origin.lerp(target,f)
		node.draw_line(origin,p,Color(c,.22*(1.0-f)),12,true)
		node.draw_arc(p,18+f*36,-PI*.65,PI*.65,28,Color(c,1.0-f*.75),4,true)
		if f>.75:burst(node,target,c,(f-.75)/.25,36)
