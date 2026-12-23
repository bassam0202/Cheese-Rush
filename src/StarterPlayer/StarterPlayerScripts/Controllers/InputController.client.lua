-- Keyboard/gamepad input for the auto-runner.
-- Forward movement is automatic; the player controls only lateral direction and jump.
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local raceInput = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RaceInput")

local leftDown = false
local rightDown = false
local gamepadX = 0
local jumpQueued = false
local dirty = true
local lastAxis = 99
local lastSend = 0
local SEND_INTERVAL = 1 / 20

local function getLateralAxis()
    local keyboardAxis = (rightDown and 1 or 0) - (leftDown and 1 or 0)
    return math.clamp(keyboardAxis + gamepadX, -1, 1)
end

local function markDirty()
    dirty = true
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left then
        leftDown = true
        markDirty()
    elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right then
        rightDown = true
        markDirty()
    elseif input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Up
        or input.KeyCode == Enum.KeyCode.ButtonA then
        jumpQueued = true
        markDirty()
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left then
        leftDown = false
        markDirty()
    elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right then
        rightDown = false
        markDirty()
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Gamepad1
        and input.KeyCode == Enum.KeyCode.Thumbstick1 then
        local newX = math.clamp(input.Position.X, -1, 1)
        if math.abs(newX - gamepadX) >= 0.04 then
            gamepadX = newX
            markDirty()
        end
    end
end)

RunService.Heartbeat:Connect(function()
    local now = os.clock()
    local axis = getLateralAxis()
    if dirty and now - lastSend >= SEND_INTERVAL then
        raceInput:FireServer({
            Lateral = axis,
            Jump = jumpQueued,
        })
        lastAxis = axis
        jumpQueued = false
        dirty = false
        lastSend = now
    end
end)
