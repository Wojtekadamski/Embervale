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
		target=target.clamp(Vector2(1,1),Vector2(23,23))
		state.position=state.position.move_toward(target,dt*3.1)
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
	var col:Color=GRASS[h%4]
	if x==0 or y==0 or x==24 or y==24:
		col=Color("#347579") if h%2==0 else Color("#3d8585")
	elif (abs(y-4)<=0 and x<=21) or (x==9 and y<19) or (y==17 and x>=9):
		col=Color("#aa9b6b") if h%2==0 else Color("#b2a778")
	elif x>=18 and y>=14:
		col=Color("#596a69") if h%2==0 else Color("#536363")
	shape(p,Vector2(59,30),col)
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
	if k%4==0: draw_circle(p+Vector2(-11,-28),3,Color("#e4b46a"))

func rock(p:Vector2):
	shape(p+Vector2(0,6),Vector2(25,11),Color(0.1,0.19,0.18,0.45))
	poly([p+Vector2(-20,5),p+Vector2(-17,-18),p+Vector2(4,-29),p+Vector2(23,-10),p+Vector2(18,9),p+Vector2(-5,12)],Color("#8b9b93"))
	poly([p+Vector2(4,-29),p+Vector2(23,-10),p+Vector2(18,9),p+Vector2(-5,12),p+Vector2(0,-6)],Color("#556e69"))
	draw_line(p+Vector2(-17,-18),p+Vector2(4,-29),Color("#c8d3b6"),2,true)

func house(p:Vector2,i:int):
	var h:float=50 if i==0 else 31
	var w:float=33 if i==0 else 25
	shape(p,Vector2(w+14,21),Color("#3b5140"))
	poly([p+Vector2(-w,-12),p+Vector2(0,4),p+Vector2(0,-h),p+Vector2(-w,-h-16)],Color("#d4ba91"))
	poly([p+Vector2(0,4),p+Vector2(w,-12),p+Vector2(w,-h-16),p+Vector2(0,-h)],Color("#a99172"))
	var roof=Color("#af624d") if i!=0 else Color("#699b94")
	poly([p+Vector2(-w-7,-h-15),p+Vector2(0,-h-37),p+Vector2(w+7,-h-15),p+Vector2(0,-h+5)],roof)
	poly([p+Vector2(0,-h-37),p+Vector2(w+7,-h-15),p+Vector2(0,-h+5)],roof.darkened(0.29))
	draw_rect(Rect2(p+Vector2(-12,-19),Vector2(10,17)),Color("#514935"))
	if i==0:
		draw_line(p+Vector2(0,-h-36),p+Vector2(0,-h-69),GOLD,3,true)
		poly([p+Vector2(0,-h-68),p+Vector2(27,-h-61),p+Vector2(0,-h-51)],GOLD)
	box(Rect2(p+Vector2(-58,17),Vector2(116,28)),Color("#193c36"),Color("#78936c"),6)
	centered(str(Campaign.BUILDINGS[i].name)+" "+str(state.building_levels[i]),Rect2(p+Vector2(-58,17),Vector2(116,28)),13)

func unit(p:Vector2,i:int,bob:float=0.0,enemy:bool=false):
	var c=Color(Campaign.ENEMIES[i].color if enemy else Campaign.HEROES[i].color)
	var scale_f:float=1.48 if enemy and i==3 else 1.16 if enemy else 1.0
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
	elif i==1:
		draw_arc(Vector2(19,-22),14,-PI/2,PI/2,14,Color("#f1cf85"),4,true)
		draw_line(Vector2(19,-36),Vector2(19,-8),PAPER,1,true)
	else:
		draw_line(Vector2(17,-47),Vector2(17,0),Color("#754c36"),4,true)
		draw_circle(Vector2(17,-48),6,c.lightened(0.25))
	draw_set_transform(Vector2.ZERO)

