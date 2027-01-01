extends Node2D
const Campaign=preload("res://scripts/campaign.gd")
const SAVE="user://embervale-v1.json"
const INK=Color("#142d30")
const GOLD=Color("#eac477")
const PAPER=Color("#e8f0d7")
const GRASS=[Color("#486c48"),Color("#557b50"),Color("#587e55"),Color("#4e7450")]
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

func _ready():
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
		state.position=state.position.move_toward(target,dt*3.1)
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
	s.bg_color=c
	s.border_color=edge
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	draw_style_box(s,r)

func txt(s:String,p:Vector2,size:int=20,c:Color=PAPER):
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func centered(s:String,r:Rect2,size:int=20,c:Color=PAPER):
	var w:float=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	txt(s,Vector2(r.position.x+(r.size.x-w)/2,r.position.y+(r.size.y+size*0.7)/2),size,c)

func button(id:String,r:Rect2,label:String,active:bool=true,accent:bool=false):
	box(r,Color("#32695e") if accent else Color("#1b3d3f") if active else Color("#243339"),GOLD if accent else Color("#72927b") if active else Color("#4b5553"),11)
	centered(label,r,19,Color("#fff0bb") if active else Color("#a1a8a0"))
	if active: buttons.append({"id":id,"rect":r})

func hpbar(p:Vector2,w:float,value:float,c:Color=Color("#8fd186")):
	draw_rect(Rect2(p,Vector2(w,7)),Color("#233334"))
	draw_rect(Rect2(p,Vector2(w*clampf(value,0,1),7)),c)

func grass_cell(x:int,y:int):
	var p=iso(Vector2(x,y))
	if p.x<-65 or p.x>1345 or p.y<-90 or p.y>890: return
	var h:int=posmod(x*7919+y*6323+x*y*113,29)
	var palette:Array=[GRASS,[Color("#77979d"),Color("#95b2b5"),Color("#859ea4"),Color("#b2c7c2")],[Color("#775454"),Color("#695052"),Color("#845d50"),Color("#936b55")]][state.region]
	var col:Color=palette[h%4]
	if x==0 or y==0 or x==24 or y==24:
		col=[Color("#347579"),Color("#b1d6e0"),Color("#bf673e")][state.region] if h%2==0 else [Color("#3d8585"),Color("#8dbbcf"),Color("#e28a50")][state.region]
	elif (abs(y-4)<=0 and x<=21) or (x==9 and y<19) or (y==17 and x>=9):
		col=[Color("#aa9b6b"),Color("#a3a99d"),Color("#a18968")][state.region] if h%2==0 else [Color("#b2a778"),Color("#b9bfba"),Color("#b39573")][state.region]
	elif x>=18 and y>=14:
		col=[Color("#596a69"),Color("#788894"),Color("#615159")][state.region] if h%2==0 else [Color("#536363"),Color("#6a828e"),Color("#68515a")][state.region]
	shape(p,Vector2(59,30),col)
	# Subtle tile bevels and region-specific surface detail.
	if h%2==0: draw_line(p+Vector2(-58,0),p+Vector2(0,-29),col.lightened(0.10),1,true)
	if state.region==2 and h%6==0:
		draw_line(p+Vector2(-20,-2),p+Vector2(-3,4),Color("#c68d64"),2,true)
		draw_line(p+Vector2(-3,4),p+Vector2(14,-4),Color("#c68d64"),2,true)
	if h%3==0:
		for j in 3:
			var o=Vector2((j-1)*11,((h+j*3)%11)-7)
			draw_line(p+o,p+o+Vector2(-2,-6),col.lightened(0.25),2,true)
	if h%11==0 and x>1 and y>1:
		draw_circle(p+Vector2(-8,3),2.3,Color("#e8c580"))
		draw_circle(p+Vector2(8,-4),2.0,Color("#f0d5aa"))

