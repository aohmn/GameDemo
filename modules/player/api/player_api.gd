extends RefCounted
class_name PlayerAPI

signal wallet_changed(currency_id: StringName, new_balance: int)
signal profile_changed(display_name: String)

var _profile: PlayerProfile
var _wallet: PlayerWallet

func initialize(config: PlayerConfig) -> bool:
    if config == null:
        return false
    _profile = PlayerProfile.new()
    _wallet = PlayerWallet.new()
    if not _profile.configure(config.default_display_name):
        return false
    return _wallet.initialize(
        config.starting_currency_id,
        config.starting_currency_amount
    )

func get_display_name() -> String:
    if _profile == null:
        return ""
    return _profile.display_name

func set_display_name(value: String) -> bool:
    if _profile == null or not _profile.configure(value):
        return false
    profile_changed.emit(_profile.display_name)
    return true

func get_balance(currency_id: StringName) -> int:
    if _wallet == null:
        return 0
    return _wallet.get_balance(currency_id)

func add_currency(currency_id: StringName, amount: int) -> bool:
    if _wallet == null or not _wallet.add_currency(currency_id, amount):
        return false
    wallet_changed.emit(currency_id, _wallet.get_balance(currency_id))
    return true

func spend_currency(currency_id: StringName, amount: int) -> bool:
    if _wallet == null or not _wallet.spend_currency(currency_id, amount):
        return false
    wallet_changed.emit(currency_id, _wallet.get_balance(currency_id))
    return true

func get_profile_snapshot() -> Dictionary:
    if _profile == null:
        return {}
    return _profile.get_snapshot()

func get_wallet_snapshot() -> Dictionary:
    if _wallet == null:
        return {}
    return _wallet.get_snapshot()
