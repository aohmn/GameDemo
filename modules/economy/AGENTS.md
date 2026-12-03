# economy — Player wallet and fish sale transactions.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Wallet balance, add/spend, and persistence | `modules/economy/economy_module.gd` | `_ready, balance, add, spend, save_data, load_data` |
| Fish sale transaction | `modules/economy/economy_module.gd` | `_on_shop_sell_requested` |

## Contract
- API: EconomyModule.balance() returns the current linh thach balance; add(amount) credits positive amounts; spend(amount) deducts funds and returns whether the balance was sufficient.
- Registration: EconomyModule registers itself with Registry under `&"economy"`.
- Emits: EventBus.wallet_changed(balance) after wallet initialization or a balance change; EventBus.toast_requested(text) after a successful fish sale.
- Listens: EventBus.shop_sell_requested(item_id, count); requires the inventory service and a fish ItemData resource, removes the requested quantity, and credits sell_price multiplied by the removed quantity.
- Persistence: Save.load_module/save_module(`&"economy"`) stores the wallet balance in `user://save.cfg`.
- Currency: `linh thach`.
- Data: Uses Registry category `items`; only items with category `&"fish"` can be sold.
- Stats keys: None.

## Needs
- Core: Registry.get_data, Registry.register_service, Registry.service, Save.load_module/save_module, EventBus.wallet_changed, shop_sell_requested, toast_requested.
- Inventory: InventoryModule.count and remove through Registry service `&"inventory"`.

## Roadmap
[x] M2 wallet
[x] M3 sell fish, shop
[ ] M4 per-map prices