func tree(p:Vector2,k:int=0):
	draw_set_transform(p+Vector2(0,2),0,Vector2(1,0.42))
	draw_circle(Vector2.ZERO,24,Color(0.08,0.16,0.12,0.32))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(p+Vector2(-5,-28),Vector2(10,28)),Color("#75513b"))
	for j in 3:
		var y=-20-j*16
		var w=28-j*5
		poly([p+Vector2(-w,y+9),p+Vector2(0,y-26),p+Vector2(w,y+9),p+Vector2(3,y+15)],Color("#274b42") if j==0 else Color("#347455") if j==1 else Color("#579661"))
		poly([p+Vector2(0,y-26),p+Vector2(w,y+9),p+Vector2(3,y+15)],Color("#285848"))
	if state.region==1:
		for j in 3:
			var y=-20-j*16
			var w=28-j*5
			poly([p+Vector2(-w+4,y+1),p+Vector2(0,y-26),p+Vector2(w-5,y+1),p+Vector2(0,y-5)],Color("#dce8df"))
	elif state.region==2:
		draw_line(p+Vector2(0,-5),p+Vector2(0,-66),Color("#704343"),9,true)
		draw_line(p+Vector2(-18,-31),p+Vector2(0,-43),Color("#d99465"),4,true)
		draw_line(p+Vector2(0,-39),p+Vector2(21,-54),Color("#d99465"),4,true)
	else:
		draw_circle(p+Vector2(-11,-28),3,Color("#e4b46a"))
		draw_circle(p+Vector2(9,-43),2,Color("#edc88c"))

func rock(p:Vector2):
	shape(p+Vector2(0,6),Vector2(25,11),Color(0.1,0.19,0.18,0.45))
	poly([p+Vector2(-20,5),p+Vector2(-17,-18),p+Vector2(4,-29),p+Vector2(23,-10),p+Vector2(18,9),p+Vector2(-5,12)],Color("#8b9b93"))
	poly([p+Vector2(4,-29),p+Vector2(23,-10),p+Vector2(18,9),p+Vector2(-5,12),p+Vector2(0,-6)],Color("#556e69"))
	draw_line(p+Vector2(-17,-18),p+Vector2(4,-29),Color("#c8d3b6"),2,true)
	if state.region!=0:
		var gem:Color=Color("#afecff") if state.region==1 else Color("#f0ad76")
		poly([p+Vector2(-7,-8),p+Vector2(-10,-31),p+Vector2(0,-43),p+Vector2(12,-27),p+Vector2(8,-5)],gem)
		poly([p+Vector2(0,-43),p+Vector2(12,-27),p+Vector2(8,-5),p+Vector2(2,-23)],gem.darkened(0.34))

