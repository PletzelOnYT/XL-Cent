
-- XL Cent
-- Movement testing interface for your own Roblox experience.
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- Flight assets are from the supplied reference and may require owner permissions.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

local Speed = 1
local Jump = 1
local FlySpeed = 50
local Flying = false
local Noclip = false
local InfiniteJump = false
local Spinning = false
local connections = {}

local function track(connection)
    table.insert(connections, connection)
    return connection
end

local cleanup
local controls
local controlsModule = Player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5)

if controlsModule then
    local ok, result = pcall(function()
        return require(controlsModule):GetControls()
    end)
    if ok then controls = result end
end

local function getCharacter()
    return Player.Character
end

local function getHumanoid()
    local c = getCharacter()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function updateMovement()
    local hum = getHumanoid()
    if not hum then return end
    hum.WalkSpeed = 16 * Speed
    hum.UseJumpPower = true
    hum.JumpPower = 50 * Jump
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "XLCent"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = Player:WaitForChild("PlayerGui")

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function stroke(obj, transparency)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(255,255,255)
    s.Thickness = 1
    s.Transparency = transparency or 0.8
    s.Parent = obj
end

local function glass(parent, size, position)
    local frame = Instance.new("Frame")
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = Color3.fromRGB(15,15,17)
    frame.BackgroundTransparency = 0.12
    frame.BorderSizePixel = 0
    frame.Parent = parent
    corner(frame, 14)
    stroke(frame)
    return frame
end

local Main = Instance.new("CanvasGroup")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(570,390)
Main.BackgroundColor3 = Color3.fromRGB(15,15,17)
Main.BackgroundTransparency = 0.12
Main.BorderSizePixel = 0
Main.GroupTransparency = 1
Main.Parent = GUI

corner(Main,14)
stroke(Main)

Main.AnchorPoint = Vector2.new(0.5,0.5)
Main.Position = UDim2.fromScale(0.5,0.5)

local Top = Instance.new("Frame")
Top.Size = UDim2.new(1,0,0,55)
Top.BackgroundTransparency = 1
Top.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,-130,1,0)
Title.Position = UDim2.fromOffset(18,0)
Title.BackgroundTransparency = 1
Title.Text = "XL Cent"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 17
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Top

local function makeButton(parent, text, size, position)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = Color3.fromRGB(35,35,38)
    b.BackgroundTransparency = 0.15
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.AutoButtonColor = true
    b.Parent = parent
    corner(b,9)
    return b
end

local Minimize = makeButton(
    Top,"—",UDim2.fromOffset(35,32),
    UDim2.new(1,-83,0,11)
)

local Close = makeButton(
    Top,"×",UDim2.fromOffset(35,32),
    UDim2.new(1,-42,0,11)
)

local Mini = Instance.new("TextButton")
Mini.Size = UDim2.fromOffset(58,58)
Mini.Position = UDim2.new(0,30,0.5,-29)
Mini.BackgroundColor3 = Color3.fromRGB(236,115,169)
Mini.BackgroundTransparency = 0.08
Mini.Text = "XL"
Mini.TextColor3 = Color3.new(1,1,1)
Mini.Font = Enum.Font.GothamBold
Mini.TextSize = 17
Mini.Visible = false
Mini.Parent = GUI

corner(Mini,14)
stroke(Mini,0.35)

-- Opening and closing animation

local windowPosition = Main.Position
local windowTween
local transitionId = 0
local transitioning = false

