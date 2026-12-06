-- XL Cent V4
-- Movement testing interface for your own Roblox experience.
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- Camera-relative flight and server-authorized touch fling.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

local Speed = 1
local Jump = 1
local FlySpeed = 45
local Flying = false
local Noclip = false
local InfiniteJump = false
local FlingEnabled = false
local connections = {}
local function track(connection)
    table.insert(connections, connection)
    return connection
end
local cleanup
local controls
local controlsModule = Player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5)
if controlsModule then
    local ok, result = pcall(function() return require(controlsModule):GetControls() end)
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

local playerGui = Player:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("XLCent")
if previous then previous:Destroy() end
GUI.Parent = playerGui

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
Main.Size = UDim2.fromOffset(490,340)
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

local GREEN = Color3.fromRGB(38,172,105)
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
    b.AutoButtonColor = false
    b.BorderSizePixel = 0
    b.Parent = parent
    corner(b,9)
    stroke(b,0.88)
    local pressScale = Instance.new("UIScale",b)
    local function pop(v)
        TweenService:Create(pressScale,TweenInfo.new(0.14,Enum.EasingStyle.Quad),{Scale=v}):Play()
    end
    b.MouseButton1Down:Connect(function() pop(0.95) end)
    b.MouseButton1Up:Connect(function() pop(1) end)
    b.MouseLeave:Connect(function() pop(1) end)
    return b
end

local Minimize = makeButton(
    Top,"—",UDim2.fromOffset(35,32),UDim2.new(1,-83,0,11)
)

local Close = makeButton(
    Top,"×",UDim2.fromOffset(35,32),UDim2.new(1,-42,0,11)
)

local Mini = Instance.new("TextButton")
Mini.Size = UDim2.fromOffset(40,40)
Mini.Position = UDim2.new(0,14,0.5,-20)
Mini.BackgroundColor3 = GREEN
Mini.BackgroundTransparency = 0.08
Mini.Text = "XL"
Mini.TextColor3 = Color3.new(1,1,1)
Mini.Font = Enum.Font.GothamBold
Mini.TextSize = 15
Mini.Visible = false
Mini.Parent = GUI
corner(Mini,10)
stroke(Mini,0.35)
-- Upload a logo in Roblox Creator Dashboard and paste its asset ID below.
local LOGO_IMAGE = "" -- e.g. "rbxassetid://YOUR_ASSET_ID"
if LOGO_IMAGE ~= "" then
    Mini.Text = ""
    local logo = Instance.new("ImageLabel",Mini)
    logo.BackgroundTransparency = 1
    logo.Size = UDim2.new(1,-8,1,-8)
    logo.Position = UDim2.fromOffset(4,4)
    logo.ScaleType = Enum.ScaleType.Fit
    logo.Image = LOGO_IMAGE
end

local windowPosition = Main.Position
local windowTween, scaleTween
local transitionId = 0
local transitioning = false
local scale = Instance.new("UIScale",Main)
local fitScale = 1
local lastViewport
local function resize()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local v = cam.ViewportSize
    if v == lastViewport then return end
    lastViewport = v
    local touch = UIS.TouchEnabled and not UIS.KeyboardEnabled
    fitScale = math.max(0.2,math.min(touch and 0.88 or 1,(v.X-44)/490,(v.Y-54)/340))
    if not transitioning then scale.Scale = fitScale end
    local x = math.max(0,(v.X-490*fitScale)/2-8)
    local y = math.max(0,(v.Y-340*fitScale)/2-8)
    windowPosition = UDim2.new(0.5,math.clamp(windowPosition.X.Offset,-x,x),0.5,math.clamp(windowPosition.Y.Offset,-y,y))
    if not transitioning then Main.Position = windowPosition end
