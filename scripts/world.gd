extends Node2D
const Campaign=preload("res://scripts/campaign.gd")
const SAVE="user://embervale-v1.json"
const INK=Color("#19161e")
const GOLD=Color("#daba79")
const PAPER=Color("#e4dbc9")
const HERO_ART:Texture2D=preload("res://assets/dark/heroes.png")
const ENEMY_ART:Texture2D=preload("res://assets/pixel/enemies.png")
const OBJECT_ART:Texture2D=preload("res://assets/dark/objects.png")
const TERRAIN_ART:Texture2D=preload("res://assets/dark/terrain.png")
const LIGHT_ART:Texture2D=preload("res://assets/dark/light.png")
const MIST_ART:Texture2D=preload("res://assets/dark/mist.png")
const VIGNETTE_ART:Texture2D=preload("res://assets/dark/vignette.png")
const CELL=96
const ENEMY_HEIGHTS=[40,48,53,64,43,54,54,64,45,56,52,68]
const N=25
const TILE=Vector2(58,29)
const CENTER=Vector2(640,412)
var state=Campaign.new()
var camera=Vector2(4,4)
var target=Vector2(4,4)
var buttons:Array=[]
var modal:String=""
var clock:float=0.0
var battle_timer:float=0.0
var save_timer:float=0.0
var toast:String=""
var toast_time:float=0.0
var font:Font=ThemeDB.fallback_font
var hero_font:Font=ThemeDB.fallback_font
var flash:float=0.0
var first_open:bool=true
var update_checker:Node
var update_status:String=""
var update_url:String=""
var roster_page:int=0
var selected_hero:int=0
var approaching_npc:bool=false
var hero_facing:float=1.0
var is_walking:bool=false
var world_labels:Array=[]

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	update_checker=preload("res://scripts/update_check.gd").new()
	add_child(update_checker)
	update_checker.completed.connect(func(message:String,url:String):
		update_status=message
		update_url=url)
	if FileAccess.file_exists(SAVE):
		var parsed=JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if parsed is Dictionary and state.restore(parsed): first_open=false
	camera=state.position
	target=state.position
	if first_open: modal="intro"
	print("EMBER_BOOT_READY")
	queue_redraw()

func save_game():
	if state.battle>=0: return
	var f=FileAccess.open(SAVE+".tmp",FileAccess.WRITE)
	if f==null: return
	f.store_string(JSON.stringify(state.snapshot()))
	f.close()
	var err=DirAccess.rename_absolute(SAVE+".tmp",SAVE)
	if err!=OK: push_warning("Nie udało się zapisać gry: %d"%err)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

func tell(s:String):
	toast=s
	toast_time=4.0

func _process(dt):
	clock+=dt
	toast_time=maxf(0,toast_time-dt)
	flash=maxf(0,flash-dt)
	if state.battle>=0 and modal=="":
		is_walking=false
		battle_timer+=dt
		if battle_timer>=0.76:
			battle_timer=0
			var prev:int=state.battle
			var message:String=state.fight_round()
			flash=0.22
			if prev>=0 and state.battle<0:
				tell(message)
				target=state.position
				save_game()
	elif modal=="" and state.battle<0:
		var stick=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): stick.y-=1
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN): stick.y+=1
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): stick.x-=1
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): stick.x+=1
		if stick.length()>0.2:
			var v=Vector2(stick.x+stick.y,stick.y-stick.x).normalized()
			target=state.position+v*0.9
			approaching_npc=false
		target=target.clamp(Vector2(1,1),Vector2(23,23))
		var before:Vector2=state.position
		state.position=state.position.move_toward(target,dt*3.1)
		is_walking=before.distance_to(state.position)>0.001
		if is_walking:
			var dir:Vector2=state.position-before
			if absf(dir.x-dir.y)>0.005:hero_facing=signf(dir.x-dir.y)
		if approaching_npc and state.position.distance_to(Campaign.NPC_POS)<1.15:
			approaching_npc=false
			target=state.position
			modal="npc"
		for i in Campaign.RESOURCES.size():
			if state.gather(i):
				var r:Dictionary=Campaign.RESOURCES[i]
				var names={"gold":"złota","wood":"drewna","stone":"kamienia"}
				tell("+%d %s"%[r.amount,names[r.type]])
				save_game()
		for i in Campaign.ENEMIES.size():
			if state.begin(i):
				battle_timer=0
				target=state.position
				break
		state.produce(dt)
		save_timer+=dt
		if save_timer>=10:
			save_timer=0
			save_game()
	camera=camera.lerp(state.position,1.0-exp(-dt*8.0))
	queue_redraw()

func iso(p:Vector2)->Vector2:
	var rel=p-camera
	return CENTER+Vector2((rel.x-rel.y)*TILE.x,(rel.x+rel.y)*TILE.y)

func uniso(p:Vector2)->Vector2:
	var v=p-CENTER
	return camera+Vector2(v.x/TILE.x+v.y/TILE.y,v.y/TILE.y-v.x/TILE.x)*0.5

func poly(points:Array,c:Color):
	draw_colored_polygon(PackedVector2Array(points),c)