func house(p:Vector2,i:int):
	var h:float=(57 if i==0 else 36)+float(state.building_levels[i]-1)*4
	var w:float=39 if i==0 else 29
	shape(p,Vector2(w+14,21),Color("#3b5140"))
	poly([p+Vector2(-w,-12),p+Vector2(0,4),p+Vector2(0,-h),p+Vector2(-w,-h-16)],Color("#d4ba91"))
	poly([p+Vector2(0,4),p+Vector2(w,-12),p+Vector2(w,-h-16),p+Vector2(0,-h)],Color("#a99172"))
	var roof=Color("#af624d") if i!=0 else Color("#699b94")
	poly([p+Vector2(-w-7,-h-15),p+Vector2(0,-h-37),p+Vector2(w+7,-h-15),p+Vector2(0,-h+5)],roof)
	poly([p+Vector2(0,-h-37),p+Vector2(w+7,-h-15),p+Vector2(0,-h+5)],roof.darkened(0.29))
	# Stone foundation, timber frame, warm windows, tiled roof and chimney.
	draw_line(p+Vector2(-w,-12),p+Vector2(0,4),Color("#72694f"),4,true)
	draw_line(p+Vector2(0,4),p+Vector2(w,-12),Color("#64563e"),4,true)
	draw_line(p+Vector2(-w,-h-12),p+Vector2(-w,-12),Color("#7e5d43"),3,true)
	draw_line(p+Vector2(0,-h),p+Vector2(0,4),Color("#715840"),3,true)
	draw_line(p+Vector2(w,-h-12),p+Vector2(w,-12),Color("#725a43"),3,true)
	for j in 3:
		draw_line(p+Vector2(-w-2+j*9,-h-17-j*5),p+Vector2(j*9,-h+1-j*5),roof.darkened(.22),1,true)
	draw_rect(Rect2(p+Vector2(-15,-21),Vector2(13,20)),Color("#514935"))
	draw_rect(Rect2(p+Vector2(-27,-h-1),Vector2(10,13)),Color("#614b35"))
	draw_rect(Rect2(p+Vector2(-25,-h+1),Vector2(6,9)),GOLD)
	draw_rect(Rect2(p+Vector2(12,-h+3),Vector2(11,12)),Color("#63503d"))
	draw_rect(Rect2(p+Vector2(14,-h+5),Vector2(7,8)),Color("#f4d28d"))
	if i!=0:
		draw_rect(Rect2(p+Vector2(15,-h-39),Vector2(9,24)),Color("#7d7166"))
		draw_rect(Rect2(p+Vector2(13,-h-41),Vector2(13,4)),Color("#b3a08d"))
	if i==0:
		draw_line(p+Vector2(0,-h-36),p+Vector2(0,-h-69),GOLD,3,true)
		poly([p+Vector2(0,-h-68),p+Vector2(27,-h-61),p+Vector2(0,-h-51)],GOLD)
	box(Rect2(p+Vector2(-58,17),Vector2(116,28)),Color("#193c36"),Color("#78936c"),6)
	centered(str(Campaign.BUILDINGS[i].name)+" "+str(state.building_levels[i]),Rect2(p+Vector2(-58,17),Vector2(116,28)),13)

func unit(p:Vector2,i:int,bob:float=0.0,enemy:bool=false,multiplier:float=1.0):
	var c=Color(Campaign.ENEMIES[i].color if enemy else Campaign.HEROES[i].color)
	var scale_f:float=(1.65 if enemy and i%4==3 else 1.16 if enemy else 1.0)*multiplier
	var q=p+Vector2(0,bob)
	draw_set_transform(p,0,Vector2(scale_f,0.40*scale_f))
	draw_circle(Vector2.ZERO,19,Color(0.06,0.12,0.10,0.5))
	draw_set_transform(q,0,Vector2.ONE*scale_f)
	# boots, cloak, torso, face and silhouette
	draw_line(Vector2(-7,-8),Vector2(-8,1),Color("#233b3e"),7,true)
	draw_line(Vector2(7,-8),Vector2(8,1),Color("#233b3e"),7,true)
	poly([Vector2(-16,-28),Vector2(15,-28),Vector2(20,-3),Vector2(0,-7),Vector2(-18,-1)],c.darkened(0.4))
	draw_circle(Vector2(0,-21),15,Color("#1a3134"))
	draw_circle(Vector2(0,-22),13,c)
	draw_arc(Vector2(0,-22),11,PI,TAU,14,c.lightened(.22),3,true)
	draw_line(Vector2(-11,-16),Vector2(11,-16),Color("#47382d"),3,true)
	draw_rect(Rect2(-3,-19,6,6),Color("#e3be7b"))
	draw_arc(Vector2(0,-22),13,0,PI,12,INK,2,true)
	draw_circle(Vector2(0,-43),13,Color("#283b3c"))
	draw_circle(Vector2(0,-43),10,Color("#e7ba8a") if not enemy else c)
	draw_arc(Vector2(0,-45),11,PI,TAU,16,c.darkened(0.4),5,true)
	draw_circle(Vector2(-4,-43),1.6,INK)
	draw_circle(Vector2(4,-43),1.6,INK)
	if enemy:
		poly([Vector2(-10,-48),Vector2(-17,-66),Vector2(-2,-55)],c.lightened(0.3))
		poly([Vector2(10,-48),Vector2(17,-66),Vector2(2,-55)],c.lightened(0.3))
	elif i==0 or i==5:
		shape(Vector2(-19,-20),Vector2(11,14),Color("#dfc17a"))
		shape(Vector2(-19,-20),Vector2(6,9),c)
		draw_line(Vector2(17,-31),Vector2(17,-7),Color("#ecdfbc"),4,true)
	elif i==4:
		draw_line(Vector2(18,-45),Vector2(18,-5),Color("#a97c4f"),5,true)
		poly([Vector2(18,-45),Vector2(32,-48),Vector2(34,-37),Vector2(21,-33)],Color("#dce0d6"))
	elif i==7:
		poly([Vector2(13,-22),Vector2(23,-42),Vector2(28,-29)],Color("#dce1dc"))
		poly([Vector2(-13,-22),Vector2(-24,-40),Vector2(-29,-26)],Color("#dce1dc"))
	elif i==8:
		draw_circle(Vector2(19,-26),10,Color("#e9b65b"))
		draw_rect(Rect2(15,-39,8,7),Color("#dce1b2"))
	elif i==9:
		draw_circle(Vector2(18,-20),12,Color("#ac7545"))
		draw_line(Vector2(23,-21),Vector2(30,-39),Color("#ddbb79"),5,true)
	elif i==1:
		draw_arc(Vector2(19,-22),14,-PI/2,PI/2,14,Color("#f1cf85"),4,true)
		draw_line(Vector2(19,-36),Vector2(19,-8),PAPER,1,true)
	else:
		draw_line(Vector2(17,-47),Vector2(17,0),Color("#754c36"),4,true)
		draw_circle(Vector2(17,-48),6,c.lightened(0.25))
	draw_set_transform(Vector2.ZERO)

