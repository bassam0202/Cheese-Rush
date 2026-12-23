-- Receives server-authored race updates and exposes them as player attributes
-- for the HUD and biome progression UI.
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

local function setStartInstructionVisible(visible)
    local track = workspace:FindFirstChild("CheeseRushTrack")
    local startingArea = track and track:FindFirstChild("StartingArea")
    local startHeader = startingArea and startingArea:FindFirstChild("StartHeader")
    local startSign = startHeader and startHeader:FindFirstChild("StartSign")

    if startSign and startSign:IsA("BillboardGui") then
        startSign.Enabled = visible
    end
end

raceStateRemote.OnClientEvent:Connect(function(state)
    if typeof(state) ~= "table" then return end

    if isFiniteNumber(state.Distance) then
        player:SetAttribute("RaceDistance", math.max(0, state.Distance))
    end
    if isFiniteNumber(state.Speed) then
        player:SetAttribute("RaceSpeed", math.max(0, state.Speed))
    end
    if isFiniteNumber(state.Lateral) then
        player:SetAttribute("RaceLateral", math.clamp(state.Lateral, -1, 1))
    end
    if isFiniteNumber(state.MaxDistance) then
        player:SetAttribute("RaceMaxDistance", math.max(0, state.MaxDistance))
    end
    if isFiniteNumber(state.Duration) then
        player:SetAttribute("RaceDuration", math.max(0, state.Duration))
    end
    if isFiniteNumber(state.Elapsed) then
        player:SetAttribute("RaceElapsed", math.max(0, state.Elapsed))
    end
    if isFiniteNumber(state.CheeseLevel) then
        player:SetAttribute("CheeseLevel", math.max(0, state.CheeseLevel))
    end
    if isFiniteNumber(state.JumpCooldown) then
        player:SetAttribute("JumpCooldown", math.max(0, state.JumpCooldown))
    end
    if isFiniteNumber(state.JumpCooldownRemaining) then
        player:SetAttribute("JumpCooldownRemaining", math.clamp(
            state.JumpCooldownRemaining,
            0,
            player:GetAttribute("JumpCooldown") or state.JumpCooldown
        ))
    end

    if isFiniteNumber(state.ReturnCountdown) then
        player:SetAttribute("RaceReturnCountdown", math.clamp(state.ReturnCountdown, 0, 5))
    end
    if isFiniteNumber(state.StartSpeed) then
        player:SetAttribute("RaceStartSpeed", math.max(0, state.StartSpeed))
    end
    if isFiniteNumber(state.MinSpeed) then
        player:SetAttribute("RaceMinSpeed", math.max(0, state.MinSpeed))
    end
    if typeof(state.Finished) == "boolean" then
        player:SetAttribute("RaceFinished", state.Finished)
    end
    if typeof(state.Active) == "boolean" then
        player:SetAttribute("RaceStarted", state.Active)
        -- This is a local-only visibility change, so other players still see
        -- the start instruction until they enter the race themselves.
        setStartInstructionVisible(not state.Active)
    end
end)
