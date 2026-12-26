-- Place this Script beside the LootKit ModuleScript in ServerScriptService.
local Players = game:GetService("Players")
local Kit = require(script.Parent:WaitForChild("LootKit"))
local roll = Kit.newPool({{"Scrap", 75}, {"Motor", 20}, {"Core", 5}})
local gate = Kit.newCooldown(5)
local prompt = workspace:WaitForChild("JunkPile"):WaitForChild("ProximityPrompt")

prompt.Triggered:Connect(function(player)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root or not prompt.Enabled then return end
    if (root.Position - prompt.Parent.Position).Magnitude > prompt.MaxActivationDistance then
        return
    end
    if gate:try(player.UserId) then
        print(player.Name, "found", roll())
    end
end)

Players.PlayerRemoving:Connect(function(player)
    gate:clear(player.UserId)
end)
