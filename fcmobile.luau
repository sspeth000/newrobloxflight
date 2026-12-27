
--// FLIGHT CONTROLLER V11
--// Drift-corrected camera-relative flight
--// Instant movement, Physics state, draggable GUI

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- SETTINGS
--==================================================

local SPEED = 45
local DEADZONE = 0.05

--==================================================
-- GUI PARENT
--==================================================

local function getSafeContainer()

    if type(gethui) == "function" then
        local success, result = pcall(gethui)
        if success and result then
            return result
        end
    end

    if type(getgenv) == "function" then
        local success, env = pcall(getgenv)

        if success and type(env) == "table"
            and type(env.gethui) == "function" then

            local ok, result = pcall(env.gethui)

            if ok and result then
                return result
            end
        end
    end

    local success = pcall(function()
        return CoreGui.Name
    end)

    if success then
        return CoreGui
    end

    return PlayerGui
end

local GUI_PARENT = getSafeContainer()

pcall(function()
    local old = GUI_PARENT:FindFirstChild("FlightControllerV11")
    if old then
        old:Destroy()
    end
end)

--==================================================
-- GUI
--==================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FlightControllerV11"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GUI_PARENT

local Panel = Instance.new("Frame")
Panel.Name = "MainPanel"
Panel.Size = UDim2.fromOffset(260, 205)
Panel.Position = UDim2.new(0.5, -130, 0.5, -102)
Panel.BackgroundColor3 = Color3.fromRGB(22, 24, 31)
Panel.BorderSizePixel = 0
Panel.Active = true
Panel.Parent = ScreenGui

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 12)
PanelCorner.Parent = Panel

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = Color3.fromRGB(65, 72, 90)
PanelStroke.Thickness = 1
PanelStroke.Parent = Panel

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 42)
Header.BackgroundColor3 = Color3.fromRGB(31, 35, 45)
Header.BorderSizePixel = 0
Header.Active = true
Header.Parent = Panel

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local HeaderCover = Instance.new("Frame")
HeaderCover.Size = UDim2.new(1, 0, 0, 12)
HeaderCover.Position = UDim2.new(0, 0, 1, -12)
HeaderCover.BackgroundColor3 = Header.BackgroundColor3
HeaderCover.BorderSizePixel = 0
HeaderCover.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -55, 1, 0)
Title.Position = UDim2.fromOffset(13, 0)
Title.BackgroundTransparency = 1
Title.Text = "FLIGHT CONTROLLER"
Title.TextColor3 = Color3.fromRGB(235, 238, 245)
Title.TextSize = 13
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinimizeButton"
MinimizeButton.Size = UDim2.fromOffset(32, 30)
MinimizeButton.Position = UDim2.new(1, -38, 0, 6)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(48, 53, 66)
MinimizeButton.Text = "−"
MinimizeButton.TextColor3 = Color3.fromRGB(240, 240, 245)
MinimizeButton.TextSize = 22
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 7)
MinCorner.Parent = MinimizeButton

local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -24, 1, -55)
Content.Position = UDim2.fromOffset(12, 49)
Content.BackgroundTransparency = 1
Content.Parent = Panel

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, 0, 0, 25)
Status.BackgroundTransparency = 1
Status.Text = "STATUS: DISABLED"
Status.TextColor3 = Color3.fromRGB(220, 100, 100)
Status.TextSize = 12
Status.Font = Enum.Font.GothamBold
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Content

local FlightToggle = Instance.new("TextButton")
FlightToggle.Size = UDim2.new(1, 0, 0, 42)
FlightToggle.Position = UDim2.fromOffset(0, 34)
FlightToggle.BackgroundColor3 = Color3.fromRGB(45, 125, 85)
FlightToggle.Text = "ENABLE FLIGHT"
FlightToggle.TextColor3 = Color3.new(1, 1, 1)
FlightToggle.TextSize = 13
FlightToggle.Font = Enum.Font.GothamBold
FlightToggle.Parent = Content

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 8)
ToggleCorner.Parent = FlightToggle

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(1, 0, 0, 20)
SpeedLabel.Position = UDim2.fromOffset(0, 88)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "FLIGHT SPEED"
SpeedLabel.TextColor3 = Color3.fromRGB(175, 182, 198)
SpeedLabel.TextSize = 11
SpeedLabel.Font = Enum.Font.GothamBold
SpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
SpeedLabel.Parent = Content

local SpeedInput = Instance.new("TextBox")
SpeedInput.Size = UDim2.new(1, 0, 0, 35)
SpeedInput.Position = UDim2.fromOffset(0, 112)
SpeedInput.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
SpeedInput.Text = tostring(SPEED)
SpeedInput.PlaceholderText = "Enter speed"
SpeedInput.TextColor3 = Color3.fromRGB(240, 240, 245)
SpeedInput.TextSize = 13
SpeedInput.Font = Enum.Font.Gotham
SpeedInput.ClearTextOnFocus = false
SpeedInput.Parent = Content

local SpeedCorner = Instance.new("UICorner")
SpeedCorner.CornerRadius = UDim.new(0, 7)
SpeedCorner.Parent = SpeedInput

