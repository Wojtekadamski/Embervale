extends RefCounted
## One collision authority for mouse, touch, controller and dungeon movement.
static func clear_cell(nav:AStarGrid2D,p:Vector2i)->bool:
	return nav.region.has_point(p) and not nav.is_point_solid(p)

static func segment_clear(nav:AStarGrid2D,a:Vector2,b:Vector2)->bool:
	var prev:Vector2i=Vector2i(a.round())
	if not clear_cell(nav,prev):return false
	var steps:int=maxi(1,ceili(a.distance_to(b)*12.0))
	for j in range(1,steps+1):
		var cell:Vector2i=Vector2i(a.lerp(b,float(j)/steps).round())
		if not clear_cell(nav,cell):return false
		# No diagonally squeezing between two blocked corners.
		if cell.x!=prev.x and cell.y!=prev.y:
			if not clear_cell(nav,Vector2i(cell.x,prev.y)) or not clear_cell(nav,Vector2i(prev.x,cell.y)):return false
		prev=cell
	return true

static func nearest(nav:AStarGrid2D,p:Vector2)->Vector2:
	var q:Vector2i=Vector2i(p.round()).clamp(nav.region.position+Vector2i.ONE,nav.region.end-Vector2i(2,2))
	if clear_cell(nav,q):return p.clamp(Vector2(nav.region.position+Vector2i.ONE),Vector2(nav.region.end-Vector2i(2,2)))
	var best:Vector2=Vector2(q)
	var best_d:float=INF
	for dy in range(-4,5):
		for dx in range(-4,5):
			var tile:Vector2i=q+Vector2i(dx,dy)
			if clear_cell(nav,tile) and Vector2(tile).distance_squared_to(p)<best_d:
				best=Vector2(tile)
				best_d=best.distance_squared_to(p)
	return best

static func route(nav:AStarGrid2D,start:Vector2,goal:Vector2,allow_direct:bool=true)->Array:
	if not clear_cell(nav,Vector2i(start.round())) or not clear_cell(nav,Vector2i(goal.round())):return []
	if (allow_direct or start.round()==goal.round()) and segment_clear(nav,start,goal):return [goal]
	var points:Array=[]
	for cell in nav.get_id_path(Vector2i(start.round()),Vector2i(goal.round())):
		var p=Vector2(cell)
		if points.is_empty() and p.distance_to(start)<.001:continue
		points.append(p)
	if points.is_empty():return []
	if not segment_clear(nav,points[-1],goal):return []
	if points[-1].distance_to(goal)>.001:points.append(goal)
	return points

static func step(nav:AStarGrid2D,start:Vector2,goal:Vector2,budget:float)->Vector2:
	var next:Vector2=start.move_toward(goal,maxf(0,budget))
	return next if segment_clear(nav,start,next) else start
