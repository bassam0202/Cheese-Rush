-- Minimal circular jump button with a clockwise cooldown ring.
-- The server remains authoritative for jump eligibility and cooldown.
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

local orb = Instance.new("TextButton")
orb.Name = "JumpOrb"
orb.AnchorPoint = Vector2.new(0, 1)
orb.Position = UDim2.new(0, 24, 1, -24)
orb.Size = UDim2.fromOffset(96, 96)
orb.BackgroundColor3 = Color3.fromRGB(25, 35, 52)
orb.BorderSizePixel = 0
orb.Text = ""
orb.AutoButtonColor = false
orb.Active = true
orb.Selectable = true
orb.Parent = screenGui

local orbCorner = Instance.new("UICorner")
orbCorner.CornerRadius = UDim.new(1, 0)
orbCorner.Parent = orb

local orbStroke = Instance.new("UIStroke")
orbStroke.Color = Color3.fromRGB(112, 231, 166)
orbStroke.Thickness = 2
orbStroke.Transparency = 0.08
orbStroke.Parent = orb

local arrow = Instance.new("TextLabel")
arrow.Name = "JumpArrow"
arrow.BackgroundTransparency = 1
arrow.AnchorPoint = Vector2.new(0.5, 0.5)
arrow.Position = UDim2.fromScale(0.5, 0.47)
arrow.Size = UDim2.fromOffset(76, 78)
arrow.Font = Enum.Font.GothamBlack
arrow.Text = "↑"
arrow.TextColor3 = Color3.fromRGB(255, 255, 255)
arrow.TextSize = 62
arrow.Parent = orb

local timer = Instance.new("TextLabel")
timer.Name = "CooldownText"
timer.BackgroundTransparency = 1
timer.AnchorPoint = Vector2.new(0.5, 1)
timer.Position = UDim2.new(0.5, 0, 1, -11)
timer.Size = UDim2.fromOffset(48, 17)
timer.Font = Enum.Font.GothamBold
timer.Text = ""
timer.TextColor3 = Color3.fromRGB(255, 205, 135)
timer.TextSize = 11
timer.Parent = orb

local DOT_COUNT = 20
local DOT_RADIUS = 43
local DOT_SIZE = 5
local dots = {}

for index = 1, DOT_COUNT do
    -- Dot 1 starts at twelve o'clock; the following dots progress clockwise.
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

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = dot

    dots[index] = dot
end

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
        -- In the lobby, preserve standard Roblox jumping.
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Jump = true
        end
        return
    end

    -- During the race, the server validates the jump request and cooldown.
    raceInput:FireServer({ Jump = true })
end

orb.Activated:Connect(requestJump)

RunService.RenderStepped:Connect(function()
    local cooldown = player:GetAttribute("JumpCooldown")
    if typeof(cooldown) ~= "number" or cooldown <= 0 then
        cooldown = GameConfig.Race.JumpCooldown
    end

    -- Smooth the server's cooldown snapshots between network updates.
    local remaining = math.max(0, lastServerRemaining - (os.clock() - lastServerUpdateAt))
    remaining = math.clamp(remaining, 0, cooldown)
    local progress = math.clamp(1 - (remaining / cooldown), 0, 1)
    local ready = remaining <= 0.03
    local litDots = math.floor(progress * DOT_COUNT + 0.5)

    local chargeColor = ready
        and Color3.fromRGB(112, 231, 166)
        or Color3.fromRGB(255, 190, 100)

    for index, dot in ipairs(dots) do
        dot.BackgroundColor3 = index <= litDots
            and chargeColor
            or Color3.fromRGB(67, 81, 99)
    end

    arrow.TextColor3 = ready
        and Color3.fromRGB(255, 255, 255)
        or Color3.fromRGB(205, 211, 220)
    orbStroke.Color = chargeColor

    timer.Text = ready and "" or string.format("%.1f", remaining)
    timer.TextColor3 = chargeColor
end)