func _draw():
	buttons=[]
	draw_rect(Rect2(0,0,1280,800),[Color("#234448"),Color("#405b70"),Color("#4f3a43")][state.region])
	for d in range(49):
		for x in range(N):
			var y=d-x
			if y>=0 and y<N: grass_cell(x,y)
	var objects:Array=[]
	for x in range(2,24):
		for y in range(2,24):
			var key:int=posmod(x*53+y*67+x*y*19,31)
			if key==0 and (x>6 or y>6) and x!=9 and y!=4 and y!=17:
				objects.append({"p":Vector2(x,y),"kind":"tree","i":key})
			elif key==8 and x>=18:
				objects.append({"p":Vector2(x,y),"kind":"rock","i":key})
	var houses=[Vector2(3,2),Vector2(2,6),Vector2(6,2),Vector2(6,5),Vector2(3,8)]
	if state.region==0:
		for i in houses.size(): objects.append({"p":houses[i],"kind":"house","i":i})
	else:
		objects.append({"p":Vector2(3,2),"kind":"camp","i":0})
	objects.append({"p":Campaign.NPC_POS,"kind":"npc","i":state.region})
	for i in Campaign.RESOURCES.size():
		if Campaign.resource_region(i)==state.region and not state.gathered.has(i):
			objects.append({"p":Campaign.point(Campaign.RESOURCES[i].pos),"kind":"resource","i":i})
	for i in Campaign.ENEMIES.size():
		if Campaign.enemy_region(i)==state.region and not state.defeated.has(i): objects.append({"p":Campaign.point(Campaign.ENEMIES[i].pos),"kind":"enemy","i":i})
	var offsets=[Vector2(0,0),Vector2(-0.45,0.38),Vector2(0.25,0.77),Vector2(-0.65,0.98),Vector2(0.60,0.96),Vector2(-0.18,1.35)]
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
			"rock": rock(p)
			"house": house(p,i)
			"camp":
				shape(p,Vector2(45,24),Color("#433e37"))
				poly([p+Vector2(-36,4),p+Vector2(0,-55),p+Vector2(29,3),p+Vector2(0,-8)],Color("#d5a96e"))
				poly([p+Vector2(0,-55),p+Vector2(29,3),p+Vector2(43,-17),p+Vector2(16,-66)],Color("#9a694e"))
				poly([p+Vector2(-12,0),p+Vector2(0,-22),p+Vector2(11,0)],INK)
			"npc":
				unit(p,9,0.0,false,1.08)
				var mark=Rect2(p+Vector2(-80,-105),Vector2(160,28))
				box(mark,Color("#6a5434"),GOLD,6)
				centered(Campaign.REGIONS[state.region].npc,mark,13,GOLD)
				draw_circle(p+Vector2(0,-67+sin(clock*3)*3),10,GOLD)
				centered("!" if state.sidequests[state.region]<2 else "✓",Rect2(p+Vector2(-10,-77+sin(clock*3)*3),Vector2(20,20)),16,INK)
				if state.battle<0:buttons.append({"id":"npc","rect":Rect2(p+Vector2(-55,-108),Vector2(110,112))})
			"resource":
				var r:Dictionary=Campaign.RESOURCES[i]
				if r.type=="wood": tree(p)
				elif r.type=="stone": rock(p)
				else:
					box(Rect2(p+Vector2(-18,-20),Vector2(36,24)),Color("#80533a"),GOLD,4)
					draw_rect(Rect2(p+Vector2(-4,-17),Vector2(8,18)),GOLD)
				draw_circle(p+Vector2(0,-87+sin(clock*3)*3),10,GOLD)
				centered("+",Rect2(p+Vector2(-10,-97+sin(clock*3)*3),Vector2(20,20)),16,INK)
			"hero":
				unit(p,i,sin(clock*8+i)*1.7)
				hpbar(p+Vector2(-19,-63),38,float(state.hp[i])/state.max_hp(i))
			"enemy":
				unit(p,i,sin(clock*4+i)*2,true)
				var e:Dictionary=Campaign.ENEMIES[i]
				hpbar(p+Vector2(-30,-98),60,float(state.enemy_hp)/e.hp if state.battle==i else 1,Color("#e57c73"))
				var r=Rect2(p+Vector2(-88,-126),Vector2(176,23))
				box(r,Color("#402e35"),Color("#b98073"),5)
				centered(e.name,r,13)
	draw_hud()
	if modal!="": draw_modal()

