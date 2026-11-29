class_name QuestSpec
extends Resource
## Định nghĩa 1 nhiệm vụ ngắn độc lập bằng dữ liệu .tres.

@export var id: String = ""
@export var title: String = ""
@export var description: String = ""
@export var event_type: String = "catch_fish" # catch_fish | absorb_exp | layer_up | breakthrough
@export var min_tier: int = 0
@export var target_count: int = 1
@export var reward_spirit_stone: int = 0
@export var reward_item_id: String = ""
@export var reward_item_count: int = 0
