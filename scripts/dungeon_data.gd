extends RefCounted
const SIZE=35
const EXTRA_BATTLE_OFFSET=20000
# Three handcrafted labyrinths. Rooms and corridors are actual traversable cells.
const MAPS=[
	{"name":"Krypta Bez Imion","entry":[8,5],"required":0,"desc":"Pod dawną kaplicą nekromanta pilnuje skarbu zakonu.","rooms":[Rect2i(1,1,5,5),Rect2i(10,1,6,6),Rect2i(1,10,6,6),Rect2i(10,10,6,6),Rect2i(6,6,5,5),Rect2i(5,3,6,2),Rect2i(3,5,2,6),Rect2i(6,7,5,2),Rect2i(11,6,2,5),Rect2i(5,11,6,2)]},
	{"name":"Lodowe Katakumby","entry":[18,15],"required":6,"desc":"Pod srebrną bramą śpi pradawny lodowy smok.","rooms":[Rect2i(1,1,5,5),Rect2i(8,2,8,4),Rect2i(2,8,5,7),Rect2i(10,9,6,7),Rect2i(7,7,4,4),Rect2i(5,3,4,2),Rect2i(3,5,2,4),Rect2i(6,9,5,2),Rect2i(10,5,2,5),Rect2i(11,7,3,3)]},
	{"name":"Piekielna Kuźnia","entry":[20,6],"required":11,"desc":"W głębi ruin płonie kuźnia potężnego strażnika przepaści.","rooms":[Rect2i(1,1,5,5),Rect2i(10,1,6,5),Rect2i(1,11,6,5),Rect2i(10,10,6,6),Rect2i(6,7,5,3),Rect2i(3,5,2,7),Rect2i(5,4,6,1),Rect2i(9,4,2,4),Rect2i(9,9,3,3),Rect2i(6,12,5,2)]},
	{"name":"Krypta Zatopionej Korony","entry":[20,14],"required":15,"desc":"Pod pałacem królowej śpią straże zatopionych tronów.","rooms":[Rect2i(1,1,6,6),Rect2i(10,1,6,6),Rect2i(1,10,6,6),Rect2i(10,10,6,6),Rect2i(6,6,5,5),Rect2i(5,3,6,2),Rect2i(3,5,2,6),Rect2i(6,7,5,2),Rect2i(11,6,2,5),Rect2i(5,11,6,2)]},
	{"name":"Świątynia Miedzianych Cierni","entry":[20,6],"required":-1,"desc":"Zbadaj kamień runiczny na pograniczu, aby otworzyć świątynię.","rooms":[Rect2i(1,1,5,5),Rect2i(10,1,6,6),Rect2i(1,10,6,6),Rect2i(10,10,6,6),Rect2i(6,6,5,5),Rect2i(5,3,6,2),Rect2i(3,5,2,6),Rect2i(6,7,5,2),Rect2i(11,6,2,5),Rect2i(5,11,6,2)]},
	{"name":"Obserwatorium Nocy","entry":[20,6],"required":-1,"desc":"Zbadaj kamień runiczny na pograniczu, aby otworzyć świątynię.","rooms":[Rect2i(1,1,5,5),Rect2i(10,1,6,6),Rect2i(1,10,6,6),Rect2i(10,10,6,6),Rect2i(6,6,5,5),Rect2i(5,3,6,2),Rect2i(3,5,2,6),Rect2i(6,7,5,2),Rect2i(11,6,2,5),Rect2i(5,11,6,2)]},
	{"name":"Katakumby Bez Imion","entry":[6,25],"required":-1,"desc":"Drugie piętro lochu. Przed skarbcem czekają elitarni strażnicy.","rooms":[]},
	{"name":"Serce Wiecznego Lodu","entry":[6,25],"required":-1,"desc":"Drugie piętro lochu. Przed skarbcem czekają elitarni strażnicy.","rooms":[]},
	{"name":"Komora Spalonej Korony","entry":[6,25],"required":-1,"desc":"Drugie piętro lochu. Przed skarbcem czekają elitarni strażnicy.","rooms":[]},
	{"name":"Skarbiec Topieli","entry":[6,25],"required":-1,"desc":"Drugie piętro lochu. Przed skarbcem czekają elitarni strażnicy.","rooms":[]},
	{"name":"Pustynny Grobowiec","entry":[6,25],"required":-1,"desc":"Drugie piętro lochu. Przed skarbcem czekają elitarni strażnicy.","rooms":[]},
	{"name":"Krypta Zaćmienia","entry":[6,25],"required":-1,"desc":"Drugie piętro lochu. Przed skarbcem czekają elitarni strażnicy.","rooms":[]}
]
const SIDE_ROOMS=[[Rect2i(17,4,5,5),Rect2i(21,6,3,2)],[Rect2i(17,16,5,5),Rect2i(21,17,3,2)],[Rect2i(4,16,6,5),Rect2i(6,19,3,3)],[Rect2i(14,18,8,4),Rect2i(19,20,5,4)]]
const LOWER_ROOMS=[Rect2i(1,1,7,7),Rect2i(7,4,9,2),Rect2i(15,2,9,8),Rect2i(19,9,2,10),Rect2i(11,18,14,7),Rect2i(23,21,5,2),Rect2i(27,16,6,12),Rect2i(17,24,2,6),Rect2i(9,29,14,4)]
const DEEP_ROOMS=[Rect2i(15,11,9,3),Rect2i(22,3,11,11),Rect2i(26,13,3,9),Rect2i(22,14,11,5),Rect2i(22,21,11,11),Rect2i(18,25,5,3),Rect2i(10,23,10,9),Rect2i(9,25,3,3),Rect2i(3,20,7,10)]

