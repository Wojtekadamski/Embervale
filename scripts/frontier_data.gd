extends RefCounted
## Stable identifiers: eight encounter groups, eight landmarks and eight caches per realm.
const SIZE=200
const CHUNK=10
const CHUNKS=20
const EXTRA_PER_REALM=90
const EXTRA_PER_SECTOR=6
const PER_REALM=8
const TOTAL=392
const BATTLE_OFFSET=28 # 16 existing world enemies + 12 existing dungeon enemies
const ROUTE_POS=[[23,10],[34,10],[42,16],[53,25],[46,39],[35,52],[18,50],[8,40]]
const SITE_POS=[[27,7],[37,16],[51,12],[55,32],[50,47],[37,55],[16,55],[6,33]]
const CACHE_POS=[[26,14],[38,7],[49,20],[56,37],[42,45],[33,56],[12,47],[6,25]]
const GROUPS=[
	["Wataha wilków","Banda na trakcie","Mroczna kaplica","Kamienna zasadzka","Gwardia Dzików","Przeklęty oddział","Straż Żelaznego Mostu","Władca Głuszy"],
	["Białe kły","Zaginiony oddział","Kryształowa straż","Polarna zasadzka","Kult mrozu","Gwardia przełęczy","Elita Króla Zimy","Książę Zamieci"],
	["Popielne kły","Maruderzy legionu","Kult spalonej wieży","Rycerze pożogi","Sfora echa","Gwardia ruin","Elita Piekielnej Kuźni","Herold Pożaru"],
	["Sfora topielców","Utopiona gwardia","Kapłani topieli","Straż zatoki","Widma przeprawy","Kult korony","Elita Królowej","Książę Głębin"]
]
const SITES=[
	["Wartownia Traktu","Dom przy starym młynie","Leśna świątynia","Obóz Wędrowców","Krypta pod korzeniami","Stara gajówka","Fort Zachodni","Zapomniane ognisko"],
	["Warta Północna","Zasypana chata","Kamień śnieżnych przysiąg","Obóz Zwiadowców","Grota lodowych świec","Pęknięta wieża","Fort Lodowego Mostu","Wóz alchemika"],
	["Wieża Iskry","Spalony dom","Ołtarz Popiołu","Obóz Ocalałych","Krypta runmistrza","Ostatnia latarnia","Fort Żelaznej Warty","Skład popielnych"],
	["Brama Przewoźnika","Zatopiony dom","Ołtarz Utonionych","Obóz nad Topielą","Grobowiec Wioślarzy","Latarnia pośród mgieł","Fort Północnej Zatoki","Skrzynia na brzegu"]
]
const LORE=[
	"Na murze jest znak starego szlaku. Rozpal latarnię, by później wrócić bez długiej wędrówki.",
	"Wśród szczątków domu znajdujesz listy rodzin. Ocalone zapasy przydadzą się osadzie.",
	"Kamienne runy opisują dawne przymierze. W środku czeka niewielki dar strażników.",
	"Ocalałe drogowskazy prowadzą do bezpiecznego obozu. Możesz do niego wracać.",
	"Za ukrytą płytą leży szkatułka dawnego zakonu. Nie wszystkie opowieści przepadły.",
	"Rdza i popiół skrywają medalion wśród porzuconych zapasów.",
	"Za murami można bezpiecznie odpocząć. Rozpal sygnał, by otworzyć punkt podróży.",
	"Porzucone wyposażenie wyprawy czeka pod płótnem. Zbierasz je na następny etap."
]
const ROLE_NAMES=[["Stróż","Łowca","Zielarka","Wilk Żarowy"],["Strażnik Szronu","Łucznik Lodu","Wiedźma Mrozu","Ryś"],["Rycerz Echa","Popielny Łucznik","Czarnoksiężnik","Popielny Ogar"],["Rycerz Topieli","Widmowy Łucznik","Kapłanka","Topielec"]]
const FORMATIONS=[[3,3],[0,1],[2,0],[1,3],[0,2,1],[3,0,2],[0,1,2],[0,2,3]]
const PATTERNS=["guard","flank","heal","cleave"]
static func realm(id:int)->int:return floori(id/8.0) if id<32 else floori((id-32)/float(EXTRA_PER_REALM))
static func local(id:int)->int:return id%8 if id<32 else (id-32)%EXTRA_PER_SECTOR
static func sector(id:int)->int:return 0 if id<32 else 1+floori(((id-32)%EXTRA_PER_REALM)/float(EXTRA_PER_SECTOR))
static func ids(r:int)->Array:
	var result:Array=Array(range(r*8,r*8+8))
	result.append_array(Array(range(32+r*EXTRA_PER_REALM,32+(r+1)*EXTRA_PER_REALM)))
	return result
