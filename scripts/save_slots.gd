extends RefCounted
## Local campaign slots. Slot 0 intentionally keeps the historical save filename.
## Save payloads remain plain Campaign snapshots, compatible with backup import/export.
const C=preload("res://scripts/campaign.gd")
const NG=preload("res://scripts/newgame_plus.gd")
const LIMIT=256*1024
const COUNT=3
const FILES=["embervale-v1.json","embervale-slot-2.json","embervale-slot-3.json"]
const ACTIVE_FILE="embervale-active-slot.txt"

var _directory:String
var _active_slot:int=0
var active_slot:int:
	get:return _active_slot
var _bound_state:C
# Empty digest represents a slot with no committed file. After each save this is
# replaced with the exact disk digest; stale or newly corrupt files cannot be
# overwritten by an autosave from a previously opened campaign.
var _bound_digest:String=""

func _init(directory:String="user://"):
	_directory=directory
	_active_slot=_read_active()

func _slot_path(slot:int)->String:
	return _directory.path_join(FILES[slot])

func _active_path()->String:
	return _directory.path_join(ACTIVE_FILE)

func _valid_slot(slot:int)->bool:
	return slot>=0 and slot<COUNT

func _read_active()->int:
	var file=FileAccess.open(_active_path(),FileAccess.READ)
	if file==null:return 0
	if file.get_length()!=1:
		file.close()
		return 0
	var raw:String=file.get_as_text()
	file.close()
	return int(raw) if raw in ["0","1","2"] else 0

static func _digest(bytes:PackedByteArray)->String:
	var context=HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	return context.finish().hex_encode()

func _inspect(slot:int)->Dictionary:
	if not _valid_slot(slot):return {"status":"invalid","state":null,"digest":"","modified":0}
	var path:String=_slot_path(slot)
	if not FileAccess.file_exists(path):
		# An interrupted initial write (or a directory in place of a file)
		# must not be mistaken for an empty save and silently overwritten.
		var orphan:bool=FileAccess.file_exists(path+".tmp") or DirAccess.dir_exists_absolute(path) or DirAccess.dir_exists_absolute(path+".tmp")
		return {"status":"corrupt" if orphan else "empty","state":null,"digest":"","modified":0}
	var modified:int=FileAccess.get_modified_time(path)
	var file=FileAccess.open(path,FileAccess.READ)
	if file==null:return {"status":"corrupt","state":null,"digest":"","modified":modified}
	var length:int=file.get_length()
	if length<=0 or length>LIMIT:
		file.close()
		return {"status":"corrupt","state":null,"digest":"","modified":modified}
	var bytes:PackedByteArray=file.get_buffer(length)
	file.close()
	if bytes.size()!=length:return {"status":"corrupt","state":null,"digest":"","modified":modified}
	var json=JSON.new()
	if json.parse(bytes.get_string_from_utf8())!=OK or not json.data is Dictionary:return {"status":"corrupt","state":null,"digest":"","modified":modified}
	var parsed:Dictionary=json.data
	var candidate=C.new()
	if not candidate.restore(parsed):return {"status":"corrupt","state":null,"digest":"","modified":modified}
	return {"status":"ready","state":candidate,"digest":_digest(bytes),"modified":modified}

func slot_info(slot:int)->Dictionary:
	var info:Dictionary=_inspect(slot)
	var candidate:C=info.state
	return {"status":info.status,"level":candidate.level if candidate!=null else -1,"region":candidate.region if candidate!=null else -1,"dungeon":candidate.dungeon if candidate!=null else -1,"quest":candidate.quest if candidate!=null else -1,"modified":info.modified,"ng_plus_tier":int(candidate.snapshot().get("ng_plus_tier",0)) if candidate!=null else 0}

func _bind(info:Dictionary)->Dictionary:
	if info.status=="empty":
		_bound_state=C.new()
		_bound_digest=""
		return {"status":"new","state":_bound_state}
	if info.status=="ready":
		_bound_state=info.state
		_bound_digest=info.digest
		return {"status":"ready","state":_bound_state}
	_bound_state=null
	_bound_digest=""
	return {"status":"corrupt","state":null}

func open_active()->Dictionary:
	# A second call during a session must not discard unsaved progress.
	if _bound_state!=null:return {"status":"new" if _bound_digest.is_empty() else "ready","state":_bound_state}
	return _bind(_inspect(_active_slot))

func _atomic_write(path:String,bytes:PackedByteArray)->bool:
	var tmp:String=path+".tmp"
	var file=FileAccess.open(tmp,FileAccess.WRITE)
	if file==null:return false
	file.store_buffer(bytes)
	file.flush()
	var ok:bool=file.get_error()==OK and file.get_position()==bytes.size()
	file.close()
	if not ok:return false
	# Both paths are in the same directory: the old committed save survives any
	# interrupted write before this rename, and active-slot metadata is atomic too.
	return DirAccess.rename_absolute(tmp,path)==OK

