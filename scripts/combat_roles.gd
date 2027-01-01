extends RefCounted

const LABELS={"defender":"Obrońca","support":"Wsparcie","controller":"Kontroler","assassin":"Zabójca","brute":"Napastnik","boss":"Boss"}
const STYLES={
	"cleave":["Rozdarcie","Pęknięcie ziemi","Krwawy zamach"],
	"blizzard":["Lodowa igła","Biała zamieć","Wieczna zima"],
	"inferno":["Żar","Ściana ognia","Pożoga"],
	"tide":["Topiel","Przypływ","Zew głębin"],
	"copper":["Cierniowy cios","Miedziana skorupa","Burza kolców"],
	"eclipse":["Światło gwiazd","Złamane lustro","Wieczna noc"]
}

static func role(e:Dictionary,boss:bool=false)->String:
	if boss:return "boss"
	return e.get("role",{"guard":"defender","heal":"support","frost":"controller","flank":"assassin","drain":"support"}.get(e.pattern,"brute"))

static func intent(e:Dictionary,role_id:String,phase:int,n:int,target:int,weak:int,group_size:int)->Dictionary:
	var k:String="strike"
	var label:String="Cios"
	var detail:String="Atak w pierwszą linię."
	if role_id=="boss":
		var profile:String=e.get("boss_profile",e.pattern)
		var style:Array=STYLES.get(profile,STYLES.cleave)
		label=style[phase-1]+" • "+String(e.name)
		match profile:
			"cleave":
				if n%3==0 or phase==3 and n%2==0:k="area"
				elif phase>=2 and n%3==2:k="control"
			"blizzard":
				if n%3==0:k="area"
				elif n%4==0 or phase>=2 and n%3==2:k="control"
			"inferno":
				if n%3==0 or n%5==0:k="area"
				elif phase>=2 and n%3==2:k="control"
			"tide":
				if n%4==0 or phase==3 and n%3==0:k="area"
				elif n%4==2 or phase>=2 and n%4==3:k="drain"
			"copper":
				if phase>=2 and n%4==1:k="defend"
				elif n%3==0 or phase==3 and n%2==0:k="area"
				elif phase>=2 and n%3==2:k="control"
			"eclipse":
				if phase>=2 and n%4==1:k="drain"
				elif n%3==0 or phase==3 and n%3==2:k="area"
				elif n%2==0:k="control"
		detail="Faza %d/3. "%phase
		if k=="area":detail+="Atak obszarowy: osłona ogranicza obrażenia."
		elif k=="control":detail+="Nakłada mróz lub znamię. Osłona chroni cel."
		elif k=="defend":detail+="Twarda skorupa: podatność przełamuje dodatkowy pancerz."
		elif k=="drain":detail+="Przywraca część HP za wyrządzone szkody. Trucizna ogranicza leczenie."
		else:detail+="Uderzenie w pierwszą linię."
	elif role_id=="defender" and group_size>1 and n%3==0:
		k="defend";label="Mur tarcz";detail="Wzmacnia własny pancerz. Przełam podatnością."
	elif role_id=="support" and group_size>1:
		if weak>=0:k="heal";label="Leczenie";detail="Leczy najbardziej rannego sojusznika. Trucizna osłabia leczenie."
		else:k="buff";label="Błogosławieństwo";detail="Wzmacnia ataki żyjących sojuszników. Pokonaj wsparcie jako pierwsze."
	elif role_id=="controller" and n%3==2:
		k="control";label="Klątwa krępująca";detail="Obniża inicjatywę i obrażenia celu. Osłona zapobiega klątwie."
	elif role_id=="assassin":
		k="assassinate";label="Zasadzka";detail="Celuje w najbardziej rannego bohatera tylnej linii."
	elif e.pattern=="drain" and n%3==0:
		k="drain";label="Wyssanie";detail="Leczy się po ataku."
	elif e.pattern=="cleave" and n%3==0:
		k="area";label="Zamach";detail="Atakuje całą drużynę."
	return {"kind":k,"label":label,"detail":detail,"phase":phase,"target":-1 if k in ["area","buff","heal","defend"] else target,"power":int(e.atk),"ally_target":weak}