const ENEMIES=[
	{"name":"Szkielet strażnik","pos":[11,3],"hp":165,"atk":26,"armor":3,"gold":35,"xp":30,"radius":0.65,"pattern":"guard","loot":11},
	{"name":"Pająk grobowy","pos":[3,12],"hp":195,"atk":32,"armor":2,"gold":40,"xp":40,"radius":0.65,"pattern":"normal","loot":3},
	{"name":"Mnich widmo","pos":[8,8],"hp":270,"atk":38,"armor":4,"gold":60,"xp":55,"radius":0.65,"pattern":"drain","loot":12},
	{"name":"Lisz Bez Imion","pos":[13,13],"hp":560,"atk":51,"armor":5,"gold":125,"xp":130,"radius":0.75,"pattern":"cleave","loot":15},
	{"name":"Nietoperz kryształu","pos":[11,3],"hp":500,"atk":52,"armor":5,"gold":90,"xp":90,"radius":0.65,"pattern":"frost","loot":1},
	{"name":"Lodowy upiór","pos":[4,12],"hp":700,"atk":72,"armor":9,"gold":120,"xp":115,"radius":0.65,"pattern":"guard","loot":13},
	{"name":"Troll ze szronu","pos":[8,8],"hp":820,"atk":84,"armor":10,"gold":145,"xp":130,"radius":0.65,"pattern":"cleave","loot":4},
	{"name":"Smok Srebrnego Lodu","pos":[13,13],"hp":1500,"atk":100,"armor":12,"gold":290,"xp":280,"radius":0.75,"pattern":"blizzard","loot":9},
	{"name":"Żywiołak lawy","pos":[11,3],"hp":1000,"atk":90,"armor":9,"gold":150,"xp":160,"radius":0.65,"pattern":"cleave","loot":2},
	{"name":"Obsydianowy rycerz","pos":[3,12],"hp":1350,"atk":108,"armor":14,"gold":185,"xp":200,"radius":0.65,"pattern":"guard","loot":8},
	{"name":"Popielny czarnoksiężnik","pos":[8,8],"hp":1500,"atk":120,"armor":10,"gold":210,"xp":220,"radius":0.65,"pattern":"drain","loot":14},
	{"name":"Strażnik Piekielnej Kuźni","pos":[13,13],"hp":2850,"atk":145,"armor":16,"gold":600,"xp":560,"radius":0.75,"pattern":"inferno","loot":10},
	{"name":"Straż Topieli","pos":[11,3],"hp":1700,"atk":120,"armor":14,"gold":220,"xp":230,"radius":0.65,"pattern":"guard","loot":13},
	{"name":"Topielec Grobowy","pos":[3,12],"hp":1850,"atk":125,"armor":11,"gold":250,"xp":255,"radius":0.65,"pattern":"drain","loot":14},
	{"name":"Kapłan Zatopionych","pos":[8,8],"hp":2100,"atk":138,"armor":12,"gold":285,"xp":290,"radius":0.65,"pattern":"frost","loot":15},
	{"name":"Strażnik Krypty Korony","pos":[13,13],"hp":3650,"atk":155,"armor":17,"gold":620,"xp":600,"radius":0.75,"pattern":"tide","loot":9},
	{"name":"Ghoul krypt","pos":[25,6],"hp":235,"atk":32,"armor":4,"gold":45,"xp":40,"radius":0.65,"pattern":"guard","loot":1},
	{"name":"Łucznik kościany","pos":[29,11],"hp":300,"atk":39,"armor":5,"gold":60,"xp":56,"radius":0.65,"pattern":"flank","loot":7},
	{"name":"Sługa Lisza","pos":[27,17],"hp":365,"atk":45,"armor":6,"gold":75,"xp":72,"radius":0.65,"pattern":"drain","loot":12},
	{"name":"Rycerz Grobu","pos":[29,24],"hp":450,"atk":54,"armor":7,"gold":90,"xp":88,"radius":0.65,"pattern":"cleave","loot":13},
	{"name":"Cień Zakonu","pos":[15,26],"hp":620,"atk":67,"armor":8,"gold":105,"xp":104,"radius":0.65,"pattern":"frost","loot":14},
	{"name":"Arcylisz","pos":[6,25],"hp":960,"atk":84,"armor":9,"gold":120,"xp":120,"radius":0.75,"pattern":"cleave","loot":15},
	{"name":"Lodowy sługa","pos":[25,6],"hp":564,"atk":54,"armor":7,"gold":108,"xp":96,"radius":0.65,"pattern":"guard","loot":1},
	{"name":"Duch Szronu","pos":[29,11],"hp":720,"atk":66,"armor":8,"gold":144,"xp":134,"radius":0.65,"pattern":"flank","loot":7},
	{"name":"Kryształowy zwiadowca","pos":[27,17],"hp":876,"atk":76,"armor":9,"gold":180,"xp":173,"radius":0.65,"pattern":"drain","loot":12},
	{"name":"Rycerz Zamieci","pos":[29,24],"hp":1080,"atk":92,"armor":10,"gold":216,"xp":211,"radius":0.65,"pattern":"cleave","loot":13},
	{"name":"Smok Północnej Bramy","pos":[15,26],"hp":1488,"atk":114,"armor":11,"gold":252,"xp":250,"radius":0.65,"pattern":"frost","loot":14},
	{"name":"Lodowy Tytan","pos":[6,25],"hp":2304,"atk":143,"armor":12,"gold":288,"xp":288,"radius":0.75,"pattern":"blizzard","loot":15},
	{"name":"Piekielny sługa","pos":[25,6],"hp":987,"atk":77,"armor":10,"gold":189,"xp":168,"radius":0.65,"pattern":"guard","loot":1},
	{"name":"Rycerz Żaru","pos":[29,11],"hp":1260,"atk":94,"armor":11,"gold":252,"xp":235,"radius":0.65,"pattern":"flank","loot":7},
	{"name":"Zakon Ognia","pos":[27,17],"hp":1533,"atk":108,"armor":12,"gold":315,"xp":302,"radius":0.65,"pattern":"drain","loot":12},
	{"name":"Obsydianowy strażnik","pos":[29,24],"hp":1890,"atk":130,"armor":13,"gold":378,"xp":370,"radius":0.65,"pattern":"cleave","loot":13},
	{"name":"Smok Popiołu","pos":[15,26],"hp":2604,"atk":161,"armor":14,"gold":441,"xp":437,"radius":0.65,"pattern":"frost","loot":14},
	{"name":"Król Piekielnej Kuźni","pos":[6,25],"hp":4032,"atk":202,"armor":15,"gold":504,"xp":504,"radius":0.75,"pattern":"inferno","loot":15},
	{"name":"Wodny sługa","pos":[25,6],"hp":1434,"atk":96,"armor":13,"gold":274,"xp":244,"radius":0.65,"pattern":"guard","loot":1},
	{"name":"Łucznik Topieli","pos":[29,11],"hp":1830,"atk":117,"armor":14,"gold":366,"xp":342,"radius":0.65,"pattern":"flank","loot":7},
	{"name":"Utoniony kapłan","pos":[27,17],"hp":2226,"atk":135,"armor":15,"gold":458,"xp":439,"radius":0.65,"pattern":"drain","loot":12},
	{"name":"Rycerz Głębin","pos":[29,24],"hp":2745,"atk":162,"armor":16,"gold":549,"xp":537,"radius":0.65,"pattern":"cleave","loot":13},
	{"name":"Strażnik Tronu","pos":[15,26],"hp":3782,"atk":201,"armor":17,"gold":640,"xp":634,"radius":0.65,"pattern":"frost","loot":14},
	{"name":"Władca Głębin","pos":[6,25],"hp":5856,"atk":252,"armor":18,"gold":732,"xp":732,"radius":0.75,"pattern":"tide","loot":15},
	{"name":"Strażnik Cierni","pos":[11,3],"hp":1692,"atk":119,"armor":14,"gold":324,"xp":288,"radius":0.65,"pattern":"guard","loot":7},
	{"name":"Zwiadowca Cierni","pos":[3,12],"hp":2232,"atk":135,"armor":15,"gold":432,"xp":396,"radius":0.65,"pattern":"flank","loot":12},
	{"name":"Kapłan Cierni","pos":[8,8],"hp":2736,"atk":159,"armor":16,"gold":540,"xp":504,"radius":0.65,"pattern":"drain","loot":14},
	{"name":"Władca Cierni","pos":[13,13],"hp":6120,"atk":231,"armor":17,"gold":1080,"xp":864,"radius":0.75,"pattern":"inferno","loot":15},
	{"name":"Strażnik Zaćmienia","pos":[11,3],"hp":1998,"atk":134,"armor":16,"gold":382,"xp":340,"radius":0.65,"pattern":"guard","loot":7},
	{"name":"Zwiadowca Zaćmienia","pos":[3,12],"hp":2635,"atk":152,"armor":17,"gold":510,"xp":468,"radius":0.65,"pattern":"flank","loot":12},
	{"name":"Kapłan Zaćmienia","pos":[8,8],"hp":3230,"atk":179,"armor":18,"gold":638,"xp":595,"radius":0.65,"pattern":"drain","loot":14},
	{"name":"Władca Zaćmienia","pos":[13,13],"hp":7225,"atk":259,"armor":19,"gold":1275,"xp":1020,"radius":0.75,"pattern":"blizzard","loot":15},
	{"name":"Strażnik Kości Głębi","pos":[18,5],"hp":275,"atk":33,"armor":6,"gold":53,"xp":47,"radius":0.65,"pattern":"guard","loot":7},
	{"name":"Zwiadowca Kości Głębi","pos":[16,21],"hp":363,"atk":38,"armor":7,"gold":70,"xp":64,"radius":0.65,"pattern":"flank","loot":12},
	{"name":"Kapłan Kości Głębi","pos":[30,22],"hp":445,"atk":45,"armor":8,"gold":88,"xp":82,"radius":0.65,"pattern":"drain","loot":14},
	{"name":"Władca Kości Głębi","pos":[14,30],"hp":994,"atk":65,"armor":9,"gold":176,"xp":140,"radius":0.75,"pattern":"cleave","loot":15},
	{"name":"Strażnik Szronu Głębi","pos":[5,18],"hp":660,"atk":62,"armor":8,"gold":126,"xp":112,"radius":0.65,"pattern":"guard","loot":7},
	{"name":"Zwiadowca Szronu Głębi","pos":[21,16],"hp":870,"atk":70,"armor":9,"gold":168,"xp":154,"radius":0.65,"pattern":"flank","loot":12},
	{"name":"Kapłan Szronu Głębi","pos":[22,30],"hp":1067,"atk":82,"armor":10,"gold":211,"xp":197,"radius":0.65,"pattern":"drain","loot":14},
	{"name":"Władca Szronu Głębi","pos":[30,14],"hp":2387,"atk":119,"armor":11,"gold":421,"xp":337,"radius":0.75,"pattern":"blizzard","loot":15},
	{"name":"Strażnik Popiołu Głębi","pos":[18,5],"hp":1155,"atk":91,"armor":10,"gold":221,"xp":197,"radius":0.65,"pattern":"guard","loot":7},
	{"name":"Zwiadowca Popiołu Głębi","pos":[16,21],"hp":1523,"atk":104,"armor":11,"gold":295,"xp":270,"radius":0.65,"pattern":"flank","loot":12},
	{"name":"Kapłan Popiołu Głębi","pos":[30,22],"hp":1867,"atk":122,"armor":12,"gold":369,"xp":344,"radius":0.65,"pattern":"drain","loot":14},
	{"name":"Władca Popiołu Głębi","pos":[14,30],"hp":4177,"atk":177,"armor":13,"gold":737,"xp":590,"radius":0.75,"pattern":"inferno","loot":15},
	{"name":"Strażnik Topieli Głębi","pos":[5,18],"hp":1677,"atk":119,"armor":12,"gold":321,"xp":285,"radius":0.65,"pattern":"guard","loot":7},
	{"name":"Zwiadowca Topieli Głębi","pos":[21,16],"hp":2212,"atk":135,"armor":13,"gold":428,"xp":393,"radius":0.65,"pattern":"flank","loot":12},
	{"name":"Kapłan Topieli Głębi","pos":[22,30],"hp":2712,"atk":158,"armor":14,"gold":535,"xp":500,"radius":0.65,"pattern":"drain","loot":14},
	{"name":"Władca Topieli Głębi","pos":[30,14],"hp":6066,"atk":230,"armor":15,"gold":1071,"xp":856,"radius":0.75,"pattern":"tide","loot":15},
	{"name":"Strażnik Cierni Głębi","pos":[18,5],"hp":1980,"atk":133,"armor":14,"gold":379,"xp":337,"radius":0.65,"pattern":"guard","loot":7},
	{"name":"Zwiadowca Cierni Głębi","pos":[16,21],"hp":2611,"atk":151,"armor":15,"gold":505,"xp":463,"radius":0.65,"pattern":"flank","loot":12},
	{"name":"Kapłan Cierni Głębi","pos":[30,22],"hp":3201,"atk":178,"armor":16,"gold":632,"xp":590,"radius":0.65,"pattern":"drain","loot":14},
	{"name":"Władca Cierni Głębi","pos":[14,30],"hp":7160,"atk":258,"armor":17,"gold":1264,"xp":1011,"radius":0.75,"pattern":"inferno","loot":15},
	{"name":"Strażnik Zaćmienia Głębi","pos":[5,18],"hp":2337,"atk":150,"armor":16,"gold":448,"xp":398,"radius":0.65,"pattern":"guard","loot":7},
	{"name":"Zwiadowca Zaćmienia Głębi","pos":[21,16],"hp":3083,"atk":170,"armor":17,"gold":597,"xp":547,"radius":0.65,"pattern":"flank","loot":12},
	{"name":"Kapłan Zaćmienia Głębi","pos":[22,30],"hp":3779,"atk":200,"armor":18,"gold":746,"xp":696,"radius":0.65,"pattern":"drain","loot":14},
	{"name":"Władca Zaćmienia Głębi","pos":[30,14],"hp":8453,"atk":290,"armor":19,"gold":1492,"xp":1193,"radius":0.75,"pattern":"blizzard","loot":15}
]
const CHESTS=[
	{"pos":[5,4],"loot":0,"gold":20}, {"pos":[14,4],"loot":6,"gold":35},
	{"pos":[5,4],"loot":7,"gold":50}, {"pos":[14,4],"loot":13,"gold":65},
	{"pos":[5,4],"loot":14,"gold":80}, {"pos":[14,4],"loot":5,"gold":100},
	{"pos":[5,4],"loot":13,"gold":110},
	{"pos":[14,4],"loot":14,"gold":135},
	{"pos":[32,4],"loot":2,"gold":40},
	{"pos":[32,29],"loot":8,"gold":60},
	{"pos":[20,5],"loot":15,"gold":80},
	{"pos":[32,4],"loot":2,"gold":80},
	{"pos":[32,29],"loot":8,"gold":120},
	{"pos":[19,18],"loot":15,"gold":160},
	{"pos":[32,4],"loot":2,"gold":120},
	{"pos":[32,29],"loot":8,"gold":180},
	{"pos":[6,18],"loot":15,"gold":240},
	{"pos":[32,4],"loot":2,"gold":160},
	{"pos":[32,29],"loot":8,"gold":240},
	{"pos":[16,19],"loot":15,"gold":320},
	{"pos":[5,4],"loot":8,"gold":288},
	{"pos":[32,29],"loot":15,"gold":468},
	{"pos":[5,4],"loot":8,"gold":340},
	{"pos":[32,29],"loot":15,"gold":552},
	{"pos":[22,4],"loot":8,"gold":47},
	{"pos":[20,31],"loot":15,"gold":76},
	{"pos":[4,22],"loot":8,"gold":112},
	{"pos":[31,20],"loot":15,"gold":183},
	{"pos":[22,4],"loot":8,"gold":197},
	{"pos":[20,31],"loot":15,"gold":319},
	{"pos":[4,22],"loot":8,"gold":285},
	{"pos":[31,20],"loot":15,"gold":464},
	{"pos":[22,4],"loot":8,"gold":337},
	{"pos":[20,31],"loot":15,"gold":548},
	{"pos":[4,22],"loot":8,"gold":398},
	{"pos":[31,20],"loot":15,"gold":646}
]
const TRAPS=[
	{"pos":[7,3],"damage":15},{"pos":[3,8],"damage":22},{"pos":[11,8],"damage":26},
	{"pos":[7,3],"damage":26},{"pos":[3,7],"damage":34},{"pos":[10,8],"damage":40},
	{"pos":[7,4],"damage":40},{"pos":[3,8],"damage":48},{"pos":[10,8],"damage":55},
	{"pos":[7,3],"damage":55},
	{"pos":[3,8],"damage":61},
	{"pos":[11,8],"damage":70},
	{"pos":[19,12],"damage":18},
	{"pos":[27,20],"damage":24},
	{"pos":[20,26],"damage":30},
	{"pos":[11,26],"damage":36},
	{"pos":[19,12],"damage":36},
	{"pos":[27,20],"damage":48},
	{"pos":[20,26],"damage":60},
	{"pos":[11,26],"damage":72},
	{"pos":[19,12],"damage":54},
	{"pos":[27,20],"damage":72},
	{"pos":[20,26],"damage":90},
	{"pos":[11,26],"damage":108},
	{"pos":[19,12],"damage":72},
	{"pos":[27,20],"damage":96},
	{"pos":[20,26],"damage":120},
	{"pos":[11,26],"damage":144},
	{"pos":[7,3],"damage":108},
	{"pos":[27,20],"damage":180},
	{"pos":[7,3],"damage":128},
	{"pos":[27,20],"damage":212},
	{"pos":[19,13],"damage":18},
	{"pos":[25,21],"damage":29},
	{"pos":[13,19],"damage":42},
	{"pos":[21,25],"damage":70},
	{"pos":[19,13],"damage":74},
	{"pos":[25,21],"damage":123},
	{"pos":[13,19],"damage":107},
	{"pos":[21,25],"damage":178},
	{"pos":[19,13],"damage":126},
	{"pos":[25,21],"damage":211},
	{"pos":[13,19],"damage":149},
	{"pos":[21,25],"damage":249}
]
static func passable(dungeon:int,p:Vector2i)->bool:
	if dungeon<0 or dungeon>=MAPS.size() or p.x<=0 or p.y<=0 or p.x>=SIZE-1 or p.y>=SIZE-1:return false
	if dungeon>=6:
		var q:Vector2i=Vector2i(p.y,p.x) if dungeon%2==1 else p
		return LOWER_ROOMS.any(func(r):return r.has_point(q))
	return MAPS[dungeon].rooms.any(func(r):return r.has_point(p)) or DEEP_ROOMS.any(func(r):return r.has_point(p)) or (dungeon<4 and SIDE_ROOMS[dungeon].any(func(r):return r.has_point(p)))