func shape(p:Vector2,r:Vector2,c:Color):
	poly([p+Vector2(0,-r.y),p+Vector2(r.x,0),p+Vector2(0,r.y),p+Vector2(-r.x,0)],c)

func box(r:Rect2,c:Color,edge:Color=Color("#6f947a"),radius:int=12):
	var s=StyleBoxFlat.new()
	s.bg_color=c.lerp(Color("#1a1923"),0.65)
	s.border_color=edge.lerp(Color("#a8916f"),0.48)
	s.set_border_width_all(2)
	s.set_corner_radius_all(mini(radius,4))
	draw_style_box(s,r)
	if r.size.x>=85 and r.size.y>=26:
		# Two-pixel engraved upper edge and restrained gold corner details.
		draw_line(r.position+Vector2(7,4),r.position+Vector2(r.size.x-7,4),Color(0.82,0.68,0.45,0.22),1)
		draw_rect(Rect2(r.position+Vector2(3,3),Vector2(3,3)),s.border_color.lightened(.20))
		draw_rect(Rect2(r.end-Vector2(6,6),Vector2(3,3)),s.border_color.lightened(.12))

func txt(s:String,p:Vector2,size:int=20,c:Color=PAPER):
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func centered(s:String,r:Rect2,size:int=20,c:Color=PAPER):
	var w:float=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	txt(s,Vector2(r.position.x+(r.size.x-w)/2,r.position.y+(r.size.y+size*0.7)/2),size,c)

func button(id:String,r:Rect2,label:String,active:bool=true,accent:bool=false):
	box(r,Color("#6c3437") if accent and active else Color("#373039") if active else Color("#252630"),GOLD if accent and active else Color("#9a8668") if active else Color("#4b4750"),11)
	centered(label,r,19,Color("#efe4cb") if active else Color("#9c98a0"))
	if active: buttons.append({"id":id,"rect":r})

func hpbar(p:Vector2,w:float,value:float,c:Color=Color("#8fd186")):
	draw_rect(Rect2(p,Vector2(w,7)),Color("#171a20"))
	draw_rect(Rect2(p,Vector2(w*clampf(value,0,1),7)),c)

func grass_cell(x:int,y:int):
	var p=iso(Vector2(x,y))
	if p.x<-65 or p.x>1345 or p.y<-90 or p.y>890:return
	var h:int=posmod(x*7919+y*6323+x*y*113,29)
	var kind:int=0
	if x<=0 or y<=0 or x>=24 or y>=24:
		kind=3
	elif (y==4 and x<=21) or (x==9 and y<19) or (y==17 and x>=9):
		kind=1
	elif x>=18 and y>=14:
		kind=2
	var src=Rect2((h%4)*60,(state.region*4+kind)*30,60,30)
	draw_texture_rect_region(TERRAIN_ART,Rect2(p-Vector2(60,30),Vector2(120,60)),src)

func art(tex:Texture2D,id:int,p:Vector2,scale:float=1.5,flip:float=1.0,tint:Color=Color.WHITE):
	var src=Rect2((id%4)*CELL,floori(id/4.0)*CELL,CELL,CELL)
	# Atlas silhouettes are bottom-center anchored. Flip around that exact point.
	draw_set_transform(p.round(),0,Vector2(scale*flip,scale))
	draw_texture_rect_region(tex,Rect2(-CELL/2.0,-CELL,CELL,CELL),src,tint)
	draw_set_transform(Vector2.ZERO)

func shadow(p:Vector2,radius:float):
	draw_set_transform(p.round(),0,Vector2(1.0,0.37))
	draw_circle(Vector2.ZERO,radius,Color(0.05,0.08,0.09,0.33))
	draw_set_transform(Vector2.ZERO)

func ambient_color()->Color:
	return [Color("#f9e9d8"),Color("#d9e8fc"),Color("#f7d8cb")][state.region]

func glow(p:Vector2,radius:float,color:Color):
	var size=Vector2(radius*2,radius*0.88)
	draw_texture_rect(LIGHT_ART,Rect2(p-size/2,size),false,color)

func torch(p:Vector2):
	shadow(p,9)
	var q:Vector2=p.round()
	# Iron pole, brazier and flickering, pixel-aligned flame.
	draw_rect(Rect2(q+Vector2(-2,-30),Vector2(4,30)),Color("#342a29"))
	draw_rect(Rect2(q+Vector2(-1,-30),Vector2(1,28)),Color("#937052"))
	draw_rect(Rect2(q+Vector2(-6,-34),Vector2(12,5)),Color("#352a2a"))
	draw_rect(Rect2(q+Vector2(-4,-38),Vector2(8,7)),Color("#cb6b36"))
	var y:float=roundf(sin(clock*8+p.x)*2)
	draw_rect(Rect2(q+Vector2(-3,-43+y),Vector2(6,9-y)),Color("#f7af52"))
	draw_rect(Rect2(q+Vector2(-1,-45+y),Vector2(3,8-y)),Color("#ffdd90"))
	for k in range(3):
		var life:float=fposmod(clock*0.75+k*0.31+p.x,1.0)
		var ember=q+Vector2(roundf(sin(life*7+k)*4),-43-roundf(life*18))
		draw_rect(Rect2(ember,Vector2(2,2)),Color(1.0,0.65,0.25,1.0-life))

