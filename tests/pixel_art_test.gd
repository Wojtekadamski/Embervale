extends SceneTree

var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)

func _initialize():
	for name in ["pixel/heroes","pixel/enemies","pixel/objects","dark/heroes","dark/objects","world/landmarks","world/icons","loot/dungeon_enemies","story/marsh"]:
		var tex=load("res://assets/"+name+".png") as Texture2D
		check(tex!=null,name+" loaded")
		if tex==null:continue
		var img:Image=tex.get_image()
		check(img.get_size()==Vector2i(384,288),name+" dimensions")
		for i in range(12):
			var cell:Image=img.get_region(Rect2i(i%4*96,floori(i/4.0)*96,96,96))
			var bounds:Rect2i=cell.get_used_rect()
			check(bounds.size.x>=15 and bounds.size.y>=20,name+" populated "+str(i))
			check(bounds.end.y==96 and bounds.position.x>0 and bounds.end.x<96,name+" bottom center padding "+str(i))
	for pack_name in ["pixel","dark"]:
		var tex=load("res://assets/"+pack_name+"/terrain.png") as Texture2D
		check(tex!=null,pack_name+" terrain loaded")
		if tex!=null:
			var img=tex.get_image()
			check(img.get_size()==Vector2i(240,360),pack_name+" terrain atlas dimensions")
			for i in range(48):
				var cell=img.get_region(Rect2i(i%4*60,floori(i/4.0)*30,60,30))
				check(cell.get_pixel(30,15).a>.99 and cell.get_pixel(0,0).a==0.0,pack_name+" terrain diamond "+str(i))
		var icon=load("res://assets/"+pack_name+"/icon.png") as Texture2D
		check(icon!=null and icon.get_size()==Vector2(192,192),pack_name+" launcher icon")
	for name in ["light","mist","vignette"]:
		var tex=load("res://assets/dark/"+name+".png") as Texture2D
		check(tex!=null,name+" loaded")
		if tex==null:continue
		var img:Image=tex.get_image()
		var center:Color=img.get_pixel(floori(img.get_width()/2.0),floori(img.get_height()/2.0))
		var edge:Color=img.get_pixel(0,0)
		if name=="vignette":check(center.a==0.0 and edge.a>0.25,"vignette dark edges, clear center")
		else:check(center.a>0.1 and edge.a==0.0,name+" transparent edges and visible center")
	var items=load("res://assets/loot/items.png") as Texture2D
	check(items!=null and items.get_size()==Vector2(384,384),"16 loot icons atlas")
	if items!=null:
		var img:Image=items.get_image()
		for i in range(16):
			var cell=img.get_region(Rect2i(i%4*96,floori(i/4.0)*96,96,96))
			var bounds=cell.get_used_rect()
			check(bounds.size.x>=13 and bounds.size.y>=20,"loot icon "+str(i))
			check(bounds.end.y==96 and bounds.position.x>0 and bounds.end.x<96,"loot padding "+str(i))
	var swamp=load("res://assets/story/terrain.png") as Texture2D
	check(swamp!=null and swamp.get_size()==Vector2(240,120),"marsh terrain atlas")
	if swamp!=null:
		var img:Image=swamp.get_image()
		for i in range(16):
			var cell=img.get_region(Rect2i(i%4*60,floori(i/4.0)*30,60,30))
			check(cell.get_pixel(30,15).a>.99 and cell.get_pixel(0,0).a==0.0,"marsh diamond "+str(i))
	var roles=load("res://assets/combat/roles.png") as Texture2D
	check(roles!=null and roles.get_size()==Vector2(384,192),"8 combat role sprites")
	if roles!=null:
		var img:Image=roles.get_image()
		for i in range(8):
			var cell=img.get_region(Rect2i(i%4*96,floori(i/4.0)*96,96,96))
			var bounds:Rect2i=cell.get_used_rect()
			check(bounds.size.x>=30 and bounds.size.y>=45,"role sprite populated "+str(i))
			check(bounds.end.y>=94 and bounds.position.x>0 and bounds.end.x<96,"role sprite bottom anchor and padding "+str(i))
	var title_font=load("res://assets/fonts/Cinzel.ttf") as Font
	check(title_font!=null,"Cinzel heading font loaded")
	if title_font!=null:
		for ch in "ĄĆĘŁŃÓŚŹŻąćęłńóśźż":
			check(title_font.has_char(ch.unicode_at(0)),"Polish font char "+ch)
	print("EMBER_PIXEL_ART: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