static func sector_ids(r:int,s:int)->Array:
	if s==0:return Array(range(r*8,r*8+8))
	var start:int=32+r*EXTRA_PER_REALM+(s-1)*EXTRA_PER_SECTOR
	return Array(range(start,start+EXTRA_PER_SECTOR))
static func near_ids(r:int,p:Vector2,radius:float)->Array:
	var result:Array=[]
	if p.x-radius<60 and p.y-radius<60:result.append_array(sector_ids(r,0))
	for y in range(clampi(floori((p.y-radius)/50),0,3),clampi(floori((p.y+radius)/50),0,3)+1):
		for x in range(clampi(floori((p.x-radius)/50),0,3),clampi(floori((p.x+radius)/50),0,3)+1):
			var s:int=y*4+x
			if s>0:result.append_array(sector_ids(r,s))
	return result
static func sector_name(s:int)->String:
	return ["Trakt osady","Wschodnie lasy","Stare pogranicze","Daleki wschód","Południowe wzgórza","Wąwóz obrońców","Kamienny szlak","Forteczna straż","Ciche doliny","Złamanie szlaku","Pustkowie","Zaginiona warownia","Dalekie moczary","Krawędź królestwa","Północna warta","Kres krainy"][s]
static func sector_origin(s:int)->Vector2:return Vector2((s%4)*50,floori(s/4.0)*50)
static func far_positions(id:int,kind:int)->Array:
	var s:int=sector(id)
	var k:int=local(id)
	var positions:Array=[[[15,15],[36,14],[25,24],[40,31],[15,38],[35,43]],[[12,22],[38,6],[27,32],[44,21],[9,43],[28,44]],[[20,11],[43,15],[19,29],[30,39],[8,34],[41,45]]]
	var p:Vector2=sector_origin(s)+at(positions[kind][k])
	p=nearest_walkable(p,realm(id))
	return [roundi(p.x),roundi(p.y)]
static func chunk_id(r:int,p:Vector2)->int:
	return r*CHUNKS*CHUNKS+clampi(floori(p.y/CHUNK),0,CHUNKS-1)*CHUNKS+clampi(floori(p.x/CHUNK),0,CHUNKS-1)
static func chunk_realm(i:int)->int:return floori(i/float(CHUNKS*CHUNKS))
static func at(p:Array)->Vector2:return Vector2(p[0],p[1])
static func is_camp(id:int)->bool:return local(id) in [0,3,6] if id<32 else local(id)==0
static func passable(p:Vector2i,r:int=0)->bool:
	if p.x<1 or p.y<1 or p.x>=SIZE-1 or p.y>=SIZE-1:return false
	# Different crossings per realm; old starter district remains connected.
	var wall_x:int=[29,31,28,30][r]
	var wall_y:int=[34,36,37,32][r]
	var crossings:Array=[[10,31,51],[12,29,53],[9,27,50],[15,30,49]][r]
	var bridges:Array=[[14,44,55],[12,43,54],[18,39,55],[15,46,54]][r]
	if p.y<60 and p.x in [wall_x,wall_x+1] and not crossings.any(func(y):return abs(p.y-y)<=2):return false
	if p.x<60 and p.y in [wall_y,wall_y+1] and not bridges.any(func(x):return abs(p.x-x)<=2):return false
	# Deep wilderness: ravines between sectors, with a few crossings in every band.
	if p.x in [99,100,149,150] and absi(posmod(p.y,50)-[24,26,22,28][r])>3 and absi(posmod(p.y,50)-8)>2:return false
	if p.y in [99,100,149,150] and absi(posmod(p.x,50)-[24,26,22,28][r])>3 and absi(posmod(p.x,50)-41)>2:return false
	return true