local SpeedStroke = Instance.new("UIStroke")
SpeedStroke.Color = Color3.fromRGB(65, 72, 90)
SpeedStroke.Thickness = 1
SpeedStroke.Parent = SpeedInput

local MiniButton = Instance.new("TextButton")
MiniButton.Name = "MiniButton"
MiniButton.Size = UDim2.fromOffset(54, 54)
MiniButton.Position = UDim2.new(0.5, -27, 0.5, -27)
MiniButton.BackgroundColor3 = Color3.fromRGB(35, 105, 170)
MiniButton.Text = "FC"
MiniButton.TextColor3 = Color3.new(1, 1, 1)
MiniButton.TextSize = 17
MiniButton.Font = Enum.Font.GothamBold
MiniButton.Visible = false
MiniButton.Active = true
MiniButton.AutoButtonColor = false
MiniButton.Parent = ScreenGui

local MiniCorner = Instance.new("UICorner")
MiniCorner.CornerRadius = UDim.new(1, 0)
MiniCorner.Parent = MiniButton

local MiniStroke = Instance.new("UIStroke")
MiniStroke.Color = Color3.fromRGB(105, 175, 235)
MiniStroke.Thickness = 2
MiniStroke.Parent = MiniButton

--==================================================
-- WINDOW POSITION MEMORY
--==================================================

local ExpandedPosition = Panel.Position
local MinimizedPosition = MiniButton.Position

local function minimizeGUI()

    if not Panel.Visible then
        return
    end

    ExpandedPosition = Panel.Position
    Panel.Visible = false
    MiniButton.Position = MinimizedPosition
    MiniButton.Visible = true

end

local function expandGUI()

    if Panel.Visible then
        return
    end

    MiniButton.Visible = false
    Panel.Position = ExpandedPosition
    Panel.Visible = true

end

MinimizeButton.Activated:Connect(minimizeGUI)

--==================================================
-- DRAG SYSTEM
--==================================================

local function makeDraggable(handle, getPosition, setPosition, onTap)

    local dragging = false
    local dragged = false
    local activeInput
    local dragStart
    local startPosition

    local DRAG_THRESHOLD = 7

    handle.InputBegan:Connect(function(input)

        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        dragging = true
        dragged = false
        activeInput = input
        dragStart = input.Position
        startPosition = getPosition()

    end)

    UserInputService.InputChanged:Connect(function(input)

        if not dragging then
            return
        end

        local isMouseMovement =
            input.UserInputType == Enum.UserInputType.MouseMovement

        local isActiveTouch = input == activeInput

        if not isMouseMovement and not isActiveTouch then
            return
        end

        local delta = input.Position - dragStart

        if delta.Magnitude > DRAG_THRESHOLD then
            dragged = true
        end

        if dragged then

            setPosition(UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            ))

        end

    end)

    UserInputService.InputEnded:Connect(function(input)

        if not dragging or not activeInput then
            return
        end

        local isMouseRelease =
            activeInput.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseButton1

        local isTouchRelease = input == activeInput

        if not isMouseRelease and not isTouchRelease then
            return
        end

        dragging = false
        activeInput = nil

        if not dragged and onTap then
            onTap()
        end

    end)

end

makeDraggable(
    Header,
    function()
        return Panel.Position
    end,
    function(position)
        Panel.Position = position
        ExpandedPosition = position
    end
)

makeDraggable(
    MiniButton,
    function()
        return MiniButton.Position
    end,
    function(position)
        MiniButton.Position = position
        MinimizedPosition = position
    end,
    expandGUI
)

--==================================================
-- FLIGHT SYSTEM
--==================================================

local Character
local Humanoid
local Root

local FlightEnabled = false

local FlightAttachment
local FlightVelocity
local Controls
local FlightRaycastParams = RaycastParams.new()
FlightRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
FlightRaycastParams.RespectCanCollide = true

local OriginalPlatformStand = false
local OriginalAutoRotate = true

local function getControls()

    if Controls then
        return Controls
    end

    local success, result = pcall(function()
        local PlayerScripts = Player:WaitForChild("PlayerScripts")
        local PlayerModule = require(
            PlayerScripts:WaitForChild("PlayerModule")
        )

        return PlayerModule:GetControls()
    end)

    if success then
        Controls = result
    end

    return Controls

end

local function getCharacterParts()

    Character = Player.Character

    if not Character then
        return false
    end

    Humanoid = Character:FindFirstChildOfClass("Humanoid")
    Root = Character:FindFirstChild("HumanoidRootPart")

    return Humanoid ~= nil and Root ~= nil

end

local function removeFlightObjects()

    if FlightVelocity then
        FlightVelocity:Destroy()
        FlightVelocity = nil
    end

    if FlightAttachment then
        FlightAttachment:Destroy()
        FlightAttachment = nil
    end

end

