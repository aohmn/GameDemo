class_name PlayerLocomotion

static func compute(speed_ratio: float, time: float, walk_phase: float, state: Dictionary) -> float:
    var ratio: float = clampf(speed_ratio, 0.0, 1.0)
    if ratio <= 0.01:
        state["torso_y"] = sin(time * 1.6) * 0.012
        state["torso_x"] = 0.0
        state["torso_y_rot"] = 0.0
        state["head_x"] = 0.0
        state["head_y"] = sin(time * 0.7) * 0.05
        state["left_arm_x"] = sin(time * 1.6) * 0.03
        state["right_arm_x"] = 0.61 - sin(time * 1.6) * 0.03
        state["left_leg_x"] = 0.0
        state["right_leg_x"] = 0.0
        state["left_leg_z"] = 0.0
        state["right_leg_z"] = 0.0
        return walk_phase

    var speed: float = lerpf(5.0, 10.0, ratio)
    var next_phase: float = walk_phase + speed * state.get("delta", 0.016)
    var leg_amp: float = lerpf(0.15, 0.65, ratio)
    var leg_swing: float = sin(next_phase) * leg_amp
    state["torso_y"] = absf(sin(next_phase)) * 0.03 * ratio
    state["torso_x"] = 0.0
    state["torso_y_rot"] = -sin(next_phase) * 0.08 * ratio
    state["head_x"] = 0.0
    state["head_y"] = 0.0
    state["left_leg_x"] = leg_swing
    state["right_leg_x"] = -leg_swing
    state["left_arm_x"] = -leg_swing * 0.5
    state["right_arm_x"] = 0.61 + sin(next_phase) * 0.18
    state["left_leg_z"] = 0.0
    state["right_leg_z"] = 0.0
    return next_phase
