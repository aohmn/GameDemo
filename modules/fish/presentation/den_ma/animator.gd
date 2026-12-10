extends Node3D
class_name DenMaAnimator

var fish_root: Node3D
var body: Node3D
var jaw: Node3D
var mouth: Node3D
var fins: Array[Node3D] = []
var lanterns: Array[Node3D] = []
var lights: Array[OmniLight3D] = []
var attack: bool = false
var elapsed: float = 0.0

func configure(root: Node3D, body_part: Node3D, jaw_part: Node3D, mouth_part: Node3D, fin_parts: Array[Node3D], lure_pivots: Array[Node3D], lure_lights: Array[OmniLight3D]) -> void:
    fish_root = root
    body = body_part
    jaw = jaw_part
    mouth = mouth_part
    fins = fin_parts
    lanterns = lure_pivots
    lights = lure_lights
    set_attack(false)

func set_attack(active: bool) -> void:
    attack = active
    if is_instance_valid(mouth):
        mouth.visible = true
        mouth.scale.y = 1.0 if active else 0.28
    for light in lights:
        light.visible = active
        light.light_energy = 3.8 if active else 0.0

func _process(delta: float) -> void:
    elapsed += delta
    if not is_instance_valid(fish_root):
        return
    var breath: float = sin(elapsed * 1.15) * 0.025
    fish_root.scale = Vector3(1.0 + breath, 1.0 + breath * 0.65, 1.0 + breath)
    fish_root.position.x = sin(elapsed * 0.55) * (0.08 if not attack else 0.38)
    fish_root.rotation.z = sin(elapsed * 0.7) * 0.018
    for i in range(fins.size()):
        var fin: Node3D = fins[i]
        fin.rotation.x = sin(elapsed * 1.1 + float(i) * 1.4) * (0.08 if not attack else 0.3)
        fin.rotation.y = sin(elapsed * 0.8 + float(i)) * 0.05
    for i in range(lanterns.size()):
        var lantern: Node3D = lanterns[i]
        lantern.rotation.x = sin(elapsed * 1.8 + float(i)) * 0.18
        lantern.rotation.z = cos(elapsed * 1.4 + float(i) * 0.7) * 0.14
        if i < lights.size() and attack:
            lights[i].light_energy = 3.2 + sin(elapsed * 5.0 + float(i)) * 1.1
    if is_instance_valid(jaw):
        jaw.rotation.z = lerpf(jaw.rotation.z, -0.58 if attack else 0.0, delta * 2.5)
