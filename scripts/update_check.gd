extends Node
## Opt-in HTTPS download with exact release asset, size, SHA-256 and Android identity checks.
signal completed(message:String, release_url:String)
const ENDPOINT="https://api.github.com/repos/Wojtekadamski/Embervale/releases?per_page=20"
const RELEASE_PREFIX="https://github.com/Wojtekadamski/Embervale/releases/tag/"
const DOWNLOAD_PREFIX="https://github.com/Wojtekadamski/Embervale/releases/download/"
const PACKAGE="pl.wojtekadamski.embervale"
const BUILD=17
const MAX_APK=160*1024*1024
const FILE="user://Embervale-update.apk"
var request:HTTPRequest
var transfer:HTTPRequest
var checking:bool=false
var downloading:bool=false
var ready_to_install:bool=false
var candidate:Dictionary={}
var release_url:String=""
var last_message:String=""
var last_check:float=0

func _ready():
	request=HTTPRequest.new()
	request.timeout=15
	request.body_size_limit=1048576
	add_child(request)
	request.request_completed.connect(handle_result)
	transfer=HTTPRequest.new()
	transfer.timeout=260
	transfer.body_size_limit=MAX_APK
	transfer.max_redirects=5
	add_child(transfer)
	transfer.request_completed.connect(download_finished)
	DirAccess.remove_absolute(FILE)
	# Exercise the real Java bridge on Android, without network or installer side effects.
	if OS.get_name()=="Android":
		call_deferred("android_self_test")

func notify(message:String):
	last_message=message
	completed.emit(message,release_url)

func check():
	if checking or downloading:return
	checking=true
	ready_to_install=false
	candidate={}
	release_url=""
	DirAccess.remove_absolute(FILE)
	notify("Sprawdzanie…")
	var err=request.request(ENDPOINT,["Accept: application/vnd.github+json","User-Agent: Embervale-Android"])
	if err!=OK:
		checking=false
		notify("Nie można rozpocząć sprawdzania.")

static func version_build(tag:String)->int:
	var regex=RegEx.new()
	regex.compile("^v[0-9]+\\.[0-9]+\\.[0-9]+(?:-alpha)?-build([1-9][0-9]{0,8})$")
	var matched=regex.search(tag)
	return -1 if matched==null else int(matched.get_string(1))

static func valid_digest(value)->bool:
	if not value is String:return false
	var regex=RegEx.new()
	regex.compile("^sha256:[0-9a-f]{64}$")
	return regex.search(value)!=null

static func select_release(parsed,current:int)->Dictionary:
	if not parsed is Array:return {}
	var best:int=current
	var selected:Dictionary={}
	for r in parsed:
		if not r is Dictionary or r.get("draft",true) or not r.get("tag_name","") is String:continue
		var tag:String=r.tag_name
		var number:int=version_build(tag)
		if number<=best or not r.get("assets",[]) is Array:continue
		for asset in r.assets:
			if not asset is Dictionary or asset.get("name","")!="Embervale.apk" or asset.get("state","")!="uploaded":continue
			var size=asset.get("size",0)
			if not typeof(size) in [TYPE_INT,TYPE_FLOAT] or size<=0 or size>MAX_APK or size!=int(size):continue
			var url:String=DOWNLOAD_PREFIX+tag+"/Embervale.apk"
			if asset.get("browser_download_url","")!=url or not valid_digest(asset.get("digest")):continue
			best=number
			selected={"build":number,"tag":tag,"url":url,"size":int(size),"sha":String(asset.digest).substr(7)}
			break
	return selected

func handle_result(result:int,code:int,_headers:PackedStringArray,body:PackedByteArray):
	checking=false
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200:
		notify("Brak połączenia lub GitHub niedostępny.")
		return
	var parsed=JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Array:
		notify("Nie udało się odczytać wersji.")
		return
	candidate=select_release(parsed,BUILD)
	if candidate.is_empty():
		notify("Brak nowszego, zweryfikowanego wydania APK.")
	else:
		release_url=RELEASE_PREFIX+candidate.tag
		notify("Dostępna wersja: "+candidate.tag)

func can_download()->bool:
	return OS.get_name()=="Android" and not candidate.is_empty() and not downloading and not checking and not ready_to_install

func download():
	if not can_download():return
	# Never offer in-app installation to a debug-signed APK or another package.
	var info:Dictionary=installed_identity()
	if info.get("package","")!=PACKAGE or info.get("cert","")!=release_cert() or release_cert().is_empty():
		notify("Inny podpis instalacji. Otwórz wydanie w przeglądarce.")
		return
	DirAccess.remove_absolute(FILE)
	transfer.download_file=FILE
	transfer.body_size_limit=int(candidate.size)
	downloading=true
	notify("Pobieranie APK…")
	var err=transfer.request(candidate.url,["User-Agent: Embervale-Android","Accept: application/octet-stream"])
	if err!=OK:
		downloading=false
		notify("Nie można rozpocząć pobierania.")

func cancel():
	if not downloading:return
	transfer.cancel_request()
	downloading=false
	DirAccess.remove_absolute(FILE)
	notify("Pobieranie anulowane.")

func progress()->float:
	if not downloading or candidate.is_empty():return 0.0
	return clampf(float(transfer.get_downloaded_bytes())/float(candidate.size),0,1)