end
resize()
local function animateWindow(open)
    transitionId += 1
    local id = transitionId
    if windowTween then windowTween:Cancel() end
    if scaleTween then scaleTween:Cancel() end
    if not open and Main.Visible and not transitioning then windowPosition = Main.Position end
    transitioning = true
    local offset = UDim2.fromOffset(0,22)
    if open then
        Mini.Visible = false
        Main.Visible = true
        Main.Position = windowPosition + offset
        Main.GroupTransparency = 1
        scale.Scale = fitScale * 0.90
    end
    local info = TweenInfo.new(open and 0.34 or 0.19,Enum.EasingStyle.Quint,open and Enum.EasingDirection.Out or Enum.EasingDirection.In)
    windowTween = TweenService:Create(Main,info,{Position=open and windowPosition or windowPosition+offset,GroupTransparency=open and 0 or 1})
    scaleTween = TweenService:Create(scale,info,{Scale=open and fitScale or fitScale*0.93})
    windowTween.Completed:Once(function(state)
        if id ~= transitionId or state ~= Enum.PlaybackState.Completed then return end
        transitioning = false
        Main.Visible = open
        Mini.Visible = not open
        Main.Position = windowPosition
        scale.Scale = fitScale
    end)
    windowTween:Play(); scaleTween:Play()
end
Minimize.Activated:Connect(function() if not transitioning then animateWindow(false) end end)
Mini.Activated:Connect(function() if not transitioning then animateWindow(true) end end)
Close.Activated:Connect(function()
    if cleanup then cleanup() end
    GUI:Destroy()
end)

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
        (dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
        or input == dragInput
    ) then
        local delta = input.Position - dragStart
        local v = workspace.CurrentCamera.ViewportSize
        local x = math.max(0,(v.X-490*fitScale)/2-8)
        local y = math.max(0,(v.Y-340*fitScale)/2-8)
        Main.Position = UDim2.new(0.5,math.clamp(startPos.X.Offset+delta.X,-x,x),0.5,math.clamp(startPos.Y.Offset+delta.Y,-y,y))
        windowPosition = Main.Position
    end
end))

track(UIS.InputEnded:Connect(function(input)
    if input == dragInput then
        dragging = false
        dragInput = nil
    end
end))

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0,112,1,-70)
Sidebar.Position = UDim2.fromOffset(12,58)
Sidebar.BackgroundTransparency = 1
Sidebar.Parent = Main

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1,-147,1,-75)
Content.Position = UDim2.fromOffset(132,62)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Categories = {"Movement","Troll","Tools","Visuals"}
local Pages = {}
local Active = nil

