-- Sends bounded input intent only; server owns race distance and rewards.
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local raceInput = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RaceInput")
local lane = 0
local lastSend = 0
local SEND_INTERVAL = 1 / 20

local function send(jump)
    if os.clock() - lastSend < SEND_INTERVAL then return end
    lastSend = os.clock()
    raceInput:FireServer({ Lane = lane, Jump = jump == true })
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left then
        lane = math.max(-1, lane - 1)
        send(false)
    elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right then
        lane = math.min(1, lane + 1)
        send(false)
    elseif input.KeyCode == Enum.KeyCode.Space then
        send(true)
    end
end)

UserInputService.InputChanged:Connect(function(input, processed)
    if processed then return end
    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        if input.KeyCode == Enum.KeyCode.Thumbstick1 then
            lane = math.clamp(input.Position.X, -1, 1)
            send(false)
        end
    end
end)