func atmosphere(front:bool):
	# Fog remains translucent and behind UI, with region-specific tint.
	var fog:Color=[Color(0.65,0.78,0.82,0.62),Color(0.75,0.86,1.0,0.85),Color(0.88,0.55,0.48,0.42)][state.region]
	if front:
		draw_texture_rect(MIST_ART,Rect2(-80+sin(clock*.18)*100,480,810,165),false,Color(fog,0.33))
		draw_texture_rect(MIST_ART,Rect2(490+cos(clock*.19)*90,350,760,140),false,Color(fog,0.28))
		draw_texture_rect(VIGNETTE_ART,Rect2(0,0,1280,800),false)
		# Drifting sparse snowflakes, embers or mist motes (not UI elements).
		for i in range(36):
			var x:float=fposmod(i*193.0+clock*(8 if state.region==1 else 4)+sin(i*4.0+clock*.45)*11,1280)
			var y:float=fposmod(i*97.0+clock*(12 if state.region==1 else -9),800)
			var c:Color=Color(.73,.85,.96,.46) if state.region==1 else Color(1.0,.48,.19,.43) if state.region==2 else Color(.70,.77,.71,.18)
			draw_rect(Rect2(Vector2(roundf(x),roundf(y)),Vector2(2,2)),c)
	else:
		draw_texture_rect(MIST_ART,Rect2(-210+sin(clock*.12)*100,120,1100,210),false,fog)
		draw_texture_rect(MIST_ART,Rect2(480+cos(clock*.16)*160,240,900,165),false,Color(fog,0.48))

func add_label(value:String,r:Rect2,bg:Color,edge:Color,size:int=13):
	world_labels.append({"value":value,"rect":r,"bg":bg,"edge":edge,"size":size})

func draw_world_labels():
	# Labels are a separate final world pass: foreground roofs never obscure text.
	var placed:Array=[]
	for label in world_labels:
		var r:Rect2=label.rect
		for attempt in range(3):
			if not placed.any(func(other):return other.intersects(r)):break
			r.position.y+=r.size.y+2
		if placed.any(func(other):return other.intersects(r)):continue
		if r.position.y<92 or r.end.y>650:continue
		placed.append(r)
		box(r,label.bg,label.edge,4)
		centered(label.value,r,label.size)

func tree(p:Vector2,k:int=0):
	shadow(p,28)
	art(OBJECT_ART,6+state.region,p,1.52,1.0,ambient_color())

func rock(p:Vector2):
	shadow(p,19)
	art(OBJECT_ART,10 if state.region==1 else 9,p,1.45,1.0,ambient_color())

func house(p:Vector2,i:int):
	var scale_f:float=1.65+0.07*float(state.building_levels[i]-1)
	shadow(p,44 if i==0 else 34)
	art(OBJECT_ART,i,p,scale_f,1.0,ambient_color())
	var r=Rect2(p+Vector2(-58,15),Vector2(116,28))
	add_label(str(Campaign.BUILDINGS[i].name)+" "+str(state.building_levels[i]),r,Color("#25232b"),Color("#b09a6b"),13)

func unit(p:Vector2,i:int,bob:float=0.0,enemy:bool=false,multiplier:float=1.0,flip:float=1.0):
	var scale_f:float=1.55*multiplier
	var pos:Vector2=p+Vector2(0,roundf(bob))
	shadow(p,22*multiplier if not enemy else 28*multiplier)
	var tint:Color=Color("#c1bec7") if enemy else ambient_color() if multiplier==1.0 else Color.WHITE
	art(ENEMY_ART if enemy else HERO_ART,i,pos,scale_f,flip,tint)

func npc_art(p:Vector2,r:int):
	shadow(p,18)
	art(HERO_ART,10 if r==0 else 11 if r==1 else 2,p,1.6,1.0,ambient_color() if r!=2 else Color("#c9b9ee"))

func effect(p:Vector2,enemy_id:int):
	# A brief pixelated impact star, slash and orange/blue magical motes.
	var f:float=clampf(flash/0.22,0,1)
	var c:Color=Color("#bfe9ff") if state.region==1 else Color("#ffd487")
	var q:Vector2=p+Vector2(0,-ENEMY_HEIGHTS[enemy_id]*0.75)
	for j in range(8):
		var angle:float=j*TAU/8.0
		var distance:float=9+(1-f)*37
		var point:Vector2=(q+Vector2(cos(angle),sin(angle))*distance).round()
		draw_rect(Rect2(point-Vector2(2,2),Vector2(4,4)),Color(c,f))
		draw_rect(Rect2(point+Vector2(2,-4),Vector2(2,2)),Color(c,f*.85))
	for j in range(7):
		var point:Vector2=(q+Vector2(j*6-18,roundf(-j*2+10))).round()
		draw_rect(Rect2(point,Vector2(7,4)),Color(Color("#fff2c4"),f))

