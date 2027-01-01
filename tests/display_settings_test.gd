extends SceneTree
const P=preload("res://scripts/display_settings.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:failures+=1;printerr("FAIL: "+msg)
func _initialize():
	var dir:String="user://display-test-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(dir)
	var p=P.new(dir)
	check(p.values==P.DEFAULTS,"new defaults")
	check(not p.set_value("fps",120) and not p.set_value("high_contrast","yes") and not p.set_value("unknown",true),"reject invalid options")
	check(p.set_value("fps",30),"save fps")
	check(p.set_value("large_labels",true),"save large")
	check(p.set_value("reduced_motion",true),"save effects")
	check(p.set_value("high_contrast",true),"save contrast")
	var loaded=P.new(dir)
	check(loaded.values==p.values,"independent preference persistence")
	check(loaded.label_size(20)==23,"label growth")
	check(loaded.text_color(Color("#888888")).r>Color("#888888").r,"contrast lightens")
	loaded.apply()
	check(Engine.max_fps==30,"frame cap")
	Engine.max_fps=60
	var path:String=dir.path_join(P.FILE)
	var f=FileAccess.open(path,FileAccess.WRITE);f.store_string('{"fps":999,"large_labels":"x","reduced_motion":true}');f.close()
	var repaired=P.new(dir)
	check(repaired.values.fps==60 and not repaired.values.large_labels and repaired.values.reduced_motion,"invalid fields safely default")
	f=FileAccess.open(path,FileAccess.WRITE);f.store_string("malformed");f.close()
	# malformed preferences should not crash boot; JSON parse_string may log a
	# diagnostic from Godot, so use a valid non-dictionary instead for this check.
	var safe=P.new(dir)
	check(safe.values==P.DEFAULTS,"corrupt file safely defaults")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(dir)
	print("EMBER_DISPLAY: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
