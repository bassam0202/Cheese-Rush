-- All currency changes happen on the server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local EconomyService = {}
local collectRemote

function EconomyService.Init()
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    collectRemote = remotes:WaitForChild("CollectCheese")

    collectRemote.OnServerEvent:Connect(function(player, collectible)
        -- Do not accept an arbitrary client-provided amount. The collectible must
        -- be a server-created tagged object inside a reasonable interaction range.
        if typeof(collectible) ~= "Instance" or not collectible:IsA("BasePart") then return end
        if not collectible:IsDescendantOf(workspace) then return end
        if collectible:GetAttribute("CheeseCollectible") ~= true then return end

        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root or (root.Position - collectible.Position).Magnitude > 14 then return end
        if collectible:GetAttribute("Collected") == true then return end

        collectible:SetAttribute("Collected", true)
        PlayerData.AddCoins(player, 1)
        collectible:Destroy()
    end)
end

return EconomyService
