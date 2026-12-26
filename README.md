# Roblox Loot Kit

Roll a reward from a weighted list and limit how often each player can collect it. The module has no dependencies.

## Try a junk pile in Studio

1. In ServerScriptService, create a ModuleScript named `LootKit`. Replace its contents with [LootKit.lua](LootKit.lua).
2. Add a small anchored Part named `JunkPile` to Workspace near your spawn. Insert a ProximityPrompt inside the part and keep its default name.
3. In ServerScriptService, create a Script and paste in [JunkPile.server.lua](JunkPile.server.lua).
4. Press Play and interact with the pile. Check Output for your reward. Try again within five seconds and the server skips the roll.

The demo only prints rewards. To grant items, connect the successful roll to your server inventory code. Cooldowns reset when players leave.

## Customize the drops

```lua
local Kit = require(game.ServerScriptService.LootKit)
local roll = Kit.newPool({{"Scrap", 75}, {"Motor", 20}, {"Core", 5}})
print(roll())
```

Weights are relative. The example gives Core a 5% chance. Doubling every weight keeps the same odds. Use a dense array with positive integer weights totaling at most 2,147,483,647. Build the pool once and reuse it. Each roll uses binary search.

For repeatable tests, pass a function accepting the inclusive ticket bounds, e.g. `roll(function(low, high) return high end)` selects Core.

## Cooldowns

Create a gate with `Kit.newCooldown(seconds)`. Call `gate:try(userId)` to get a success boolean and seconds remaining. Success starts the timer. Early retries leave the deadline unchanged. Call `gate:clear(userId)` on player removal. A second constructor argument can supply a clock returning seconds.

## Tests

Run `lua test.lua` from the repository root with Lua 5.4. The suite checks all 100 tickets, invalid weights, independent timers, cleanup and exact expiry. Use Studio for the ProximityPrompt example.

MIT licensed. See [LICENSE](LICENSE).
