extends RefCounted
## Controller navigation uses the same enabled hit rectangles as touch. It emits
## only IDs from the current rendered surface, never actions hidden by a modal.
const DEADZONE=.22
const NAV_THRESHOLD=.65
const NAV_RELEASE=.35
var active_device:int=-1
var visible:bool=false
var focus_id:String=""
var focus_rect:Rect2=Rect2()
var _context:String=""
var _pressed:Dictionary={}
var _axis_latched:Dictionary={}
var _awaiting_draw:bool=false

func _init():
	Input.joy_connection_changed.connect(_connection_changed)

func _connection_changed(device:int,connected:bool):
	if connected:return
	var prefix:String=str(device)+":"
	for key in _pressed.keys():
		if String(key).begins_with(prefix):_pressed.erase(key)
	for key in _axis_latched.keys():
		if String(key).begins_with(prefix):_axis_latched.erase(key)
	if active_device==device:active_device=-1
	if Input.get_connected_joypads().is_empty():reset_focus()

func reset_focus():
	visible=false
	focus_id=""
	focus_rect=Rect2()
	_awaiting_draw=false

func device_for(connected:Array)->int:
	if active_device in connected:return active_device
	return int(connected[0]) if not connected.is_empty() else -1

func movement(connected:Array=Input.get_connected_joypads(),reader:Callable=Callable())->Vector2:
	var device:int=device_for(connected)
	if device<0:return Vector2.ZERO
	var axis:Callable=reader if reader.is_valid() else Callable(Input,"get_joy_axis")
	var raw=Vector2(float(axis.call(device,JOY_AXIS_LEFT_X)),float(axis.call(device,JOY_AXIS_LEFT_Y)))
	return raw.limit_length(1.0) if raw.length()>=DEADZONE else Vector2.ZERO

func find_button(buttons:Array,id:String)->Dictionary:
	for b in buttons:
		if String(b.id)==id:return b
	return {}

func default_button(buttons:Array,context:String)->Dictionary:
	# Prefer continuing play over the modal close/skip buttons.
	var preferred:Array=["prologue_next"] if context=="prologue" else ["battle_basic","battle_class","battle_guard","battle_auto"] if context.begins_with("combat") else ["party","journal","help"] if context=="world" else []
	for id in preferred:
		var button:Dictionary=find_button(buttons,id)
		if not button.is_empty():return button
	if context=="intro":
		for j in range(buttons.size()-1,-1,-1):
			if buttons[j].id=="close":return buttons[j]
	for b in buttons:
		if b.id!="close":return b
	return buttons[0] if not buttons.is_empty() else {}

func select_button(b:Dictionary):
	if b.is_empty():
		focus_id="";focus_rect=Rect2()
	else:
		focus_id=String(b.id);focus_rect=b.rect

func current(buttons:Array)->Dictionary:
	# Several visual subrectangles can share an ID; select the same physical
	# rectangle when possible (e.g. inventory cards with multiple hit areas).
	for b in buttons:
		if b.id==focus_id and b.rect==focus_rect:return b
	return find_button(buttons,focus_id)

func sync(buttons:Array,context:String):
	_awaiting_draw=false
	if not visible:return
	if context!=_context:
		_context=context
		select_button(default_button(buttons,context))
	else:
		var old:Dictionary=current(buttons)
		select_button(default_button(buttons,context) if old.is_empty() else old)

func navigate(buttons:Array,direction:Vector2):
	if buttons.is_empty():return
	var b:Dictionary=current(buttons)
	if b.is_empty():select_button(default_button(buttons,_context));return
	var origin:Vector2=b.rect.get_center()
	var best:Dictionary={}
	var score:float=INF
	for candidate in buttons:
		if candidate.id==b.id and candidate.rect==b.rect:continue
		var delta:Vector2=candidate.rect.get_center()-origin
		var along:float=delta.dot(direction)
		if along<1.0:continue
		var across:float=absf(delta.cross(direction))
		# Prefer candidates in the same row/column without making diagonal
		# choices impossible. No wrap: a held direction cannot jump across lists.
		var rank:float=along+across*2.35+across*across/maxf(along,1.0)*.35
		if rank<score:
			score=rank;best=candidate
	if not best.is_empty():select_button(best)