local function animateWindow(open)
    transitionId += 1
    local id = transitionId

    if windowTween then
        windowTween:Cancel()
    end

    if not open and Main.Visible and not transitioning then
        windowPosition = Main.Position
    end

    transitioning = true
    local offset = UDim2.fromOffset(0,18)

    if open then
        Mini.Visible = false
        Main.Visible = true
        Main.Position = windowPosition + offset
        Main.GroupTransparency = 1
    else
        Mini.Visible = true
    end

    windowTween = TweenService:Create(
        Main,
        TweenInfo.new(
            open and 0.30 or 0.20,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        {
            Position = open and windowPosition or windowPosition + offset,
            GroupTransparency = open and 0 or 1
        }
    )

    windowTween.Completed:Once(function(state)
        if id ~= transitionId or state ~= Enum.PlaybackState.Completed then
            return
        end

        transitioning = false
        Main.Visible = open

        if not open then
            Main.Position = windowPosition
        end
    end)

    windowTween:Play()
end

Minimize.Activated:Connect(function()
    animateWindow(false)
end)

Mini.Activated:Connect(function()
    animateWindow(true)
end)

Close.Activated:Connect(function()
    if cleanup then cleanup() end
    GUI:Destroy()
end)

-- Responsive GUI scaling

local scale = Instance.new("UIScale")
scale.Parent = Main

local function resize()
    local cam = workspace.CurrentCamera

    if cam then
        local v = cam.ViewportSize

        scale.Scale = math.min(
            1,
            math.max(
                0.25,
                math.min((v.X-24)/570,(v.Y-32)/390)
            )
        )
    end
end

resize()

-- Window dragging

local dragging = false
local dragStart, startPos, dragInput

Top.InputBegan:Connect(function(input)
    if transitioning then return end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragInput = input
        dragStart = input.Position
        startPos = Main.Position
    end
end)

track(UIS.InputChanged:Connect(function(input)
    if dragging and dragInput and (
        (dragInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement)
        or input == dragInput
    ) then

        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end))

track(UIS.InputEnded:Connect(function(input)
    if input == dragInput then
        dragging = false
        dragInput = nil
    end
end))

-- Sidebar and pages

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0,145,1,-70)
Sidebar.Position = UDim2.fromOffset(12,58)
Sidebar.BackgroundTransparency = 1
Sidebar.Parent = Main

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1,-175,1,-75)
Content.Position = UDim2.fromOffset(160,62)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Categories = {"Movement","Troll","Tools"}
local Pages = {}
local Active = nil

for i,name in ipairs(Categories) do
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.fromScale(1,1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.new(1,1,1)
    page.CanvasSize = UDim2.new(0,0,0,0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = Content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0,10)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    Pages[name] = page

    local tab = makeButton(
        Sidebar,
        name,
        UDim2.new(1,-5,0,40),
        UDim2.fromOffset(0,(i-1)*49)
    )

    tab.Activated:Connect(function()
        for n,p in pairs(Pages) do
            p.Visible = n == name
        end

        for _,v in ipairs(Sidebar:GetChildren()) do
            if v:IsA("TextButton") then
                v.BackgroundColor3 = Color3.fromRGB(35,35,38)
            end
        end

        tab.BackgroundColor3 = Color3.fromRGB(85,85,90)
        Active = name
    end)
end

local orders = {}

local function order(parent, obj)
    orders[parent] = (orders[parent] or 0) + 1
    obj.LayoutOrder = orders[parent]
end

local function section(parent, name)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,-8,0,30)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent

    order(parent,label)
end

-- Mobile-friendly sliders