func draw_hud():
	box(Rect2(20,16,1240,76),Color("#173438ef"),Color("#78977c"),15)
	txt("EMBER",Vector2(40,47),25,GOLD)
	txt("VALE",Vector2(132,47),25)
	txt(Campaign.REGIONS[state.region].name,Vector2(40,72),15,Color("#b5caba"))
	for k in 3:
		var item=[["ZŁOTO",state.gold,GOLD],["DREWNO",state.wood,Color("#acdda7")],["KAMIEŃ",state.stone,Color("#c6d4db")]][k]
		var x:float=335+k*170
		draw_circle(Vector2(x,46),13,item[2])
		txt(str(item[1]),Vector2(x+24,53),23)
		txt(item[0],Vector2(x-8,74),12,Color("#b3c9b9"))
	txt("POZIOM "+str(state.level),Vector2(890,46),22,GOLD)
	hpbar(Vector2(889,62),154,float(state.xp)/(state.level*45),GOLD)
	button("help",Rect2(1096,28,143,50),"Pomoc")
	box(Rect2(22,108,352,107),Color("#173438df"),Color("#78977c"),12)
	txt("KRONIKA • "+str(state.quest+1 if state.quest<5 else 5)+"/5",Vector2(39,135),15,GOLD)
	var quests=["Zbierz dwa złoża w dolinie.","Pokonaj leśnego wilka.","Zniszcz Strażnika Otchłani.","Pokonaj Króla Zimy.","Pokonaj Władcę Popiołu.","Królestwo odzyskało spokój!"]
	txt(quests[state.quest],Vector2(39,165),19)
	txt("Dotknij kroniki: zadania NPC",Vector2(39,193),16,Color("#b8cdbb"))
	if state.battle<0:buttons.append({"id":"journal","rect":Rect2(22,108,352,107)})
	var map=Rect2(1100,105,158,158)
	box(map,Color("#213b36e8"),Color("#779a7b"))
	for i in Campaign.RESOURCES.size():
		if Campaign.resource_region(i)==state.region and not state.gathered.has(i): draw_circle(map.position+Vector2(9,9)+Campaign.point(Campaign.RESOURCES[i].pos)*5.7,3,GOLD)
	for i in Campaign.ENEMIES.size():
		if Campaign.enemy_region(i)==state.region and not state.defeated.has(i): draw_circle(map.position+Vector2(9,9)+Campaign.point(Campaign.ENEMIES[i].pos)*5.7,4,Color("#ea8c7e"))
	draw_circle(map.position+Vector2(9,9)+Campaign.NPC_POS*5.7,4,Color("#f2e79a"))
	draw_circle(map.position+Vector2(9,9)+state.position*5.7,5,Color("#c1f5d5"))
	button("map",Rect2(1100,272,158,43),"Mapa świata",state.battle<0,true)
	box(Rect2(20,650,1240,130),Color("#173438f2"),Color("#78977c"),16)
	for j in state.party.size():
		var i:int=state.party[j]
		var x:float=35+j*119
		box(Rect2(x,663,109,102),Color("#284b48"),Color(Campaign.HEROES[i].color),10)
		unit(Vector2(x+20,731),i,0,false,0.72)
		txt(Campaign.HEROES[i].name,Vector2(x+42,694),15)
		txt(str(state.attack(i))+" ATK",Vector2(x+42,715),13,GOLD)
		if j==0:txt("FRONT",Vector2(x+42,735),10,Color("#d7b57a"))
		hpbar(Vector2(x+9,747),90,float(state.hp[i])/state.max_hp(i))
	button("party",Rect2(764,666,150,97),"Drużyna",state.battle<0,true)
	button("base",Rect2(926,666,150,97),"Osada",state.battle<0)
	button("home",Rect2(1088,666,155,97),"Powrót",state.battle<0)
	if toast_time>0:
		var r=Rect2(395,107,680,43)
		box(r,Color("#193936f2"),GOLD)
		centered(toast,r,19,GOLD)
	if state.battle>=0:
		box(Rect2(422,547,436,86),Color("#422f39f4"),Color("#dc9c7d"))
		centered(Campaign.ENEMIES[state.battle].name,Rect2(430,552,420,32),22,GOLD)
		centered(state.result,Rect2(430,587,420,32),16)
		if flash>0:
			draw_circle(iso(Campaign.point(Campaign.ENEMIES[state.battle].pos))+Vector2(0,-35),28*(1-flash/0.3),Color(1,0.7,0.35,flash*2))