for i,name in ipairs(Categories) do
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.fromScale(1,1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
    page.ClipsDescendants = true
    page.ScrollBarImageColor3 = Color3.new(1,1,1)
    page.CanvasSize = UDim2.new(0,0,0,0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = Content

    local padding = Instance.new("UIPadding", page)
    padding.PaddingLeft = UDim.new(0,5)
    padding.PaddingRight = UDim.new(0,5)
    padding.PaddingTop = UDim.new(0,4)
    padding.PaddingBottom = UDim.new(0,8)
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0,7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    Pages[name] = page

    local tab = makeButton(
        Sidebar,name,
        UDim2.new(1,-7,0,37),
        UDim2.fromOffset(2,(i-1)*45)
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
        tab.BackgroundColor3 = Color3.fromRGB(28,105,66)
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
    label.Size = UDim2.new(1,-4,0,24)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    order(parent,label)
end

local function slider(parent, name, minimum, maximum, initial, callback)
    local holder = glass(parent,UDim2.new(1,-4,0,64),UDim2.new())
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
    bar.Position = UDim2.fromOffset(12,42)
    bar.BackgroundColor3 = Color3.fromRGB(65,65,70)
    bar.Parent = holder
    corner(bar,5)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = GREEN
    fill.Size = UDim2.fromScale((initial-minimum)/(maximum-minimum),1)
    fill.Parent = bar
    corner(fill,5)

    local knob = Instance.new("TextButton")
    knob.Size = UDim2.fromOffset(15,15)
    knob.AnchorPoint = Vector2.new(0.5,0.5)
    knob.Position = UDim2.fromScale((initial-minimum)/(maximum-minimum),0.5)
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
            (input.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1
        )
        setValue(minimum+(maximum-minimum)*x)
    end

    -- A wide hit target makes sliders easier to use on touch screens.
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
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            activeInput = input
            parent.ScrollingEnabled = false
            move(input)
        end
    end
    hit.InputBegan:Connect(begin)
    track(UIS.InputChanged:Connect(function(input)
        if not activeInput then return end
        if input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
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

local function toggle(parent,name,initial,callback)
    local holder = glass(parent,UDim2.new(1,-4,0,42),UDim2.new())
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
    local button = makeButton(holder,"",UDim2.fromOffset(44,24),UDim2.new(1,-54,0.5,-12))
    corner(button,13)
    local knob = Instance.new("Frame",button)
    knob.Size = UDim2.fromOffset(16,16)
    knob.Position = UDim2.fromOffset(4,4)
    knob.BackgroundColor3 = Color3.fromRGB(242,246,244)
    knob.BorderSizePixel = 0
    corner(knob,9)
    local function set(v,notify)
        enabled = v
        TweenService:Create(button,TweenInfo.new(0.18),{BackgroundColor3=v and GREEN or Color3.fromRGB(54,54,59)}):Play()
        TweenService:Create(knob,TweenInfo.new(0.2,Enum.EasingStyle.Quart),{Position=UDim2.fromOffset(v and 24 or 4,4)}):Play()
        if notify then callback(v) end
    end
    set(initial,false)
    button.Activated:Connect(function() set(not enabled,true) end)
    local rowHit = Instance.new("TextButton",holder)
    rowHit.Text = ""
    rowHit.BackgroundTransparency = 1
    rowHit.Size = UDim2.new(1,-60,1,0)
    rowHit.Activated:Connect(function() set(not enabled,true) end)
    return set
end

-- Runtime physics state. Constraints are created on the current character and
-- removed when the corresponding feature is disabled or the character changes.
local boundCharacter, boundHum, boundRoot
local original, collisionStates = nil, {}
local attachment, lift, facing
local flightWasActive = false
local closed = false
local function destroy(obj)
    if obj then obj:Destroy() end
end
local function restoreCollisions()
    for part,value in pairs(collisionStates) do
        if part.Parent then part.CanCollide = value end
    end
    table.clear(collisionStates)
end
local function detach()
    destroy(lift); destroy(facing); destroy(attachment)
    lift, facing, attachment = nil,nil,nil
    restoreCollisions()
    if boundHum and boundHum.Parent and original then
        boundHum.AutoRotate = original.AutoRotate
        boundHum.PlatformStand = original.PlatformStand
        boundHum.WalkSpeed = original.WalkSpeed
        boundHum.JumpPower = original.JumpPower
        boundHum.JumpHeight = original.JumpHeight
        boundHum.UseJumpPower = original.UseJumpPower
        if flightWasActive and not original.PlatformStand then
            boundHum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end
    if boundRoot and boundRoot.Parent then
        if flightWasActive then boundRoot.AssemblyLinearVelocity = Vector3.zero end
    end
    flightWasActive = false
    boundCharacter, boundHum, boundRoot, original = nil,nil,nil,nil
end
local function bindCharacter()
    local char = getCharacter()
    local hum = getHumanoid()
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if char == boundCharacter and hum == boundHum and root == boundRoot and hum and hum.Health > 0 then return hum,root end
    detach()
    if not char or not hum or not root or hum.Health <= 0 then return nil,nil end
    boundCharacter, boundHum, boundRoot = char,hum,root
    original = {AutoRotate=hum.AutoRotate,PlatformStand=hum.PlatformStand,WalkSpeed=hum.WalkSpeed,
        JumpPower=hum.JumpPower,JumpHeight=hum.JumpHeight,UseJumpPower=hum.UseJumpPower}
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
local function flightAxes(hum,cf)
    if UIS:GetFocusedTextBox() then return 0,0,0 end
    local move
    if not controls then
        local scripts = Player:FindFirstChild("PlayerScripts")
        local module = scripts and scripts:FindFirstChild("PlayerModule")
        if module then pcall(function() controls = require(module):GetControls() end) end
    end
    if controls then
        local ok, result = pcall(function() return controls:GetMoveVector() end)
        if ok and typeof(result)=="Vector3" then move=result end
    end
    local forward,side
    if move then
        forward,side = -move.Z,move.X
    else
        local flat = Vector3.new(cf.LookVector.X,0,cf.LookVector.Z)
        flat = flat.Magnitude > 0.001 and flat.Unit or Vector3.new(0,0,-1)
        local right = flat:Cross(Vector3.yAxis)
        forward,side = hum.MoveDirection:Dot(flat),hum.MoveDirection:Dot(right)
    end
    local vertical = (UIS:IsKeyDown(Enum.KeyCode.Space) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 1 or 0)
    return forward,side,vertical
end
local function updatePhysics(dt)
    local hum,root = bindCharacter()
    if not hum or not root or hum.Health <= 0 then return end
    if Flying then
        if not lift then
            lift = Instance.new("LinearVelocity")
            lift.Name = "XLFlightVelocity"
            lift.Attachment0 = getAttachment(root)
            lift.RelativeTo = Enum.ActuatorRelativeTo.World
            lift.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
            lift.ForceLimitsEnabled = false
            lift.VectorVelocity = Vector3.zero
            lift.Parent = root
            facing = Instance.new("AlignOrientation")
            facing.Name = "XLFlightOrientation"
            facing.Mode = Enum.OrientationAlignmentMode.OneAttachment
            facing.Attachment0 = getAttachment(root)
            facing.Responsiveness = 35
            facing.MaxTorque = math.huge
            facing.CFrame = root.CFrame.Rotation
            facing.Parent = root
            hum.AutoRotate = false
            hum.PlatformStand = true
        end
        local cam = workspace.CurrentCamera
        if cam then
            local cf = cam.CFrame
            local forward,side,vertical = flightAxes(hum,cf)
            local dir = cf.LookVector*forward + cf.RightVector*side + Vector3.yAxis*vertical
            if dir.Magnitude > 1 then dir=dir.Unit end
            lift.VectorVelocity = dir * FlySpeed
            -- Remain upright; camera pitch changes travel direction only.
            local flat = Vector3.new(cf.LookVector.X,0,cf.LookVector.Z)
            if flat.Magnitude > 0.001 then
                facing.CFrame = CFrame.lookAt(Vector3.zero,flat.Unit)
            end
        else
            lift.VectorVelocity = Vector3.zero
        end
    elseif flightWasActive then
        destroy(lift); destroy(facing); lift,facing=nil,nil
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        hum.AutoRotate = original.AutoRotate
        hum.PlatformStand = original.PlatformStand
        if not original.PlatformStand then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end
    flightWasActive = Flying
    if Noclip then
        for _,part in ipairs(boundCharacter:GetDescendants()) do
            if part:IsA("BasePart") then
                if collisionStates[part] == nil then collisionStates[part] = part.CanCollide end
                if part.CanCollide then part.CanCollide = false end
            end
        end
    elseif next(collisionStates) then
        restoreCollisions()
    end
end

local movement = Pages.Movement
section(movement,"MOVEMENT SETTINGS")
toggle(movement,"Fly",false,function(enabled) Flying = enabled end)
toggle(movement,"Noclip",false,function(enabled) Noclip = enabled end)
toggle(movement,"Infinite Jump",false,function(enabled) InfiniteJump = enabled end)
section(movement,"SLIDERS")
slider(movement,"Speed Multiplier",0.5,5,1,function(v) Speed=v; updateMovement() end)
slider(movement,"Jump Multiplier",0.5,5,1,function(v) Jump=v; updateMovement() end)
slider(movement,"Fly Speed",10,300,45,function(v) FlySpeed=v end)

track(UIS.JumpRequest:Connect(function()
    if InfiniteJump and not Flying then
        local hum = getHumanoid()
        if hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

local troll = Pages.Troll
section(troll,"TESTING EFFECTS")
local flingRemote = ReplicatedStorage:FindFirstChild("XLCentTouchFling")
local flingSwitch, flingStatus, flingConnection
local flingRequest = 0
local function setFlingStatus(message, enabled)
    flingStatus.Text = message
    flingStatus.TextColor3 = enabled and GREEN or Color3.fromRGB(180,180,185)
end
local function connectFling(remote)
    if flingConnection then flingConnection:Disconnect() end
    flingConnection = track(remote.OnClientEvent:Connect(function(request, enabled, message)
        if request ~= flingRequest then return end
        FlingEnabled = enabled == true
        flingSwitch(FlingEnabled,false)
        setFlingStatus(tostring(message),FlingEnabled)
    end))
end
flingSwitch = toggle(troll,"Fling",false,function(enabled)
    flingRequest = flingRequest + 1
    local request = flingRequest
    local remote = ReplicatedStorage:FindFirstChild("XLCentTouchFling")
    if not remote or not remote:IsA("RemoteEvent") then
        FlingEnabled = false
        flingSwitch(false,false)
        setFlingStatus("Install the server companion first.",false)
        return
    end
    flingRemote = remote
    connectFling(remote)
    setFlingStatus("Waiting for server...",false)
    remote:FireServer(enabled,request)
    task.delay(3,function()
        if closed or request ~= flingRequest then return end
        if flingStatus.Text == "Waiting for server..." then
            FlingEnabled = false
            flingSwitch(false,false)
            setFlingStatus("No reply. Update the server companion.",false)
            flingRequest = flingRequest + 1
            remote:FireServer(false,flingRequest)
        end
    end)
end)
flingStatus = Instance.new("TextLabel")
flingStatus.Size = UDim2.new(1,-4,0,40)
flingStatus.BackgroundTransparency = 1
flingStatus.Font = Enum.Font.Gotham
flingStatus.TextSize = 12
flingStatus.TextWrapped = true
flingStatus.TextXAlignment = Enum.TextXAlignment.Left
flingStatus.Parent = troll
order(troll,flingStatus)
setFlingStatus(flingRemote and "Ready: tagged test NPCs only." or "Install the server companion first.",false)

-- Anti-fling: only suppress contact between our character and other characters.
-- Client-side protection is best-effort, not a server-side security guarantee.
local AntiFling = false
local antiFolder
local antiPairs = {}
local function clearAnti()
    if antiFolder then antiFolder:Destroy(); antiFolder = nil end
    table.clear(antiPairs)
end
local function characterParts(model)
    local parts = {}
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then table.insert(parts, part) end
    end
    return parts
end
local function updateAnti()
    local char = Player.Character
    if not AntiFling or not char or not char.Parent then clearAnti(); return end
    if not antiFolder or antiFolder.Parent ~= char then
        clearAnti()
        antiFolder = Instance.new("Folder")
        antiFolder.Name = "XLAntiFling"
        antiFolder.Parent = char
    end
    local own = characterParts(char)
    local valid = {}
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= Player and other.Character and other.Character.Parent then
            for _, b in ipairs(characterParts(other.Character)) do
                valid[b] = true
                local map = antiPairs[b] or {}
                antiPairs[b] = map
                for _, a in ipairs(own) do
                    if not map[a] or not map[a].Parent then
                        local constraint = Instance.new("NoCollisionConstraint")
                        constraint.Part0 = a
                        constraint.Part1 = b
                        constraint.Parent = antiFolder
                        map[a] = constraint
                    end
                end
                for a, constraint in pairs(map) do
                    if not a:IsDescendantOf(char) then constraint:Destroy(); map[a] = nil end
                end
            end
        end
    end
    for b, map in pairs(antiPairs) do
        if not valid[b] then
            for _, constraint in pairs(map) do constraint:Destroy() end
            antiPairs[b] = nil
        end
    end
end

local tools = Pages.Tools
section(tools,"PROTECTION")
toggle(tools,"Anti-Fling",false,function(enabled)
    AntiFling = enabled
    updateAnti()
end)

section(tools,"PLAYER UTILITIES")
local reset = makeButton(tools,"Reset Character",UDim2.new(1,-4,0,37),UDim2.new())
order(tools,reset)
local refresh = makeButton(tools,"Refresh Character",UDim2.new(1,-4,0,37),UDim2.new())
order(tools,refresh)
local function respawn(button, action)
    local remote = ReplicatedStorage:FindFirstChild("ECRespawnRequest")
    if remote and remote:IsA("RemoteEvent") then
        remote:FireServer(action)
    else
        local text = button.Text
        button.Text = "Requires server script"
        task.delay(2,function() if button.Parent then button.Text = text end end)
    end
end
reset.Activated:Connect(function() respawn(reset,"reset") end)
refresh.Activated:Connect(function() respawn(refresh,"refresh") end)


-- Visual debug overlays for explicitly tagged targets in your own experience.
-- Tag an NPC or test character model XL_VisualTarget or XL_FlingTarget in Studio.
local CollectionService = game:GetService("CollectionService")
local V = {
    esp=false, names=true, distance=true, health=true, boxes=false,
    espThrough=true, espHue=145, espRange=250,
    chams=false, chamsThrough=true, chamsHue=145, chamsRange=250,
    fillOpacity=0.35, outlineOpacity=1,
}
local visualFolder = Instance.new("Folder")
visualFolder.Name = "XLVisuals"
visualFolder.Parent = GUI
local visualsByModel = {}
local function clearVisuals()
    for model, entry in pairs(visualsByModel) do
        entry.folder:Destroy(); visualsByModel[model] = nil
    end
end
local function makeVisual(model, root)
    local folder = Instance.new("Folder", visualFolder)
    folder.Name = "Target"
    local billboard = Instance.new("BillboardGui", folder)
    billboard.Name = "ESPLabel"
    billboard.Adornee = root
    billboard.Size = UDim2.fromOffset(180,54)
    billboard.StudsOffsetWorldSpace = Vector3.new(0,3.5,0)
    billboard.LightInfluence = 0
    local label = Instance.new("TextLabel", billboard)
    label.Size = UDim2.fromScale(1,1)
    label.BackgroundTransparency = 1
    label.TextStrokeTransparency = 0.3
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 13
    label.TextWrapped = true
    local box = Instance.new("SelectionBox", folder)
    box.Adornee = model
    box.LineThickness = 0.035
    box.SurfaceTransparency = 1
    local cham = Instance.new("Highlight", folder)
    cham.Adornee = model
    local entry = {folder=folder, billboard=billboard, label=label, box=box, cham=cham}
    visualsByModel[model] = entry
    return entry
end
local function updateVisuals()
    if not V.esp and not V.chams then clearVisuals(); return end
    local cam = workspace.CurrentCamera
    if not cam then clearVisuals(); return end
    local targets = {}
    for _, tag in ipairs({"XL_VisualTarget", "XL_FlingTarget"}) do
        for _, model in ipairs(CollectionService:GetTagged(tag)) do
            if model:IsA("Model") and model ~= Player.Character and model:IsDescendantOf(workspace) then
                targets[model] = true
            end
        end
    end
    local keep = {}
    for model in pairs(targets) do
        local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
        local hum = model:FindFirstChildOfClass("Humanoid")
        if root and root:IsA("BasePart") and (not hum or hum.Health > 0) then
            local dist = (root.Position-cam.CFrame.Position).Magnitude
            local showESP = V.esp and dist <= V.espRange
            local showChams = V.chams and dist <= V.chamsRange
            if showESP or showChams then
                keep[model] = true
                local entry = visualsByModel[model] or makeVisual(model,root)
                entry.billboard.Adornee = root
                entry.billboard.AlwaysOnTop = V.espThrough
                local espColor = Color3.fromHSV(V.espHue/360,0.75,1)
                local chamColor = Color3.fromHSV(V.chamsHue/360,0.75,1)
                local lines = {}
                if V.names then table.insert(lines,model.Name) end
                if V.distance then table.insert(lines,string.format("%.0f studs",dist)) end
                if V.health and hum then table.insert(lines,string.format("HP %.0f / %.0f",hum.Health,hum.MaxHealth)) end
                entry.label.Text = table.concat(lines,"\n")
                entry.label.TextColor3 = espColor
                entry.billboard.Enabled = showESP and #lines > 0
                entry.box.Visible = showESP and V.boxes
                entry.box.Color3 = espColor
                entry.cham.Enabled = showChams
                entry.cham.FillColor = chamColor
                entry.cham.OutlineColor = chamColor
                entry.cham.FillTransparency = 1-V.fillOpacity
                entry.cham.OutlineTransparency = 1-V.outlineOpacity
                entry.cham.DepthMode = V.chamsThrough and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
            end
        end
    end
    for model, entry in pairs(visualsByModel) do
        if not keep[model] then entry.folder:Destroy(); visualsByModel[model] = nil end
    end
end


local visuals = Pages.Visuals
section(visuals,"ESP")
toggle(visuals,"ESP",false,function(v) V.esp=v; updateVisuals() end)
toggle(visuals,"Names",true,function(v) V.names=v end)
toggle(visuals,"Distance",true,function(v) V.distance=v end)
toggle(visuals,"Health",true,function(v) V.health=v end)
toggle(visuals,"Boxes",false,function(v) V.boxes=v end)
toggle(visuals,"Labels through walls",true,function(v) V.espThrough=v end)
slider(visuals,"ESP Color Hue",0,360,145,function(v) V.espHue=v end)
slider(visuals,"ESP Range (studs)",25,1000,250,function(v) V.espRange=v end)
section(visuals,"CHAMS")
toggle(visuals,"Chams",false,function(v) V.chams=v; updateVisuals() end)
toggle(visuals,"Chams through walls",true,function(v) V.chamsThrough=v end)
slider(visuals,"Chams Color Hue",0,360,145,function(v) V.chamsHue=v end)
slider(visuals,"Fill Opacity",0,1,0.35,function(v) V.fillOpacity=v end)
slider(visuals,"Outline Opacity",0,1,1,function(v) V.outlineOpacity=v end)
slider(visuals,"Chams Range (studs)",25,1000,250,function(v) V.chamsRange=v end)
section(visuals,"TAGGED TEST TARGETS")

local antiElapsed, visualElapsed = 0,0
track(RunService.Heartbeat:Connect(function(dt)
    if closed then return end
    antiElapsed = antiElapsed + dt
    visualElapsed = visualElapsed + dt
    if AntiFling and antiElapsed >= 0.35 then antiElapsed = 0; updateAnti() end
    if (V.esp or V.chams) and visualElapsed >= 0.10 then visualElapsed = 0; updateVisuals() end
end))

track(Player.CharacterRemoving:Connect(function()
    clearAnti()
    if flingRemote and flingRemote:IsA("RemoteEvent") and flingRemote.Parent then flingRemote:FireServer(false) end
    flingRequest = flingRequest + 1
    FlingEnabled = false
    flingSwitch(false,false)
    setFlingStatus("Off after respawn.",false)
    detach()
end))
track(RunService.PreSimulation:Connect(function(dt)
    if not closed then updatePhysics(dt) end
end))
track(RunService.RenderStepped:Connect(resize))
cleanup = function()
    if closed then return end
    closed = true
    transitionId += 1
    if windowTween then windowTween:Cancel() end
    if scaleTween then scaleTween:Cancel() end
    if flingRemote and flingRemote:IsA("RemoteEvent") and flingRemote.Parent then flingRemote:FireServer(false) end
    Flying,Noclip,InfiniteJump,FlingEnabled = false,false,false,false
    for _,connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
    AntiFling = false
    clearAnti()
    clearVisuals()
    detach()
end
GUI.Destroying:Connect(cleanup)

Pages.Movement.Visible = true
Active = "Movement"
local firstTab = Sidebar:FindFirstChildOfClass("TextButton")
if firstTab then firstTab.BackgroundColor3 = Color3.fromRGB(28,105,66) end

animateWindow(true)
print("XL Cent V4 loaded.")
