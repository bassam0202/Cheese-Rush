-- Server-authoritative runner movement.
-- Clients send only lateral input and a jump request; distance and progression
-- are measured and enforced by the server.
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

local function calculateDuration(cheeseLevel)
    return GameConfig.Race.BaseRunDuration
        + cheeseLevel * GameConfig.Race.RunDurationPerCheeseLevel
end

local function getSpeedAtElapsed(startSpeed, elapsed)
    local minimumSpeed = GameConfig.Race.MinRunSpeed
    local deceleration = GameConfig.Race.Deceleration
    local elapsedTime = math.max(0, elapsed)

    -- Quadratic slowdown: the longer the run lasts, the faster speed is lost.
    return math.max(
        minimumSpeed,
        startSpeed - deceleration * elapsedTime * elapsedTime
    )
end

local function calculateMaxDistance(startSpeed, duration)
    local minimumSpeed = GameConfig.Race.MinRunSpeed
    local deceleration = GameConfig.Race.Deceleration

    if deceleration <= 0 or startSpeed <= minimumSpeed then
        return math.min(GameConfig.Race.FinishDistance, startSpeed * duration)
    end

    -- Solve startSpeed - deceleration * t^2 = minimumSpeed.
    local timeToMinimum = math.sqrt((startSpeed - minimumSpeed) / deceleration)
    local decelerationTime = math.min(duration, timeToMinimum)

    -- Integral of the quadratic speed curve:
    -- distance = startSpeed*t - (deceleration*t^3)/3.
    local distanceDuringDeceleration =
        startSpeed * decelerationTime
        - (deceleration * decelerationTime * decelerationTime * decelerationTime) / 3

    local timeAtMinimum = math.max(0, duration - decelerationTime)
    local totalDistance =
        distanceDuringDeceleration + minimumSpeed * timeAtMinimum

    return math.min(GameConfig.Race.FinishDistance, totalDistance)
end

local function prepareCharacter(player, state)
    local character = player.Character
    if not character then return nil, nil end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return nil, nil end

    if state.Character ~= character then
        state.Character = character
        state.StartZ = root.Position.Z
        state.Distance = 0
        state.Elapsed = 0
        state.Finished = false
        state.LastJumpAt = -math.huge

        humanoid.AutoRotate = false
        humanoid.WalkSpeed = 0
        humanoid.UseJumpPower = true
        humanoid.JumpPower = 0

        -- Face down the track (+Z). Server ownership keeps the auto-run speed
        -- and lateral limits authoritative rather than client-controlled.
        root.CFrame = CFrame.lookAt(
            root.Position,
            root.Position + Vector3.new(0, 0, 1)
        )
        pcall(function()
            root:SetNetworkOwner(nil)
        end)
    end

    return humanoid, root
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
        if not state or not state.Active or state.Finished or typeof(input) ~= "table" then return end

        local now = os.clock()
        if now - state.LastInputAt < 0.02 then return end
        state.LastInputAt = now

        local lateral = input.Lateral
        if typeof(lateral) == "number" and lateral == lateral
            and lateral > -math.huge and lateral < math.huge then
            state.Lateral = math.clamp(lateral, -1, 1)
        end

        if input.Jump == true and now - state.LastJumpRequestAt >= 0.15 then
            state.JumpRequested = true
            state.LastJumpRequestAt = now
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        states[player] = nil
    end)

    -- The player can explore the staging area first. Crossing the start trigger
    -- is the only way to begin the automatic run.
    task.spawn(function()
        local track = workspace:WaitForChild("CheeseRushTrack", 30)
        if not track then
            warn("[CheeseRush] Track was not created; start trigger was not connected.")
            return
        end

        local startingArea = track:WaitForChild("StartingArea", 30)
        if not startingArea then
            warn("[CheeseRush] StartingArea is missing.")
            return
        end

        local trigger = startingArea:WaitForChild("StartTrigger", 30)
        if not trigger or not trigger:IsA("BasePart") then
            warn("[CheeseRush] StartTrigger is missing or invalid.")
            return
        end

        trigger.Touched:Connect(function(hit)
            local character = hit:FindFirstAncestorOfClass("Model")
            if not character then return end

            local player = Players:GetPlayerFromCharacter(character)
            if player then
                RaceService.Begin(player)
            end
        end)
    end)

    local broadcastAccumulator = 0
    RunService.Heartbeat:Connect(function(dt)
        for player, state in pairs(states) do
            if player.Parent == Players and state.Active then
                if state.Character and state.Character ~= player.Character then
                    -- A respawn returns the player to the staging area.
                    state.Active = false
                    state.Character = nil
                    state.Lateral = 0
                    state.JumpRequested = false
                end
            end

            if player.Parent == Players and state.Active then
                local humanoid, root = prepareCharacter(player, state)

                if humanoid and root and humanoid.Health > 0 then
                    if not state.Finished then
                        state.Elapsed += dt
                        state.Speed = getSpeedAtElapsed(state.StartSpeed, state.Elapsed)

                        local currentVelocity = root.AssemblyLinearVelocity
                        local lateralVelocity = state.Lateral * GameConfig.Race.LateralSpeed

                        -- Invisible track walls are the physical boundary. These
                        -- checks also prevent the controller from pushing outward
                        -- once the character reaches either edge.
                        local halfWidth = GameConfig.Race.TrackWidth / 2 - 2
                        if root.Position.X <= -halfWidth and lateralVelocity < 0 then
                            lateralVelocity = 0
                        elseif root.Position.X >= halfWidth and lateralVelocity > 0 then
                            lateralVelocity = 0
                        end

                        local verticalVelocity = currentVelocity.Y
                        if state.JumpRequested then
                            if humanoid.FloorMaterial ~= Enum.Material.Air
                                and os.clock() - state.LastJumpAt >= GameConfig.Race.JumpCooldown then
                                verticalVelocity = GameConfig.Race.JumpPower
                                state.LastJumpAt = os.clock()
                                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                            end
                            state.JumpRequested = false
                        end

                        root.AssemblyLinearVelocity = Vector3.new(
                            lateralVelocity,
                            verticalVelocity,
                            state.Speed
                        )

                        state.Distance = math.max(
                            state.Distance,
                            math.max(0, root.Position.Z - state.StartZ)
                        )

                        if state.Distance >= state.MaxDistance
                            or state.Elapsed >= state.Duration then
                            state.Distance = math.min(state.Distance, state.MaxDistance)
                            state.Finished = true
                            state.Lateral = 0
                            local finishVelocity = root.AssemblyLinearVelocity
                            root.AssemblyLinearVelocity = Vector3.new(0, finishVelocity.Y, 0)
                        end
                    else
                        local finishVelocity = root.AssemblyLinearVelocity
                        root.AssemblyLinearVelocity = Vector3.new(0, finishVelocity.Y, 0)
                    end
                end
            end
        end

        broadcastAccumulator += dt
        if broadcastAccumulator >= 0.1 then
            broadcastAccumulator = 0
            for player, state in pairs(states) do
                if player.Parent == Players then
                    raceStateRemote:FireClient(player, {
                        Distance = state.Distance,
                        Speed = state.Speed,
                        Lateral = state.Lateral,
                        Finished = state.Finished,
                        MaxDistance = state.MaxDistance,
                        Duration = state.Duration,
                        Elapsed = state.Elapsed,
                        CheeseLevel = state.CheeseLevel,
                        StartSpeed = state.StartSpeed,
                        MinSpeed = GameConfig.Race.MinRunSpeed,
                        JumpCooldown = GameConfig.Race.JumpCooldown,
                        JumpCooldownRemaining = math.max(
                            0,
                            GameConfig.Race.JumpCooldown - (os.clock() - state.LastJumpAt)
                        ),
                        Active = state.Active,
                    })
                end
            end
        end
    end)
