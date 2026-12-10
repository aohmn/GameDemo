extends RefCounted

static func build(parent: Node3D) -> Camera3D:
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color("#092D3A")
    sky_material.sky_horizon_color = Color("#164A50")
    sky_material.ground_bottom_color = Color("#071D27")
    sky_material.ground_horizon_color = Color("#123A40")
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color("#4B8790")
    environment.ambient_light_energy = 0.42
    environment.fog_enabled = true
    environment.fog_light_color = Color("#174B52")
    environment.fog_density = 0.035
    environment.glow_enabled = true
    environment.glow_intensity = 1.25
    environment.glow_bloom = 0.18
    var world := WorldEnvironment.new()
    world.environment = environment
    parent.add_child(world)
    _add_lights(parent)
    _add_floor(parent)
    _add_particles(parent)
    var camera := Camera3D.new()
    camera.fov = 42.0
    parent.add_child(camera)
    return camera

static func _add_lights(parent: Node3D) -> void:
    var key := DirectionalLight3D.new()
    key.rotation_degrees = Vector3(-48.0, -28.0, 18.0)
    key.light_color = Color("#F6D7A0")
    key.light_energy = 1.8
    key.shadow_enabled = true
    parent.add_child(key)
    var rim := DirectionalLight3D.new()
    rim.rotation_degrees = Vector3(-12.0, 155.0, 0.0)
    rim.light_color = Color("#58C7D0")
    rim.light_energy = 2.2
    parent.add_child(rim)

static func _add_floor(parent: Node3D) -> void:
    var floor := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(70.0, 70.0)
    floor.mesh = plane
    floor.position.y = -4.15
    var sand := StandardMaterial3D.new()
    sand.albedo_color = Color("#75664B")
    sand.roughness = 1.0
    floor.material_override = sand
    parent.add_child(floor)
    for i in range(35):
        var rock := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(0.3 + float(i % 4) * 0.2, 0.12 + float(i % 3) * 0.1, 0.35)
        rock.mesh = box
        rock.position = Vector3(float((i * 17) % 28 - 14), -4.0, float((i * 11) % 24 - 12))
        rock.rotation.y = float(i) * 0.7
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color("#5A5946")
        rock.material_override = mat
        parent.add_child(rock)

static func _add_particles(parent: Node3D) -> void:
    var particles := GPUParticles3D.new()
    particles.amount = 240
    particles.lifetime = 12.0
    var process := ParticleProcessMaterial.new()
    process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
    process.emission_box_extents = Vector3(12.0, 7.0, 12.0)
    process.direction = Vector3(0.0, 1.0, 0.0)
    process.spread = 28.0
    process.initial_velocity_min = 0.04
    process.initial_velocity_max = 0.22
    process.gravity = Vector3(0.0, 0.015, 0.0)
    particles.process_material = process
    var mote := SphereMesh.new()
    mote.radius = 0.025
    mote.height = 0.05
    var mote_mat := StandardMaterial3D.new()
    mote_mat.albedo_color = Color("#A8D7C7")
    mote_mat.emission_enabled = true
    mote_mat.emission = Color("#397C78")
    mote.material = mote_mat
    particles.draw_pass_1 = mote
    parent.add_child(particles)