func _draw():
	buttons=[]
	world_labels=[]
	draw_rect(Rect2(0,0,1280,800),[Color("#1c2933"),Color("#2a3948"),Color("#332a32")][state.region])
	var left:int=floori(camera.x)-13
	var top:int=floori(camera.y)-13
	for d in range(53):
		for x in range(left,left+27):
			var y:int=top+d-(x-left)
			if y>=top and y<top+27:grass_cell(x,y)
	atmosphere(false)
	var objects:Array=[]
	var torches=[Vector2(4,2),Vector2(4,6),Vector2(8,4),Vector2(11,4),Vector2(9,12),Vector2(15,17),Vector2(20,17)]
	for light_pos in torches:
		var q:Vector2=iso(light_pos)
		if q.x>-170 and q.x<1450 and q.y>-120 and q.y<920:
			glow(q,90+5*sin(clock*4+q.x),Color(1.0,.50,.20,.43))
			objects.append({"p":light_pos,"kind":"torch","i":0})
	for x in range(2,24):
		for y in range(2,24):
			var key:int=posmod(x*53+y*67+x*y*19,31)
			if key in [0,7,17] and (x>7 or y>8) and x!=9 and y!=4 and y!=17:
				objects.append({"p":Vector2(x,y),"kind":"tree","i":key})
			elif key==8 and x>=18:
				objects.append({"p":Vector2(x,y),"kind":"rock","i":key})
	var houses=[Vector2(3,2),Vector2(2,6),Vector2(6,2),Vector2(6,5),Vector2(3,8)]
	if state.region==0:
		for i in houses.size():
			objects.append({"p":houses[i],"kind":"house","i":i})
			glow(iso(houses[i]),105 if i==0 else 76,Color(1.0,.53,.20,.32))
	else:
		objects.append({"p":Vector2(3,2),"kind":"camp","i":0})
		glow(iso(Vector2(3,2)),105,Color(1.0,.48,.22,.46))
	objects.append({"p":Campaign.NPC_POS,"kind":"npc","i":state.region})
	for i in Campaign.RESOURCES.size():
		if Campaign.resource_region(i)==state.region and not state.gathered.has(i):
			objects.append({"p":Campaign.point(Campaign.RESOURCES[i].pos),"kind":"resource","i":i})
	for i in Campaign.ENEMIES.size():
		if Campaign.enemy_region(i)==state.region and not state.defeated.has(i): objects.append({"p":Campaign.point(Campaign.ENEMIES[i].pos),"kind":"enemy","i":i})
	var offsets=[Vector2(0,0),Vector2(-0.65,0.55),Vector2(0.6,-0.35),Vector2(0.1,1.25),Vector2(1.3,0.15),Vector2(0.9,0.9)]
	for j in state.party.size():
		var i:int=state.party[j]
		if state.hp[i]>0:
			objects.append({"p":state.position+offsets[j],"kind":"hero","i":i})
	objects.sort_custom(func(a,b):return a.p.x+a.p.y<b.p.x+b.p.y)
	var tp=iso(target)
	if target.distance_to(state.position)>0.2 and state.battle<0:
		shape(tp,Vector2(15,8),Color(1,0.88,0.56,0.7))
	for obj in objects:
		var p:Vector2=iso(obj.p)
		if p.x<-130 or p.x>1410 or p.y<-80 or p.y>930: continue
		var i:int=obj.i
		match obj.kind:
			"tree": tree(p)
			"torch": torch(p)
			"rock": rock(p)
			"house": house(p,i)
			"camp":
				shadow(p,38)
				art(OBJECT_ART,5,p,1.65,1.0,ambient_color())
			"npc":
				npc_art(p,state.region)
				var mark=Rect2(p+Vector2(-80,-132),Vector2(160,28))
				add_label(Campaign.REGIONS[state.region].npc,mark,Color("#513a28"),GOLD,13)
				var marker:Vector2=p+Vector2(0,-101+roundf(sin(clock*3)*3))
				shape(marker,Vector2(11,11),GOLD)
				centered("!" if state.sidequests[state.region]<2 else "✓",Rect2(marker-Vector2(10,10),Vector2(20,20)),16,INK)
				if state.battle<0:buttons.append({"id":"npc","rect":Rect2(p+Vector2(-55,-108),Vector2(110,112))})
			"resource":
				var r:Dictionary=Campaign.RESOURCES[i]
				if r.type=="wood": tree(p)
				elif r.type=="stone": rock(p)
				else:
					shadow(p,18)
					art(OBJECT_ART,11,p,1.6,1.0,ambient_color())
				var marker=p+Vector2(0,-100+roundf(sin(clock*3)*3))
				shape(marker,Vector2(10,10),GOLD)
				centered("+",Rect2(marker-Vector2(10,10),Vector2(20,20)),16,INK)
			"hero":
				var walk_bob:float=roundf(absf(sin(clock*10+i))*3) if is_walking else 0
				var facing:float=hero_facing
				if state.battle>=0:
					facing=signf(iso(Campaign.point(Campaign.ENEMIES[state.battle].pos)).x-p.x)
					if facing==0:facing=1
					if flash>0:p.x+=roundf(facing*flash*18)
				unit(p,i,-walk_bob,false,1.0,facing)
				hpbar(p+Vector2(-19,-96),38,float(state.hp[i])/state.max_hp(i))
				if is_walking:
					for dust in range(2):
						draw_rect(Rect2(p+Vector2(roundf(sin(clock*9+dust)*7),4+dust*2),Vector2(2,2)),Color(.85,.76,.61,.35))
			"enemy":
				var face:float=signf(iso(state.position).x-p.x)
				if face==0:face=1
				unit(p,i,-roundf(absf(sin(clock*3+i))*2),true,1.0,face)
				var e:Dictionary=Campaign.ENEMIES[i]
				var h:float=float(ENEMY_HEIGHTS[i])*1.55
				hpbar(p+Vector2(-30,-h-8),60,float(state.enemy_hp)/e.hp if state.battle==i else 1,Color("#e57c73"))
				var r=Rect2(p+Vector2(-88,-h-36),Vector2(176,23))
				add_label(e.name,r,Color("#482931"),Color("#c28b77"),13)
	atmosphere(true)
	draw_world_labels()
	draw_hud()
	if modal!="": draw_modal()

