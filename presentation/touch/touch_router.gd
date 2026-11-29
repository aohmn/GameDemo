extends Node
## Đường xử lý chạm DUY NHẤT cho HUD (bỏ nối đôi pressed + touch helper).
## Tự tìm Button dưới ngón tay, phát tín hiệu `pressed` khi nhả, theo dõi từng ngón
## nên giữ joystick bằng ngón 1 vẫn bấm được nút bằng ngón 2.

const MIN_TOUCH: float = 44.0
const TAP_MAX_DIST: float = 14.0

var _root: Control
var _touches: Dictionary = {}


func setup(root_control: Control) -> void:
	_root = root_control
	if _root == null:
		return
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enforce_min_sizes(_root)
	var tree: SceneTree = get_tree()
	if tree != null and not tree.node_added.is_connected(_on_node_added):
		tree.node_added.connect(_on_node_added)


## Mọi nút trong HUD phải cao/rộng tối thiểu 44 px, kể cả nút tạo muộn.
func enforce_min_sizes(node: Node) -> void:
	if node is Button:
		var btn := node as Button
		var cur: Vector2 = btn.custom_minimum_size
		btn.custom_minimum_size = Vector2(maxf(MIN_TOUCH, cur.x), maxf(MIN_TOUCH, cur.y))
	for child in node.get_children():
		enforce_min_sizes(child)


func _on_node_added(node: Node) -> void:
	if _root == null or not is_instance_valid(_root):
		return
	if node is Button and _root.is_ancestor_of(node):
		enforce_min_sizes(node)


func _input(event: InputEvent) -> void:
	if _root == null or not is_instance_valid(_root) or not _root.is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if _press(touch.index, touch.position):
				get_viewport().set_input_as_handled()
		elif _release(touch.index, touch.position):
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		_track_move((event as InputEventScreenDrag).index, (event as InputEventScreenDrag).position)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if _press(-1, mb.position):
					get_viewport().set_input_as_handled()
			elif _release(-1, mb.position):
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _touches.has(-1):
		_track_move(-1, (event as InputEventMouseMotion).position)


func _press(index: int, pos: Vector2) -> bool:
	if _touches.has(index):
		return false
	var btn: Button = _find_button(_root, pos)
	if btn == null:
		return false
	_touches[index] = {"btn": btn, "start": pos, "moved": false}
	btn.modulate = Color(0.78, 0.78, 0.78)
	return true


func _release(index: int, pos: Vector2) -> bool:
	if not _touches.has(index):
		return false
	var entry: Dictionary = _touches[index]
	_touches.erase(index)
	var btn: Button = entry["btn"] as Button
	if btn == null or not is_instance_valid(btn):
		return true
	btn.modulate = Color.WHITE
	var start: Vector2 = entry["start"]
	var moved: bool = bool(entry["moved"]) or pos.distance_to(start) > TAP_MAX_DIST
	if moved or not btn.is_visible_in_tree() or btn.disabled:
		return true
	if btn.get_global_rect().has_point(pos) and not _covered(btn, pos):
		btn.emit_signal("pressed")
	return true


func _track_move(index: int, pos: Vector2) -> void:
	if not _touches.has(index):
		return
	var entry: Dictionary = _touches[index]
	var start: Vector2 = entry["start"]
	if pos.distance_to(start) > TAP_MAX_DIST:
		entry["moved"] = true


func _find_button(node: Node, pos: Vector2) -> Button:
	var count: int = node.get_child_count()
	for i in range(count - 1, -1, -1):
		var child: Node = node.get_child(i)
		if child is CanvasItem and not (child as CanvasItem).is_visible_in_tree():
			continue
		if child is Button:
			var btn := child as Button
			if not btn.disabled and btn.mouse_filter != Control.MOUSE_FILTER_IGNORE:
				if btn.get_global_rect().has_point(pos) and not _covered(btn, pos):
					return btn
		var found: Button = _find_button(child, pos)
		if found != null:
			return found
	return null


## Nút bị lớp phủ STOP phía trên che thì không nhận chạm.
func _covered(btn: Control, pos: Vector2) -> bool:
	var cur: Node = btn
	while cur != null and cur.get_parent() != null:
		var parent: Node = cur.get_parent()
		if parent is Window:
			break
		for i in range(cur.get_index() + 1, parent.get_child_count()):
			var sib: Node = parent.get_child(i)
			if sib is Control:
				var ctrl := sib as Control
				if ctrl.is_visible_in_tree() and ctrl.mouse_filter == Control.MOUSE_FILTER_STOP:
					if ctrl.get_global_rect().has_point(pos):
						return true
		cur = parent
	return false