static func grid(r:int=0,limit:int=SIZE)->AStarGrid2D:
	var nav=AStarGrid2D.new()
	nav.region=Rect2i(0,0,limit,limit)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	for y in limit:
		for x in limit:nav.set_point_solid(Vector2i(x,y),not passable(Vector2i(x,y),r))
	return nav

static func nearest_walkable(p:Vector2,r:int=0)->Vector2:
	var q=Vector2i(p.round()).clamp(Vector2i(1,1),Vector2i(SIZE-2,SIZE-2))
	if passable(q,r):return p.clamp(Vector2.ONE,Vector2(SIZE-2,SIZE-2))
	for distance in range(1,5):
		for dy in range(-distance,distance+1):
			for dx in range(-distance,distance+1):
				var tile=q+Vector2i(dx,dy)
				if passable(tile,r):return Vector2(tile)
	return Vector2(4,4)

static func layout_pos(base:Array,r:int,k:int)->Array:
	var delta:Vector2=Vector2.ZERO if r==0 else Vector2((k+r)%3-1,(k*2+r)%3-1)*r
	var p:Vector2=nearest_walkable(at(base)+delta,r)
	return [roundi(p.x),roundi(p.y)]

static func group(id:int)->Dictionary:
	var r:int=realm(id)
	var k:int=local(id)
	var scale:float=[1.0,2.9,5.0,9.0][r]
	var tier:float=1.0+k*.09+(sector(id)*.045 if id>=32 else 0.0)
	var foes:Array=[]
	for j in FORMATIONS[k].size():
		var role:int=FORMATIONS[k][j]
		var hp:int=roundi([116,75,86,98][role]*scale*tier)
		var atk:int=roundi([26,23,20,28][role]*scale*.67*tier)
		var armor:int=roundi([7,2,3,2][role]+r*2)
		var pattern:String=PATTERNS[role]
		var name:String=ROLE_NAMES[r][role]
		var art:int=r*4+[2,1,2,0][role]
		if (k==7 or (id>=32 and k==5)) and j==0:
			name=GROUPS[r][7] if id>=32 else GROUPS[r][k]
			hp=roundi(hp*1.65)
			atk=roundi(atk*1.24)
			pattern=["cleave","blizzard","inferno","tide"][r]
			art=r*4+3
		elif (k==6 or (id>=32 and k==4)) and j==0:
			name="Elitarny "+name
			hp=roundi(hp*1.36)
			armor+=4
		foes.append({"name":name,"hp":hp,"atk":atk,"armor":armor,"pattern":pattern,"art":art})
	return {"name":GROUPS[r][7 if id>=32 and k==5 else k]+(" • "+sector_name(sector(id)) if id>=32 else ""),"pos":far_positions(id,0) if id>=32 else layout_pos(ROUTE_POS[k],r,k),"foes":foes,"tier":2 if k==7 or (id>=32 and k==5) else 1 if k==6 or (id>=32 and k==4) else 0,"gold":roundi((35+k*9)*scale),"xp":roundi((24+k*8)*scale),"loot":[[0,6,11,1,7,3,8,12],[1,7,12,4,13,9,13,14],[2,7,14,4,8,13,10,14],[4,9,12,2,14,8,13,15]][r][k]}

static func site(id:int)->Dictionary:
	var r:int=realm(id)
	var k:int=local(id)
	var factor:int=r+1
	return {"name":SITES[r][k]+(" • "+sector_name(sector(id)) if id>=32 else ""),"pos":far_positions(id,1) if id>=32 else layout_pos(SITE_POS[k],r,k),"art":[1,3,2,6,0,5,1,7][k],"lore":LORE[k]+" "+["W oddali słyszysz szmer lasu.","Szron pokrywa dawne inskrypcje.","Wiatr przynosi zapach popiołu.","Mgła skrywa zatopione ruiny."][r],"reward":[(18+k*3)*factor,8*factor,6*factor,(12+k*5)*factor,1 if k in [2,4,7] else 0],"camp":is_camp(id),"hidden":k in [4,7]}

static func cache(id:int)->Dictionary:
	var r:int=realm(id)
	var k:int=local(id)
	return {"pos":far_positions(id,2) if id>=32 else layout_pos(CACHE_POS[k],r,k),"type":["wood","stone","gold"][k%3],"amount":(14+k*2)*(r+1)}
