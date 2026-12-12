class_name ShipStandPoints

const STAND_OFFSETS: Array[Vector3] = [
    Vector3(-1.85, ShipPalette.DECK_Y, 0.2),
    Vector3(-1.85, ShipPalette.DECK_Y, 2.0),
    Vector3(-1.85, ShipPalette.DECK_Y, 3.8),
    Vector3(1.85, ShipPalette.DECK_Y, 0.2),
    Vector3(1.85, ShipPalette.DECK_Y, 2.0),
    Vector3(1.85, ShipPalette.DECK_Y, 3.8)
]

static func create_markers(parent: Node3D) -> void:
    for index: int in range(STAND_OFFSETS.size()):
        var marker := Marker3D.new()
        marker.name = "StandPoint_%d" % index
        marker.position = STAND_OFFSETS[index]
        marker.rotation.y = PI * 0.5 if STAND_OFFSETS[index].x < 0.0 else -PI * 0.5
        parent.add_child(marker)