static func grid(dungeon:int)->AStarGrid2D:
	var nav=AStarGrid2D.new()
	nav.region=Rect2i(0,0,SIZE,SIZE)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	nav.update()
	for y in range(SIZE):
		for x in range(SIZE):
			var p=Vector2i(x,y)
			nav.set_point_solid(p,not passable(dungeon,p))
	return nav

static func enemy_dungeon(i:int)->int:return 4+floori((i-40)/4.0) if i>=40 else floori(i/4.0) if i<16 else floori((i-16)/6.0)
static func chest_dungeon(i:int)->int:return 4+floori((i-20)/2.0) if i>=20 else floori(i/2.0) if i<8 else floori((i-8)/3.0)
static func trap_dungeon(i:int)->int:return 4+floori((i-28)/2.0) if i>=28 else floori(i/3.0) if i<12 else floori((i-12)/4.0)
static func enemy_ids(r:int)->Array:
	if r>=4:return Array(range(40+(r-4)*4,40+(r-3)*4))
	var ids:Array=Array(range(r*4,r*4+4))
	ids.append_array(Array(range(16+r*6,16+(r+1)*6)))
	return ids
static func chest_ids(r:int)->Array:
	if r>=4:return Array(range(20+(r-4)*2,20+(r-3)*2))
	var ids:Array=Array(range(r*2,r*2+2))
	ids.append_array(Array(range(8+r*3,8+(r+1)*3)))
	return ids