func _disk_matches_bound()->bool:
	var info:Dictionary=_inspect(_active_slot)
	if _bound_digest.is_empty():return info.status=="empty"
	return info.status=="ready" and info.digest==_bound_digest

func _write_bound(candidate:C)->bool:
	if _bound_state==null or candidate==null or candidate.battle>=0:return false
	if not _disk_matches_bound():return false
	var snapshot:Dictionary=candidate.snapshot()
	# Validate using exactly the format the loader will read, not only the in-memory
	# Dictionary. JSON precision/normalization and the model's migrations matter.
	var bytes:PackedByteArray=JSON.stringify(snapshot).to_utf8_buffer()
	if bytes.is_empty() or bytes.size()>LIMIT:return false
	var parsed=JSON.parse_string(bytes.get_string_from_utf8())
	var verified=C.new()
	if not parsed is Dictionary or not verified.restore(parsed):return false
	if not _atomic_write(_slot_path(_active_slot),bytes):return false
	_bound_digest=_digest(bytes)
	_bound_state=candidate
	return true

func save_active(state:C)->bool:
	# Only the campaign returned by this manager for its active slot may autosave.
	if state==null or state!=_bound_state:return false
	return _write_bound(state)

func replace_active(candidate:C)->bool:
	# Backup flow must call this only after the user explicitly confirms import.
	# An empty or valid loaded slot is replaceable; a corrupt slot is preserved.
	if _bound_state==null or _bound_state.battle>=0:return false
	return _write_bound(candidate)

func switch_to(slot:int,current_state:C)->Dictionary:
	if not _valid_slot(slot):return {"status":"error","state":null}
	if _bound_state!=null and _bound_state.battle>=0:return {"status":"error","state":null}
	if current_state!=null and current_state!=_bound_state:return {"status":"error","state":null}
	if slot==_active_slot:return open_active()
	var target:Dictionary=_inspect(slot)
	if target.status=="corrupt":return {"status":"corrupt","state":null}
	if _bound_state!=null:
		if current_state!=null:
			if not save_active(current_state):return {"status":"error","state":null}
		elif not _bound_digest.is_empty() or not _disk_matches_bound():
			# Null is allowed only for a corrupt startup with no bound campaign,
			# or a genuinely empty slot that has not begun gameplay.
			return {"status":"error","state":null}
	# Do not create a new slot file merely because it was selected. Its first
	# actual save (after prologue) materializes it, preserving the fresh status.
	if not _atomic_write(_active_path(),str(slot).to_utf8_buffer()):return {"status":"error","state":null}
	_active_slot=slot
	return _bind(target)

func ng_plus_available(state:C)->bool:
	# A fork starts from the committed, verified campaign. Never silently save or
	# alter the original slot as part of this action.
	if state==null or state!=_bound_state or _bound_digest.is_empty() or not NG.available(state):return false
	var info:Dictionary=_inspect(_active_slot)
	return info.status=="ready" and info.digest==_bound_digest and NG.available(info.state) and info.state.snapshot()==state.snapshot()

func fork_ng_plus(slot:int,state:C)->Dictionary:
	if not _valid_slot(slot) or slot==_active_slot or state==null or state!=_bound_state:return {"status":"error","state":null}
	if not NG.available(state):return {"status":"incomplete","state":null}
	if not ng_plus_available(state):return {"status":"error","state":null}
	var target:Dictionary=_inspect(slot)
	if target.status!="empty":return {"status":"occupied" if target.status=="ready" else "corrupt","state":null}
	var candidate:C=NG.fork(state)
	if candidate==null:return {"status":"error","state":null}
	var bytes:PackedByteArray=JSON.stringify(candidate.snapshot()).to_utf8_buffer()
	if bytes.is_empty() or bytes.size()>LIMIT:return {"status":"error","state":null}
	var parsed=JSON.parse_string(bytes.get_string_from_utf8())
	var verified=C.new()
	if not parsed is Dictionary or not verified.restore(parsed):return {"status":"error","state":null}
	# Only commit to a freshly observed empty slot, never a ready or corrupt save.
	if _inspect(slot).status!="empty" or not _disk_matches_bound():return {"status":"error","state":null}
	var path:String=_slot_path(slot)
	if not _atomic_write(path,bytes):return {"status":"error","state":null}
	var digest:String=_digest(bytes)
	if not _atomic_write(_active_path(),str(slot).to_utf8_buffer()):
		# Roll back only our own just-created file if selecting it failed. An
		# unexpected change is preserved rather than deleted.
		var written:Dictionary=_inspect(slot)
		if written.status=="ready" and written.digest==digest:DirAccess.remove_absolute(path)
		return {"status":"error","state":null}
	_active_slot=slot
	_bound_digest=digest
	_bound_state=candidate
	return {"status":"ready","state":candidate}
