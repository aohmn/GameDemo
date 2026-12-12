class_name GrouperAnimator
extends RefCounted
## Điều khiển chuyển động bơi chậm nặng và vùng vẫy mạnh của Cá mú.

var _front: Node3D
var _mid: Node3D
var _tail: Node3D
var _pec_l: Node3D
var _pec_r: Node3D
var _time: float = 0.0
var _blend: float = 0.0
var _struggling: bool = false


func setup(front: Node3D, mid: Node3D, tail: Node3D, pec_l: Node3D, pec_r: Node3D) -> void:
    _front = front
    _mid = mid
    _tail = tail
    _pec_l = pec_l
    _pec_r = pec_r


func set_struggling(active: bool) -> void:
    _struggling = active


func update(delta: float) -> void:
    var target: float = 1.0 if _struggling else 0.0
    _blend = move_toward(_blend, target, delta / 0.2)
    _time += delta
    var freq: float = lerpf(4.5, 11.5, _blend)
    var amp_front: float = lerpf(0.05, 0.14, _blend)
    var amp_mid: float = lerpf(0.14, 0.34, _blend)
    var amp_tail: float = lerpf(0.28, 0.62, _blend)
    var amp_pec: float = lerpf(0.16, 0.42, _blend)
    if _front != null:
        _front.rotation.y = sin(_time * freq) * amp_front
    if _mid != null:
        _mid.rotation.y = sin(_time * freq - 0.8) * amp_mid
    if _tail != null:
        _tail.rotation.y = sin(_time * freq - 1.6) * amp_tail
    if _pec_l != null:
        _pec_l.rotation.y = 0.35 + sin(_time * freq * 1.1) * amp_pec
    if _pec_r != null:
        _pec_r.rotation.y = -0.35 - sin(_time * freq * 1.1) * amp_pec
