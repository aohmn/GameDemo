class_name CultivationModule
extends Node

const SAVE_MODULE_ID: StringName = &"cultivation"
const REALM_KIND: StringName = &"realms"
const DEFAULT_REALM_ID: StringName = &"luyen_khi"
const FISHING_PULL_POWER_KEY: StringName = &"fishing.pull_power"

var rank: int = 0
var total_cultivation: float = 0.0

func _ready() -> void:
    EventBus.fish_caught.connect(_on_fish_caught)
    EventBus.breakthrough_requested.connect(_on_breakthrough_requested)
    EventBus.debug_rank_requested.connect(_on_debug_rank_requested)
    load_data(Save.load_module(SAVE_MODULE_ID))
    _emit_state()
    EventBus.realm_changed.emit(_current_realm().id, rank)

func _current_realm() -> RealmData:
    var realm: RealmData = _realm_for_rank(rank)
    return realm

func _realm_for_rank(target_rank: int) -> RealmData:
    for realm_id: StringName in Registry.list_ids(REALM_KIND):
        var realm: RealmData = Registry.get_data(REALM_KIND, realm_id) as RealmData
        if realm != null and realm.rank == target_rank:
            return realm
    return Registry.get_data(REALM_KIND, DEFAULT_REALM_ID) as RealmData

func _next_realm() -> RealmData:
    return _realm_for_rank(rank + 1) if rank < Registry.list_ids(REALM_KIND).size() - 1 else null

func _on_fish_caught(fish_data: FishData) -> void:
    if fish_data == null or fish_data.cultivation_yield <= 0.0:
        return
    var spirit_density: float = maxf(Stats.get_value(&"world.spirit_density"), 1.0)
    total_cultivation += fish_data.cultivation_yield * spirit_density
    save_data()
    _emit_state()

func _on_breakthrough_requested() -> void:
    var current: RealmData = _current_realm()
    if _next_realm() == null or total_cultivation < current.threshold:
        return
    total_cultivation -= current.threshold
    rank += 1
    var next_realm: RealmData = _current_realm()
    EventBus.realm_changed.emit(next_realm.id, rank)
    EventBus.toast_requested.emit("Đột phá thành công: %s!" % next_realm.display_name)
    save_data()
    _emit_state()

func _on_debug_rank_requested() -> void:
    if not OS.is_debug_build() or _next_realm() == null:
        return
    rank += 1
    total_cultivation = 0.0
    var realm: RealmData = _current_realm()
    EventBus.realm_changed.emit(realm.id, rank)
    save_data()
    _emit_state()

func _emit_state() -> void:
    var realm: RealmData = _current_realm()
    if realm == null:
        return
    Stats.set_base(FISHING_PULL_POWER_KEY, maxf(realm.qi_force, 0.0))
    EventBus.cultivation_state_changed.emit(
        realm.display_name, rank, total_cultivation, realm.threshold,
        _next_realm() != null and total_cultivation >= realm.threshold
    )

func save_data() -> void:
    Save.save_module(SAVE_MODULE_ID, {"rank": rank, "total_cultivation": total_cultivation})

func load_data(data: Dictionary) -> void:
    rank = clampi(int(data.get("rank", 0)), 0, maxi(Registry.list_ids(REALM_KIND).size() - 1, 0))
    var saved_total: Variant = data.get("total_cultivation", 0.0)
    if saved_total is float or saved_total is int:
        total_cultivation = maxf(float(saved_total), 0.0)