local function stopFlight()

    FlightEnabled = false

    removeFlightObjects()

    if Root and Root.Parent then
        Root.AssemblyAngularVelocity = Vector3.zero
    end

    if Humanoid and Humanoid.Parent then
        Humanoid.PlatformStand = OriginalPlatformStand
        Humanoid.AutoRotate = OriginalAutoRotate
        Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end

    Status.Text = "STATUS: DISABLED"
    Status.TextColor3 = Color3.fromRGB(220, 100, 100)

    FlightToggle.Text = "ENABLE FLIGHT"
    FlightToggle.BackgroundColor3 = Color3.fromRGB(45, 125, 85)

end

local function startFlight()

    if not getCharacterParts() then
        return
    end

    FlightRaycastParams.FilterDescendantsInstances = { Character }
    FlightRaycastParams.CollisionGroup = Root.CollisionGroup

    if not getControls() then
        warn("Flight Controller: Could not load controls.")
        return
    end

    removeFlightObjects()

    OriginalPlatformStand = Humanoid.PlatformStand
    OriginalAutoRotate = Humanoid.AutoRotate

    FlightAttachment = Instance.new("Attachment")
    FlightAttachment.Name = "FlightControllerAttachment"
    FlightAttachment.Parent = Root

    FlightVelocity = Instance.new("LinearVelocity")
    FlightVelocity.Name = "FlightControllerVelocity"
    FlightVelocity.Attachment0 = FlightAttachment
    FlightVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    FlightVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    FlightVelocity.ForceLimitsEnabled = false
    FlightVelocity.VectorVelocity = Vector3.zero
    FlightVelocity.Parent = Root

    FlightEnabled = true

    Humanoid.AutoRotate = false
    Humanoid.PlatformStand = true
    Humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    Status.Text = "STATUS: ENABLED"
    Status.TextColor3 = Color3.fromRGB(100, 220, 145)

    FlightToggle.Text = "DISABLE FLIGHT"
    FlightToggle.BackgroundColor3 = Color3.fromRGB(155, 65, 65)

end

--==================================================
-- SPEED INPUT
--==================================================

SpeedInput.FocusLost:Connect(function()

    local value = tonumber(SpeedInput.Text)

    if value then
        SPEED = math.max(0, value)
    end

    SpeedInput.Text = tostring(SPEED)

end)

--==================================================
-- FLIGHT TOGGLE
--==================================================

FlightToggle.Activated:Connect(function()

    if FlightEnabled then
        stopFlight()
    else
        startFlight()
    end

end)

--==================================================
-- DRIFT-CORRECTED MOVEMENT
--==================================================

RunService.PreSimulation:Connect(function(deltaTime)

    if not FlightEnabled then
        return
    end

    if not Root or not Root.Parent
        or not Humanoid or Humanoid.Health <= 0 then

        stopFlight()
        return
    end

    local controls = getControls()
    local camera = workspace.CurrentCamera

    if not controls or not camera or not FlightVelocity then
        return
    end

    local moveVector = controls:GetMoveVector()

    -- Build direction from camera axes.
    local direction =
        camera.CFrame.RightVector * moveVector.X
        - camera.CFrame.LookVector * moveVector.Z

    if direction.Magnitude > 1 then
        direction = direction.Unit
    end

    if direction.Magnitude < DEADZONE then
        direction = Vector3.zero
    end

    local targetVelocity = direction * SPEED
    local displacement = targetVelocity * deltaTime

    if displacement.Magnitude > 0 then
        local hit = workspace:Blockcast(
            Root.CFrame,
            Root.Size,
            displacement,
            FlightRaycastParams
        )

        if hit then
            local intoSurface = targetVelocity:Dot(hit.Normal)
            if intoSurface < 0 then
                targetVelocity -= hit.Normal * intoSurface
            end
        end
    end

    FlightVelocity.VectorVelocity = targetVelocity

    -- Correct accumulated rotational drift.
    Root.AssemblyAngularVelocity = Vector3.zero

    -- Maintain trip-like state.
    if not Humanoid.PlatformStand then
        Humanoid.PlatformStand = true
    end

    if Humanoid:GetState() ~= Enum.HumanoidStateType.Physics then
        Humanoid:ChangeState(Enum.HumanoidStateType.Physics)
    end

end)

--==================================================
-- CAMERA ROTATION
--==================================================

RunService.PostSimulation:Connect(function()

    if not FlightEnabled then
        return
    end

    if not Root or not Root.Parent then
        return
    end

    local camera = workspace.CurrentCamera

    if not camera then
        return
    end

    Root.CFrame =
        CFrame.new(Root.Position)
        * camera.CFrame.Rotation

    Root.AssemblyAngularVelocity = Vector3.zero

end)

--==================================================
-- RESPAWN HANDLING
--==================================================

Player.CharacterAdded:Connect(function(newCharacter)

    local wasEnabled = FlightEnabled

    stopFlight()

    Character = newCharacter

    task.wait(0.5)

    getCharacterParts()

    if wasEnabled then
        startFlight()
    end

end)

--==================================================
-- CLEANUP
--==================================================

ScreenGui.Destroying:Connect(function()
    stopFlight()
end)

print("Flight Controller V11 loaded.")