static func verify_file(path:String,size:int,sha:String)->bool:
	var f=FileAccess.open(path,FileAccess.READ)
	if f==null:return false
	var length:int=f.get_length()
	f.close()
	return length==size and FileAccess.get_sha256(path)==sha

func download_finished(result:int,code:int,_headers:PackedStringArray,_body:PackedByteArray):
	if not downloading:return
	downloading=false
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200 or not verify_file(FILE,candidate.size,candidate.sha):
		DirAccess.remove_absolute(FILE)
		notify("Pobieranie nieudane lub błędna suma kontrolna.")
		return
	var installed:Dictionary=installed_identity()
	var archive:Dictionary=archive_identity(ProjectSettings.globalize_path(FILE))
	if not valid_identity(installed,archive,candidate.build,release_cert()):
		DirAccess.remove_absolute(FILE)
		notify("APK odrzucone: niezgodny podpis, pakiet lub wersja.")
		return
	ready_to_install=true
	notify("APK zweryfikowane. Wybierz Zainstaluj.")

static func valid_identity(installed:Dictionary,archive:Dictionary,build:int,pin:String)->bool:
	return not pin.is_empty() and installed.get("package","")==PACKAGE and archive.get("package","")==PACKAGE and installed.get("cert","")==pin and archive.get("cert","")==pin and archive.get("build",-1)==build and build>int(installed.get("build",0))

func install():
	if not ready_to_install or candidate.is_empty():return
	# Revalidate just before granting the narrow FileProvider URI to the installer.
	if not verify_file(FILE,candidate.size,candidate.sha) or not valid_identity(installed_identity(),archive_identity(ProjectSettings.globalize_path(FILE)),candidate.build,release_cert()):
		ready_to_install=false
		DirAccess.remove_absolute(FILE)
		notify("Plik zmienił się lub podpis jest niezgodny.")
		return
	var runtime=Engine.get_singleton("AndroidRuntime")
	if runtime==null:return
	var activity=runtime.getActivity()
	var manager=activity.getPackageManager()
	if not manager.canRequestPackageInstalls():
		var proxy=Engine.get_singleton("JavaClassWrapper")
		var intent_class=proxy.wrap("android.content.Intent")
		var uri_class=proxy.wrap("android.net.Uri")
		var intent=intent_class.Intent()
		intent.setAction("android.settings.MANAGE_UNKNOWN_APP_SOURCES")
		intent.setData(uri_class.parse("package:"+PACKAGE))
		activity.startActivity(intent)
		notify("Zezwól na instalowanie z Embervale; wróć i wybierz Zainstaluj.")
		return
	if OS.shell_open(ProjectSettings.globalize_path(FILE))==OK:
		notify("Potwierdź aktualizację w instalatorze systemowym.")
	else:
		notify("Nie można otworzyć instalatora. Otwórz wydanie ręcznie.")

static func release_cert()->String:
	# A public certificate fingerprint, never a signing secret.
	return FileAccess.get_file_as_string("res://docs/release-cert-sha256.txt").strip_edges().to_lower() if FileAccess.file_exists("res://docs/release-cert-sha256.txt") else ""

static func package_identity(info)->Dictionary:
	if info==null:return {}
	var signing=info.signingInfo
	if signing==null or signing.hasMultipleSigners():return {}
	var signers=signing.getApkContentsSigners()
	if signers==null or signers.size()!=1:return {}
	var bytes:PackedByteArray=signers[0].toByteArray()
	if bytes.is_empty():return {}
	var hash=HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(bytes)
	return {"package":String(info.packageName),"build":int(info.getLongVersionCode()),"cert":hash.finish().hex_encode()}

static func installed_identity()->Dictionary:
	if OS.get_name()!="Android" or not Engine.has_singleton("AndroidRuntime"):return {}
	var runtime=Engine.get_singleton("AndroidRuntime")
	var activity=runtime.getActivity()
	if activity==null:return {}
	var pm=activity.getPackageManager()
	# GET_SIGNING_CERTIFICATES (API >=28). Older systems retain browser fallback.
	var bridge=Engine.get_singleton("JavaClassWrapper")
	if bridge==null or bridge.wrap("android.os.Build$VERSION").SDK_INT<28:return {}
	return package_identity(pm.getPackageInfo(PACKAGE,134217728))

static func archive_identity(path:String)->Dictionary:
	if OS.get_name()!="Android" or not Engine.has_singleton("AndroidRuntime"):return {}
	var runtime=Engine.get_singleton("AndroidRuntime")
	var activity=runtime.getActivity()
	if activity==null:return {}
	return package_identity(activity.getPackageManager().getPackageArchiveInfo(path,134217728))

func android_self_test():
	var installed:Dictionary=installed_identity()
	if installed.is_empty():
		push_warning("EMBER_UPDATER_ANDROID_UNAVAILABLE")
		return
	var activity=Engine.get_singleton("AndroidRuntime").getActivity()
	var path:String=String(activity.getApplicationInfo().sourceDir)
	var archive:Dictionary=archive_identity(path)
	if installed==archive and installed.get("package","")==PACKAGE and installed.get("build",0)==BUILD and String(installed.get("cert","")).length()==64:
		print("EMBER_UPDATER_ANDROID_PASS")
	else:
		push_warning("EMBER_UPDATER_ANDROID_MISMATCH")
