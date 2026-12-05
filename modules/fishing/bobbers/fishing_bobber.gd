# gdlint: disable=max-file-lines
class_name FishingBobber
extends Node3D

const BOBBER_HEIGHT: float = 0.04
const BOBBER_AMPLITUDE: float = 0.025
const BOBBER_SPEED: float = 3.2
const BITE_DIP: float = 0.08
const BITE_DIP_SPEED: float = 11.0
const DIP_DURATION: float = 0.22

var bobber_id: StringName = &"bobber_cork"
var _body_mesh: MeshInstance3D
var _tip_mesh: MeshInstance3D
var _body_material: StandardMaterial3D
var _tip_material: StandardMaterial3D
var _splash: CPUParticles3D
var _target_position: Vector3 = Vector3.ZERO
var _is_active: bool = false
var _bite_active: bool = false
var _time: float = 0.0
var _dip_timer: float = 0.0


func _ready() -> void:
	_build_model()
	_build_splash()
	set_active(false)


func configure(id: StringName, data: BobberData) -> void:
	bobber_id = id
	if data == null:
		return
	if _body_material != null:
		_body_material.albedo_color = data.bobber_color
	if _tip_material != null:
		_tip_material.albedo_color = data.bobber_tip_color
	if _body_mesh != null:
		_body_mesh.scale = Vector3.ONE * data.bobber_scale


func set_active(active: bool, target_position: Vector3 = Vector3.ZERO) -> void:
	_is_active = active
	_bite_active = false
	_time = 0.0
	_dip_timer = 0.0
	if active:
		_target_position = target_position
	if _body_mesh != null:
		_body_mesh.visible = active
		if active:
			_body_mesh.global_position = _target_position + Vector3.UP * BOBBER_HEIGHT


func set_bite_active(active: bool) -> void:
	_bite_active = active
	if active:
		trigger_splash()


func trigger_dip() -> void:
	_dip_timer = DIP_DURATION


func trigger_splash() -> void:
	if _splash == null:
		return
	_splash.global_position = get_world_position()
	_splash.restart()
	_splash.emitting = true


func play_animation(anim_name: StringName) -> void:
	match anim_name:
		&"idle":
			_bite_active = false
		&"bite":
			set_bite_active(true)
		&"dip":
			trigger_dip()
		&"splash":
			trigger_splash()


func get_world_position() -> Vector3:
	if _body_mesh != null and _body_mesh.visible:
		return _body_mesh.global_position
	return _target_position + Vector3.UP * BOBBER_HEIGHT


func _process(delta: float) -> void:
	if not _is_active or _body_mesh == null:
		return
	_time += delta
	if _dip_timer > 0.0:
		_dip_timer = maxf(0.0, _dip_timer - delta)
	var dip: float = BITE_DIP * absf(sin(_time * BITE_DIP_SPEED)) if _bite_active else 0.0
	var extra_dip: float = 0.09 * (_dip_timer / DIP_DURATION) if _dip_timer > 0.0 else 0.0
	var wave: float = sin(_time * BOBBER_SPEED) * BOBBER_AMPLITUDE
	_body_mesh.global_position = _target_position + Vector3.UP * (BOBBER_HEIGHT + wave - dip - extra_dip)


func _build_model() -> void:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 10
	sphere.rings = 6
	sphere.radius = 0.065
	sphere.height = 0.12
	_body_material = StandardMaterial3D.new()
	_body_material.albedo_color = Color(0.94, 0.27, 0.12, 1.0)
	_body_material.roughness = 0.35
	_body_mesh = MeshInstance3D.new()
	_body_mesh.name = "BobberBody"
	_body_mesh.mesh = sphere
	_body_mesh.material_override = _body_material
	_body_mesh.top_level = true
	add_child(_body_mesh)

	var tip := CylinderMesh.new()
	tip.radial_segments = 6
	tip.top_radius = 0.012
	tip.bottom_radius = 0.016
	tip.height = 0.08
	_tip_material = StandardMaterial3D.new()
	_tip_material.albedo_color = Color(0.96, 0.94, 0.88, 1.0)
	_tip_material.roughness = 0.4
	_tip_mesh = MeshInstance3D.new()
	_tip_mesh.name = "BobberTip"
	_tip_mesh.mesh = tip
	_tip_mesh.material_override = _tip_material
	_tip_mesh.position = Vector3(0.0, 0.07, 0.0)
	_body_mesh.add_child(_tip_mesh)


func _build_splash() -> void:
	_splash = CPUParticles3D.new()
	_splash.name = "BobberSplash"
	_splash.emitting = false
	_splash.one_shot = true
	_splash.amount = 10
	_splash.lifetime = 0.35
	_splash.explosiveness = 0.9
	_splash.direction = Vector3.UP
	_splash.spread = 50.0
	_splash.initial_velocity_min = 1.2
	_splash.initial_velocity_max = 2.4
	_splash.gravity = Vector3(0.0, -9.8, 0.0)
	_splash.top_level = true
	var drop := SphereMesh.new()
	drop.radial_segments = 6
	drop.rings = 4
	drop.radius = 0.025
	drop.height = 0.05
	_splash.mesh = drop
	add_child(_splash)