local function slider(parent, name, minimum, maximum, initial, callback)
    local holder = glass(
        parent,
        UDim2.new(1,-8,0,72),
        UDim2.new()
    )

    holder.BackgroundTransparency = 0.25
    order(parent,holder)

    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(12,7)
    label.Size = UDim2.new(1,-24,0,22)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1,-24,0,6)
    bar.Position = UDim2.fromOffset(12,48)
    bar.BackgroundColor3 = Color3.fromRGB(65,65,70)
    bar.Parent = holder

    corner(bar,5)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.new(1,1,1)
    fill.Size = UDim2.fromScale(
        (initial-minimum)/(maximum-minimum),1
    )
    fill.Parent = bar

    corner(fill,5)

    local knob = Instance.new("TextButton")
    knob.Size = UDim2.fromOffset(15,15)
    knob.AnchorPoint = Vector2.new(0.5,0.5)
    knob.Position = UDim2.fromScale(
        (initial-minimum)/(maximum-minimum),0.5
    )
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.Text = ""
    knob.Parent = bar

    corner(knob,20)

    local value = initial

    local function setValue(v)
        value = math.clamp(v,minimum,maximum)
        local alpha = (value-minimum)/(maximum-minimum)

        fill.Size = UDim2.fromScale(alpha,1)
        knob.Position = UDim2.fromScale(alpha,0.5)
        label.Text = name.."  |  "..string.format("%.1f",value)

        callback(value)
    end

    local function move(input)
        local x = math.clamp(
            (input.Position.X-bar.AbsolutePosition.X)
            /bar.AbsoluteSize.X,
            0,1
        )

        setValue(minimum+(maximum-minimum)*x)
    end

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1,0,0,34)
    hit.Position = UDim2.fromOffset(0,-14)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.ZIndex = 4
    hit.Parent = bar

    local activeInput

    local function begin(input)
        if activeInput then return end

        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            activeInput = input
            parent.ScrollingEnabled = false
            move(input)
        end
    end

    hit.InputBegan:Connect(begin)

    track(UIS.InputChanged:Connect(function(input)
        if not activeInput then return end

        if input == activeInput or (
            activeInput.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            move(input)
        end
    end))

    track(UIS.InputEnded:Connect(function(input)
        if input == activeInput then
            activeInput = nil
            parent.ScrollingEnabled = true
        end
    end))

    label.Text = name.."  |  "..initial

    return setValue
end

-- Toggle buttons

local function toggle(parent,name,initial,callback)
    local holder = glass(
        parent,
        UDim2.new(1,-8,0,48),
        UDim2.new()
    )

    holder.BackgroundTransparency = 0.25
    order(parent,holder)

    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(12,0)
    label.Size = UDim2.new(1,-80,1,0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local enabled = initial

    local button = makeButton(
        holder,
        enabled and "ON" or "OFF",
        UDim2.fromOffset(48,28),
        UDim2.new(1,-60,0.5,-14)
    )

    button.BackgroundColor3 = enabled
        and Color3.fromRGB(100,100,105)
        or Color3.fromRGB(35,35,38)

    button.Activated:Connect(function()
        enabled = not enabled

        button.Text = enabled and "ON" or "OFF"

        button.BackgroundColor3 = enabled
            and Color3.fromRGB(100,100,105)
            or Color3.fromRGB(35,35,38)

        callback(enabled)
    end)
end

-- Movement and flight physics

local boundCharacter, boundHum, boundRoot
local original, collisionStates = nil, {}
local attachment, lift, facing, spin
local idleTrack, moveTrack, windSound
local flyingAnimation = nil

local FLIGHT_ANIMS = {
    R15 = {
        idle = "rbxassetid://77529400769588",
        move = "rbxassetid://132105268936736"
    },
    R6 = {
        idle = "rbxassetid://83451170384745",
        move = "rbxassetid://100590141246788"
    },
}

local WIND_SFX = "rbxassetid://93035214379043"

local function stopFlightEffects()
    for _,track in pairs({
        idle = idleTrack,
        move = moveTrack
    }) do
        pcall(function()
            track:Stop(0.12)
            track:Destroy()
        end)
    end

    idleTrack = nil
    moveTrack = nil
    flyingAnimation = nil

    if windSound then
        windSound:Destroy()
        windSound = nil
    end
end

local function loadFlightEffects(hum, root)
    local animator = hum:FindFirstChildOfClass("Animator")

    local ids = FLIGHT_ANIMS[
        hum.RigType == Enum.HumanoidRigType.R6
        and "R6" or "R15"
    ]

    local function load(id)
        if not animator then return nil end

        local anim = Instance.new("Animation")
        anim.AnimationId = id

        local ok, result = pcall(function()
            return animator:LoadAnimation(anim)
        end)

        anim:Destroy()

        if not ok then
            warn("[XL Cent] Flight animation unavailable: " .. id)
            return nil
        end

        result.Priority = Enum.AnimationPriority.Action
        result.Looped = true

        return result
    end

    idleTrack = load(ids.idle)
    moveTrack = load(ids.move)

    windSound = Instance.new("Sound")
    windSound.Name = "XLFlightWind"
    windSound.SoundId = WIND_SFX
    windSound.Looped = true
    windSound.Volume = 1.2
    windSound.Parent = root
end

local function updateFlightEffects(moving)
    if flyingAnimation == moving then return end

    flyingAnimation = moving

    local desired, other

    if moving then
        desired, other = moveTrack, idleTrack
    else
        desired, other = idleTrack, moveTrack
    end

    if other then
        pcall(function()
            other:Stop(0.15)
        end)
    end

    if desired then
        pcall(function()
            desired:Play(0.15)
        end)
    end

    if windSound then
        if moving then
            windSound:Play()
        else
            windSound:Stop()
        end
    end
end

local flightWasActive, spinWasActive = false, false
local upInput, downInput
local closed = false

-- Mobile flight controls

local touchFly = Instance.new("Frame")
touchFly.Name = "FlightTouchControls"
touchFly.AnchorPoint = Vector2.new(1,0.5)
touchFly.Position = UDim2.new(1,-18,0.5,0)
touchFly.Size = UDim2.fromOffset(66,112)
touchFly.BackgroundTransparency = 1
touchFly.Visible = false
touchFly.Parent = GUI

local up = makeButton(
    touchFly,"UP",
    UDim2.fromOffset(66,50),
    UDim2.fromOffset(0,0)
)

local down = makeButton(
    touchFly,"DOWN",
    UDim2.fromOffset(66,50),
    UDim2.fromOffset(0,62)
)

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1
end

up.InputBegan:Connect(function(input)
    if isPress(input) then upInput = input end
end)

down.InputBegan:Connect(function(input)
    if isPress(input) then downInput = input end
end)

track(UIS.InputEnded:Connect(function(input)
    if input == upInput then upInput = nil end
    if input == downInput then downInput = nil end
end))

track(UIS.WindowFocusReleased:Connect(function()
    upInput, downInput = nil, nil
end))

local function destroy(obj)
    if obj then obj:Destroy() end
end

local function restoreCollisions()
    for part,value in pairs(collisionStates) do
        if part.Parent then
            part.CanCollide = value
        end
    end

    table.clear(collisionStates)
end

local function detach()
    stopFlightEffects()

    destroy(lift)
    destroy(facing)
    destroy(spin)
    destroy(attachment)

    lift, facing, spin, attachment = nil,nil,nil,nil

    restoreCollisions()

    if boundHum and boundHum.Parent and original then
        boundHum.AutoRotate = original.AutoRotate
        boundHum.PlatformStand = original.PlatformStand
        boundHum.WalkSpeed = original.WalkSpeed
        boundHum.JumpPower = original.JumpPower
        boundHum.JumpHeight = original.JumpHeight
        boundHum.UseJumpPower = original.UseJumpPower

        if flightWasActive and not original.PlatformStand then
            boundHum:ChangeState(
                Enum.HumanoidStateType.GettingUp
            )
        end
    end

    if boundRoot and boundRoot.Parent then
        if flightWasActive then
            boundRoot.AssemblyLinearVelocity = Vector3.zero
        end

        if spinWasActive then
            boundRoot.AssemblyAngularVelocity = Vector3.zero
        end
    end

    flightWasActive, spinWasActive = false,false

    boundCharacter, boundHum, boundRoot, original =
        nil,nil,nil,nil
end

local function bindCharacter()
    local char = getCharacter()
    local hum = getHumanoid()
    local root = char and char:FindFirstChild("HumanoidRootPart")

    if char == boundCharacter
        and hum == boundHum
        and root == boundRoot
        and hum
        and hum.Health > 0 then

        return hum,root
    end

    detach()

    if not char or not hum or not root or hum.Health <= 0 then
        return nil,nil
    end

    boundCharacter = char
    boundHum = hum
    boundRoot = root

    original = {
        AutoRotate = hum.AutoRotate,
        PlatformStand = hum.PlatformStand,
        WalkSpeed = hum.WalkSpeed,
        JumpPower = hum.JumpPower,
        JumpHeight = hum.JumpHeight,
        UseJumpPower = hum.UseJumpPower
    }

    updateMovement()

    return hum,root
end

local function getAttachment(root)
    if not attachment then
        attachment = Instance.new("Attachment")
        attachment.Name = "ECMovementAttachment"
        attachment.Parent = root
    end

    return attachment
end

-- Camera-relative movement.
-- Uses the default Roblox joystick on mobile.

local function flightDirection(hum)
    if UIS:GetFocusedTextBox() then
        return Vector3.zero
    end

    local cam = workspace.CurrentCamera

    if not controls then
        local scripts = Player:FindFirstChild("PlayerScripts")
        local module = scripts and scripts:FindFirstChild("PlayerModule")

        if module then
            pcall(function()
                controls = require(module):GetControls()
            end)
        end
    end

    local move

    if controls then
        local ok, result = pcall(function()
            return controls:GetMoveVector()
        end)

        if ok and typeof(result) == "Vector3" then
            move = result
        end
    end

    if not move then
        local x =
            (UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0)
            - (UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0)

        local z =
            (UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
            - (UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0)

        move = Vector3.new(x,0,z)
    end

    local dir = cam and (
        cam.CFrame.RightVector * move.X
        - cam.CFrame.LookVector * move.Z
    ) or hum.MoveDirection

    local vertical =
        (upInput or UIS:IsKeyDown(Enum.KeyCode.Space))
        and 1 or 0

    if downInput or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        vertical -= 1
    end

    dir += Vector3.yAxis * vertical

    if dir.Magnitude > 1 then
        dir = dir.Unit
    end

    return dir.Magnitude > 0.01 and dir or Vector3.zero
end

local function updatePhysics()
    local hum,root = bindCharacter()

    touchFly.Visible = Flying and UIS.TouchEnabled

    if not hum or not root or hum.Health <= 0 then
        return
    end

    if Flying or Spinning then
        hum.AutoRotate = false
    elseif flightWasActive or spinWasActive then
        hum.AutoRotate = original.AutoRotate
    end

    -- Flight

    if Flying then
        if not lift then
            lift = Instance.new("LinearVelocity")
            lift.Name = "ECFlightVelocity"
            lift.Attachment0 = getAttachment(root)
            lift.RelativeTo = Enum.ActuatorRelativeTo.World
            lift.VelocityConstraintMode =
                Enum.VelocityConstraintMode.Vector

            lift.ForceLimitsEnabled = false
            lift.VectorVelocity = Vector3.zero
            lift.Parent = root

            hum.PlatformStand = true

            loadFlightEffects(hum,root)
        end

        local direction = flightDirection(hum)

        lift.VectorVelocity = direction * FlySpeed

        updateFlightEffects(direction.Magnitude > 0.01)

        if not Spinning then
            if not facing then
                facing = Instance.new("AlignOrientation")
                facing.Name = "ECFlightOrientation"
                facing.Mode = Enum.OrientationAlignmentMode.OneAttachment
                facing.Attachment0 = getAttachment(root)
                facing.Responsiveness = 30
                facing.MaxTorque = math.huge
                facing.Parent = root
            end

            local camera = workspace.CurrentCamera

            if direction.Magnitude > 0.01 then
                local unit = direction.Unit

                local upVector =
                    math.abs(unit:Dot(Vector3.yAxis)) > 0.98
                    and Vector3.zAxis or Vector3.yAxis

                facing.CFrame = CFrame.lookAt(
                    Vector3.zero,unit,upVector
                )
            elseif camera then
                facing.CFrame = camera.CFrame.Rotation
            end
        else
            destroy(facing)
            facing = nil
        end

    elseif flightWasActive then
        stopFlightEffects()

        destroy(lift)
        destroy(facing)

        lift,facing = nil,nil

        root.AssemblyLinearVelocity = Vector3.zero
        hum.PlatformStand = original.PlatformStand

        if not original.PlatformStand then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end

        upInput,downInput = nil,nil
    end

    -- Continuous character rotation

    if Spinning then
        if not spin then
            spin = Instance.new("AngularVelocity")
            spin.Name = "ECSpin"
            spin.Attachment0 = getAttachment(root)
            spin.RelativeTo = Enum.ActuatorRelativeTo.World
            spin.MaxTorque = math.huge
            spin.AngularVelocity = Vector3.new(0,20,0)
            spin.Parent = root
        end
    elseif spinWasActive then
        destroy(spin)
        spin = nil

        root.AssemblyAngularVelocity = Vector3.zero
    end

    flightWasActive = Flying
    spinWasActive = Spinning

    -- Collision testing

    if Noclip then
        for _,part in ipairs(boundCharacter:GetDescendants()) do
            if part:IsA("BasePart") then
                if collisionStates[part] == nil then
                    collisionStates[part] = part.CanCollide
                end

                if part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    elseif next(collisionStates) then
        restoreCollisions()
    end
end

-- Movement tab
-- Toggles appear above sliders.

local movement = Pages.Movement

section(movement,"MOVEMENT SETTINGS")

toggle(movement,"Fly",false,function(enabled)
    Flying = enabled
end)

toggle(movement,"Noclip",false,function(enabled)
    Noclip = enabled
end)

toggle(movement,"Infinite Jump",false,function(enabled)
    InfiniteJump = enabled
end)

section(movement,"SLIDERS")

slider(movement,"Speed Multiplier",0.5,5,1,function(v)
    Speed = v
    updateMovement()
end)

slider(movement,"Jump Multiplier",0.5,5,1,function(v)
    Jump = v
    updateMovement()
end)

slider(movement,"Fly Speed",10,300,50,function(v)
    FlySpeed = v
end)

track(UIS.JumpRequest:Connect(function()
    if InfiniteJump and not Flying then
        local hum = getHumanoid()

        if hum and hum.Health > 0 then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

-- Troll tab

local troll = Pages.Troll

section(troll,"TESTING EFFECTS")

toggle(troll,"Spin Character",false,function(enabled)
    Spinning = enabled
end)

-- Tools tab

local tools = Pages.Tools

section(tools,"PLAYER UTILITIES")

local reset = makeButton(
    tools,
    "Reset Character",
    UDim2.new(1,-8,0,42),
    UDim2.new()
)

order(tools,reset)

local refresh = makeButton(
    tools,
    "Refresh Character",
    UDim2.new(1,-8,0,42),
    UDim2.new()
)

order(tools,refresh)

local function respawn(button, action)
    local remote = ReplicatedStorage:FindFirstChild(
        "ECRespawnRequest"
    )

    if remote and remote:IsA("RemoteEvent") then
        remote:FireServer(action)
    else
        local text = button.Text

        button.Text = "Requires server script"

        task.delay(2,function()
            if button.Parent then
                button.Text = text
            end
        end)
    end
end

reset.Activated:Connect(function()
    respawn(reset,"reset")
end)

refresh.Activated:Connect(function()
    respawn(refresh,"refresh")
end)

-- Character lifecycle

track(Player.CharacterRemoving:Connect(function()
    detach()
end))

track(RunService.PreSimulation:Connect(function()
    if not closed then
        updatePhysics()
    end
end))

track(RunService.RenderStepped:Connect(resize))

-- Cleanup

cleanup = function()
    if closed then return end

    closed = true
    transitionId += 1

    if windowTween then
        windowTween:Cancel()
    end

    Flying = false
    Noclip = false
    InfiniteJump = false
    Spinning = false

    for _,connection in ipairs(connections) do
        connection:Disconnect()
    end

    table.clear(connections)

    detach()
end

GUI.Destroying:Connect(cleanup)

-- Initial page and opening animation

Pages.Movement.Visible = true
Active = "Movement"

local firstTab = Sidebar:FindFirstChildOfClass("TextButton")

if firstTab then
    firstTab.BackgroundColor3 = Color3.fromRGB(85,85,90)
end

animateWindow(true)

print("XL Cent loaded.")
