extends RefCounted
class_name FishingFightPhysics

const Config = preload("res://modules/fishing/config/fishing_config.gd")
var _rng := RandomNumberGenerator.new()
var _fish_id: String = ""
var _fish_position := Vector3.ZERO
var _fish_velocity := Vector3.ZERO
var _direction := Vector3.RIGHT
var _mass: float = 1.0
var _line_paid_out: float = 0.0
var _initial_distance: float = 1.0
var _turn_elapsed: float = 0.0
var _burst_elapsed: float = 0.0
var _burst_cooldown: float = 0.0
var _grouper_dive: bool = true
var _grouper_timer: float = 0.0
var fight_duration: float = 0.0

func start_fight(fish: Dictionary, size_cm: float, source_position: Vector3, cast: Vector3) -> void:
    _rng.randomize()
    _fish_id = str(fish.get("id", "anchovy"))
    var size_factor: float = clampf(size_cm / Config.FISH_SIZE_REFERENCE_CM, Config.FISH_SIZE_FACTOR_MIN, Config.FISH_SIZE_FACTOR_MAX)
    match _fish_id:
        "mackerel":
            _mass = lerpf(Config.MACKEREL_MASS_MIN, Config.MACKEREL_MASS_MAX, size_factor / Config.FISH_SIZE_FACTOR_MAX)
            fight_duration = Config.MACKEREL_FIGHT_SECONDS
        "grouper":
            _mass = lerpf(Config.GROUPER_MASS_MIN, Config.GROUPER_MASS_MAX, size_factor / Config.FISH_SIZE_FACTOR_MAX)
            fight_duration = Config.GROUPER_FIGHT_SECONDS
        _:
            _mass = lerpf(Config.ANCHOVY_MASS_MIN, Config.ANCHOVY_MASS_MAX, size_factor / Config.FISH_SIZE_FACTOR_MAX)
            fight_duration = Config.ANCHOVY_FIGHT_SECONDS
    _fish_position = cast + Vector3.DOWN * Config.FISH_HOOK_DEPTH
    _fish_velocity = Vector3.ZERO
    _direction = Vector3.RIGHT
    _line_paid_out = _fish_position.distance_to(source_position) + Config.FISH_LINE_INITIAL_SLACK
    _initial_distance = _horizontal_distance(_fish_position, source_position)
    _turn_elapsed = 0.0
    _burst_elapsed = 0.0
    _burst_cooldown = Config.MACKEREL_BURST_START
    _grouper_dive = true
    _grouper_timer = Config.GROUPER_DIVE_SECONDS

func simulate(
    delta: float,
    holding: bool,
    source_position: Vector3,
    tension: float,
    control_power: float = 1.0,
    drag_force: float = 1.0,
    retrieve_speed: float = 1.0
) -> Dictionary:
    _turn_elapsed += delta
    if _turn_elapsed >= Config.FISH_TURN_SECONDS:
        _turn_elapsed = 0.0
        _direction = Vector3(_rng.randf_range(Config.FISH_DIRECTION_MIN, Config.FISH_DIRECTION_MAX), _rng.randf_range(Config.FISH_DIRECTION_MIN * Config.FISH_DIRECTION_VARIANCE, Config.FISH_DIRECTION_MAX * Config.FISH_DIRECTION_VARIANCE), _rng.randf_range(Config.FISH_DIRECTION_MIN, Config.FISH_DIRECTION_MAX)).normalized()
    var thrust: float = Config.ANCHOVY_THRUST
    if _fish_id == "mackerel":
        thrust = Config.MACKEREL_THRUST
        _burst_cooldown -= delta
        if _burst_elapsed <= Config.FISH_TIMER_ZERO and _burst_cooldown <= Config.FISH_TIMER_ZERO:
            _burst_elapsed = Config.MACKEREL_BURST_SECONDS
            _burst_cooldown = Config.MACKEREL_BURST_COOLDOWN
        if _burst_elapsed > Config.FISH_TIMER_ZERO:
            thrust = Config.MACKEREL_BURST_SPEED
            _burst_elapsed -= delta
    elif _fish_id == "grouper":
        thrust = Config.GROUPER_THRUST
        _grouper_timer -= delta
        if _grouper_timer <= Config.FISH_TIMER_ZERO:
            _grouper_dive = not _grouper_dive
            _grouper_timer = Config.GROUPER_DIVE_SECONDS if _grouper_dive else Config.GROUPER_RECOVERY_SECONDS
        _direction.y = Config.FISH_DIVE_Y if _grouper_dive else Config.FISH_DIVE_RECOVERY_Y
        if _grouper_dive: thrust += Config.FISH_DIVE_SPEED
    _fish_velocity += _direction * thrust / maxf(_mass, Config.FISH_MASS_FLOOR) * delta
    var toward_source: Vector3 = (source_position - _fish_position).normalized()
    _fish_velocity += toward_source * tension * Config.FISH_REEL_PULL * control_power * drag_force / maxf(_mass, Config.FISH_MASS_FLOOR) * delta
    _fish_velocity *= exp(-Config.FISH_WATER_DRAG * delta)
    _fish_position += _fish_velocity * delta
    var distance: float = _fish_position.distance_to(source_position)
    var horizontal_distance: float = _horizontal_distance(_fish_position, source_position)
    if holding:
        var reel_rate: float = Config.REEL_SPEED * retrieve_speed
        if tension < Config.IDEAL_FORCE_MIN or tension > Config.IDEAL_FORCE_MAX:
            reel_rate *= Config.REEL_OUTSIDE_IDEAL_MULTIPLIER
        _line_paid_out = maxf(Config.FISH_TIMER_ZERO, _line_paid_out - reel_rate * delta)
    else:
        _line_paid_out += Config.DRAG_PAYOUT_SPEED * delta
    var stretch: float = maxf(Config.FISH_TIMER_ZERO, distance - _line_paid_out)
    var force: float = clampf(stretch * Config.LINE_STRETCH_GAIN + _fish_velocity.length() * _mass * Config.FISH_VELOCITY_PULL, Config.FORCE_MIN, Config.FORCE_MAX)
    var progress: float = clampf(1.0 - horizontal_distance / maxf(_initial_distance, Config.FISH_DISTANCE_EPSILON), Config.FISH_TIMER_ZERO, Config.CAST_CHARGE_MAX_RATIO) * Config.FORCE_MAX
    return {"position": _fish_position, "distance": horizontal_distance, "force": force, "progress": progress}

func _horizontal_distance(a: Vector3, b: Vector3) -> float:
    return Vector2(a.x - b.x, a.z - b.z).length()
