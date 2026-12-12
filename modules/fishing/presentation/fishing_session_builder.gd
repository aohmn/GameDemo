extends RefCounted
class_name FishingSessionBuilder

const HudScript = preload("res://modules/fishing/presentation/fishing_hud.gd")
const ShadowScript = preload("res://modules/fishing/presentation/fishing_surface_shadow.gd")
const RopeScript = preload("res://modules/fishing/presentation/fishing_verlet_rope.gd")
const Config = preload("res://modules/fishing/config/fishing_config.gd")

static func build(root: Node3D) -> Dictionary:
    var result: Dictionary = {}
    var anchor := Node3D.new()
    root.add_child(anchor)
    result["fish_anchor"] = anchor
    var bobber := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = Config.BOBBER_RADIUS
    sphere.height = Config.BOBBER_RADIUS * Config.BOBBER_DIAMETER_MULTIPLIER
    bobber.mesh = sphere
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("#ed3438")
    bobber.material_override = material
    bobber.visible = false
    root.add_child(bobber)
    result["bobber"] = bobber
    var rope: FishingVerletRope = RopeScript.new() as FishingVerletRope
    rope.visible = false
    root.add_child(rope)
    result["rope"] = rope
    var shadow: FishingSurfaceShadow = ShadowScript.new() as FishingSurfaceShadow
    shadow.visible = false
    root.add_child(shadow)
    result["shadow"] = shadow
    var hud: FishingHUD = HudScript.new() as FishingHUD
    root.add_child(hud)
    hud.build()
    hud.hint_label.visible = false
    result["hud"] = hud
    return result
