extends RefCounted
class_name FishingWorldBuilder

var fish_anchor: Node3D
var camera: Camera3D
var bobber: Node3D
var line: MeshInstance3D
var rod_tip: Vector3
var environment: Environment
var waves: Array[MeshInstance3D] = []
var rays: Array[MeshInstance3D] = []

func build(root: Node3D) -> void:
    _create_environment(root)
    _create_water(root)
    _create_boat(root)
    _create_bobber(root)
    _create_camera(root)
    fish_anchor = Node3D.new()
    fish_anchor.position = Vector3(2.0, -3.0, -5.5)
    root.add_child(fish_anchor)
    _create_rays(root)

func _create_environment(root: Node3D) -> void:
    var world := WorldEnvironment.new()
    environment = Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.08, 0.25, 0.43)
    sky_material.sky_horizon_color = Color(0.95, 0.58, 0.32)
    sky_material.ground_bottom_color = Color(0.04, 0.12, 0.2)
    sky_material.ground_horizon_color = Color(0.58, 0.38, 0.25)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.ambient_light_energy = 0.8
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.68, 0.79, 0.82)
    environment.fog_density = 0.003
    world.environment = environment
    root.add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
    sun.light_color = Color(1.0, 0.78, 0.56)
    sun.light_energy = 1.45
    sun.shadow_enabled = true
    root.add_child(sun)

func _create_water(root: Node3D) -> void:
    var water := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(80.0, 80.0)
    water.mesh = plane
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.025, 0.28, 0.38)
    material.metallic = 0.18
    material.roughness = 0.24
    material.uv1_scale = Vector3(8.0, 8.0, 8.0)
    water.material_override = material
    root.add_child(water)
    for i in range(9):
        var wave := _add_box(root, Vector3(2.4 + float(i % 3), 0.012, 0.06), Vector3(-8.0 + float(i) * 2.0, 0.035, -7.0 + float(i % 3) * 4.0), Color(0.65, 0.87, 0.88, 0.22))
        (wave.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        waves.append(wave)

func _create_boat(root: Node3D) -> void:
    var boat := Node3D.new()
    boat.position = Vector3(-2.6, 0.35, 0.0)
    root.add_child(boat)
    _add_box(boat, Vector3(4.6, 0.62, 1.8), Vector3.ZERO, Color(0.28, 0.14, 0.08))
    _add_box(boat, Vector3(4.0, 0.16, 1.55), Vector3(0.0, 0.39, 0.0), Color(0.66, 0.39, 0.18))
    _add_box(boat, Vector3(0.85, 0.8, 0.95), Vector3(-0.75, 0.82, 0.0), Color(0.82, 0.7, 0.48))
    _add_box(boat, Vector3(0.92, 0.16, 1.0), Vector3(-0.75, 1.3, 0.0), Color(0.13, 0.28, 0.34))
    _add_box(boat, Vector3(0.42, 0.7, 0.42), Vector3(0.82, 0.83, 0.0), Color(0.18, 0.34, 0.48))
    _add_box(boat, Vector3(0.48, 0.48, 0.48), Vector3(0.82, 1.42, 0.0), Color(0.72, 0.48, 0.31))
    _add_box(boat, Vector3(0.58, 0.15, 0.58), Vector3(0.82, 1.72, 0.0), Color(0.12, 0.2, 0.25))
    _add_box(boat, Vector3(0.18, 0.52, 0.18), Vector3(1.25, 1.35, 0.0), Color(0.25, 0.16, 0.1))
    rod_tip = boat.position + Vector3(1.55, 2.15, -0.35)
    var rod := _add_box(boat, Vector3(0.08, 2.3, 0.08), Vector3(1.25, 2.05, -0.35), Color(0.12, 0.11, 0.09))
    rod.rotation.z = -0.45

func _create_bobber(root: Node3D) -> void:
    bobber = Node3D.new()
    bobber.position = Vector3(-0.6, 0.2, -1.2)
    root.add_child(bobber)
    var mesh := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.17
    sphere.height = 0.34
    mesh.mesh = sphere
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(1.0, 0.35, 0.08)
    material.roughness = 0.35
    mesh.material_override = material
    bobber.add_child(mesh)
    _add_box(bobber, Vector3(0.22, 0.08, 0.22), Vector3(0.0, 0.08, 0.0), Color(1.0, 0.9, 0.68))
    line = MeshInstance3D.new()
    var rope := CylinderMesh.new()
    rope.top_radius = 0.012
    rope.bottom_radius = 0.012
    rope.height = 1.0
    line.mesh = rope
    var rope_material := StandardMaterial3D.new()
    rope_material.albedo_color = Color(0.1, 0.12, 0.12)
    line.material_override = rope_material
    root.add_child(line)

func _create_camera(root: Node3D) -> void:
    camera = Camera3D.new()
    camera.position = Vector3(0.0, 7.0, 14.0)
    camera.fov = 48.0
    root.add_child(camera)
    camera.look_at(Vector3(0.0, 0.0, -2.0), Vector3.UP)
    camera.current = true

func _create_rays(root: Node3D) -> void:
    for i in range(3):
        var ray := MeshInstance3D.new()
        var cone := CylinderMesh.new()
        cone.top_radius = 0.04
        cone.bottom_radius = 0.72
        cone.height = 7.0
        ray.mesh = cone
        var material := StandardMaterial3D.new()
        material.albedo_color = Color(0.55, 0.83, 0.92, 0.075)
        material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        ray.material_override = material
        ray.position = Vector3(-3.0 + float(i) * 3.0, -3.3, -3.0)
        ray.visible = false
        root.add_child(ray)
        rays.append(ray)

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var part := MeshInstance3D.new()
    part.mesh = mesh
    part.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.78
    part.material_override = material
    parent.add_child(part)
    return part
