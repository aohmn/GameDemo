extends RefCounted
class_name BaseMapMockAPI

const SPOTS: Array[Dictionary] = [
    {"id": "harbor", "name": "Bến Cảng", "description": "Vùng nước an toàn quanh bến, phù hợp cho chuyến câu đầu tiên.", "map_position": Vector2(0.18, 0.78)},
    {"id": "lagoon", "name": "Phá Xanh", "description": "Vùng nước nông, yên ả với nhiều loài cá nhỏ.", "map_position": Vector2(0.32, 0.58)},
    {"id": "coral", "name": "Rạn San Hô", "description": "Rạn san hô nhiều màu sắc, nơi sinh sống của cá rạn.", "map_position": Vector2(0.55, 0.72)},
    {"id": "kelp", "name": "Rừng Tảo", "description": "Những cụm tảo dày tạo nơi ẩn nấp cho cá.", "map_position": Vector2(0.73, 0.56)},
    {"id": "rocks", "name": "Bãi Đá", "description": "Địa hình đá ngầm, thích hợp thử sức với cá khỏe.", "map_position": Vector2(0.84, 0.34)},
    {"id": "drift", "name": "Đám Rác Trôi", "description": "Khu vực vật thể trôi nổi và các món đồ sưu tập.", "map_position": Vector2(0.48, 0.28)},
    {"id": "wreck", "name": "Xác Tàu", "description": "Khu vực bí ẩn quanh xác tàu cũ, có cơ hội gặp cá hiếm.", "map_position": Vector2(0.27, 0.19)},
    {"id": "abyss", "name": "Vực Xanh", "description": "Vùng nước sâu dành cho những chuyến câu thử thách.", "map_position": Vector2(0.68, 0.12)}
]

var _selected_spot_id: String = "harbor"

func get_spots() -> Array[Dictionary]:
    return SPOTS.duplicate(true)

func select_spot(spot_id: String) -> Dictionary:
    for spot: Dictionary in SPOTS:
        if String(spot.get("id", "")) == spot_id:
            _selected_spot_id = spot_id
            return spot.duplicate(true)
    return {}

func get_selected_spot_id() -> String:
    return _selected_spot_id
