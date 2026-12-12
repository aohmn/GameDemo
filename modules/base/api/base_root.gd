extends Node3D
class_name BaseIslandRoot

@onready var _base_api: BaseAPI = $BaseIslandOverview/BaseAPI


func get_public_api() -> BaseAPI:
    return _base_api
