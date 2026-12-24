-- Server entry point: wires services and creates the RemoteEvents used by clients.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local NetworkNames = require(Shared:WaitForChild("NetworkNames"))

local Services = script.Parent:WaitForChild("Services")
local PlayerData = require(Services:WaitForChild("PlayerData"))
local RaceService = require(Services:WaitForChild("RaceService"))
local EconomyService = require(Services:WaitForChild("EconomyService"))
local UpgradeService = require(Services:WaitForChild("UpgradeService"))

local remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not remotes then
    remotes = Instance.new("Folder")
    remotes.Name = "Remotes"
    remotes.Parent = ReplicatedStorage
end

local function ensureRemote(name)
    local remote = remotes:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = remotes
    end
    return remote
end

for _, name in pairs(NetworkNames) do
    ensureRemote(name)
end

local purchaseUpgradeRemote = remotes:WaitForChild(NetworkNames.PurchaseUpgrade)
local claimDailyRewardRemote = remotes:WaitForChild(NetworkNames.ClaimDailyReward)

RaceService.Init()
EconomyService.Init()

local function setupPlayer(player)
    -- Allow players to toggle Roblox's native Shift Lock with Shift.
    player.DevEnableMouseLock = true

    local profile = PlayerData.Load(player)
    local speedLevel = profile.Upgrades.Speed
    local speed = GameConfig.Race.BaseSpeed + speedLevel * GameConfig.Upgrades.Speed.SpeedPerLevel
    local cheeseLevel = profile.Upgrades.CheeseSize
    RaceService.Start(player, speed, cheeseLevel)
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
    PlayerData.Remove(player)
end)

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(setupPlayer, player)
end

purchaseUpgradeRemote.OnServerEvent:Connect(function(player, upgradeName)
    local success, result = UpgradeService.Purchase(player, upgradeName)
    if success then
        local profile = PlayerData.Get(player)
        if profile and upgradeName == "Speed" then
            local speed = GameConfig.Race.BaseSpeed
                + profile.Upgrades.Speed * GameConfig.Upgrades.Speed.SpeedPerLevel
            RaceService.SetSpeed(player, speed)
        elseif profile and upgradeName == "CheeseSize" then
            RaceService.SetCheeseLevel(player, profile.Upgrades.CheeseSize)
        end
    end
    purchaseUpgradeRemote:FireClient(player, success, result)
end)

claimDailyRewardRemote.OnServerEvent:Connect(function(player)
    local profile = PlayerData.Get(player)
    if not profile then return end

    local now = os.time()
    local oneDay = 24 * 60 * 60
    if now - profile.LastDailyClaim < oneDay then
        claimDailyRewardRemote:FireClient(player, false, "Already claimed")
        return
    end

    local nextStreak
    if profile.LastDailyClaim > 0 and now - profile.LastDailyClaim <= 2 * oneDay then
        nextStreak = (profile.DailyStreak % #GameConfig.DailyRewards) + 1
    else
        nextStreak = 1
    end

    local reward = GameConfig.DailyRewards[nextStreak]
    profile.LastDailyClaim = now
    profile.DailyStreak = nextStreak
    PlayerData.AddCoins(player, reward)
    claimDailyRewardRemote:FireClient(player, true, reward)
end)
