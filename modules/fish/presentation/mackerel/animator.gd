class_name MackerelAnimator

var _front: Node3D
var _mid: Node3D
var _tail: Node3D
var _pectoral_l: Node3D
var _pectoral_r: Node3D
var _time: float = 0.0
var _struggling: bool = false
var _blend: float = 0.0

func setup(front: Node3D, mid: Node3D, tail: Node3D, pec_l: Node3D, pec_r: Node3D) -> void:
    _front = front
    _mid = mid
    _tail = tail
    _pectoral_l = pec_l
    _pectoral_r = pec_r

func set_struggling(active: bool) -> void:
    _struggling = active

func step(delta: float) -> void:
    _time += delta
    var target: float = 1.0 if _struggling else 0.0
    _blend = move_toward(_blend, target, delta / 0.2)
    var freq: float = lerpf(5.0, 16.0, _blend)
    var amp_front: float = lerpf(0.04, 0.18, _blend)
    var amp_mid: float = lerpf(0.10, 0.35, _blend)
    var amp_tail: float = lerpf(0.32, 0.70, _blend)
    if _front != null:
        _front.rotation.y = sin(_time * freq) * amp_front
        _front.rotation.x = sin(_time * 9.0) * 0.25 * _blend
        _front.position.y = sin(_time * 2.2) * 0.04 * (1.0 - _blend)
    if _mid != null:
        _mid.rotation.y = sin(_time * freq - 0.9) * amp_mid
    if _tail != null:
        _tail.rotation.y = sin(_time * freq - 1.8) * amp_tail
    var flap: float = sin(_time * 6.0) * 0.3 * (1.0 - _blend)
    var fold: float = lerpf(0.25, 0.05, _blend)
    if _pectoral_l != null:
        _pectoral_l.rotation.y = -fold - flap
    if _pectoral_r != null:
        _pectoral_r.rotation.y = fold + flap
