class_name PlayerFishingPoses

static func compute(pose: StringName, charge: float, tension: float, time: float, reel_phase: float, state: Dictionary) -> float:
    var c: float = clampf(charge, 0.0, 1.0)
    var t: float = clampf(tension, 0.0, 100.0) / 100.0
    state["torso_y_rot"] = 0.0
    state["head_x"] = 0.0
    state["head_y"] = 0.0
    if pose == &"charge":
        state["torso_x"] = 0.06 + 0.20 * c
        state["torso_y"] = 0.0
        state["right_arm_x"] = lerpf(0.61, -0.9, c)
        state["left_arm_x"] = -0.35 * c
        state["left_leg_x"] = 0.08
        state["right_leg_x"] = -0.08
        return reel_phase
    if pose == &"wait":
        state["torso_x"] = 0.0
        state["torso_y"] = sin(time * 1.6) * 0.012
        state["right_arm_x"] = 0.9
        state["left_arm_x"] = 0.5
        state["left_leg_x"] = 0.0
        state["right_leg_x"] = 0.0
        return reel_phase
    if pose == &"reel":
        var speed: float = lerpf(7.0, 12.0, t)
        var next_phase: float = reel_phase + speed * state.get("delta", 0.016)
        state["torso_x"] = lerpf(0.08, 0.30, t)
        state["torso_y"] = sin(time * 24.0) * 0.015 if tension > 70.0 else 0.0
        state["right_arm_x"] = 1.0
        state["left_arm_x"] = 0.9 + 0.5 * sin(next_phase)
        state["left_leg_x"] = 0.12
        state["right_leg_x"] = -0.12
        return next_phase
    return reel_phase
