class_name PlayerOneShots

var active_name: StringName = &""
var elapsed: float = 0.0
var duration: float = 0.0

func start(anim_name: StringName) -> bool:
    match anim_name:
        &"cast":
            duration = 0.5
        &"bite":
            duration = 0.35
        &"victory":
            duration = 1.4
        &"fail":
            duration = 0.9
        _:
            return false
    active_name = anim_name
    elapsed = 0.0
    return true

func step(delta: float, state: Dictionary) -> StringName:
    if active_name == &"":
        return &""
    elapsed += delta
    if elapsed >= duration:
        var finished: StringName = active_name
        active_name = &""
        return finished
    var t: float = elapsed / duration
    if active_name == &"cast":
        if elapsed < 0.2:
            state["right_arm_x"] = 1.45
            state["torso_x"] = -0.2
            state["left_arm_x"] = 0.6
        else:
            var k: float = (elapsed - 0.2) / 0.3
            state["right_arm_x"] = lerpf(1.45, 0.9, k)
            state["torso_x"] = lerpf(-0.2, 0.0, k)
            state["left_arm_x"] = lerpf(0.6, 0.5, k)
    elif active_name == &"bite":
        var k: float = sin(t * PI)
        state["torso_x"] = 0.2 * k
        state["head_x"] = 0.25 * k
        state["right_arm_x"] = lerpf(0.9, 1.2, k)
    elif active_name == &"victory":
        state["right_arm_x"] = 2.7
        state["left_arm_x"] = 2.7
        state["head_x"] = 0.15
        state["root_y"] = absf(sin(t * PI * 2.0)) * 0.15
    elif active_name == &"fail":
        var k: float = 1.0 if elapsed < 0.7 else lerpf(1.0, 0.0, (elapsed - 0.7) / 0.2)
        state["torso_x"] = -0.25 * k
        state["head_x"] = -0.3 * k
        state["left_arm_x"] = 0.1 * k
        state["right_arm_x"] = lerpf(0.61, 0.1, k)
    return &""
