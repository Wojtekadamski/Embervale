extends RefCounted
const C=preload("res://scripts/campaign.gd")
const LIMIT=256*1024

static func export_save(path:String,state)->bool:
	if path.is_empty() or state.battle>=0:return false
	var payload:String=JSON.stringify(state.snapshot())
	var file=FileAccess.open(path,FileAccess.WRITE)
	if file==null:return false
	file.store_string(payload)
	var ok:bool=file.get_error()==OK
	file.close()
	return ok

static func import_save(path:String):
	var file=FileAccess.open(path,FileAccess.READ)
	if file==null:return null
	if file.get_length()<=0 or file.get_length()>LIMIT:
		file.close()
		return null
	var bytes:PackedByteArray=file.get_buffer(LIMIT+1)
	file.close()
	if bytes.size()>LIMIT:return null
	var parsed=JSON.parse_string(bytes.get_string_from_utf8())
	if not parsed is Dictionary:return null
	var candidate=C.new()
	if not candidate.restore(parsed):return null
	return candidate
