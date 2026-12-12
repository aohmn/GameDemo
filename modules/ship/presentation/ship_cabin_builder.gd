class_name ShipCabinBuilder

static func build(emitter: ShipMeshEmitter) -> void:
    var base_y: float = ShipPalette.DECK_Y
    emitter.add_box(Vector3(0.0, base_y + 0.85, -4.3), Vector3(3.1, 1.7, 3.2), ShipPalette.HULL_WHITE)
    emitter.add_box(Vector3(0.0, base_y + 0.65, -2.68), Vector3(0.75, 1.3, 0.1), ShipPalette.DOOR_SHADOW)
    for side: float in [-1.0, 1.0]:
        emitter.add_box(Vector3(side * 1.56, base_y + 1.05, -4.1), Vector3(0.06, 0.55, 1.8), ShipPalette.GLASS)
    emitter.add_box(Vector3(0.0, base_y + 1.76, -4.3), Vector3(3.3, 0.14, 3.4), ShipPalette.BLUE_TRIM)

    emitter.add_box(Vector3(0.0, base_y + 2.35, -4.4), Vector3(2.2, 1.05, 2.1), ShipPalette.HULL_WHITE)
    emitter.add_box(Vector3(0.0, base_y + 2.42, -3.33), Vector3(1.6, 0.48, 0.06), ShipPalette.GLASS)
    for side: float in [-1.0, 1.0]:
        emitter.add_box(Vector3(side * 1.11, base_y + 2.42, -4.4), Vector3(0.06, 0.46, 1.3), ShipPalette.GLASS)

    var roof_y: float = base_y + 2.95
    emitter.add_box(Vector3(0.0, roof_y, -4.35), Vector3(2.65, 0.16, 2.55), ShipPalette.BLUE_TRIM)
    _build_roof_rail(emitter, roof_y + 0.08)
    _build_mast(emitter, roof_y + 0.08)

static func _build_roof_rail(emitter: ShipMeshEmitter, y: float) -> void:
    var h: float = 0.35
    emitter.add_box(Vector3(0.0, y + h, -3.15), Vector3(2.5, 0.05, 0.05), ShipPalette.STEEL_RAIL)
    emitter.add_box(Vector3(0.0, y + h, -5.55), Vector3(2.5, 0.05, 0.05), ShipPalette.STEEL_RAIL)
    for side: float in [-1.0, 1.0]:
        emitter.add_box(Vector3(side * 1.25, y + h, -4.35), Vector3(0.05, 0.05, 2.4), ShipPalette.STEEL_RAIL)
        for pz: float in [-5.55, -4.35, -3.15]:
            emitter.add_box(Vector3(side * 1.25, y + h * 0.5, pz), Vector3(0.05, h, 0.05), ShipPalette.STEEL_RAIL)

static func _build_mast(emitter: ShipMeshEmitter, y: float) -> void:
    emitter.add_box(Vector3(0.0, y + 0.75, -4.6), Vector3(0.12, 1.5, 0.12), ShipPalette.STEEL_RAIL)
    emitter.add_box(Vector3(0.0, y + 1.15, -4.55), Vector3(0.95, 0.08, 0.08), ShipPalette.STEEL_RAIL)
    emitter.add_box(Vector3(-0.35, y + 1.3, -4.55), Vector3(0.28, 0.2, 0.24), ShipPalette.HULL_WHITE)
    emitter.add_box(Vector3(0.35, y + 1.3, -4.55), Vector3(0.28, 0.2, 0.24), ShipPalette.HULL_WHITE)