func draw_hud():
	box(Rect2(20,16,1240,76),Color("#211d26ef"),Color("#9d8769"),15)
	txt("EMBER",Vector2(40,47),25,GOLD)
	txt("VALE",Vector2(132,47),25)
	txt(Campaign.REGIONS[state.region].name,Vector2(40,72),15,Color("#c3b6a2"))
	for k in 3:
		var item=[["ZŁOTO",state.gold,GOLD],["DREWNO",state.wood,Color("#acdda7")],["KAMIEŃ",state.stone,Color("#c6d4db")]][k]
		var x:float=335+k*170
		draw_circle(Vector2(x,46),13,item[2])
		txt(str(item[1]),Vector2(x+24,53),23)
		txt(item[0],Vector2(x-8,74),12,Color("#b3c9b9"))
	txt("POZIOM "+str(state.level),Vector2(890,46),22,GOLD)
	hpbar(Vector2(889,62),154,float(state.xp)/(state.level*45),GOLD)
	button("help",Rect2(1096,28,143,50),"Pomoc")
	box(Rect2(22,108,352,107),Color("#211d26df"),Color("#9d8769"),12)
	txt("KRONIKA • "+str(state.quest+1 if state.quest<5 else 5)+"/5",Vector2(39,135),15,GOLD)
	var quests=["Zbierz dwa złoża w dolinie.","Pokonaj leśnego wilka.","Zniszcz Strażnika Otchłani.","Pokonaj Króla Zimy.","Pokonaj Władcę Popiołu.","Królestwo odzyskało spokój!"]
	txt(quests[state.quest],Vector2(39,165),19)
	txt("Dotknij kroniki: zadania NPC",Vector2(39,193),16,Color("#c1b6a8"))
	if state.battle<0:buttons.append({"id":"journal","rect":Rect2(22,108,352,107)})
	var map=Rect2(1100,105,158,158)
	box(map,Color("#211f29e8"),Color("#9e896b"))
	for i in Campaign.RESOURCES.size():
		if Campaign.resource_region(i)==state.region and not state.gathered.has(i): draw_circle(map.position+Vector2(9,9)+Campaign.point(Campaign.RESOURCES[i].pos)*5.7,3,GOLD)
	for i in Campaign.ENEMIES.size():
		if Campaign.enemy_region(i)==state.region and not state.defeated.has(i): draw_circle(map.position+Vector2(9,9)+Campaign.point(Campaign.ENEMIES[i].pos)*5.7,4,Color("#ea8c7e"))
	draw_circle(map.position+Vector2(9,9)+Campaign.NPC_POS*5.7,4,Color("#f2e79a"))
	draw_circle(map.position+Vector2(9,9)+state.position*5.7,5,Color("#c1f5d5"))
	button("map",Rect2(1100,272,158,43),"Mapa świata",state.battle<0,true)
	box(Rect2(20,650,1240,130),Color("#201e27f2"),Color("#9d8769"),16)
	for j in state.party.size():
		var i:int=state.party[j]
		var x:float=35+j*119
		box(Rect2(x,663,109,102),Color("#322d37"),Color(Campaign.HEROES[i].color),10)
		unit(Vector2(x+20,731),i,0,false,0.62)
		txt(Campaign.HEROES[i].name,Vector2(x+42,694),15)
		txt(str(state.attack(i))+" ATK",Vector2(x+42,715),13,GOLD)
		if j==0:txt("FRONT",Vector2(x+42,735),10,Color("#d7b57a"))
		hpbar(Vector2(x+9,747),90,float(state.hp[i])/state.max_hp(i))
	button("party",Rect2(764,666,150,97),"Drużyna",state.battle<0,true)
	button("base",Rect2(926,666,150,97),"Osada",state.battle<0)
	button("home",Rect2(1088,666,155,97),"Powrót",state.battle<0)
	if toast_time>0:
		var r=Rect2(395,107,680,43)
		box(r,Color("#33282bf2"),GOLD)
		centered(toast,r,19,GOLD)
	if state.battle>=0:
		box(Rect2(422,547,436,86),Color("#422f39f4"),Color("#dc9c7d"))
		centered(Campaign.ENEMIES[state.battle].name,Rect2(430,552,420,32),22,GOLD)
		centered(state.result,Rect2(430,587,420,32),16)
		if flash>0:
			effect(iso(Campaign.point(Campaign.ENEMIES[state.battle].pos)),state.battle)

