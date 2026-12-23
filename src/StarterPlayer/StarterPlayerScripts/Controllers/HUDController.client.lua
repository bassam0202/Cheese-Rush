-- Compact jump cooldown HUD. Cooldown timing comes from server-authored race state.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CheeseRushHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 10
screenGui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "JumpCooldownPanel"
panel.AnchorPoint = Vector2.new(0, 1)
panel.Position = UDim2.new(0, 24, 1, -112)
panel.Size = UDim2.fromOffset(210, 72)
panel.BackgroundColor3 = Color3.fromRGB(23, 29, 42)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 12)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(91, 112, 137)
panelStroke.Transparency = 0.25
panelStroke.Thickness = 1
panelStroke.Parent = panel

local title = Instance.new("TextLabel")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(14, 8)
title.Size = UDim2.fromOffset(100, 18)
title.Font = Enum.Font.GothamBold
title.Text = "PULO"
title.TextColor3 = Color3.fromRGB(245, 247, 250)
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local keyHint = Instance.new("TextLabel")
keyHint.Name = "KeyHint"
keyHint.BackgroundColor3 = Color3.fromRGB(48, 58, 75)
keyHint.Position = UDim2.new(1, -62, 0, 7)
keyHint.Size = UDim2.fromOffset(48, 20)
keyHint.Font = Enum.Font.GothamBold
keyHint.Text = "ESPAÇO"
keyHint.TextColor3 = Color3.fromRGB(225, 232, 240)
keyHint.TextSize = 10
keyHint.Parent = panel

local keyCorner = Instance.new("UICorner")
keyCorner.CornerRadius = UDim.new(0, 5)
keyCorner.Parent = keyHint

local status = Instance.new("TextLabel")
status.Name = "Status"
status.BackgroundTransparency = 1
status.Position = UDim2.fromOffset(14, 28)
status.Size = UDim2.new(1, -28, 0, 16)
status.Font = Enum.Font.GothamMedium
status.Text = "PULO DISPONÍVEL"
status.TextColor3 = Color3.fromRGB(109, 229, 153)
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = panel

local barBackground = Instance.new("Frame")
barBackground.Name = "CooldownBarBackground"
barBackground.Position = UDim2.fromOffset(14, 52)
barBackground.Size = UDim2.new(1, -28, 0, 8)
barBackground.BackgroundColor3 = Color3.fromRGB(54, 64, 80)
barBackground.BorderSizePixel = 0
barBackground.ClipsDescendants = true
barBackground.Parent = panel

local barBackgroundCorner = Instance.new("UICorner")
barBackgroundCorner.CornerRadius = UDim.new(1, 0)
barBackgroundCorner.Parent = barBackground

local barFill = Instance.new("Frame")
barFill.Name = "CooldownProgress"
barFill.Size = UDim2.fromScale(1, 1)
barFill.BackgroundColor3 = Color3.fromRGB(109, 229, 153)
barFill.BorderSizePixel = 0
barFill.Parent = barBackground

local barFillCorner = Instance.new("UICorner")
barFillCorner.CornerRadius = UDim.new(1, 0)
barFillCorner.Parent = barFill

local lastServerRemaining = player:GetAttribute("JumpCooldownRemaining") or 0
local lastServerUpdateAt = os.clock()

player:GetAttributeChangedSignal("JumpCooldownRemaining"):Connect(function()
    local value = player:GetAttribute("JumpCooldownRemaining")
    if typeof(value) == "number" then
        lastServerRemaining = value
        lastServerUpdateAt = os.clock()
    end
end)

RunService.RenderStepped:Connect(function()
    local cooldown = player:GetAttribute("JumpCooldown")
    if typeof(cooldown) ~= "number" or cooldown <= 0 then
        cooldown = GameConfig.Race.JumpCooldown
    end

    -- Smoothly count down between the server's 10 Hz authoritative updates.
    local remaining = math.max(0, lastServerRemaining - (os.clock() - lastServerUpdateAt))
    remaining = math.clamp(remaining, 0, cooldown)
    local progress = math.clamp(1 - (remaining / cooldown), 0, 1)
    local ready = remaining <= 0.03

    barFill.Size = UDim2.fromScale(progress, 1)
    if ready then
        status.Text = "PULO DISPONÍVEL"
        status.TextColor3 = Color3.fromRGB(109, 229, 153)
        barFill.BackgroundColor3 = Color3.fromRGB(109, 229, 153)
    else
        status.Text = string.format("RECARGA  %.1fs", remaining)
        status.TextColor3 = Color3.fromRGB(255, 195, 104)
        barFill.BackgroundColor3 = Color3.fromRGB(255, 195, 104)
    end
end)
