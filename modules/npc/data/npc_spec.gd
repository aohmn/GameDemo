class_name NpcSpec
extends Resource
## Dữ liệu định nghĩa NPC độc lập hoàn toàn với logic.

@export var id: String = ""
@export var display_name: String = ""
@export var role_title: String = ""
@export var robe_color: Color = Color(0.25, 0.55, 0.72)
@export var hair_color: Color = Color(0.15, 0.12, 0.10)
@export var dialog_lines: Array[String] = []
@export var action_type: String = "none" # none | open_shop | quest
@export var action_label: String = ""
@export var quest_text: String = ""
## Lịch trình theo giờ: [{"from_hour": 6, "to_hour": 18, "position": Vector3(0,0,0)}]
@export var schedule: Array[Dictionary] = []