static func trap_ids(r:int)->Array:
	if r>=4:return Array(range(28+(r-4)*2,28+(r-3)*2))
	var ids:Array=Array(range(r*3,r*3+3))
	ids.append_array(Array(range(12+r*4,12+(r+1)*4)))
	return ids
static func is_boss(i:int)->bool:return (i-40)%4==3 if i>=40 else i%4==3 if i<16 else (i-16)%6==5
static func prerequisites(i:int)->Array:
	if not is_boss(i):return []
	var r:int=enemy_dungeon(i)
	if i<16:return Array(range(r*4,r*4+3))
	return enemy_ids(r).filter(func(j):return j!=i)
static func art_index(i:int)->int:
	return i if i<12 else (i*3+enemy_dungeon(i))%12
static func battle_id(i:int)->int:return 16+i if i<12 else EXTRA_BATTLE_OFFSET+i
static func is_battle(id:int)->bool:return (id>=16 and id<28) or (id>=EXTRA_BATTLE_OFFSET+12 and id<EXTRA_BATTLE_OFFSET+ENEMIES.size())
static func from_battle(id:int)->int:return id-16 if id<28 else id-EXTRA_BATTLE_OFFSET

# Floor identifiers 0–5 are entrances, 6–11 are lower floors. Old IDs never move.
const RUNES=[Vector2(4,3),Vector2(12,4),Vector2(28,24)]
const STAIR=Vector2(6,25)
const RUNE_NAMES=["Słońce","Księżyc","Gwiazda"]
const RUNE_ORDER=[[0,1,2],[1,2,0],[2,0,1],[1,0,2],[2,1,0],[0,2,1]]
static func realm(di:int)->int:return di if di<6 else di-6
static func entrance_boss(di:int)->int:return enemy_ids(di)[-1]
