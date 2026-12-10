extends RefCounted
class_name PlayerProfile

var display_name: String = "Angler"

func configure(new_display_name: String) -> bool:
    var cleaned_name: String = new_display_name.strip_edges()
    if cleaned_name.is_empty() or cleaned_name.length() > 24:
        return false
    display_name = cleaned_name
    return true

func get_snapshot() -> Dictionary:
    return {"display_name": display_name}
