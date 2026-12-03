# inventory — Player item storage, stacking, and item counts.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Item resource schema | `modules/inventory/item_data.gd` | exported item fields |
| Stacked item counts, fish-catch collection, and persistence | `modules/inventory/inventory_module.gd` | `_ready, add, remove, count, list, save_data, load_data` |
| Fish item definitions | `data/items/*.tres` | Registry category `items`, ids match FishData resource basenames |

## Contract
- API: InventoryModule.add(item_id, amount = 1) and remove(item_id, amount = 1) return the quantity added/removed; count(item_id) returns total quantity; list() returns item dictionaries with item_id, count, and stack counts.
- Registration: InventoryModule registers itself with Registry under `&"inventory"`.
- Emits: EventBus.inventory_changed(item_id, count) after an item quantity changes.
- Listens: EventBus.fish_caught(FishData); the fish resource path basename is added as the item id.
- Persistence: Save.load_module/save_module(`&"inventory"`) stores item ids and stack arrays in `user://save.cfg`.
- Stacking: stackable items fill stacks up to max_stack; non-stackable items use one item per stack. Total count may span multiple stacks.
- Data: ItemData defines display_name, category, stackable, max_stack, and sell_price. Each FishData resource has a matching item resource. Sell price is initialized to 0 pending economy balance.
- Stats keys: None.

## Needs
- Core: Registry.get_data, Registry.register_service, Save.load_module/save_module, EventBus.fish_caught and inventory_changed.

## Roadmap
[x] M1 add/remove/count, stacking, save
[ ] M2 categories
[ ] M3 capacity via Stats
[ ] M4 equipment slots
