extends SceneTree
const U=preload("res://scripts/update_check.gd")
const B=preload("res://scripts/save_backup.gd")
const C=preload("res://scripts/campaign.gd")
var checks:int=0
var failures:int=0
const DIGEST="0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+msg)
func release(build:int)->Dictionary:
	var tag:String="v1.0.0-alpha-build"+str(build)
	return {"draft":false,"tag_name":tag,"assets":[{"name":"Embervale.apk","state":"uploaded","size":1000,"digest":"sha256:"+DIGEST,"browser_download_url":U.DOWNLOAD_PREFIX+tag+"/Embervale.apk"}]}
func _initialize():
	var r=release(11)
	check(U.select_release([release(9),r,release(12)],10).build==12,"highest new release")
	check(U.select_release([release(10)],10).is_empty(),"no downgrade")
	r.assets[0].digest="sha256:bad"
	check(U.select_release([r],10).is_empty(),"invalid digest")
	r=release(11);r.assets[0].browser_download_url="https://evil.invalid/Embervale.apk"
	check(U.select_release([r],10).is_empty(),"exact host path")
	r=release(11);r.assets[0].size=U.MAX_APK+1
	check(U.select_release([r],10).is_empty(),"bound max size")
	r=release(11);r.draft=true
	check(U.select_release([r],10).is_empty(),"draft excluded")
	r=release(11);r.assets[0].name="Embervale-debug.apk"
	check(U.select_release([r],10).is_empty(),"debug asset excluded")
	r=release(11);r.assets[0].state="new"
	check(U.select_release([r],10).is_empty(),"must be uploaded")
	var installed={"package":U.PACKAGE,"build":10,"cert":DIGEST}
	var archive={"package":U.PACKAGE,"build":11,"cert":DIGEST}
	check(U.valid_identity(installed,archive,11,DIGEST),"same cert package newer build")
	check(not U.valid_identity(installed,archive,12,DIGEST),"wrong version")
	check(not U.valid_identity(installed,archive,11,""),"missing pin")
	archive.cert="bad"
	check(not U.valid_identity(installed,archive,11,DIGEST),"wrong cert")
	archive.cert=DIGEST;archive.package="bad"
	check(not U.valid_identity(installed,archive,11,DIGEST),"wrong package")
	archive.package=U.PACKAGE;archive.build=9
	check(not U.valid_identity(installed,archive,9,DIGEST),"downgrade")
	var f=FileAccess.open("user://test-apk",FileAccess.WRITE)
	f.store_string("fixture");f.close()
	var sha:String=FileAccess.get_sha256("user://test-apk")
	check(U.verify_file("user://test-apk",7,sha),"verify exact file")
	check(not U.verify_file("user://test-apk",6,sha),"reject truncation")
	check(not U.verify_file("user://test-apk",7,DIGEST),"reject modified bytes")
	var c=C.new()
	c.hp[0]-=5
	check(B.export_save("user://test-backup.json",c),"export snapshot")
	var copied=B.import_save("user://test-backup.json")
	check(copied!=null and copied.snapshot()==c.snapshot(),"validated import")
	f=FileAccess.open("user://test-backup.json",FileAccess.WRITE);f.store_string("{}");f.close()
	check(B.import_save("user://test-backup.json")==null,"reject invalid save")
	f=FileAccess.open("user://test-backup.json",FileAccess.WRITE);f.store_buffer(PackedByteArray(range(B.LIMIT+1)));f.close()
	check(B.import_save("user://test-backup.json")==null,"reject large file")
	DirAccess.remove_absolute("user://test-backup.json")
	DirAccess.remove_absolute("user://test-apk")
	print("EMBER_UPDATE_BACKUP: %d checks, %d failed"%[checks,failures])
	quit(1 if failures>0 else 0)