func draw_modal():
	buttons=[]
	draw_rect(Rect2(0,0,1280,800),Color(0.025,0.06,0.08,0.77))
	box(Rect2(180,95,920,610),Color("#27232d"),Color("#bbac76"),20)
	button("close",Rect2(990,110,90,44),"Zamknij")
	match modal:
		"intro":
			txt("Witaj w Embervale",Vector2(234,167),34,GOLD)
			txt("Ostatnia iskra",Vector2(234,224),25)
			for j in 5:
				txt(["Dolina zamilkła po pojawieniu się Strażnika Otchłani.","Odbuduj osadę i poprowadź drużynę przez lasy oraz ruiny.","Dotknij terenu, by przesunąć drużynę. Zasoby zbierasz z bliska.","Zbliż się do potwora — bohaterowie walczą automatycznie.","W menu Drużyna rekrutujesz, a w Osadzie ulepszasz budynki."][j],Vector2(234,278+j*45),20)
			button("close",Rect2(234,575,330,66),"Rozpocznij wyprawę",true,true)
		"party":
			txt("Drużyna • "+str(state.party.size())+"/6  ·  talenty "+str(state.points),Vector2(214,157),29,GOLD)
			txt("Bohaterowie "+str(roster_page*6+1)+"–"+str(mini(roster_page*6+6,Campaign.HEROES.size())),Vector2(214,190),17)
			button("pageprev",Rect2(810,164,119,38),"Wstecz",roster_page>0)
			button("pagenext",Rect2(940,164,128,38),"Dalej",roster_page*6+6<Campaign.HEROES.size())
			for j in range(6):
				var i:int=roster_page*6+j
				if i>=Campaign.HEROES.size():break
				var h:Dictionary=Campaign.HEROES[i]
				var x:float=213+(j%2)*432
				var y:float=211+floori(j/2.0)*150
				box(Rect2(x,y,420,140),Color("#302a34"),Color(h.color),10)
				unit(Vector2(x+33,y+73),i,0,false,0.83)
				txt(h.name+" • "+h.role,Vector2(x+64,y+28),20,GOLD)
				txt("HP %d   ATK %d   Ekw. +%d"%[state.max_hp(i),state.attack(i),state.gear[i]],Vector2(x+64,y+51),14)
				if state.owned.has(i):
					var label:String="FRONT" if state.party[0]==i else "W DRUŻYNIE" if state.party.has(i) else "REZERWA"
					txt(label+" • "+h.talent+" "+str(state.talents[i]),Vector2(x+12,y+82),15,Color("#d4c2a4"))
					button("detail:"+str(i),Rect2(x+12,y+93,396,36),"Rozwój i formacja",true,true)
				else:
					var c:int=state.recruit_cost(i)
					var unlocked:bool=h.region<=state.highest_region()
					txt(h.skill,Vector2(x+12,y+82),14)
					button("recruit:"+str(i),Rect2(x+12,y+93,396,36),"Rekrutuj • %d złota"%c if unlocked else "Odblokuj "+Campaign.REGIONS[h.region].name,state.gold>=c and unlocked,true)
		"hero":
			var i:int=selected_hero
			var h:Dictionary=Campaign.HEROES[i]
			txt(h.name+" • "+h.role,Vector2(214,157),31,GOLD)
			button("party",Rect2(842,110,132,44),"Drużyna")
			box(Rect2(213,200,234,420),Color("#322a35"),Color(h.color),12)
			unit(Vector2(330,430),i,0,false,2.4)
			centered(h.role,Rect2(220,450,220,36),21,GOLD)
			centered("HP "+str(state.max_hp(i))+"  ATK "+str(state.attack(i)),Rect2(220,490,220,34),19)
			centered("Ekwipunek +"+str(state.gear[i]),Rect2(220,530,220,34),17)
			txt(h.skill,Vector2(478,210),18)
			txt("Punkty talentów: "+str(state.points),Vector2(478,245),22,GOLD)
			box(Rect2(477,262,591,103),Color("#2f2933"),Color("#9d8769"),10)
			txt(h.talent+"  "+str(state.talents[i])+"/3",Vector2(493,291),22,GOLD)
			txt(h.passive,Vector2(493,320),17)
			button("talent:"+str(i),Rect2(869,276,184,70),"Rozwiń • 1 pkt",state.points>0 and state.talents[i]<3,true)
			box(Rect2(477,377,591,103),Color("#2f2933"),Color("#9d8769"),10)
			txt("Witalność  "+str(state.vitality[i])+"/3",Vector2(493,406),22,GOLD)
			txt("+14 maks. HP / poziom • wymaga talentu",Vector2(493,436),15)
			button("vital:"+str(i),Rect2(869,391,184,70),"Rozwiń • 1 pkt",state.points>0 and state.talents[i]>0 and state.vitality[i]<3,true)
			var c:int=20+int(state.gear[i])*20
			button("gear:"+str(i),Rect2(477,494,591,52),"Ulepsz ekwipunek: %d złota + 5 kamienia"%c,state.gold>=c and state.stone>=5 and state.gear[i]<5,true)
			button("front:"+str(i),Rect2(477,558,284,58),"Ustaw na froncie",state.party.has(i) and state.party[0]!=i)
			button("toggle:"+str(i),Rect2(773,558,295,58),"Do rezerwy" if state.party.has(i) else "Do drużyny",state.party.size()>1 if state.party.has(i) else state.party.size()<6)
			txt("Front przyjmuje większość ataków. Rezerwa nie walczy.",Vector2(477,654),16,Color("#c3b6a2"))
		"base":
			txt("Osada • budowa i produkcja",Vector2(214,157),30,GOLD)
			txt("Co 20 s otrzymujesz zasoby. Twierdza umożliwia wyższe poziomy.",Vector2(214,190),17)
			for i in Campaign.BUILDINGS.size():
				var b:Dictionary=Campaign.BUILDINGS[i]
				var y:float=211+i*84
				box(Rect2(211,y,858,78),Color("#2f2933"),Color("#9d8769"),10)
				txt(b.name+" • poziom "+str(state.building_levels[i]),Vector2(228,y+29),21,GOLD)
				txt(b.effect,Vector2(228,y+56),16)
				var c:Array=state.cost(i)
				button("upgrade:"+str(i),Rect2(709,y+14,343,54),"%d zł  /  %d dr  /  %d kam"%c,state.gold>=c[0] and state.wood>=c[1] and state.stone>=c[2] and state.building_levels[i]<5 and (i==0 or state.building_levels[i]<=state.building_levels[0]),true)
			button("research",Rect2(211,646,858,43),"Akademia i badania",true,true)
		"research":
			txt("Akademia",Vector2(214,157),31,GOLD)
			button("base",Rect2(842,110,132,44),"Osada")
			txt("Badania zużywają zasoby. Limit wyznacza poziom twierdzy.",Vector2(214,190),17)
			for i in Campaign.RESEARCH.size():
				var b:Dictionary=Campaign.RESEARCH[i]
				var y:float=221+i*136
				box(Rect2(213,y,854,118),Color("#2f2933"),Color("#9d8769"),10)
				txt(b.name+" • "+str(state.research[i])+"/4",Vector2(233,y+34),23,GOLD)
				txt(b.effect,Vector2(233,y+64),16)
				var c:Array=state.research_cost(i)
				button("study:"+str(i),Rect2(734,y+24,315,65),"%d zł / %d dr / %d kam"%c,state.gold>=c[0] and state.wood>=c[1] and state.stone>=c[2] and state.research[i]<4 and state.research[i]<state.building_levels[0],true)
		"map":
			txt("Mapa świata",Vector2(214,157),31,GOLD)
			txt("Pokonaj regionalnego bossa, by otworzyć następną krainę.",Vector2(214,190),17)
			for i in Campaign.REGIONS.size():
				var r:Dictionary=Campaign.REGIONS[i]
				var x:float=212+i*288
				var a:Color=[Color("#497b54"),Color("#6d9bb4"),Color("#b47159")][i]
				var unlocked:bool=i<=state.highest_region()
				box(Rect2(x,217,274,417),Color("#2f2931"),a,14)
				for k in range(5):
					shape(Vector2(x+137,353+k*13),Vector2(115-k*11,47),a.darkened(k*.08))
				for k in 3:
					var q=Vector2(x+65+k*72,325+(k%2)*26)
					poly([q+Vector2(-27,20),q+Vector2(0,-45),q+Vector2(26,20)],a.lightened(.3))
				centered(r.name,Rect2(x+5,412,264,44),19,GOLD)
				centered("Pokonani: "+str(state.defeated.filter(func(n):return Campaign.enemy_region(n)==i).size())+"/4",Rect2(x+7,466,260,32),17)
				centered("Odblokowana" if unlocked else "Zablokowana",Rect2(x+7,500,260,32),17)
				button("travel:"+str(i),Rect2(x+13,558,248,58),"Podróżuj" if unlocked else "Pokonaj bossa",unlocked,true)
		"journal","npc":
			var r:Dictionary=Campaign.REGIONS[state.region]
			txt("Kronika • "+r.name,Vector2(214,157),29,GOLD)
			box(Rect2(213,200,850,122),Color("#302a34"),Color("#a88d62"),10)
			txt("Główna historia",Vector2(232,230),20,GOLD)
			var story=["Elara potrzebuje materiałów na odbudowę domów.","Ślady wilka prowadzą w głąb doliny.","Strażnik Otchłani blokuje drogę na północ.","Król Zimy więzi posłańców z przełęczy.","Nyra odkryła źródło klątwy w popielnych ruinach.","Pradawna klątwa została przełamana."]
			txt(story[state.quest],Vector2(232,266),19)
			txt("Ukończono: "+str(state.quest)+"/5 etapów",Vector2(232,297),17)
			box(Rect2(213,342,850,239),Color("#302a34"),Color("#a88d62"),10)
			npc_art(Vector2(272,467),state.region)
			txt(r.npc+" • "+r.task,Vector2(340,383),23,GOLD)
			txt(r.desc,Vector2(340,417),18)
			txt("Nagroda: "+str(r.reward)+" złota + 1 punkt talentu",Vector2(340,449),17,Color("#c3b6a2"))
			var status:String="Ukończone" if state.sidequests[state.region]==2 else "Odbierz nagrodę" if state.sidequests[state.region]==1 and state.side_ready(state.region) else "W trakcie" if state.sidequests[state.region]==1 else "Dostępne"
			txt(status,Vector2(340,481),18,GOLD)
			var near:bool=state.position.distance_to(Campaign.NPC_POS)<=1.45
			if near:
				button("questnpc",Rect2(340,505,485,55),"Przyjmij zadanie" if state.sidequests[state.region]==0 else "Odbierz nagrodę" if state.side_ready(state.region) else "Wróć po wykonaniu",state.sidequests[state.region]==0 or (state.sidequests[state.region]==1 and state.side_ready(state.region)),true)
			else:
				button("npc",Rect2(340,505,485,55),"Idź do NPC",state.battle<0,true)
			txt("Po przyjęciu wykonaj cele i wróć do postaci po nagrodę.",Vector2(234,643),17)
		"help":
			txt("Jak grać",Vector2(234,167),32,GOLD)
			for j in 7:
				txt(["Dotknij terenu, aby wędrować. Na PC także WASD i strzałki.","Złote znaczniki wskazują złoża; czerwone punkty — wrogów.","Podejdź do zasobu, by go zebrać. Walka rozpoczyna się z bliska.","Modyfikuj formację i talenty w karcie bohatera.","Po wygranej zdobywasz EXP. Zbadaj technologie w osadzie.","Mapa świata odblokowuje krainy. Kronika zawiera zadania NPC.","Wersja 0.4.0-alpha • Dark fantasy"][j],Vector2(234,235+j*47),20)
			button("close",Rect2(234,585,270,62),"Wróć do gry",true,true)
			button("updates",Rect2(516,585,310,62),"Sprawdź aktualizacje",not update_checker.checking)
			if not update_url.is_empty(): button("open_update",Rect2(838,585,225,62),"Otwórz wydanie",true,true)
			txt(update_status,Vector2(234,674),16,GOLD)