end

function RaceService.Start(player, speed, cheeseLevel)
    cheeseLevel = math.max(0, math.floor(cheeseLevel or 0))
    speed = math.clamp(speed, GameConfig.Race.BaseSpeed, GameConfig.Race.MaxSpeed)
    local duration = calculateDuration(cheeseLevel)

    states[player] = {
        Distance = 0,
        Active = false,
        StartSpeed = speed,
        Speed = speed,
        CheeseLevel = cheeseLevel,
        Duration = duration,
        MaxDistance = calculateMaxDistance(speed, duration),
        Elapsed = 0,
        Lateral = 0,
        JumpRequested = false,
        LastJumpAt = -math.huge,
        LastJumpRequestAt = -math.huge,
        LastInputAt = 0,
        Finished = false,
        Character = nil,
        StartZ = nil,
    }
end

function RaceService.Begin(player)
    local state = states[player]
    if not state or state.Active or state.Finished then
        return false
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or not root or humanoid.Health <= 0 then
        return false
    end

    state.Active = true
    state.Character = nil
    state.StartZ = nil
    state.Distance = 0
    state.Elapsed = 0
    state.Lateral = 0
    state.JumpRequested = false
    state.LastJumpAt = -math.huge
    state.Finished = false
    return true
end

function RaceService.SetSpeed(player, speed)
    local state = states[player]
    if not state or typeof(speed) ~= "number" then return false end

    state.StartSpeed = math.clamp(speed, GameConfig.Race.BaseSpeed, GameConfig.Race.MaxSpeed)
    state.Speed = getSpeedAtElapsed(state.StartSpeed, state.Elapsed)
    state.MaxDistance = calculateMaxDistance(state.StartSpeed, state.Duration)
    return true
end

function RaceService.SetCheeseLevel(player, cheeseLevel)
    local state = states[player]
    if not state or typeof(cheeseLevel) ~= "number" then return false end

    state.CheeseLevel = math.max(0, math.floor(cheeseLevel))
    state.Duration = calculateDuration(state.CheeseLevel)
    state.MaxDistance = calculateMaxDistance(state.StartSpeed, state.Duration)
    return true
end

function RaceService.GetState(player)
    return states[player]
end

return RaceService
