-- Server-owned race state. Clients send only input intent, never distance or rewards.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local NetworkNames = require(Shared:WaitForChild("NetworkNames"))

local RaceService = {}
local states = {}
local remotesFolder
local raceStateRemote
local raceInputRemote

local function getOrCreateRemote(name)
    local remote = remotesFolder:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = remotesFolder
    end
    return remote
end

function RaceService.Init()
    remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
    if not remotesFolder then
        remotesFolder = Instance.new("Folder")
        remotesFolder.Name = "Remotes"
        remotesFolder.Parent = ReplicatedStorage
    end

    raceStateRemote = getOrCreateRemote(NetworkNames.RaceState)
    raceInputRemote = getOrCreateRemote(NetworkNames.RaceInput)

    raceInputRemote.OnServerEvent:Connect(function(player, input)
        local state = states[player]
        if not state or typeof(input) ~= "table" then return end
        local lane = input.Lane
        if typeof(lane) == "number" and lane == lane then
            state.Lane = math.clamp(lane, -1, 1)
        end
        if input.Jump == true then
            state.JumpRequested = true
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        states[player] = nil
    end)

    local broadcastAccumulator = 0
    RunService.Heartbeat:Connect(function(dt)
        for player, state in pairs(states) do
            if player.Parent == Players and not state.Finished then
                state.Distance += state.Speed * dt
                if state.Distance >= GameConfig.Race.FinishDistance then
                    state.Distance = GameConfig.Race.FinishDistance
                    state.Finished = true
                end
            end
        end

        -- Avoid sending a state packet every rendered frame.
        broadcastAccumulator += dt
        if broadcastAccumulator >= 0.1 then
            broadcastAccumulator = 0
            for player, state in pairs(states) do
                if player.Parent == Players then
                    raceStateRemote:FireClient(player, {
                        Distance = state.Distance,
                        Speed = state.Speed,
                        Lane = state.Lane,
                        Finished = state.Finished,
                    })
                end
            end
        end
    end)
end

function RaceService.Start(player, speed)
    states[player] = {
        Distance = 0,
        Speed = math.clamp(speed, GameConfig.Race.BaseSpeed, GameConfig.Race.MaxSpeed),
        Lane = 0,
        JumpRequested = false,
        Finished = false,
    }
end

function RaceService.SetSpeed(player, speed)
    local state = states[player]
    if not state or typeof(speed) ~= "number" then return false end
    state.Speed = math.clamp(speed, GameConfig.Race.BaseSpeed, GameConfig.Race.MaxSpeed)
    return true
end

function RaceService.GetState(player)
    return states[player]
end

return RaceService
