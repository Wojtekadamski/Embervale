extends Node
## Opt-in update discovery. No downloads or executable replacement.
signal completed(message:String, release_url:String)
const ENDPOINT="https://api.github.com/repos/Wojtekadamski/Embervale/releases?per_page=20"
const RELEASE_PREFIX="https://github.com/Wojtekadamski/Embervale/releases/tag/"
var request:HTTPRequest
var checking:bool=false

func _ready():
	request=HTTPRequest.new()
	request.timeout=12.0
	request.body_size_limit=524288
	add_child(request)
	request.request_completed.connect(handle_result)

func check():
	if checking:return
	checking=true
	var err=request.request(ENDPOINT,["Accept: application/vnd.github+json","User-Agent: Embervale-Android"])
	if err!=OK:
		checking=false
		completed.emit("Nie można rozpocząć sprawdzania.","")

static func version_build(tag:String)->int:
	var regex=RegEx.new()
	regex.compile("^v[0-9]+\\.[0-9]+\\.[0-9]+(?:-alpha)?-build([1-9][0-9]{0,8})$")
	var matched=regex.search(tag)
	return -1 if matched==null else int(matched.get_string(1))

func handle_result(result:int,code:int,_headers:PackedStringArray,body:PackedByteArray):
	checking=false
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200:
		completed.emit("Brak połączenia lub GitHub niedostępny.","")
		return
	var parsed=JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Array:
		completed.emit("Nie udało się odczytać wersji.","")
		return
	var best:int=1
	var tag:String=""
	for r in parsed:
		if not r is Dictionary or r.get("draft",true) or not r.get("tag_name","") is String: continue
		var candidate:String=r.tag_name
		var n:int=version_build(candidate)
		if n<=best: continue
		if not r.get("assets",[]) is Array: continue
		for asset in r.assets:
			if asset is Dictionary and asset.get("name","")=="Embervale.apk" and asset.get("state","")=="uploaded" and asset.get("size",0)>0:
				best=n
				tag=candidate
				break
	if tag.is_empty():
		completed.emit("Brak nowszego wydania APK.","")
	else:
		completed.emit("Dostępna wersja: "+tag,RELEASE_PREFIX+tag)
