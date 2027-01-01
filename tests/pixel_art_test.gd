extends SceneTree

var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)

func _initialize():
	for name in ["heroes","enemies","objects"]:
		var tex=load("res://assets/pixel/"+name+".png") as Texture2D
		check(tex!=null,name+" loaded")
		if tex==null:continue
		var img:Image=tex.get_image()
		check(img.get_size()==Vector2i(384,288),name+" dimensions")
		for i in range(12):
			var cell:Image=img.get_region(Rect2i(i%4*96,floori(i/4.0)*96,96,96))
			var bounds:Rect2i=cell.get_used_rect()
			check(bounds.size.x>=15 and bounds.size.y>=20,name+" populated "+str(i))
			check(bounds.end.y==96 and bounds.position.x>0 and bounds.end.x<96,name+" bottom center padding "+str(i))
	var tex=load("res://assets/pixel/terrain.png") as Texture2D
	check(tex!=null,"terrain loaded")
	if tex!=null:
		var img=tex.get_image()
		check(img.get_size()==Vector2i(240,360),"terrain atlas dimensions")
		for i in range(48):
			var cell=img.get_region(Rect2i(i%4*60,floori(i/4.0)*30,60,30))
			check(cell.get_pixel(30,15).a>.99 and cell.get_pixel(0,0).a==0.0,"terrain diamond "+str(i))
	var icon=load("res://assets/pixel/icon.png") as Texture2D
	check(icon!=null and icon.get_size()==Vector2(192,192),"launcher icon")
	print("EMBER_PIXEL_ART: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