func draw_modal():
	buttons=[]
	draw_rect(Rect2(0,0,1280,800),Color(0.025,0.06,0.08,0.77))
	box(Rect2(180,95,920,610),Color("#17383d"),Color("#bbac76"),20)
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
				box(Rect2(x,y,420,140),Color("#24494b"),Color(h.color),10)
				unit(Vector2(x+33,y+73),i,0,false,0.83)
				txt(h.name+" • "+h.role,Vector2(x+64,y+28),20,GOLD)
				txt("HP %d   ATK %d   Ekw. +%d"%[state.max_hp(i),state.attack(i),state.gear[i]],Vector2(x+64,y+51),14)
				if state.owned.has(i):
					var label:String="FRONT" if state.party[0]==i else "W DRUŻYNIE" if state.party.has(i) else "REZERWA"
					txt(label+" • "+h.talent+" "+str(state.talents[i]),Vector2(x+12,y+82),15,Color("#a9dec1"))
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
			box(Rect2(213,200,234,420),Color("#28504f"),Color(h.color),12)
			unit(Vector2(330,430),i,0,false,2.4)
			centered(h.role,Rect2(220,450,220,36),21,GOLD)
			centered("HP "+str(state.max_hp(i))+"  ATK "+str(state.attack(i)),Rect2(220,490,220,34),19)
			centered("Ekwipunek +"+str(state.gear[i]),Rect2(220,530,220,34),17)
			txt(h.skill,Vector2(478,210),18)
			txt("Punkty talentów: "+str(state.points),Vector2(478,245),22,GOLD)
			box(Rect2(477,262,591,103),Color("#25494a"),Color("#78977c"),10)
			txt(h.talent+"  "+str(state.talents[i])+"/3",Vector2(493,291),22,GOLD)
			txt(h.passive,Vector2(493,320),17)
			button("talent:"+str(i),Rect2(869,276,184,70),"Rozwiń • 1 pkt",state.points>0 and state.talents[i]<3,true)
			box(Rect2(477,377,591,103),Color("#25494a"),Color("#78977c"),10)
			txt("Witalność  "+str(state.vitality[i])+"/3",Vector2(493,406),22,GOLD)
			txt("+14 maks. HP / poziom • wymaga talentu",Vector2(493,436),15)
			button("vital:"+str(i),Rect2(869,391,184,70),"Rozwiń • 1 pkt",state.points>0 and state.talents[i]>0 and state.vitality[i]<3,true)
			var c:int=20+int(state.gear[i])*20
			button("gear:"+str(i),Rect2(477,494,591,52),"Ulepsz ekwipunek: %d złota + 5 kamienia"%c,state.gold>=c and state.stone>=5 and state.gear[i]<5,true)
			button("front:"+str(i),Rect2(477,558,284,58),"Ustaw na froncie",state.party.has(i) and state.party[0]!=i)
			button("toggle:"+str(i),Rect2(773,558,295,58),"Do rezerwy" if state.party.has(i) else "Do drużyny",state.party.size()>1 if state.party.has(i) else state.party.size()<6)
			txt("Front przyjmuje większość ataków. Rezerwa nie walczy.",Vector2(477,654),16,Color("#b5caba"))
		"base":
			txt("Osada • budowa i produkcja",Vector2(214,157),30,GOLD)
			txt("Co 20 s otrzymujesz zasoby. Twierdza umożliwia wyższe poziomy.",Vector2(214,190),17)
			for i in Campaign.BUILDINGS.size():
				var b:Dictionary=Campaign.BUILDINGS[i]
				var y:float=211+i*84
				box(Rect2(211,y,858,78),Color("#25494a"),Color("#78977c"),10)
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
				box(Rect2(213,y,854,118),Color("#25494a"),Color("#78977c"),10)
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
				box(Rect2(x,217,274,417),Color("#25484a"),a,14)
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
			box(Rect2(213,200,850,122),Color("#294d4a"),Color("#b5a66f"),10)
			txt("Główna historia",Vector2(232,230),20,GOLD)
			var story=["Elara potrzebuje materiałów na odbudowę domów.","Ślady wilka prowadzą w głąb doliny.","Strażnik Otchłani blokuje drogę na północ.","Król Zimy więzi posłańców z przełęczy.","Nyra odkryła źródło klątwy w popielnych ruinach.","Pradawna klątwa została przełamana."]
			txt(story[state.quest],Vector2(232,266),19)
			txt("Ukończono: "+str(state.quest)+"/5 etapów",Vector2(232,297),17)
			box(Rect2(213,342,850,239),Color("#294d4a"),Color("#b5a66f"),10)
			unit(Vector2(272,467),9,0,false,1.3)
			txt(r.npc+" • "+r.task,Vector2(340,383),23,GOLD)
			txt(r.desc,Vector2(340,417),18)
			txt("Nagroda: "+str(r.reward)+" złota + 1 punkt talentu",Vector2(340,449),17,Color("#b5caba"))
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
				txt(["Dotknij terenu, aby wędrować. Na PC także WASD i strzałki.","Złote znaczniki wskazują złoża; czerwone punkty — wrogów.","Podejdź do zasobu, by go zebrać. Walka rozpoczyna się z bliska.","Modyfikuj formację i talenty w karcie bohatera.","Po wygranej zdobywasz EXP. Zbadaj technologie w osadzie.","Mapa świata odblokowuje krainy. Kronika zawiera zadania NPC.","Wersja 0.2.0-alpha • kampania offline"][j],Vector2(234,235+j*47),20)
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
