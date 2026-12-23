-- Shows a five-second return-to-lobby prompt when the server ends a run.
-- The server owns the countdown and teleport; this controller only presents the UI.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local returnToSpawnRemote = ReplicatedStorage
    :WaitForChild("Remotes")
    :WaitForChild("ReturnToSpawn")

local previousGui = playerGui:FindFirstChild("ReturnToSpawnHUD")
if previousGui then
    previousGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ReturnToSpawnHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 40
screenGui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "ReturnPanel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.78, 0)
panel.Size = UDim2.fromOffset(370, 158)
panel.BackgroundColor3 = Color3.fromRGB(24, 34, 48)
panel.BackgroundTransparency = 0.04
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 16)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(218, 174, 104)
panelStroke.Thickness = 1.5
panelStroke.Transparency = 0.18
panelStroke.Parent = panel

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Position = UDim2.fromOffset(18, 12)
title.Size = UDim2.new(1, -36, 0, 28)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "FIM DE CORRIDA"
title.TextColor3 = Color3.fromRGB(255, 226, 166)
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Center
title.Parent = panel

local subtitle = Instance.new("TextLabel")
subtitle.Name = "Subtitle"
subtitle.Position = UDim2.fromOffset(18, 41)
subtitle.Size = UDim2.new(1, -36, 0, 20)
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "Você parou. Volte ao lobby para tentar novamente."
subtitle.TextColor3 = Color3.fromRGB(211, 220, 230)
subtitle.TextSize = 12
subtitle.TextWrapped = true
subtitle.Parent = panel

local returnButton = Instance.new("TextButton")
returnButton.Name = "ReturnButton"
returnButton.AnchorPoint = Vector2.new(0.5, 0)
returnButton.Position = UDim2.new(0.5, 0, 0, 69)
returnButton.Size = UDim2.new(1, -36, 0, 43)
returnButton.BackgroundColor3 = Color3.fromRGB(220, 174, 91)
returnButton.BorderSizePixel = 0
returnButton.AutoButtonColor = true
returnButton.Font = Enum.Font.GothamBold
returnButton.Text = "VOLTAR AO SPAWN"
returnButton.TextColor3 = Color3.fromRGB(28, 35, 43)
returnButton.TextSize = 15
returnButton.Parent = panel

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 10)
buttonCorner.Parent = returnButton

local countdownLabel = Instance.new("TextLabel")
countdownLabel.Name = "Countdown"
countdownLabel.AnchorPoint = Vector2.new(0.5, 0)
countdownLabel.Position = UDim2.new(0.5, 0, 0, 119)
countdownLabel.Size = UDim2.new(1, -36, 0, 22)
countdownLabel.BackgroundTransparency = 1
countdownLabel.Font = Enum.Font.GothamMedium
countdownLabel.Text = "Retorno automático em 5 s"
countdownLabel.TextColor3 = Color3.fromRGB(190, 202, 215)
countdownLabel.TextSize = 12
countdownLabel.Parent = panel

local lastServerRemaining = 5
local lastServerUpdateAt = os.clock()
local requestSent = false

local function updateCountdownBaseline()
    local value = player:GetAttribute("RaceReturnCountdown")
    if typeof(value) == "number" then
        lastServerRemaining = math.clamp(value, 0, 5)
        lastServerUpdateAt = os.clock()
    end
end

local function updateVisibility()
    local finished = player:GetAttribute("RaceFinished") == true
    panel.Visible = finished

    if not finished then
        requestSent = false
        returnButton.Active = true
        returnButton.AutoButtonColor = true
        returnButton.Text = "VOLTAR AO SPAWN"
        countdownLabel.Text = "Retorno automático em 5 s"
    else
        updateCountdownBaseline()
    end
end

player:GetAttributeChangedSignal("RaceReturnCountdown"):Connect(updateCountdownBaseline)
player:GetAttributeChangedSignal("RaceFinished"):Connect(updateVisibility)

returnButton.Activated:Connect(function()
    if requestSent or player:GetAttribute("RaceFinished") ~= true then
        return
    end

    requestSent = true
    returnButton.Active = false
    returnButton.AutoButtonColor = false
    returnButton.Text = "VOLTANDO AO SPAWN..."
    returnToSpawnRemote:FireServer()
end)

RunService.RenderStepped:Connect(function()
    if not panel.Visible or requestSent then
        return
    end

    local remaining = math.max(
        0,
        lastServerRemaining - (os.clock() - lastServerUpdateAt)
    )

    if remaining <= 0 then
        countdownLabel.Text = "Voltando ao spawn..."
    else
        countdownLabel.Text = string.format(
            "Retorno automático em %d s",
            math.ceil(remaining)
        )
    end
end)

updateVisibility()
