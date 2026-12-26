# Roblox Loot Kit

Roll a reward from a weighted list and limit how often each player can collect it. Set an optional guarantee so a player never goes more than a fixed number of rolls without a particular reward. The module has no dependencies.

## Plan your odds

Download [planner.html](planner.html) using GitHub's **Download raw file** button and open it locally. Edit weights, choose a reward and copy the generated Lua into a server Script. The planner works offline and keeps no saved data.

With the example weights, Core has a 5% base chance. Starting from zero misses, the chance of at least one Core in 10 rolls is about 40.13%. With the guarantee set to 20, every run of 20 rolls includes a Core. Set the guarantee to 0 for independent rolls.

| Attempts | Independent rolls | Guarantee on roll 20 |
| ---: | ---: | ---: |
| 1 | 5% | 5% |
| 10 | 40.13% | 40.13% |
| 20 | 64.15% | 100% |

For a base probability *p* and *n* independent rolls, the chance of at least one hit is 1 − (1 − *p*)ⁿ. The guarantee overrides that calculation once the limit is reached.

## Try a junk pile in Studio

1. In ServerScriptService, create a ModuleScript named `LootKit`. Replace its contents with [LootKit.lua](LootKit.lua).
2. Add a small anchored Part named `JunkPile` to Workspace near your spawn. Insert a ProximityPrompt inside the part and keep its default name.
3. In ServerScriptService, create a Script and paste in [JunkPile.server.lua](JunkPile.server.lua).
4. Press Play and interact with the pile. Check Output for your reward. Try again within five seconds and the server skips the roll.

The demo only prints rewards. To grant items, connect the successful roll to your server inventory code. Cooldowns and miss counts reset when players leave.

## Customize the drops

```lua
local Kit = require(game.ServerScriptService.LootKit)
local roll = Kit.newPool({{"Scrap", 75}, {"Motor", 20}, {"Core", 5}})
print(roll())
```

Weights are relative. The example gives Core a 5% chance. Doubling every weight keeps the same odds. Use a dense array with positive integer weights totaling at most 2,147,483,647. Build the pool once and reuse it. Each roll uses binary search.

For repeatable tests, pass a function accepting the inclusive ticket bounds, e.g. `roll(function(low, high) return high end)` selects Core.

## Guarantee a reward

```lua
local Kit = require(game.ServerScriptService.LootKit)
local roll = Kit.newPityPool({{"Bolt", 9}, {"Core", 1}}, "Core", 3)
local misses = 0
for attempt = 1, 3 do
    local reward, nextMisses, forced = roll(misses)
    misses = nextMisses
    print(attempt, reward, misses, forced)
end
```

The limit includes the guaranteed roll. Two misses in this example force Core on the third attempt without drawing a random ticket. An earlier Core resets the counter too. The third return value is true only when the guarantee triggered.

Keep one count per player and pool on the server. Pass the updated count into the next call. For persistent inventories, save the count alongside the reward and avoid accepting counts from clients. The [Studio example](JunkPile.server.lua) shows session-only tracking and cleanup.

## Cooldowns

Create a gate with `Kit.newCooldown(seconds)`. Call `gate:try(userId)` to get a success boolean and seconds remaining. Success starts the timer. Early retries leave the deadline unchanged. Call `gate:clear(userId)` on player removal. A second constructor argument can supply a clock returning seconds.

## Tests

Run `lua test.lua` from the repository root with Lua 5.4. The suite checks all 100 tickets, invalid weights, independent timers, cleanup exact expiry, guarantee boundaries and a linear reference implementation for 32 pool sizes. Use Studio for the ProximityPrompt example.

MIT licensed. See [LICENSE](LICENSE).
