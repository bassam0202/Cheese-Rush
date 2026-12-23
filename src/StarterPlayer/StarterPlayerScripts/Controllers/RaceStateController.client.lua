-- Receives authoritative race updates from the server.
-- The local player attributes make the latest values available to future HUD
-- controllers without trusting client-provided distance, speed, or rewards.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local raceStateRemote = remotes:WaitForChild("RaceState")

local function isFiniteNumber(value)
    return typeof(value) == "number"
        and value == value
        and value > -math.huge
        and value < math.huge
end

raceStateRemote.OnClientEvent:Connect(function(state)
    if typeof(state) ~= "table" then
        return
    end

    if isFiniteNumber(state.Distance) then
        player:SetAttribute("RaceDistance", math.max(0, state.Distance))
    end

    if isFiniteNumber(state.Speed) then
        player:SetAttribute("RaceSpeed", math.max(0, state.Speed))
    end

    if isFiniteNumber(state.Lane) then
        player:SetAttribute("RaceLane", math.clamp(state.Lane, -1, 1))
    end

    if typeof(state.Finished) == "boolean" then
        player:SetAttribute("RaceFinished", state.Finished)
    end
end)
