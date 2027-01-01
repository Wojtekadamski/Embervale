extends RefCounted
## Device-wide presentation preferences, intentionally independent of campaign slots.
const FILE="embervale-display.cfg"
const DEFAULTS={"fps":60,"reduced_motion":false,"high_contrast":false,"large_labels":false}
var values:Dictionary=DEFAULTS.duplicate()
var directory:String
func _init(path:String="user://"):
	directory=path
	load_settings()
func load_settings():
	values=DEFAULTS.duplicate()
	var path:String=directory.path_join(FILE)
	if not FileAccess.file_exists(path):return
	var f=FileAccess.open(path,FileAccess.READ)
	if f==null or f.get_length()>2048 or f.get_length()<2:return
	var json=JSON.new()
	var result:int=json.parse(f.get_as_text())
	var data=json.data if result==OK else null
	f.close()
	if not data is Dictionary:return
	if typeof(data.get("fps")) in [TYPE_INT,TYPE_FLOAT] and float(data.fps) in [30.0,60.0]:values.fps=int(data.fps)
	for key in ["reduced_motion","high_contrast","large_labels"]:
		if typeof(data.get(key))==TYPE_BOOL:values[key]=data[key]
func save_settings()->bool:
	var path:String=directory.path_join(FILE)
	var tmp:String=path+".tmp"
	var f=FileAccess.open(tmp,FileAccess.WRITE)
	if f==null:return false
	f.store_string(JSON.stringify(values))
	f.flush()
	var ok:bool=f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(tmp,path)==OK
func set_value(key:String,value)->bool:
	if not DEFAULTS.has(key):return false
	if key=="fps":
		if typeof(value)!=TYPE_INT or value not in [30,60]:return false
	elif typeof(value)!=TYPE_BOOL:return false
	var old=values[key]
	values[key]=value
	if not save_settings():values[key]=old;return false
	return true
func apply():
	Engine.max_fps=int(values.fps)
func text_color(c:Color)->Color:
	if not values.high_contrast:return c
	return Color(c.lerp(Color.WHITE,.54),c.a)
func label_size(size:int)->int:
	return roundi(size*1.17) if values.large_labels else size
