extends Node3D

const BASE_SCENE: PackedScene = preload("res://modules/base/api/base_root.tscn")
const SHIP_SCENE: PackedScene = preload("res://modules/ship/api/ship_vessel.tscn")
const BERTH_ID: StringName = &"marina_berth_0"

var _base_root: BaseIslandRoot
var _base_api: BaseAPI
var _ship: ShipVessel
var _disembark_button: Button


func _ready() -> void:
    _base_root = BASE_SCENE.instantiate() as BaseIslandRoot
    if _base_root == null:
        push_error("GameRoot: BASE scene unavailable.")
        return
    add_child(_base_root)
    _base_api = _base_root.get_public_api()
    _ship = SHIP_SCENE.instantiate() as ShipVessel
    if _base_api == null or _ship == null:
        push_error("GameRoot: module API unavailable.")
        return
    add_child(_ship)
    var berth_position: Vector3 = _base_api.get_berth_world_position(BERTH_ID)
    var berth_heading: float = _base_api.get_berth_heading_degrees(BERTH_ID)
    if not _ship.moor_at_berth(BERTH_ID, berth_position, berth_heading):
        push_error("GameRoot: SHIP could not moor at BASE berth.")
        return
    _ship.set_controls_enabled(false)
    _ship.set_camera_active(false)
    _base_api.set_player_camera_active(true)
    _base_api.boarding_requested.connect(_on_boarding_requested)
    _ship.disembark_requested.connect(_on_disembark_requested)
    _build_disembark_button()


func _process(_delta: float) -> void:
    if _disembark_button != null and _ship != null:
        _disembark_button.visible = _ship.is_onboard()


func _build_disembark_button() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 20
    add_child(layer)
    _disembark_button = Button.new()
    _disembark_button.text = "XUỐNG BẾN"
    _disembark_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    _disembark_button.position = Vector2(-244.0, -92.0)
    _disembark_button.custom_minimum_size = Vector2(208.0, 64.0)
    _disembark_button.add_theme_font_size_override("font_size", 20)
    _disembark_button.visible = false
    _disembark_button.pressed.connect(_request_disembark)
    layer.add_child(_disembark_button)


func _on_boarding_requested(berth_id: StringName, dock_position: Vector3) -> void:
    if not _ship.request_boarding(berth_id, dock_position):
        return
    var previous_position: Vector3 = _base_api.get_player_world_position()
    var deck_position: Vector3 = _ship.get_boarding_world_position()
    if deck_position == Vector3.ZERO or not _base_api.set_player_world_position(deck_position):
        _ship.cancel_pending_transition()
        return
    if not _base_api.set_player_handoff_active(true):
        _base_api.set_player_world_position(previous_position)
        _ship.cancel_pending_transition()
        return
    if not _base_api.set_player_camera_active(false):
        _base_api.set_player_handoff_active(false)
        _base_api.set_player_world_position(previous_position)
        _ship.cancel_pending_transition()
        return
    if not _ship.confirm_boarding(berth_id, dock_position):
        _base_api.set_player_camera_active(true)
        _base_api.set_player_handoff_active(false)
        _base_api.set_player_world_position(previous_position)
        _ship.cancel_pending_transition()
        return
    _ship.set_camera_active(true)
    _ship.set_controls_enabled(true)


func _request_disembark() -> void:
    if _ship != null:
        _ship.request_disembark()


func _on_disembark_requested(berth_id: StringName, dock_position: Vector3) -> void:
    if berth_id != BERTH_ID or not _base_api.has_berth(berth_id):
        _ship.cancel_pending_transition()
        return
    var safe_position: Vector3 = _base_api.get_disembark_position(berth_id)
    if not dock_position.is_equal_approx(safe_position):
        _ship.cancel_pending_transition()
        return
    var previous_position: Vector3 = _base_api.get_player_world_position()
    if not _base_api.set_player_world_position(safe_position):
        _ship.cancel_pending_transition()
        return
    if not _base_api.set_player_handoff_active(false):
        _base_api.set_player_world_position(previous_position)
        _ship.cancel_pending_transition()
        return
    _base_api.set_player_camera_active(true)
    if not _ship.confirm_disembark():
        _base_api.set_player_camera_active(false)
        _base_api.set_player_handoff_active(true)
        _base_api.set_player_world_position(previous_position)
        _ship.cancel_pending_transition()
        return
    _ship.set_camera_active(false)
    _ship.set_controls_enabled(false)