func _draw():
	buttons=[]
	draw_rect(Rect2(0,0,1280,800),Color("#234448"))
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
	var houses=[Vector2(3,3),Vector2(2,5),Vector2(5,2),Vector2(5,5),Vector2(3,6)]
	for i in houses.size(): objects.append({"p":houses[i],"kind":"house","i":i})
	for i in Campaign.RESOURCES.size():
		if not state.gathered.has(i):
			objects.append({"p":Campaign.point(Campaign.RESOURCES[i].pos),"kind":"resource","i":i})
	for i in Campaign.ENEMIES.size():
		if not state.defeated.has(i): objects.append({"p":Campaign.point(Campaign.ENEMIES[i].pos),"kind":"enemy","i":i})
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
	txt("Wyprawa • Dolina Żaru",Vector2(40,72),15,Color("#b5caba"))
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
	txt("KRONIKA • "+str(state.quest+1 if state.quest<3 else 3)+"/3",Vector2(39,135),15,GOLD)
	var quests=["Zbierz dwa złoża w dolinie.","Pokonaj leśnego wilka.","Zniszcz Strażnika Otchłani.","Dolina odzyskała spokój!"]
	txt(quests[state.quest],Vector2(39,165),19)
	txt("Dotknij ziemi, aby ruszyć.",Vector2(39,193),16,Color("#b8cdbb"))
	var map=Rect2(1100,105,158,158)
	box(map,Color("#213b36e8"),Color("#779a7b"))
	for i in Campaign.RESOURCES.size():
		if not state.gathered.has(i): draw_circle(map.position+Vector2(9,9)+Campaign.point(Campaign.RESOURCES[i].pos)*5.7,3,GOLD)
	for i in Campaign.ENEMIES.size():
		if not state.defeated.has(i): draw_circle(map.position+Vector2(9,9)+Campaign.point(Campaign.ENEMIES[i].pos)*5.7,4,Color("#ea8c7e"))
	draw_circle(map.position+Vector2(9,9)+state.position*5.7,5,Color("#c1f5d5"))
	box(Rect2(20,650,1240,130),Color("#173438f2"),Color("#78977c"),16)
	for j in state.party.size():
		var i:int=state.party[j]
		var x:float=35+j*119
		box(Rect2(x,663,109,102),Color("#284b48"),Color(Campaign.HEROES[i].color),10)
		unit(Vector2(x+25,731),i)
		txt(Campaign.HEROES[i].name,Vector2(x+48,694),15)
		txt(str(state.attack(i))+" ATK",Vector2(x+48,715),13,GOLD)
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
			txt("Drużyna • "+str(state.party.size())+"/6",Vector2(214,157),30,GOLD)
			txt("Rekrutuj bohaterów i wzmacniaj ich wyposażenie.",Vector2(214,190),17)
			for i in Campaign.HEROES.size():
				var h:Dictionary=Campaign.HEROES[i]
				var x:float=213+(i%2)*432
				var y:float=211+floori(i/2.0)*150
				box(Rect2(x,y,420,140),Color("#24494b"),Color(h.color),10)
				unit(Vector2(x+34,y+72),i)
				txt(h.name+" • "+h.role,Vector2(x+64,y+28),20,GOLD)
				txt(h.skill,Vector2(x+64,y+51),14)
				if state.party.has(i):
					txt("HP %d  ·  ATK %d  ·  ekw. +%d"%[state.max_hp(i),state.attack(i),state.gear[i]],Vector2(x+12,y+82),16)
					var c:int=20+int(state.gear[i])*20
					button("gear:"+str(i),Rect2(x+12,y+93,396,36),"Ulepsz: %d złota + 5 kam."%c,state.gold>=c and state.stone>=5 and state.gear[i]<5)
				else:
					var c:int=maxi(15,int(h.cost)-(int(state.building_levels[4])-1)*10)
					txt("HP %d  ·  ATK %d"%[state.max_hp(i),state.attack(i)],Vector2(x+12,y+82),16)
					button("recruit:"+str(i),Rect2(x+12,y+93,396,36),"Rekrutuj • %d złota"%c,state.gold>=c,true)
		"base":
			txt("Osada • budowa i produkcja",Vector2(214,157),30,GOLD)
			txt("Co 20 s otrzymujesz zasoby. Twierdza umożliwia wyższe poziomy.",Vector2(214,190),17)
			for i in Campaign.BUILDINGS.size():
				var b:Dictionary=Campaign.BUILDINGS[i]
				var y:float=211+i*91
				box(Rect2(211,y,858,83),Color("#25494a"),Color("#78977c"),10)
				txt(b.name+" • poziom "+str(state.building_levels[i]),Vector2(228,y+29),21,GOLD)
				txt(b.effect,Vector2(228,y+56),16)
				var c:Array=state.cost(i)
				button("upgrade:"+str(i),Rect2(709,y+14,343,54),"%d zł  /  %d dr  /  %d kam"%c,state.gold>=c[0] and state.wood>=c[1] and state.stone>=c[2] and state.building_levels[i]<5 and (i==0 or state.building_levels[i]<=state.building_levels[0]),true)
		"help":
			txt("Jak grać",Vector2(234,167),32,GOLD)
			for j in 7:
				txt(["Dotknij terenu, aby wędrować. Na PC także WASD i strzałki.","Złote znaczniki wskazują złoża; czerwone punkty — wrogów.","Podejdź do zasobu, by go zebrać. Walka rozpoczyna się z bliska.","Strażnik stoi z przodu, łucznik zadaje obrażenia, Mira leczy.","Po zwycięstwie dostajesz EXP i złoto. Osada produkuje surowce.","Powrót przenosi drużynę do osady. Postępy zapisują się automatycznie.","Wersja 0.1.0-alpha • prototyp offline"][j],Vector2(234,235+j*47),20)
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
	for b in buttons:
		if b.rect.has_point(p):
			action(b.id)
			return
	if modal!="" or state.battle>=0 or p.y<90 or p.y>640:return
	if Rect2(22,108,352,107).has_point(p) or Rect2(1100,105,158,158).has_point(p): return
	target=uniso(p).clamp(Vector2.ONE,Vector2(23,23))

func action(id:String):
	match id:
		"close":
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
		"home":
			state.position=Vector2(4,4)
			target=state.position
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
			if ok: save_game()
			else: tell("Brak zasobów lub osiągnięto limit.")
