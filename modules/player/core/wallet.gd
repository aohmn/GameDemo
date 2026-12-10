extends RefCounted
class_name PlayerWallet

var _balances: Dictionary = {}

func initialize(currency_id: StringName, starting_amount: int) -> bool:
    if currency_id.is_empty() or starting_amount < 0:
        return false
    _balances.clear()
    _balances[currency_id] = starting_amount
    return true

func get_balance(currency_id: StringName) -> int:
    return int(_balances.get(currency_id, 0))

func add_currency(currency_id: StringName, amount: int) -> bool:
    if currency_id.is_empty() or amount <= 0:
        return false
    _balances[currency_id] = get_balance(currency_id) + amount
    return true

func spend_currency(currency_id: StringName, amount: int) -> bool:
    if currency_id.is_empty() or amount <= 0:
        return false
    var balance: int = get_balance(currency_id)
    if balance < amount:
        return false
    _balances[currency_id] = balance - amount
    return true

func get_snapshot() -> Dictionary:
    return _balances.duplicate(true)