func _activate(id:String,buttons:Array)->String:
	if id.is_empty() or find_button(buttons,id).is_empty():return ""
	_awaiting_draw=true
	return id

func handle(event:InputEvent,buttons:Array,context:String,auto_playing:bool=false)->String:
	if event is InputEventJoypadMotion:
		if event.axis not in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:return ""
		if absf(event.axis_value)>DEADZONE:active_device=event.device;visible=true
		var key:String=str(event.device)+":"+str(event.axis)
		if absf(event.axis_value)<NAV_RELEASE:_axis_latched.erase(key);return ""
		if context=="world" or absf(event.axis_value)<NAV_THRESHOLD or _axis_latched.has(key) or _awaiting_draw:return ""
		_axis_latched[key]=true
		var direction:Vector2=Vector2(signf(event.axis_value),0) if event.axis==JOY_AXIS_LEFT_X else Vector2(0,signf(event.axis_value))
		if context!=_context or focus_id.is_empty():sync(buttons,context)
		navigate(buttons,direction)
		return ""
	if not event is InputEventJoypadButton:return ""
	var key:String=str(event.device)+":"+str(event.button_index)
	if not event.pressed:
		_pressed.erase(key)
		return ""
	if _pressed.has(key):return ""
	_pressed[key]=true
	active_device=event.device
	visible=true
	if _awaiting_draw:return ""
	if context!=_context or current(buttons).is_empty():sync(buttons,context)
	match event.button_index:
		JOY_BUTTON_DPAD_UP:navigate(buttons,Vector2.UP)
		JOY_BUTTON_DPAD_DOWN:navigate(buttons,Vector2.DOWN)
		JOY_BUTTON_DPAD_LEFT:navigate(buttons,Vector2.LEFT)
		JOY_BUTTON_DPAD_RIGHT:navigate(buttons,Vector2.RIGHT)
		JOY_BUTTON_A:return _activate(focus_id,buttons)
		JOY_BUTTON_B:
			if context=="prologue":return _activate("prologue_prev",buttons)
			if not context.begins_with("combat") and context!="world":return _activate("close",buttons)
		JOY_BUTTON_START:
			if context=="prologue":return _activate("prologue_pause",buttons)
			if context=="world":return _activate("help",buttons)
			if context.begins_with("combat") and auto_playing:return _activate("battle_auto",buttons)
			if not context.begins_with("combat"):return _activate("close",buttons)
		JOY_BUTTON_X:
			if context.begins_with("combat"):return _activate("battle_basic",buttons)
		JOY_BUTTON_Y:
			if context.begins_with("combat"):return _activate("battle_class",buttons)
		JOY_BUTTON_LEFT_SHOULDER:
			if context.begins_with("combat"):return _activate("battle_weapon",buttons)
		JOY_BUTTON_RIGHT_SHOULDER:
			if context.begins_with("combat"):return _activate("battle_guard",buttons)
	return ""

func hint(context:String)->String:
	if context.begins_with("combat"):return "D-pad: cel  •  A: wybierz  •  X: atak  •  Y: zdolność  •  LB: broń  •  RB: blok  •  START: zatrzymaj AUTO"
	if context=="world":return "Lewy drążek: ruch  •  D-pad: wybór  •  A: interakcja  •  START: pomoc"
	if context=="prologue":return "D-pad: wybór  •  A: zatwierdź  •  B: poprzednia scena  •  START: pauza"
	return "D-pad / drążek: wybór  •  A: zatwierdź  •  B / START: zamknij"
