extends RefCounted
const SIZE=17
# Three handcrafted labyrinths. Rooms and corridors are actual traversable cells.
const MAPS=[
	{"name":"Krypta Bez Imion","entry":[8,5],"required":0,"desc":"Pod dawną kaplicą nekromanta pilnuje skarbu zakonu.","rooms":[Rect2i(1,1,5,5),Rect2i(10,1,6,6),Rect2i(1,10,6,6),Rect2i(10,10,6,6),Rect2i(6,6,5,5),Rect2i(5,3,6,2),Rect2i(3,5,2,6),Rect2i(6,7,5,2),Rect2i(11,6,2,5),Rect2i(5,11,6,2)]},
	{"name":"Lodowe Katakumby","entry":[18,15],"required":6,"desc":"Pod srebrną bramą śpi pradawny lodowy smok.","rooms":[Rect2i(1,1,5,5),Rect2i(8,2,8,4),Rect2i(2,8,5,7),Rect2i(10,9,6,7),Rect2i(7,7,4,4),Rect2i(5,3,4,2),Rect2i(3,5,2,4),Rect2i(6,9,5,2),Rect2i(10,5,2,5),Rect2i(11,7,3,3)]},
	{"name":"Piekielna Kuźnia","entry":[20,6],"required":11,"desc":"W głębi ruin płonie kuźnia potężnego strażnika przepaści.","rooms":[Rect2i(1,1,5,5),Rect2i(10,1,6,5),Rect2i(1,11,6,5),Rect2i(10,10,6,6),Rect2i(6,7,5,3),Rect2i(3,5,2,7),Rect2i(5,4,6,1),Rect2i(9,4,2,4),Rect2i(9,9,3,3),Rect2i(6,12,5,2)]}
]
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
	{"name":"Strażnik Piekielnej Kuźni","pos":[13,13],"hp":2850,"atk":145,"armor":16,"gold":600,"xp":560,"radius":0.75,"pattern":"inferno","loot":10}
]
const CHESTS=[
	{"pos":[5,4],"loot":0,"gold":20}, {"pos":[14,4],"loot":6,"gold":35},
	{"pos":[5,4],"loot":7,"gold":50}, {"pos":[14,4],"loot":13,"gold":65},
	{"pos":[5,4],"loot":14,"gold":80}, {"pos":[14,4],"loot":5,"gold":100}
]
const TRAPS=[
	{"pos":[7,3],"damage":15},{"pos":[3,8],"damage":22},{"pos":[11,8],"damage":26},
	{"pos":[7,3],"damage":26},{"pos":[3,7],"damage":34},{"pos":[10,8],"damage":40},
	{"pos":[7,4],"damage":40},{"pos":[3,8],"damage":48},{"pos":[10,8],"damage":55}
]
static func passable(dungeon:int,p:Vector2i)->bool:
	if dungeon<0 or dungeon>=MAPS.size() or p.x<=0 or p.y<=0 or p.x>=SIZE-1 or p.y>=SIZE-1:return false
	return MAPS[dungeon].rooms.any(func(r):return r.has_point(p))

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

static func enemy_dungeon(i:int)->int:return floori(i/4.0)
static func chest_dungeon(i:int)->int:return floori(i/2.0)
static func trap_dungeon(i:int)->int:return floori(i/3.0)
