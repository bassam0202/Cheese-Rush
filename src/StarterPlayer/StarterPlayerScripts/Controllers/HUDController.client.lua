-- Minimal circular jump cooldown HUD.
-- The ring fills clockwise as the server-validated cooldown recharges.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local GameConfig = require(
    ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig")
)
local raceInput = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RaceInput")

local oldGui = playerGui:FindFirstChild("CheeseRushHUD")
if oldGui then
    oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CheeseRushHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 20
screenGui.Parent = playerGui

local container = Instance.new("Frame")
container.Name = "JumpIndicator"
container.AnchorPoint = Vector2.new(0, 1)
container.Position = UDim2.new(0, 24, 1, -18)
container.Size = UDim2.fromOffset(104, 122)
container.BackgroundTransparency = 1
container.Parent = screenGui

local orb = Instance.new("TextButton")
orb.Name = "JumpOrb"
orb.Size = UDim2.fromOffset(100, 100)
orb.Position = UDim2.fromOffset(2, 0)
orb.BackgroundColor3 = Color3.fromRGB(25, 35, 52)
orb.BorderSizePixel = 0
orb.Text = ""
orb.AutoButtonColor = false
orb.Active = true
orb.Selectable = true
orb.Parent = container

local orbCorner = Instance.new("UICorner")
orbCorner.CornerRadius = UDim.new(1, 0)
orbCorner.Parent = orb

local orbStroke = Instance.new("UIStroke")
orbStroke.Color = Color3.fromRGB(102, 127, 151)
orbStroke.Thickness = 2
orbStroke.Transparency = 0.16
orbStroke.Parent = orb

local orbGradient = Instance.new("UIGradient")
orbGradient.Rotation = 35
orbGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(67, 91, 116)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(35, 49, 69)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(17, 25, 39)),
})
orbGradient.Parent = orb

local inner = Instance.new("Frame")
inner.Name = "OrbCenter"
inner.AnchorPoint = Vector2.new(0.5, 0.5)
inner.Position = UDim2.fromScale(0.5, 0.5)
inner.Size = UDim2.fromOffset(61, 61)
inner.BackgroundColor3 = Color3.fromRGB(20, 29, 43)
inner.BackgroundTransparency = 0.08
inner.BorderSizePixel = 0
inner.Parent = orb

local innerCorner = Instance.new("UICorner")
innerCorner.CornerRadius = UDim.new(1, 0)
innerCorner.Parent = inner

local icon = Instance.new("TextLabel")
icon.Name = "JumpIcon"
icon.BackgroundTransparency = 1
icon.Position = UDim2.fromOffset(0, 3)
icon.Size = UDim2.new(1, 0, 0, 34)
icon.Font = Enum.Font.GothamBlack
icon.Text = "↑"
icon.TextColor3 = Color3.fromRGB(255, 225, 160)
icon.TextSize = 32
icon.Parent = inner

local timer = Instance.new("TextLabel")
timer.Name = "CooldownText"
timer.BackgroundTransparency = 1
timer.Position = UDim2.fromOffset(0, 37)
timer.Size = UDim2.new(1, 0, 0, 15)
timer.Font = Enum.Font.GothamBold
timer.Text = "PULO"
timer.TextColor3 = Color3.fromRGB(124, 231, 166)
timer.TextSize = 10
timer.Parent = inner

local DOT_COUNT = 24
local DOT_RADIUS = 43
local DOT_SIZE = 6
local dots = {}

for index = 1, DOT_COUNT do
    -- Start at twelve o'clock; positive screen Y makes the fill move clockwise.
    local angle = (-math.pi / 2) + ((index - 1) / DOT_COUNT) * (math.pi * 2)
    local dot = Instance.new("Frame")
    dot.Name = string.format("ChargeDot%02d", index)
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.new(
        0.5,
        math.cos(angle) * DOT_RADIUS,
        0.5,
        math.sin(angle) * DOT_RADIUS
    )
    dot.Size = UDim2.fromOffset(DOT_SIZE, DOT_SIZE)
    dot.BackgroundColor3 = Color3.fromRGB(67, 81, 99)
    dot.BorderSizePixel = 0
    dot.ZIndex = 3
    dot.Parent = orb

    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    dots[index] = dot
end

local keyHint = Instance.new("TextLabel")
keyHint.Name = "JumpKeyHint"
keyHint.BackgroundTransparency = 1
keyHint.Position = UDim2.fromOffset(0, 101)
keyHint.Size = UDim2.fromOffset(104, 16)
keyHint.Font = Enum.Font.GothamBold
keyHint.Text = UserInputService.TouchEnabled and "TOQUE PARA PULAR" or "ESPAÇO"
keyHint.TextColor3 = Color3.fromRGB(197, 207, 220)
keyHint.TextSize = 10
keyHint.Parent = container

local lastServerRemaining = player:GetAttribute("JumpCooldownRemaining")
if typeof(lastServerRemaining) ~= "number" then
    lastServerRemaining = 0
end
local lastServerUpdateAt = os.clock()

player:GetAttributeChangedSignal("JumpCooldownRemaining"):Connect(function()
    local value = player:GetAttribute("JumpCooldownRemaining")
    if typeof(value) == "number" then
        lastServerRemaining = value
        lastServerUpdateAt = os.clock()
    end
end)

local function requestJump()
    if player:GetAttribute("RaceStarted") ~= true then
        -- In the lobby, keep the normal Roblox jump behavior.
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Jump = true
        end
        return
    end

    -- During the race, the server validates whether the jump is allowed.
    raceInput:FireServer({ Jump = true })
end

orb.Activated:Connect(requestJump)

RunService.RenderStepped:Connect(function()
    local cooldown = player:GetAttribute("JumpCooldown")
    if typeof(cooldown) ~= "number" or cooldown <= 0 then
        cooldown = GameConfig.Race.JumpCooldown
    end

    -- Smooth the server's 10 Hz cooldown snapshots for a continuous ring animation.
    local remaining = math.max(0, lastServerRemaining - (os.clock() - lastServerUpdateAt))
    remaining = math.clamp(remaining, 0, cooldown)
    local progress = math.clamp(1 - (remaining / cooldown), 0, 1)
    local ready = remaining <= 0.03
    local litDots = math.floor(progress * DOT_COUNT + 0.5)

    local chargeColor = ready
        and Color3.fromRGB(117, 231, 164)
        or Color3.fromRGB(255, 190, 100)

    for index, dot in ipairs(dots) do
        if index <= litDots then
            dot.BackgroundColor3 = chargeColor
            dot.BackgroundTransparency = 0
        else
            dot.BackgroundColor3 = Color3.fromRGB(67, 81, 99)
            dot.BackgroundTransparency = 0.08
        end
    end

    if ready then
        timer.Text = "PULO"
        timer.TextColor3 = Color3.fromRGB(124, 231, 166)
        icon.TextColor3 = Color3.fromRGB(255, 225, 160)
        orbStroke.Color = Color3.fromRGB(117, 231, 164)
    else
        timer.Text = string.format("%.1fs", remaining)
        timer.TextColor3 = Color3.fromRGB(255, 198, 119)
        icon.TextColor3 = Color3.fromRGB(255, 205, 138)
        orbStroke.Color = Color3.fromRGB(255, 190, 100)
    end
end)