func _input(event):
	var p:Vector2
	if event is InputEventScreenTouch:
		if not event.pressed:return
		p=event.position
	elif event is InputEventMouseButton:
		if not event.pressed or event.button_index!=MOUSE_BUTTON_LEFT:return
		p=event.position
	elif event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		modal="" if modal!="" else "help"
		return
	else: return
	for j in range(buttons.size()-1,-1,-1):
		var b:Dictionary=buttons[j]
		if b.rect.has_point(p):
			action(b.id)
			return
	if modal!="" or state.battle>=0 or p.y<90 or p.y>640:return
	if Rect2(22,108,352,107).has_point(p) or Rect2(1100,105,158,158).has_point(p): return
	approaching_npc=false
	target=uniso(p).clamp(Vector2.ONE,Vector2(23,23))

func action(id:String):
	match id:
		"close":
			if modal=="intro":print("EMBER_INTRO_DISMISSED")
			modal=""
			first_open=false
			save_game()
		"help": modal="help"
		"updates":
			update_status="Sprawdzanie…"
			update_url=""
			update_checker.check()
		"open_update":
			if not update_url.is_empty(): OS.shell_open(update_url)
		"party": modal="party"
		"base": modal="base"
		"research": modal="research"
		"map": modal="map"
		"journal": modal="journal"
		"pageprev": roster_page=maxi(0,roster_page-1)
		"pagenext": roster_page=mini(floori((Campaign.HEROES.size()-1)/6.0),roster_page+1)
		"npc":
			if state.position.distance_to(Campaign.NPC_POS)<=1.45:
				modal="npc"
			else:
				modal=""
				approaching_npc=true
				target=Campaign.NPC_POS
		"questnpc":
			var q:int=state.interact_npc()
			if q==1:tell("Zadanie przyjęte!")
			if q==2:tell("Zadanie ukończone: nagroda przyznana.")
			save_game()
		"home":
			state.travel(0)
			approaching_npc=false
			target=state.position
			center_camera()
			save_game()
		_:
			var words=id.split(":")
			if words.size()!=2:return
			var i:int=int(words[1])
			var ok:bool=false
			match words[0]:
				"recruit": ok=state.recruit(i)
				"gear": ok=state.equip(i)
				"upgrade": ok=state.upgrade(i)
				"talent": ok=state.learn(i,0)
				"vital": ok=state.learn(i,1)
				"front": ok=state.front(i)
				"toggle": ok=state.toggle_party(i)
				"study": ok=state.study(i)
				"travel":
					ok=state.travel(i)
					if ok:
						modal=""
						approaching_npc=false
						target=state.position
						center_camera()
				"detail":
					selected_hero=i
					modal="hero"
					return
			if ok: save_game()
			else: tell("Brak zasobów lub osiągnięto limit.")

func center_camera():
	camera=state.position
