class_name ShipPropsBuilder

static func build(emitter: ShipMeshEmitter, include_angler: bool) -> void:
    if include_angler:
        var pos: Vector3 = ShipStandPoints.STAND_OFFSETS[0]
        _build_angler(emitter, pos)
    _build_life_ring(emitter, Vector3(-1.6, ShipPalette.DECK_Y + 0.85, -3.4))

static func _build_angler(emitter: ShipMeshEmitter, pos: Vector3) -> void:
    var y: float = pos.y
    emitter.add_box(Vector3(pos.x, y + 0.36, pos.z), Vector3(0.28, 0.62, 0.3), ShipPalette.ANGLER_PANTS)
    emitter.add_box(Vector3(pos.x, y + 0.83, pos.z), Vector3(0.34, 0.58, 0.52), ShipPalette.ANGLER_SHIRT)
    emitter.add_box(Vector3(pos.x, y + 1.2, pos.z), Vector3(0.34, 0.34, 0.34), ShipPalette.ANGLER_SKIN)
    emitter.add_box(Vector3(pos.x, y + 1.4, pos.z), Vector3(0.72, 0.12, 0.72), ShipPalette.ANGLER_HAT)
    emitter.add_box(Vector3(pos.x, y + 1.5, pos.z), Vector3(0.48, 0.1, 0.48), ShipPalette.ANGLER_HAT_BRIM)

static func _build_life_ring(emitter: ShipMeshEmitter, center: Vector3) -> void:
    for angle: int in range(8):
        var a: float = TAU * float(angle) / 8.0
        var color: Color = ShipPalette.LIFE_RING_RED if angle % 2 == 0 else ShipPalette.HULL_WHITE
        emitter.add_box(
            center + Vector3(0.0, sin(a) * 0.22, cos(a) * 0.22),
            Vector3(0.1, 0.14, 0.14),
            color
        )
