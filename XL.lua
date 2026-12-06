-- XL Cent v1.8.0: Tools and avatar effects; optional authorized replication
local ok, startupError = xpcall(function()
-- XL Cent v1.8.0
-- Movement testing interface for your own Roblox experience.
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- Standalone local movement, visual diagnostics and touch-fling testing.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local VERSION = "v1.8.0"

local Speed = 1
local Jump = 1
local FlySpeed = 50
local Flying = false
local freecamActive = false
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
-- Never block the GUI on loading Roblox's movement module.
local controlsLoading = false
local nextControlsAttempt = 0
local function loadControls()
    if controls or controlsLoading or os.clock() < nextControlsAttempt then return end
    nextControlsAttempt = os.clock() + 5
    controlsLoading = true
    task.spawn(function()
        local ok, result = pcall(function()
            local scripts = Player:WaitForChild("PlayerScripts", 5)
            local module = scripts and scripts:WaitForChild("PlayerModule", 5)
            return module and require(module):GetControls()
        end)
        if ok then controls = result end
        controlsLoading = false
    end)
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
GUI.DisplayOrder = 50
GUI.Enabled = true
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

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(490,340)
Main.BackgroundColor3 = Color3.fromRGB(15,15,17)
Main.BackgroundTransparency = 0.12
Main.BorderSizePixel = 0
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
Title.Name = "Title"
Title.Size = UDim2.new(1,-140,0,23)
Title.Position = UDim2.fromOffset(18,7)
Title.BackgroundTransparency = 1
Title.Text = "XL Cent"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 4
Title.Parent = Top

local versionLabel = Instance.new("TextLabel")
versionLabel.Name = "Version"
versionLabel.Size = UDim2.new(1,-140,0,18)
versionLabel.Position = UDim2.fromOffset(18,30)
versionLabel.BackgroundTransparency = 1
versionLabel.Text = VERSION
versionLabel.TextColor3 = Color3.fromRGB(191,199,195)
versionLabel.Font = Enum.Font.GothamMedium
versionLabel.TextSize = 14
versionLabel.TextXAlignment = Enum.TextXAlignment.Left
versionLabel.ZIndex = 4
versionLabel.Parent = Top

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

-- Draw chevrons as UI geometry rather than relying on font glyph coverage.
local function dropdownCaption(button, initialText)
    button.Text = ""
    local label = Instance.new("TextLabel")
    label.Name = "DropdownCaption"
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(8,0)
    label.Size = UDim2.new(1,-40,1,0)
    label.Font = button.Font
    label.TextSize = button.TextSize
    label.TextColor3 = button.TextColor3
    label.TextTruncate = Enum.TextTruncate.AtEnd
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.Active = false
    label.ZIndex = button.ZIndex + 1
    label.Parent = button
    local icon = Instance.new("Frame")
    icon.Name = "DropdownChevron"
    icon.BackgroundTransparency = 1
    icon.AnchorPoint = Vector2.new(1,0.5)
    icon.Position = UDim2.new(1,-10,0.5,0)
    icon.Size = UDim2.fromOffset(16,16)
    icon.Active = false
    icon.ZIndex = button.ZIndex + 1
    icon.Parent = button
    local left = Instance.new("Frame")
    left.AnchorPoint = Vector2.new(0.5,0.5)
    left.Position = UDim2.fromOffset(5,8)
    left.Size = UDim2.fromOffset(9,2)
    left.BackgroundColor3 = button.TextColor3
    left.BorderSizePixel = 0
    left.ZIndex = icon.ZIndex + 1
    left.Parent = icon
    local right = left:Clone()
    right.Position = UDim2.fromOffset(11,8)
    right.Parent = icon
    local function update(text,expanded)
        label.Text = text
        left.Rotation = expanded and -45 or 45
        right.Rotation = expanded and 45 or -45
    end
    update(initialText,false)
    return update
end

local Minimize = makeButton(
    Top,"−",UDim2.fromOffset(56,48),UDim2.new(1,-122,0,3)
)

local Close = makeButton(
    Top,"×",UDim2.fromOffset(56,48),UDim2.new(1,-62,0,3)
)

Minimize.TextSize = 25
Close.TextSize = 27

local Mini = Instance.new("TextButton")
Mini.Size = UDim2.fromOffset(56,56)
Mini.Position = UDim2.new(0,14,0.5,-28)
Mini.BackgroundColor3 = GREEN
Mini.BackgroundTransparency = 0.08
Mini.Text = "XL"
Mini.TextColor3 = Color3.new(1,1,1)
Mini.Font = Enum.Font.GothamBold
Mini.TextSize = 19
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
                scale.Scale = fitScale * 0.90
    end
    local info = TweenInfo.new(open and 0.34 or 0.19,Enum.EasingStyle.Quint,open and Enum.EasingDirection.Out or Enum.EasingDirection.In)
    windowTween = TweenService:Create(Main,info,{Position=open and windowPosition or windowPosition+offset})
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
-- Modal confirmation: the X never unloads without explicit confirmation.
local confirmOverlay = Instance.new("TextButton")
confirmOverlay.Name = "CloseConfirmation"
confirmOverlay.Size = UDim2.fromScale(1,1)
confirmOverlay.BackgroundColor3 = Color3.new(0,0,0)
confirmOverlay.BackgroundTransparency = 0.38
confirmOverlay.BorderSizePixel = 0
confirmOverlay.Text = ""
confirmOverlay.AutoButtonColor = false
confirmOverlay.Modal = true
confirmOverlay.ZIndex = 20
confirmOverlay.Visible = false
confirmOverlay.Parent = GUI
local dialog = Instance.new("Frame",confirmOverlay)
dialog.AnchorPoint = Vector2.new(0.5,0.5)
dialog.Position = UDim2.fromScale(0.5,0.5)
dialog.Size = UDim2.new(1,-32,0,166)
dialog.BackgroundColor3 = Color3.fromRGB(23,24,26)
dialog.BorderSizePixel = 0
dialog.ZIndex = 21
corner(dialog,12)
stroke(dialog,0.75)
local dialogLimit = Instance.new("UISizeConstraint",dialog)
dialogLimit.MaxSize = Vector2.new(330,166)
local dialogTitle = Instance.new("TextLabel",dialog)
dialogTitle.Position = UDim2.fromOffset(14,12)
dialogTitle.Size = UDim2.new(1,-28,0,25)
dialogTitle.BackgroundTransparency = 1
dialogTitle.Text = "Close XL Cent?"
dialogTitle.Font = Enum.Font.GothamBold
dialogTitle.TextSize = 17
dialogTitle.TextColor3 = Color3.new(1,1,1)
dialogTitle.TextXAlignment = Enum.TextXAlignment.Left
dialogTitle.ZIndex = 22
local message = Instance.new("TextLabel",dialog)
message.Position = UDim2.fromOffset(14,43)
message.Size = UDim2.new(1,-28,0,63)
message.BackgroundTransparency = 1
message.Text = "All active features will be disabled and the menu will be removed. You can run XL Cent again later."
message.TextColor3 = Color3.fromRGB(200,200,205)
message.Font = Enum.Font.Gotham
message.TextSize = 13
message.TextWrapped = true
message.TextXAlignment = Enum.TextXAlignment.Left
message.ZIndex = 22
local cancelClose = makeButton(dialog,"Cancel",UDim2.new(0.5,-19,0,36),UDim2.new(0,14,1,-48))
local confirmClose = makeButton(dialog,"Close & unload",UDim2.new(0.5,-19,0,36),UDim2.new(0.5,5,1,-48))
cancelClose.ZIndex = 22
confirmClose.ZIndex = 22
confirmClose.BackgroundColor3 = Color3.fromRGB(161,49,57)
local modalTween
local function hideConfirmation()
    if modalTween then modalTween:Cancel(); modalTween = nil end
    confirmOverlay.Visible = false
end
Close.Activated:Connect(function()
    if confirmOverlay.Visible then return end
    confirmOverlay.Visible = true
    dialog.Position = UDim2.new(0.5,0,0.5,10)
    modalTween = TweenService:Create(dialog,TweenInfo.new(0.20,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=UDim2.fromScale(0.5,0.5)})
    modalTween:Play()
end)
cancelClose.Activated:Connect(hideConfirmation)
confirmClose.Activated:Connect(function()
    hideConfirmation()
    if cleanup then cleanup() end
    GUI:Destroy()
end)

local dragging = false
local dragStart, startPos, dragInput

Top.InputBegan:Connect(function(input)
    if transitioning or confirmOverlay.Visible then return end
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

local Categories = {"Movement","Troll","Tools","Visuals","Config"}
local Pages = {}
local Active = nil

for i,name in ipairs(Categories) do
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.fromScale(1,1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollingDirection = Enum.ScrollingDirection.Y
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

local configControls = {}
local function registerSetting(parent, name, initial, setter)
    local entry = {key=parent.Name .. "/" .. name, value=initial, apply=setter}
    table.insert(configControls,entry)
    return entry
end

local function slider(parent, name, minimum, maximum, initial, callback, formatter)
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
    local entry
    local function setValue(v)
        value = math.clamp(v,minimum,maximum)
        local alpha = (value-minimum)/(maximum-minimum)
        fill.Size = UDim2.fromScale(alpha,1)
        knob.Position = UDim2.fromScale(alpha,0.5)
        label.Text = name.."  |  "..(formatter and formatter(value) or string.format("%.1f",value))
        if entry then entry.value = value end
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

    label.Text = name.."  |  "..(formatter and formatter(initial) or tostring(initial))
    entry = registerSetting(parent,name,initial,function(v)
        if type(v)=="number" and v==v and math.abs(v)<math.huge then setValue(v) end
    end)
    return setValue
end

local function toggle(parent,name,initial,callback,side)
    local holder = glass(parent,UDim2.new(1,-4,0,42),UDim2.new())
    holder.BackgroundTransparency = 0.25
    order(parent,holder)

    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(12,2)
    label.Size = UDim2.new(1,-80,0,22)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder
    local sideLabel = Instance.new("TextLabel",holder)
    sideLabel.Position=UDim2.fromOffset(12,23)
    sideLabel.Size=UDim2.new(1,-80,0,14)
    sideLabel.BackgroundTransparency=1
    sideLabel.TextColor3=Color3.fromRGB(165,180,172)
    sideLabel.Font=Enum.Font.Gotham
    sideLabel.TextSize=10
    sideLabel.TextXAlignment=Enum.TextXAlignment.Left
    sideLabel.Text=side or "Client"

    local enabled = initial
    local button = makeButton(holder,"",UDim2.fromOffset(44,24),UDim2.new(1,-54,0.5,-12))
    corner(button,13)
    local knob = Instance.new("Frame",button)
    knob.Size = UDim2.fromOffset(16,16)
    knob.Position = UDim2.fromOffset(4,4)
    knob.BackgroundColor3 = Color3.fromRGB(242,246,244)
    knob.BorderSizePixel = 0
    corner(knob,9)
    local entry
    local function set(v,notify)
        enabled = v
        if entry then entry.value = v end
        TweenService:Create(button,TweenInfo.new(0.18),{BackgroundColor3=v and GREEN or Color3.fromRGB(54,54,59)}):Play()
        TweenService:Create(knob,TweenInfo.new(0.2,Enum.EasingStyle.Quart),{Position=UDim2.fromOffset(v and 24 or 4,4)}):Play()
        if notify then callback(v) end
    end
    entry = registerSetting(parent,name,initial,function(v)
        if type(v)=="boolean" then set(v,true) end
    end)
    set(initial,false)
    button.Activated:Connect(function() set(not enabled,true) end)
    local rowHit = Instance.new("TextButton",holder)
    rowHit.Text = ""
    rowHit.BackgroundTransparency = 1
    rowHit.Size = UDim2.new(1,-60,1,0)
    rowHit.Activated:Connect(function() set(not enabled,true) end)
    return set,sideLabel
end

-- Runtime physics state. Constraints are created on the current character and
-- removed when the corresponding feature is disabled or the character changes.
local boundCharacter, boundHum, boundRoot
local original, collisionStates = nil, {}
local lift, flightGyro
local flightVelocity = Vector3.zero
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
    destroy(lift)
    destroy(flightGyro)
    lift, flightGyro = nil, nil
    flightVelocity = Vector3.zero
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
        if flightWasActive then
            boundRoot.AssemblyLinearVelocity = Vector3.zero
            boundRoot.AssemblyAngularVelocity = Vector3.zero
        end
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
local function flightAxes(hum,cf)
    if UIS:GetFocusedTextBox() then return 0,0,0 end
    local move
    if not controls then loadControls() end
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
        if UIS.KeyboardEnabled then
            local f = (UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
            local r = (UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
            if f ~= 0 or r ~= 0 then forward,side = f,r end
        end
    end
    local vertical = ((UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E)) and 1 or 0) - ((UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.Q)) and 1 or 0)
    return forward,side,vertical
end
local function updatePhysics(dt)
    local hum,root = bindCharacter()
    if not hum or not root or hum.Health <= 0 then return end
    local flyActive=Flying and not freecamActive
    if flyActive then
        -- Flight pose based on the supplied Bases Menu reference.
        -- Keep the existing mobile camera-relative joystick input.
        if not lift or lift.Parent ~= root or not flightGyro or flightGyro.Parent ~= root then
            destroy(lift)
            destroy(flightGyro)
            flightVelocity = Vector3.zero
            lift = Instance.new("BodyVelocity")
            lift.Name = "XLFlightVelocity"
            lift.MaxForce = Vector3.new(1e9,1e9,1e9)
            lift.Velocity = Vector3.zero
            lift.Parent = root
            flightGyro = Instance.new("BodyGyro")
            flightGyro.Name = "XLFlightGyro"
            flightGyro.MaxTorque = Vector3.new(1e9,1e9,1e9)
            flightGyro.P = 20000
            flightGyro.D = 500
            flightGyro.CFrame = root.CFrame
            flightGyro.Parent = root
            hum.PlatformStand = true
            hum.AutoRotate = false
        end
        local cam = workspace.CurrentCamera
        local target = Vector3.zero
        if cam then
            local cf = cam.CFrame
            local forward,side,vertical = flightAxes(hum,cf)
            local dir = cf.LookVector * forward + cf.RightVector * side + Vector3.yAxis * vertical
            if dir.Magnitude > 0.01 then target = dir.Unit * FlySpeed end
            -- Match the camera-facing pitch, including when hovering or strafing.
            -- Use camera orientation at near-vertical angles to avoid a singular lookAt.
            local pos = root.Position
            if math.abs(cf.LookVector.Y) > 0.999 then
                flightGyro.CFrame = CFrame.new(pos) * cf.Rotation
            else
                flightGyro.CFrame = CFrame.new(pos, pos + cf.LookVector)
            end
        end
        flightVelocity = flightVelocity:Lerp(target, math.clamp(dt * 10,0,1))
        lift.Velocity = flightVelocity
    elseif flightWasActive then
        destroy(lift)
        destroy(flightGyro)
        lift, flightGyro = nil, nil
        flightVelocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        hum.AutoRotate = original.AutoRotate
        hum.PlatformStand = original.PlatformStand
        if not original.PlatformStand then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end
    flightWasActive = flyActive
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
-- Compact player teleport controls. Store the player, not their old character.
do
    local selectedPlayer
    local expanded = false
    local dropdown = makeButton(movement, "", UDim2.new(1,-4,0,42), UDim2.new())
    local updateCaption = dropdownCaption(dropdown,"Select Player")
    order(movement, dropdown)

    local list = Instance.new("ScrollingFrame")
    list.Name = "TeleportPlayerList"
    list.Size = UDim2.new(1,-4,0,108)
    list.BackgroundColor3 = Color3.fromRGB(21,22,24)
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = GREEN
    list.ScrollingDirection = Enum.ScrollingDirection.Y
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.CanvasSize = UDim2.new()
    list.ClipsDescendants = true
    list.Visible = false
    list.Parent = movement
    corner(list,9)
    order(movement,list)
    local padding = Instance.new("UIPadding",list)
    padding.PaddingLeft = UDim.new(0,4)
    padding.PaddingRight = UDim.new(0,7)
    padding.PaddingTop = UDim.new(0,4)
    padding.PaddingBottom = UDim.new(0,4)
    local layout = Instance.new("UIListLayout",list)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0,4)

    local teleport = makeButton(movement,"Teleport",UDim2.new(1,-4,0,42),UDim2.new())
    order(movement,teleport)

    local function updateButtons()
        updateCaption(selectedPlayer and selectedPlayer.Name or "Select Player", expanded)
    end

    local function setExpanded(value)
        expanded = value
        list.Visible = value
        updateButtons()
    end

    local function rebuild(excluded)
        if closed then return end
        if selectedPlayer and (selectedPlayer == excluded or selectedPlayer.Parent ~= Players) then
            selectedPlayer = nil
        end
        for _,child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        local available = {}
        for _,other in ipairs(Players:GetPlayers()) do
            if other ~= Player and other ~= excluded then
                table.insert(available,other)
            end
        end
        table.sort(available,function(a,b) return a.Name:lower() < b.Name:lower() end)
        for index,other in ipairs(available) do
            local row = makeButton(list,other.Name,UDim2.new(1,0,0,30),UDim2.new())
            row.LayoutOrder = index
            row.TextTruncate = Enum.TextTruncate.AtEnd
            if other == selectedPlayer then row.BackgroundColor3 = Color3.fromRGB(28,105,66) end
            row.Activated:Connect(function()
                if closed or other.Parent ~= Players then return end
                selectedPlayer = other
                setExpanded(false)
            end)
        end
        list.Size = UDim2.new(1,-4,0,math.min(108,math.max(38,#available*34+4)))
        updateButtons()
    end

    dropdown.Activated:Connect(function()
        if closed then return end
        if not expanded then rebuild(); list.CanvasPosition = Vector2.zero end
        setExpanded(not expanded)
    end)
    teleport.Activated:Connect(function()
        if closed or not selectedPlayer or selectedPlayer.Parent ~= Players then return end
        local own = Player.Character
        local target = selectedPlayer.Character
        local root = own and own:FindFirstChild("HumanoidRootPart")
        local destination = target and target:FindFirstChild("HumanoidRootPart")
        local hum = own and own:FindFirstChildOfClass("Humanoid")
        local targetHum = target and target:FindFirstChildOfClass("Humanoid")
        if not root or not destination or not hum or hum.Health <= 0 or not targetHum or targetHum.Health <= 0 then return end
        root.CFrame = destination.CFrame * CFrame.new(0,0,1)
        setExpanded(false)
    end)
    track(Players.PlayerAdded:Connect(function() rebuild() end))
    track(Players.PlayerRemoving:Connect(function(other) rebuild(other) end))
    track(movement:GetPropertyChangedSignal("Visible"):Connect(function()
        if not movement.Visible then setExpanded(false) end
    end))
    rebuild()
end

section(movement,"SETTINGS")
slider(movement,"Speed Multiplier",0.5,5,1,function(v) Speed=v; if boundHum then updateMovement() end end)
slider(movement,"Jump Multiplier",0.5,5,1,function(v) Jump=v; if boundHum then updateMovement() end end)
slider(movement,"Fly Speed",10,300,50,function(v) FlySpeed=v end)

track(UIS.JumpRequest:Connect(function()
    if InfiniteJump and not Flying then
        local hum = getHumanoid()
        if hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

local troll = Pages.Troll

-- Touch-only mechanics adapted from the supplied Macw1u Touch Fling v7.
-- No direct-player targeting, teleportation, or separate spin toggle.
local flingSwitch
local flingGeneration = 0
local flingProperties = {}
local flingAddedConnection
local pendingRoot, pendingVelocity
local flingThread
local state = {power = 1}
local M = {density = true, linear = true, angular = true, safety = true}
local CONFIG = {Density = math.huge}
local function getStrength() return 10 ^ (3 + 6 * state.power) end
local function getRoot(char)
    return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
end
local function clearContact()
    flingGeneration += 1
    if flingThread then
        pcall(task.cancel, flingThread)
        flingThread = nil
    end
    if flingAddedConnection then
        flingAddedConnection:Disconnect()
        flingAddedConnection = nil
    end
    if pendingRoot and pendingRoot.Parent then
        pendingRoot.AssemblyLinearVelocity = pendingVelocity or Vector3.zero
        pendingRoot.AssemblyAngularVelocity = Vector3.zero
    end
    pendingRoot, pendingVelocity = nil, nil
    for part, saved in pairs(flingProperties) do
        if part.Parent then
            part.CustomPhysicalProperties = saved.value
        end
    end
    table.clear(flingProperties)
end
local function bindContact()
    clearContact()
    local char = Player.Character
    if not FlingEnabled or not char then return end
    local generation = flingGeneration
    local function active()
        return not closed and FlingEnabled and generation == flingGeneration
            and Player.Character == char and char.Parent ~= nil
    end
    local function boost(part)
        if not active() or not M.density or not part:IsA("BasePart") or flingProperties[part] then return end
        flingProperties[part] = {value=part.CustomPhysicalProperties}
        local ok, err = pcall(function()
            part.CustomPhysicalProperties = PhysicalProperties.new(CONFIG.Density, 0.3, 0.5)
        end)
        if not ok then warn("[XL Cent] Touch Fling density unavailable:",err) end
    end
    for _,part in ipairs(char:GetDescendants()) do boost(part) end
    flingAddedConnection = char.DescendantAdded:Connect(boost)
    flingThread = task.defer(function()
        local flip = 0.1
        while active() do
            RunService.Heartbeat:Wait()
            if not active() then break end
            local root = getRoot(char)
            if root and root.Parent then
                local S = getStrength()
                local vel = root.AssemblyLinearVelocity
                pendingRoot, pendingVelocity = root, vel
                if M.linear then root.AssemblyLinearVelocity = vel * math.min(S / 100, 1e5) + Vector3.new(0, S, 0) end
                if M.angular then root.AssemblyAngularVelocity = Vector3.new(0, S, 0) end
                if M.safety then
                    RunService.RenderStepped:Wait()
                    if not active() then break end
                    if root.Parent then
                        root.AssemblyLinearVelocity = vel
                        root.AssemblyAngularVelocity = Vector3.zero
                    end
                    RunService.Stepped:Wait()
                    if not active() then break end
                    if root.Parent then
                        root.AssemblyLinearVelocity = vel + Vector3.new(0, flip, 0)
                        flip = -flip
                    end
                end
                pendingRoot, pendingVelocity = nil, nil
            end
        end
    end)
end
flingSwitch = toggle(troll,"Fling",false,function(enabled)
    FlingEnabled = enabled
    bindContact()

end)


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
local refresh = makeButton(tools,"Refresh Controls",UDim2.new(1,-4,0,37),UDim2.new())
order(tools,refresh)
reset.Activated:Connect(function()
    local hum = getHumanoid()
    if hum then hum.Health = 0 end
    reset.Text = "If needed, use Roblox Reset"
    task.delay(2,function() if not closed and reset.Parent then reset.Text = "Reset Character" end end)
end)
refresh.Activated:Connect(function()
    detach()
    updatePhysics(0)
    if FlingEnabled then bindContact() end
    if AntiFling then updateAnti() end
end)

-- Visual debug overlays for explicitly tagged targets in your own experience.
-- Player highlights follow the supplied Super-Hub reference. Tagged test models also work.
local CollectionService = game:GetService("CollectionService")
local V = {
    esp=false, names=true, distance=true, health=true, boxes=false,
    espColor=Color3.fromHSV(145/360,0.75,1), espRange=1000,
    chams=false, chamsThrough=true, chamsColor=Color3.fromHSV(145/360,0.75,1), chamsRange=1000,
    fillOpacity=0.35, outlineOpacity=1,
}
local worldVisualFolder = Instance.new("Folder")
worldVisualFolder.Name = "XLWorldVisuals"
worldVisualFolder.Parent = workspace
local visualsByModel = {}
local function clearVisuals()
    for model, entry in pairs(visualsByModel) do
        entry.billboard:Destroy(); entry.cham:Destroy(); entry.worldFolder:Destroy(); visualsByModel[model] = nil
    end
end
local function makeVisual(model, root)
    local billboard = Instance.new("BillboardGui", playerGui)
    billboard.Name = "XLESPLabel"
    billboard.Adornee = root
    billboard.Size = UDim2.fromOffset(180,54)
    billboard.StudsOffsetWorldSpace = Vector3.new(0,3.5,0)
    billboard.LightInfluence = 0
    billboard.MaxDistance = math.huge
    local label = Instance.new("TextLabel", billboard)
    label.Size = UDim2.fromScale(1,1)
    label.BackgroundTransparency = 1
    label.TextStrokeTransparency = 0.3
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextWrapped = true
    local worldFolder = Instance.new("Folder", worldVisualFolder)
    local box = Instance.new("SelectionBox", worldFolder)
    box.Adornee = model
    box.LineThickness = 0.035
    box.SurfaceTransparency = 1
    local cham = Instance.new("Highlight")
    cham.Name = "XLHighlight"
    cham.Adornee = model
    cham.Enabled = false
    cham.Parent = model
    local entry = {worldFolder=worldFolder, billboard=billboard, label=label, box=box, cham=cham}
    visualsByModel[model] = entry
    return entry
end
local function updateVisuals()
    if not V.esp and not V.chams then clearVisuals(); return end
    local cam = workspace.CurrentCamera
    if not cam then clearVisuals(); return end
    local targets = {}
    -- Ordinary player characters, as in the supplied reference.
    for _, other in ipairs(Players:GetPlayers()) do
        local model = other.Character
        if other ~= Player and model and model:IsDescendantOf(workspace) then
            targets[model] = other.DisplayName
        end
    end
    for _, tag in ipairs({"XL_VisualTarget", "XL_FlingTarget"}) do
        for _, model in ipairs(CollectionService:GetTagged(tag)) do
            if model:IsA("Model") and model ~= Player.Character and model:IsDescendantOf(workspace) then
                targets[model] = targets[model] or model.Name
            end
        end
    end
    local keep = {}
    for model in pairs(targets) do
        local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
        local hum = model:FindFirstChildOfClass("Humanoid")
        if root and root:IsA("BasePart") and (not hum or hum.Health > 0) then
            local dist = (root.Position-cam.CFrame.Position).Magnitude
            local showESP = V.esp and (V.espRange >= 999.5 or dist <= V.espRange)
            local showChams = V.chams and (V.chamsRange >= 999.5 or dist <= V.chamsRange)
            if showESP or showChams then
                keep[model] = true
                local entry = visualsByModel[model] or makeVisual(model,root)
                entry.billboard.Adornee = root
                entry.billboard.AlwaysOnTop = true
                local espColor = V.espColor
                local chamColor = V.chamsColor
                local lines = {}
                if V.names then table.insert(lines,targets[model]) end
                if V.distance then table.insert(lines,string.format("%.0f studs",dist)) end
                if V.health and hum then table.insert(lines,string.format("HP %.0f / %.0f",hum.Health,hum.MaxHealth)) end
                entry.label.Text = table.concat(lines,"\n")
                entry.label.TextColor3 = espColor
                entry.billboard.Enabled = showESP and #lines > 0
                entry.box.Visible = showESP and V.boxes
                entry.box.Color3 = espColor
                -- ESP alone also highlights the character, like the reference.
                -- When both toggles are on, Chams settings take priority.
                entry.cham.Enabled = showESP or showChams
                entry.cham.FillColor = showChams and chamColor or espColor
                entry.cham.OutlineColor = showChams and chamColor or Color3.new(1,1,1)
                entry.cham.FillTransparency = showChams and (1-V.fillOpacity) or 0.5
                entry.cham.OutlineTransparency = showChams and (1-V.outlineOpacity) or 0
                local through = (showChams and V.chamsThrough) or (not showChams)
                entry.cham.DepthMode = through and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
            end
        end
    end
    for model, entry in pairs(visualsByModel) do
        if not keep[model] then entry.billboard:Destroy(); entry.cham:Destroy(); entry.worldFolder:Destroy(); visualsByModel[model] = nil end
    end
end


-- Shared color-picker dialog; created only when opened and destroyed on dismissal.
local closeColorPicker
local function colorSetting(parent, name, initial, callback)
    local row = makeButton(parent,name,UDim2.new(1,-4,0,42),UDim2.new())
    row.TextXAlignment = Enum.TextXAlignment.Left
    order(parent,row)
    local pad = Instance.new("UIPadding",row)
    pad.PaddingLeft = UDim.new(0,12)
    pad.PaddingRight = UDim.new(0,10)
    local swatch = Instance.new("Frame",row)
    swatch.Size = UDim2.fromOffset(32,22)
    swatch.AnchorPoint = Vector2.new(1,0.5)
    swatch.Position = UDim2.fromScale(1,0.5)
    swatch.BorderSizePixel = 0
    corner(swatch,6); stroke(swatch,0.4)
    local current = initial
    local entry
    local function parseHex(value)
        if type(value) ~= "string" then return nil end
        local digits = value:match("^%s*#?(%x%x%x%x%x%x)%s*$")
        if not digits then return nil end
        return Color3.fromRGB(tonumber(digits:sub(1,2),16),tonumber(digits:sub(3,4),16),tonumber(digits:sub(5,6),16))
    end
    local function toHex(c)
        return string.format("#%02X%02X%02X",math.floor(c.R*255+0.5),math.floor(c.G*255+0.5),math.floor(c.B*255+0.5))
    end
    local function setColor(c)
        current = c
        swatch.BackgroundColor3 = c
        if entry then entry.value = toHex(c) end
        callback(c)
    end
    entry = registerSetting(parent,name,toHex(initial),function(v)
        local c = parseHex(v)
        if c then setColor(c) end
    end)
    entry.legacyKey = parent.Name .. "/" .. name .. " Hue"
    entry.migrate = function(v)
        if type(v)=="number" and v==v and math.abs(v)<math.huge then
            return toHex(Color3.fromHSV(math.clamp(v,0,360)/360,0.75,1))
        end
    end
    swatch.BackgroundColor3 = initial
    row.Activated:Connect(function()
        if closed then return end
        if closeColorPicker then closeColorPicker() end
        local h,s,v = current:ToHSV()
        local overlay = Instance.new("TextButton")
        overlay.Name = "XLColorPicker"
        overlay.Size = UDim2.fromScale(1,1)
        overlay.BackgroundColor3 = Color3.new(0,0,0)
        overlay.BackgroundTransparency = 0.38
        overlay.BorderSizePixel = 0
        overlay.Text = ""
        overlay.AutoButtonColor = false
        overlay.Modal = true
        overlay.ZIndex = 30
        overlay.Parent = GUI
        local panel = Instance.new("Frame",overlay)
        panel.AnchorPoint = Vector2.new(0.5,0.5)
        panel.Position = UDim2.fromScale(0.5,0.5)
        panel.Size = UDim2.fromOffset(300,270)
        panel.BackgroundColor3 = Color3.fromRGB(23,24,26)
        panel.BorderSizePixel = 0
        panel.Active = true
        panel.ZIndex = 31
        corner(panel,12); stroke(panel,0.75)
        local panelScale = Instance.new("UIScale",panel)
        local live = true
        local temporary = {}
        local function connect(signal,fn)
            local c = signal:Connect(fn)
            table.insert(temporary,c)
            return c
        end
        local function fit()
            local cam = workspace.CurrentCamera
            if cam then
                local size = cam.ViewportSize
                panelScale.Scale = math.max(0.2,math.min(1,(size.X-24)/300,(size.Y-48)/270))
            end
        end
        fit()
        connect(RunService.RenderStepped,fit)
        local function dispose()
            if not live then return end
            live = false
            for _,c in ipairs(temporary) do c:Disconnect() end
            table.clear(temporary)
            closeColorPicker = nil
        end
        local function dismiss()
            dispose()
            if overlay.Parent then overlay:Destroy() end
        end
        closeColorPicker = dismiss
        overlay.Destroying:Connect(dispose)
        local heading = Instance.new("TextLabel",panel)
        heading.Size = UDim2.new(1,-60,0,30)
        heading.Position = UDim2.fromOffset(14,7)
        heading.BackgroundTransparency = 1
        heading.Text = name
        heading.TextColor3 = Color3.new(1,1,1)
        heading.Font = Enum.Font.GothamBold
        heading.TextSize = 16
        heading.TextXAlignment = Enum.TextXAlignment.Left
        heading.ZIndex = 32
        local x = makeButton(panel,"×",UDim2.fromOffset(30,28),UDim2.new(1,-40,0,8))
        x.ZIndex = 35
        x.Activated:Connect(dismiss)
        local square = Instance.new("Frame",panel)
        square.Position = UDim2.fromOffset(14,44)
        square.Size = UDim2.fromOffset(272,116)
        square.BorderSizePixel = 0
        square.ZIndex = 32
        square.ClipsDescendants = true
        corner(square,6)
        local function gradientLayer(parent,color,rotation)
            local layer = Instance.new("Frame",parent)
            layer.Size = UDim2.fromScale(1,1)
            layer.BackgroundColor3 = color
            layer.BorderSizePixel = 0
            layer.ZIndex = parent.ZIndex+1
            corner(layer,6)
            local gradient = Instance.new("UIGradient",layer)
            gradient.Rotation = rotation
            gradient.Transparency = NumberSequence.new(0,1)
            return layer
        end
        gradientLayer(square,Color3.new(1,1,1),0)
        local black = gradientLayer(square,Color3.new(0,0,0),270)
        black.ZIndex = 34
        local hue = Instance.new("Frame",panel)
        hue.Position = UDim2.fromOffset(14,170)
        hue.Size = UDim2.fromOffset(272,20)
        hue.BackgroundColor3 = Color3.new(1,1,1)
        hue.BorderSizePixel = 0
        hue.ZIndex = 32
        hue.ClipsDescendants = true
        corner(hue,6)
        local rainbow = Instance.new("UIGradient",hue)
        local colors = {}
        for i=0,6 do colors[#colors+1] = ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1)) end
        rainbow.Color = ColorSequence.new(colors)
        local function marker(parent,w,height,radius)
            local m = Instance.new("Frame",parent)
            m.Size = UDim2.fromOffset(w,height)
            m.AnchorPoint = Vector2.new(0.5,0.5)
            m.BackgroundTransparency = 1
            m.BorderSizePixel = 0
            m.ZIndex = 36
            corner(m,radius)
            local line = Instance.new("UIStroke",m)
            line.Color = Color3.new(1,1,1); line.Thickness = 2
            return m
        end
        local dot = marker(square,12,12,8)
        local hueMarker = marker(hue,8,16,3)
        local hex = Instance.new("TextBox",panel)
        hex.Size = UDim2.fromOffset(220,30)
        hex.Position = UDim2.fromOffset(14,200)
        hex.BackgroundColor3 = Color3.fromRGB(35,35,38)
        hex.BorderSizePixel = 0
        hex.Font = Enum.Font.GothamMedium
        hex.TextColor3 = Color3.new(1,1,1)
        hex.TextSize = 14
        hex.ClearTextOnFocus = false
        hex.PlaceholderText = "#RRGGBB"
        hex.ZIndex = 32
        corner(hex,6); stroke(hex,0.75)
        local preview = Instance.new("Frame",panel)
        preview.Size = UDim2.fromOffset(42,30)
        preview.Position = UDim2.fromOffset(244,200)
        preview.BorderSizePixel = 0
        preview.ZIndex = 32
        corner(preview,6); stroke(preview,0.45)
        local cancel = makeButton(panel,"Cancel",UDim2.fromOffset(131,28),UDim2.fromOffset(14,236))
        local apply = makeButton(panel,"Apply",UDim2.fromOffset(131,28),UDim2.fromOffset(155,236))
        cancel.ZIndex = 32; apply.ZIndex = 32
        apply.BackgroundColor3 = GREEN
        local updatingHex = false
        local function refresh(updateHex)
            local c = Color3.fromHSV(h,s,v)
            square.BackgroundColor3 = Color3.fromHSV(h,1,1)
            dot.Position = UDim2.fromScale(s,1-v)
            hueMarker.Position = UDim2.fromScale(h,0.5)
            preview.BackgroundColor3 = c
            if updateHex then
                updatingHex = true
                hex.Text = toHex(c)
                updatingHex = false
            end
        end
        refresh(true)
        hex:GetPropertyChangedSignal("Text"):Connect(function()
            local c = parseHex(hex.Text)
            hex.TextColor3 = c and Color3.new(1,1,1) or Color3.fromRGB(255,150,150)
            if c and not updatingHex then
                local newH,newS,newV = c:ToHSV()
                if newS > 0 and newV > 0 then h = newH end
                s,v = newS,newV
                refresh(false)
            end
        end)
        local activeInput, activeArea
        local function move(input)
            if not activeArea or activeArea.AbsoluteSize.X <= 0 or activeArea.AbsoluteSize.Y <= 0 then return end
            local a = activeArea
            local px = math.clamp((input.Position.X-a.AbsolutePosition.X)/a.AbsoluteSize.X,0,1)
            local py = math.clamp((input.Position.Y-a.AbsolutePosition.Y)/a.AbsoluteSize.Y,0,1)
            if a == hue then h = px else s,v = px,1-py end
            refresh(true)
        end
        local function hit(area)
            local b = Instance.new("TextButton",area)
            b.Size = UDim2.fromScale(1,1)
            b.BackgroundTransparency = 1
            b.Text = ""
            b.AutoButtonColor = false
            b.ZIndex = 37
            b.InputBegan:Connect(function(input)
                if activeInput then return end
                if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                    activeInput,activeArea = input,area
                    move(input)
                end
            end)
        end
        hit(square); hit(hue)
        connect(UIS.InputChanged,function(input)
            if activeInput and (input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then move(input) end
        end)
        connect(UIS.InputEnded,function(input)
            if input == activeInput or (activeInput and activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1) then activeInput,activeArea = nil,nil end
        end)
        cancel.Activated:Connect(dismiss)
        apply.Activated:Connect(function()
            local c = parseHex(hex.Text)
            if not c then return end
            setColor(c)
            dismiss()
        end)
    end)
end

local visuals = Pages.Visuals
section(visuals,"ESP")
toggle(visuals,"ESP",false,function(v) V.esp=v; updateVisuals() end)
toggle(visuals,"Names",true,function(v) V.names=v end)
toggle(visuals,"Distance",true,function(v) V.distance=v end)
toggle(visuals,"Health",true,function(v) V.health=v end)
toggle(visuals,"Boxes",false,function(v) V.boxes=v end)
colorSetting(visuals,"ESP Color",V.espColor,function(v) V.espColor=v; updateVisuals() end)
slider(visuals,"ESP Range (studs)",25,1000,1000,function(v) V.espRange=v end,function(v) return v>=999.5 and "Unlimited" or string.format("%.0f",v) end)
section(visuals,"CHAMS")
toggle(visuals,"Chams",false,function(v) V.chams=v; updateVisuals() end)
toggle(visuals,"Chams through walls",true,function(v) V.chamsThrough=v end)
colorSetting(visuals,"Chams Color",V.chamsColor,function(v) V.chamsColor=v; updateVisuals() end)
slider(visuals,"Fill Opacity",0,1,0.35,function(v) V.fillOpacity=v end)
slider(visuals,"Outline Opacity",0,1,1,function(v) V.outlineOpacity=v end)
slider(visuals,"Chams Range (studs)",25,1000,1000,function(v) V.chamsRange=v end,function(v) return v>=999.5 and "Unlimited" or string.format("%.0f",v) end)


-- Shared avatar-effect engine. Server instances replicate normally; client instances are local.
local function createEffectEngine(actor, parent)
    local E = {active={}, elapsed=0, sample=0, phase=0, objects={}, originals={}, char=nil}
    local function destroy(o) if o and o.Parent then o:Destroy() end end
    local function rootOf(c) return c and c:FindFirstChild("HumanoidRootPart") end
    local function makePart(folder, color, size, shape)
        local p=Instance.new("Part")
        p.Name="XLEffect"; p.Size=size; p.Color=color; p.Material=Enum.Material.Neon
        p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
        if shape then p.Shape=shape end
        p.Parent=folder
        return p
    end
    local function snapshot(c, folder)
        local model=Instance.new("Model"); model.Name="XLAvatarEcho"; model.Parent=folder
        local r=rootOf(c)
        if not r then return model,{} end
        local links={}
        for _,p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p~=r and (E.originals[p] or p.Transparency)<0.95 and #links<35 then
                local q
                local ok=pcall(function() q=p:Clone() end)
                if ok and q then
                    for _,child in ipairs(q:GetDescendants()) do
                        if child:IsA("JointInstance") or child:IsA("Constraint") or child:IsA("LuaSourceContainer") or child:IsA("Attachment") or child:IsA("ParticleEmitter") or child:IsA("Trail") or child:IsA("Beam") or child:IsA("Sound") then child:Destroy() end
                    end
                    q.Anchored=true; q.CanCollide=false; q.CanTouch=false; q.CanQuery=false; q.CastShadow=false
                    q.Transparency=E.originals[p] or p.Transparency
                    q.Parent=model
                    links[#links+1]={part=q,source=p,offset=r.CFrame:ToObjectSpace(p.CFrame),size=q.Size,transparency=q.Transparency}
                end
            end
        end
        return model,links
    end
    local poseNames={Spin=true,Moonwalk=true,FakeDeath=true,UpsideDown=true,Ragdoll=true,Giant=true,Tiny=true,Floating=true,FakeLag=true}
    local function unhide()
        for part,value in pairs(E.originals) do
            if part.Parent then part.Transparency=value end
        end
        table.clear(E.originals)
    end
    local function clearObjects()
        unhide()
        for _,o in pairs(E.objects) do destroy(o.folder) end
        table.clear(E.objects)
    end
    local function folderFor(key)
        local entry=E.objects[key]
        if not entry then
            local f=Instance.new("Folder"); f.Name="XL_"..key; f.Parent=parent
            entry={folder=f,parts={}}; E.objects[key]=entry
        end
        return entry
    end
    local function drop(key)
        local o=E.objects[key]; if o then destroy(o.folder); E.objects[key]=nil end
        if key=="Pose" then unhide() end
    end
    function E:set(key,value)
        E.active[key]=value==true or nil
        if not value then drop(key) end
        if poseNames[key] and not value then
            local any=false; for k in pairs(poseNames) do if E.active[k] then any=true end end
            if not any then drop("Pose") end
        end
    end
    function E:clear()
        table.clear(E.active); clearObjects(); E.char=nil; E.phase=0
    end
    function E:resetCharacter()
        clearObjects(); E.char=nil
    end
    local function echo(entry,c)
        if not entry.links then entry.model,entry.links=snapshot(c,entry.folder) end
        return entry.links
    end
    local function paintEcho(links,rootCF,scale,alpha,liveRoot)
        for _,link in ipairs(links) do
            if link.part.Parent then
                if liveRoot and link.source.Parent then link.offset=liveRoot.CFrame:ToObjectSpace(link.source.CFrame) end
                local offset=link.offset
                link.part.Size=link.size*scale
                link.part.CFrame=rootCF*CFrame.new(offset.Position*scale)*offset.Rotation
                link.part.Transparency=math.max(link.transparency,alpha or 0)
            end
        end
    end
    local function ensureParts(entry,count,color,size,shape)
        while #entry.parts<count do entry.parts[#entry.parts+1]=makePart(entry.folder,color,size,shape) end
        return entry.parts
    end
    function E:step(dt)
        E.phase=E.phase+math.min(dt,0.1)
        local c=actor.Character; local r=rootOf(c)
        if c~=E.char then clearObjects(); E.char=c end
        if not r then return end
        local a=E.active; local t=E.phase; local cf=r.CFrame
        local pose=false; for k in pairs(poseNames) do if a[k] then pose=true end end
        if pose then
            local p=folderFor("Pose"); local links=echo(p,c)
            if #links>0 then
                for _,link in ipairs(links) do
                    local part=link.source
                    if part.Parent then
                        if E.originals[part]==nil then E.originals[part]=part.Transparency end
                        part.Transparency=1
                    end
                end
            end
            local poseCF=cf
            local sz=a.Giant and 2 or (a.Tiny and 0.45 or 1)
            if a.FakeLag then
                if not p.lagCF or t-(p.lagTime or 0)>=0.45 then p.lagCF=cf; p.lagTime=t end
                poseCF=p.lagCF
            end
            if a.Floating then poseCF=poseCF+Vector3.new(0,2+0.4*math.sin(t*3),0) end
            if a.Spin then poseCF=poseCF*CFrame.Angles(0,t*7,0) end
            if a.Moonwalk then poseCF=poseCF*CFrame.Angles(0,math.pi,0) end
            if a.UpsideDown then poseCF=poseCF*CFrame.Angles(0,0,math.pi) end
            if a.FakeDeath then poseCF=poseCF*CFrame.new(0,-1.6,0)*CFrame.Angles(math.pi/2,0,0) end
            if a.Ragdoll then poseCF=poseCF*CFrame.new(0,-1.3,0)*CFrame.Angles(math.pi/2,0,0.25*math.sin(t*3)) end
            local liveRoot=r
            if a.FakeLag or a.FakeDeath then liveRoot=nil end
            paintEcho(links,poseCF,sz,0,liveRoot)
            if a.Ragdoll then
                for i,link in ipairs(links) do
                    local n=link.source.Name:lower()
                    if n:find("arm") or n:find("leg") or n:find("hand") or n:find("foot") then
                        link.part.CFrame=link.part.CFrame*CFrame.Angles(math.sin(t*3+i)*0.45,0,math.cos(t*2+i)*0.35)
                    end
                end
            end
        else drop("Pose") end
        if a.CloneArmy then
            local entry=folderFor("CloneArmy")
            if not entry.clones then
                entry.clones={}
                for i=1,4 do local _,links=snapshot(c,entry.folder); entry.clones[i]=links end
            end
            for i,links in ipairs(entry.clones) do
                local angle=t*0.8+i*math.pi/2
                paintEcho(links,cf*CFrame.new(math.cos(angle)*5,0,math.sin(angle)*5),1,0.1,r)
            end
        end
        for _,key in ipairs({"Afterimage","GhostTrail"}) do
            if a[key] then
                local entry=folderFor(key); entry.samples=entry.samples or {}
                if t-(entry.last or -1)>0.24 then
                    entry.last=t
                    local model,links=snapshot(c,entry.folder)
                    paintEcho(links,cf,1,0.45,r)
                    if key=="GhostTrail" then for _,l in ipairs(links) do l.part.Color=Color3.fromRGB(110,225,255); l.part.Material=Enum.Material.Neon end end
                    entry.samples[#entry.samples+1]={model=model,links=links,time=t}
                end
                for i=#entry.samples,1,-1 do
                    local sample=entry.samples[i]; local age=t-sample.time
                    if age>1.15 or #entry.samples>5 then destroy(sample.model); table.remove(entry.samples,i)
                    else for _,l in ipairs(sample.links) do l.part.Transparency=math.max(l.transparency,0.45+0.54*age/1.15) end end
                end
            end
        end
        if a.Tornado then
            local entry=folderFor("Tornado")
            for i,p in ipairs(ensureParts(entry,18,Color3.fromRGB(170,225,255),Vector3.new(0.35,0.35,2))) do
                local y=(i-1)/17*9-3; local ang=t*5+i*0.85; local radius=1.5+(i-1)/17*4
                local pos=r.Position+Vector3.new(math.cos(ang)*radius,y,math.sin(ang)*radius)
                p.CFrame=CFrame.new(pos)*CFrame.Angles(0,-ang,0.3); p.Transparency=0.35
            end
        end
        if a.Lightning then
            local entry=folderFor("Lightning")
            local last=r.Position+Vector3.new(0,4,0)
            for i,p in ipairs(ensureParts(entry,8,Color3.fromRGB(100,200,255),Vector3.new(0.13,0.13,1))) do
                local pos=r.Position+Vector3.new(math.sin(t*22+i*2)*2.3,4-i*0.95,math.cos(t*18+i*2)*2.3)
                local d=pos-last; p.Size=Vector3.new(0.14,0.14,math.max(0.1,d.Magnitude))
                p.CFrame=CFrame.lookAt((pos+last)/2,pos); last=pos
            end
        end
        if a.Disco then
            local entry=folderFor("Disco")
            if not entry.highlight then
                entry.highlight=Instance.new("Highlight"); entry.highlight.Adornee=c; entry.highlight.Parent=entry.folder
                entry.highlight.DepthMode=Enum.HighlightDepthMode.Occluded; entry.highlight.FillTransparency=0.4
            end
            local color=Color3.fromHSV((t*0.5)%1,0.9,1); entry.highlight.FillColor=color; entry.highlight.OutlineColor=color
        end
    end
    return E
end

-- Additional local utilities and opt-in replicated avatar effects.
local extraCleanup
local function installExtras()
    local Lighting=game:GetService("Lighting")
    local Stats=game:GetService("Stats")
    local ReplicatedStorage=game:GetService("ReplicatedStorage")
    local extraFolder=Instance.new("Folder"); extraFolder.Name="XL_LocalEffects"; extraFolder.Parent=workspace
    local engine=createEffectEngine(Player,extraFolder)
    local state={}
    local controlsByKey={}
    local remote, serverEnabled=false,false
    local serverFolder=ReplicatedStorage:FindFirstChild("XL_Cent_18")
    if serverFolder then
        local candidate=serverFolder:FindFirstChild("Control")
        if candidate and candidate:IsA("RemoteEvent") and serverFolder:GetAttribute("Version")=="1.8.0" then remote=candidate end
    end
    local function send(action,key,value)
        if remote then remote:FireServer(action,key,value) end
    end
    local shared={Spin=true,Moonwalk=true,FakeDeath=true,UpsideDown=true,Ragdoll=true,Giant=true,Tiny=true,CloneArmy=true,Tornado=true,Afterimage=true,Disco=true,Lightning=true,Floating=true,GhostTrail=true}
    local serverOnly={BlackHole=true,ZeroGravity=true}
    local sideLabels={}
    local function refreshLabels()
        for key,label in pairs(sideLabels) do
            if serverOnly[key] then label.Text=serverEnabled and "Server" or "Server (off)"
            elseif shared[key] then label.Text=serverEnabled and "Server/Client" or "Client"
            else label.Text="Client" end
        end
    end
    if remote then
        track(remote.OnClientEvent:Connect(function(action,key,value)
            if closed then return end
            if action=="Ready" then
                serverEnabled=key==true
                refreshLabels()
                if serverEnabled then
                    for k in pairs(shared) do if state[k] then engine:set(k,false); send("Set",k,true) end end
                else
                    for k in pairs(shared) do if state[k] then engine:set(k,true) end end
                    for k in pairs(serverOnly) do if controlsByKey[k] then state[k]=false; controlsByKey[k](false,false) end end
                end
            elseif action=="Rejected" and controlsByKey[key] then
                state[key]=false; engine:set(key,false); controlsByKey[key](false,false)
            end
        end))
        send("Hello")
    end
    local function addToggle(page,key,name,side,fn)
        local set,label=toggle(page,name,false,function(value)
            state[key]=value
            if fn then fn(value) end
        end,side)
        controlsByKey[key]=set; sideLabels[key]=label
        return set
    end
    local function effectToggle(key,name)
        local side=serverOnly[key] and "Server (off)" or "Client"
        addToggle(troll,key,name,side,function(on)
            if serverOnly[key] then
                if serverEnabled then send("Set",key,on)
                elseif on then state[key]=false; task.defer(function() if not closed then controlsByKey[key](false,false) end end) end
            elseif shared[key] and serverEnabled then send("Set",key,on)
            else engine:set(key,on) end
        end)
    end
    section(troll,"AVATAR EFFECTS")
    for _,spec in ipairs({{"Spin","Spin"},{"Moonwalk","Moonwalk"},{"FakeLag","Fake Lag"},{"FakeDeath","Fake Death"},{"UpsideDown","Upside Down"},{"Ragdoll","Ragdoll (Visual)"},{"Giant","Giant Avatar"},{"Tiny","Tiny Avatar"},{"Floating","Floating Character"}}) do effectToggle(spec[1],spec[2]) end
    section(troll,"EFFECTS")
    for _,spec in ipairs({{"CloneArmy","Clone Army"},{"Tornado","Tornado Effect"},{"BlackHole","Black Hole"},{"ZeroGravity","Zero Gravity"},{"Afterimage","Afterimage Trail"},{"Disco","Disco Character"},{"Lightning","Lightning Aura"},{"GhostTrail","Ghost Trail"}}) do effectToggle(spec[1],spec[2]) end
    local cameraState, cameraPos, yaw, pitch, dragInput, dragLast
    local freecamSpeed=60
    local function stopFreecam()
        local s=cameraState; cameraState=nil; dragInput=nil
        if s and s.cam then
            s.cam.CameraType=s.kind; s.cam.CameraSubject=s.subject; s.cam.CFrame=s.cf
        end
    end
    local function startFreecam()
        local cam=workspace.CurrentCamera
        if not cam then return end
        if cameraState and cameraState.cam==cam then return end
        stopFreecam()
        cameraState={cam=cam,kind=cam.CameraType,subject=cam.CameraSubject,cf=cam.CFrame}
        cameraPos=cam.CFrame.Position
        pitch,yaw=cam.CFrame:ToOrientation()
        cam.CameraType=Enum.CameraType.Scriptable
    end
    track(UIS.InputBegan:Connect(function(input,processed)
        if not state.Freecam or processed or UIS:GetFocusedTextBox() then return end
        if input.UserInputType==Enum.UserInputType.MouseButton2 or (input.UserInputType==Enum.UserInputType.Touch and workspace.CurrentCamera and input.Position.X>workspace.CurrentCamera.ViewportSize.X*0.45) then
            dragInput=input; dragLast=input.Position
        end
    end))
    track(UIS.InputChanged:Connect(function(input)
        if not state.Freecam or not dragInput or not dragLast or not cameraState then return end
        if input==dragInput or (dragInput.UserInputType==Enum.UserInputType.MouseButton2 and input.UserInputType==Enum.UserInputType.MouseMovement) then
            local d=input.UserInputType==Enum.UserInputType.MouseMovement and input.Delta or input.Position-dragLast
            dragLast=input.Position; yaw=yaw-d.X*0.004; pitch=math.clamp(pitch-d.Y*0.004,-1.53,1.53)
        end
    end))
    track(UIS.InputEnded:Connect(function(input) if input==dragInput then dragInput=nil end end))
    local savedLight, savedFog, savedAtmos, savedGraphics, savedFov, savedZoom
    local function fullbright(on)
        if on and not savedLight then
            savedLight={Brightness=Lighting.Brightness,Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,GlobalShadows=Lighting.GlobalShadows}
            Lighting.Brightness=3; Lighting.Ambient=Color3.fromRGB(180,180,180); Lighting.OutdoorAmbient=Color3.fromRGB(180,180,180)
        elseif not on and savedLight then
            for k,v in pairs(savedLight) do if k~="GlobalShadows" then Lighting[k]=v end end
            savedLight=nil
        end
    end
    local function noFog(on)
        if on and not savedFog then
            savedFog={FogStart=Lighting.FogStart,FogEnd=Lighting.FogEnd}; savedAtmos={}
            Lighting.FogStart=0; Lighting.FogEnd=100000
            for _,v in ipairs(Lighting:GetChildren()) do if v:IsA("Atmosphere") then savedAtmos[v]=v.Density; v.Density=0 end end
        elseif not on and savedFog then
            Lighting.FogStart=savedFog.FogStart; Lighting.FogEnd=savedFog.FogEnd
            for v,d in pairs(savedAtmos) do if v.Parent then v.Density=d end end
            savedFog,savedAtmos=nil,nil
        end
    end
    local graphicsConn
    local function optimize(v)
        if not savedGraphics then return end
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("PostEffect") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then
            if savedGraphics[v]==nil then savedGraphics[v]=v.Enabled end; v.Enabled=false
        end
    end
    local function fpsBoost(on)
        if on and not savedGraphics then
            savedGraphics={}; for _,v in ipairs(workspace:GetDescendants()) do optimize(v) end
            for _,v in ipairs(Lighting:GetDescendants()) do optimize(v) end
            graphicsConn=workspace.DescendantAdded:Connect(optimize)
        elseif not on and savedGraphics then
            if graphicsConn then graphicsConn:Disconnect(); graphicsConn=nil end
            for v,enabled in pairs(savedGraphics) do if v.Parent then v.Enabled=enabled end end; savedGraphics=nil
        end
    end
    local fov=90; local zoom=150
    local function applyFov(on)
        local cam=workspace.CurrentCamera
        if on and cam then
            if savedFov and savedFov.cam~=cam then savedFov.cam.FieldOfView=savedFov.value; savedFov=nil end
            if not savedFov then savedFov={cam=cam,value=cam.FieldOfView} end; cam.FieldOfView=fov
        elseif savedFov then savedFov.cam.FieldOfView=savedFov.value; savedFov=nil end
    end
    local function applyZoom(on)
        if on then if not savedZoom then savedZoom=Player.CameraMaxZoomDistance end; Player.CameraMaxZoomDistance=zoom
        elseif savedZoom then Player.CameraMaxZoomDistance=savedZoom; savedZoom=nil end
    end
    local hud=Instance.new("TextLabel"); hud.Name="XLToolsHUD"; hud.Size=UDim2.fromOffset(255,80); hud.Position=UDim2.fromOffset(8,8)
    hud.BackgroundColor3=Color3.fromRGB(15,15,17); hud.BackgroundTransparency=0.25; hud.BorderSizePixel=0
    hud.TextColor3=Color3.new(1,1,1); hud.Font=Enum.Font.GothamMedium; hud.TextSize=12; hud.TextXAlignment=Enum.TextXAlignment.Left; hud.TextYAlignment=Enum.TextYAlignment.Top
    hud.Text=""; hud.Visible=false; hud.Parent=GUI; corner(hud,8)
    local cross=Instance.new("Frame"); cross.Name="XLCrosshair"; cross.AnchorPoint=Vector2.new(0.5,0.5); cross.Position=UDim2.fromScale(0.5,0.5); cross.Size=UDim2.fromOffset(1,1); cross.BackgroundTransparency=1; cross.Parent=GUI; cross.Visible=false
    local horizontal=Instance.new("Frame",cross); local vertical=Instance.new("Frame",cross)
    local crossSize=18; local crossColor=Color3.new(1,1,1)
    local function updateCross()
        for _,v in ipairs({horizontal,vertical}) do v.AnchorPoint=Vector2.new(0.5,0.5); v.Position=UDim2.fromScale(0.5,0.5); v.BorderSizePixel=0; v.BackgroundColor3=crossColor end
        horizontal.Size=UDim2.fromOffset(crossSize,2); vertical.Size=UDim2.fromOffset(2,crossSize)
    end
    updateCross()
    section(tools,"CAMERA")
    addToggle(tools,"Freecam","Freecam","Client",function(v) freecamActive=v; if v then startFreecam() else stopFreecam() end end)
    slider(tools,"Freecam Speed",10,200,60,function(v) freecamSpeed=v end)
    addToggle(tools,"FOV","FOV Changer","Client",applyFov)
    slider(tools,"FOV",40,120,90,function(v) fov=v; if state.FOV then applyFov(true) end end)
    addToggle(tools,"Zoom","Camera Zoom","Client",applyZoom)
    slider(tools,"Max Zoom",20,500,150,function(v) zoom=v; if state.Zoom then applyZoom(true) end end)
    addToggle(tools,"Crosshair","Custom Crosshair","Client",function(v) cross.Visible=v end)
    slider(tools,"Crosshair Size",6,40,18,function(v) crossSize=v; updateCross() end)
    colorSetting(tools,"Crosshair Color",crossColor,function(v) crossColor=v; updateCross() end)
    section(tools,"WORLD")
    addToggle(tools,"Fullbright","Fullbright","Client",fullbright)
    addToggle(tools,"NoFog","No Fog","Client",noFog)
    addToggle(tools,"FPSBoost","FPS Booster","Client",fpsBoost)
    addToggle(tools,"XRay","X-Ray Debug","Client",function() end)
    local debugFolder=Instance.new("Folder"); debugFolder.Name="XLDebugHighlights"; debugFolder.Parent=extraFolder
    local debugHighlights={}
    local function updateDebug()
        local keep={}
        if state.XRay then
            for _,v in ipairs(CollectionService:GetTagged("XL_DebugTarget")) do
                if v:IsDescendantOf(workspace) and (v:IsA("Model") or v:IsA("BasePart")) then
                    keep[v]=true
                    if not debugHighlights[v] then local h=Instance.new("Highlight"); h.Adornee=v; h.FillColor=Color3.fromRGB(50,180,255); h.FillTransparency=0.7; h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; h.Parent=debugFolder; debugHighlights[v]=h end
                end
            end
        end
        for v,h in pairs(debugHighlights) do if not keep[v] then h:Destroy(); debugHighlights[v]=nil end end
    end
    section(tools,"HUD")
    addToggle(tools,"Coordinates","Coordinates","Client",function() end)
    addToggle(tools,"Performance","FPS & Ping HUD","Client",function() end)
    addToggle(tools,"Inspector","Player Inspector","Client",function() end)
    local inspectorIndex=0; local inspected
    local function extraButton(page,name,side,fn)
        local b=makeButton(page,"",UDim2.new(1,-4,0,42),UDim2.new()); order(page,b)
        local title=Instance.new("TextLabel",b); title.Size=UDim2.new(1,-16,0,22); title.Position=UDim2.fromOffset(8,2); title.BackgroundTransparency=1; title.Font=Enum.Font.GothamMedium; title.TextSize=13; title.TextColor3=Color3.new(1,1,1); title.Text=name; title.TextTruncate=Enum.TextTruncate.AtEnd
        local hint=Instance.new("TextLabel",b); hint.Size=UDim2.new(1,-16,0,14); hint.Position=UDim2.fromOffset(8,24); hint.BackgroundTransparency=1; hint.Font=Enum.Font.Gotham; hint.TextSize=10; hint.TextColor3=Color3.fromRGB(165,180,172); hint.Text=side
        b.Activated:Connect(fn); return b,title,hint
    end
    extraButton(tools,"Next Player","Client",function()
        local list={}; for _,p in ipairs(Players:GetPlayers()) do if p~=Player then list[#list+1]=p end end
        if #list>0 then inspectorIndex=inspectorIndex%#list+1; inspected=list[inspectorIndex] else inspected=nil end
    end)
    section(tools,"WAYPOINTS")
    local slot=1; local waypoints={}
    slider(tools,"Waypoint Slot",1,5,1,function(v) slot=math.floor(v+0.5) end,function(v) return tostring(math.floor(v+0.5)) end)
    local saveButton,saveTitle,saveLabel=extraButton(tools,"Save Position","Client",function()
        local root=getRoot(Player.Character); if root then waypoints[slot]=root.CFrame end
        if serverEnabled then send("Save",slot) end
    end)
    local returnButton,returnTitle,returnLabel=extraButton(tools,"Return to Position","Client",function()
        if serverEnabled then send("Return",slot) else local root=getRoot(Player.Character); if root and waypoints[slot] then root.CFrame=waypoints[slot] end end
    end)
    sideLabels.SavePosition=saveLabel; sideLabels.ReturnPosition=returnLabel; shared.SavePosition=true; shared.ReturnPosition=true
    -- Save/return are actions, not effect toggles; the server never receives arbitrary coordinates.
    addToggle(troll,"Earthquake","Earthquake Camera","Client",function() end)
    local elapsed, heartbeat, frames, fps=0,0,0,0
    local shakeOffset=CFrame.identity; local shakeCam
    local function unshake()
        if shakeCam and shakeCam==workspace.CurrentCamera and not state.Freecam then shakeCam.CFrame=shakeCam.CFrame*shakeOffset:Inverse() end
        shakeCam=nil; shakeOffset=CFrame.identity
    end
    track(RunService.Heartbeat:Connect(function(dt)
        if closed then return end
        elapsed=elapsed+dt; heartbeat=heartbeat+dt
        if elapsed>=0.35 then
            fps=frames/math.max(elapsed,0.001); frames=0; elapsed=0; updateDebug()
            local lines={}
            local root=getRoot(Player.Character)
            if state.Coordinates and root then local p=root.Position; lines[#lines+1]=string.format("XYZ: %.1f, %.1f, %.1f",p.X,p.Y,p.Z) end
            if state.Performance then
                local ping="--"; local ok,val=pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end); if ok and type(val)=="number" then ping=string.format("%.0f ms",val) end
                local mem="--"; local ok2,val2=pcall(function() return Stats:GetTotalMemoryUsageMb() end); if ok2 then mem=string.format("%.0f MB",val2) end
                lines[#lines+1]=string.format("FPS: %.0f | Ping: %s | %s",fps,ping,mem)
            end
            if state.Inspector then
                if not inspected or inspected.Parent~=Players then inspected=nil; for _,p in ipairs(Players:GetPlayers()) do if p~=Player then inspected=p; break end end end
                if inspected and inspected.Parent==Players then
                    local h=inspected.Character and inspected.Character:FindFirstChildOfClass("Humanoid")
                    lines[#lines+1]=inspected.Name.." | "..(h and string.format("HP %.0f/%.0f",h.Health,h.MaxHealth) or "No character")
                else lines[#lines+1]="No player selected" end
            end
            hud.Text=table.concat(lines,"\n"); hud.Visible=#lines>0
            if state.FOV then applyFov(true) end
        end
        if remote and heartbeat>=4 then heartbeat=0; send("Ping") end
        if next(engine.active) or next(engine.objects) then
            local ok,err=pcall(engine.step,engine,dt)
            if not ok then warn("[XL Effects] "..tostring(err)); engine:clear(); for k in pairs(shared) do if controlsByKey[k] and not serverEnabled then state[k]=false; controlsByKey[k](false,false) end end; if controlsByKey.FakeLag then state.FakeLag=false; controlsByKey.FakeLag(false,false) end end
        end
    end))
    local renderKey="XL_Cent_Extras_"..tostring(Player.UserId)
    RunService:BindToRenderStep(renderKey,Enum.RenderPriority.Camera.Value+1,function(dt)
        if closed then return end
        frames=frames+1
        local cam=workspace.CurrentCamera; if not cam then return end
        if state.Freecam then
            startFreecam()
            if cameraState then
                local cf=CFrame.fromOrientation(pitch,yaw,0)
                local hum=getHumanoid()
                local forward,side,up=0,0,0
                if hum then forward,side,up=flightAxes(hum,cf); hum:Move(Vector3.zero,false) end
                local dir=cf.LookVector*forward+cf.RightVector*side+Vector3.yAxis*up
                if dir.Magnitude>0.01 then cameraPos=cameraPos+dir.Unit*freecamSpeed*math.min(dt,0.1) end
                cam.CFrame=CFrame.new(cameraPos)*cf
            end
        elseif cameraState then stopFreecam() end
        if state.Earthquake then
            local t=os.clock(); shakeOffset=CFrame.new(math.sin(t*27)*0.17,math.cos(t*31)*0.15,0)*CFrame.Angles(0,0,math.sin(t*24)*0.02)
            cam.CFrame=cam.CFrame*shakeOffset; shakeCam=cam
        else shakeOffset=CFrame.identity; shakeCam=nil end
    end)
    track(Player.CharacterRemoving:Connect(function() engine:resetCharacter(); stopFreecam() end))
    refreshLabels()
    return function()
        RunService:UnbindFromRenderStep(renderKey); freecamActive=false; unshake(); stopFreecam(); engine:clear()
        if remote then send("Clear") end
        fullbright(false); noFog(false); fpsBoost(false); applyFov(false); applyZoom(false)
        extraFolder:Destroy(); hud:Destroy(); cross:Destroy()
    end
end
extraCleanup=installExtras()

-- Named local configuration profiles. No network calls or executable config data.
do
    local page = Pages.Config
    local HttpService = game:GetService("HttpService")
    local path = "XL_Cent_Configs.json"
    local persistent = type(readfile)=="function" and type(writefile)=="function" and type(isfile)=="function"
    local profiles = {}
    local canWrite = true
    if persistent then
        local ok, data = pcall(function()
            if not isfile(path) then return {} end
            local decoded = HttpService:JSONDecode(readfile(path))
            assert(type(decoded)=="table" and type(decoded.profiles)=="table", "Invalid config file")
            return decoded.profiles
        end)
        if ok then profiles = data else canWrite = false; warn("[XL Cent] Config read failed: "..tostring(data)) end
    end
    local nameBox = Instance.new("TextBox")
    nameBox.Size = UDim2.new(1,-4,0,42)
    nameBox.BackgroundColor3 = Color3.fromRGB(35,35,38)
    nameBox.BackgroundTransparency = 0.15
    nameBox.BorderSizePixel = 0
    nameBox.TextColor3 = Color3.new(1,1,1)
    nameBox.PlaceholderColor3 = Color3.fromRGB(160,160,165)
    nameBox.Font = Enum.Font.GothamMedium
    nameBox.TextSize = 13
    nameBox.ClearTextOnFocus = false
    nameBox.PlaceholderText = "Config Name"
    nameBox.Text = ""
    nameBox.Parent = page
    corner(nameBox,9); stroke(nameBox,0.88); order(page,nameBox)
    local save = makeButton(page,"Save",UDim2.new(1,-4,0,42),UDim2.new()); order(page,save)
    local picker = makeButton(page,"",UDim2.new(1,-4,0,42),UDim2.new()); order(page,picker)
    local updateCaption = dropdownCaption(picker,"Select Config")
    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1,-4,0,108)
    list.BackgroundColor3 = Color3.fromRGB(21,22,24)
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = GREEN
    list.ScrollingDirection = Enum.ScrollingDirection.Y
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.CanvasSize = UDim2.new()
    list.ClipsDescendants = true
    list.Visible = false
    list.Parent = page
    corner(list,9); order(page,list)
    local pad = Instance.new("UIPadding",list)
    pad.PaddingLeft = UDim.new(0,4); pad.PaddingRight = UDim.new(0,7)
    pad.PaddingTop = UDim.new(0,4); pad.PaddingBottom = UDim.new(0,4)
    local layout = Instance.new("UIListLayout",list)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0,4)
    local load = makeButton(page,"Load",UDim2.new(1,-4,0,42),UDim2.new()); order(page,load)
    local delete = makeButton(page,"Delete",UDim2.new(1,-4,0,42),UDim2.new()); order(page,delete)
    local selected, expanded
    local function showList(v)
        expanded = v; list.Visible = v
        updateCaption(selected or "Select Config", v)
    end
    local function feedback(button, message, normal)
        button.Text = message
        task.delay(1.8,function() if button.Parent and button.Text==message then button.Text=normal end end)
    end
    local function rebuild()
        for _,child in ipairs(list:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
        local names = {}
        for n,v in pairs(profiles) do if type(n)=="string" and type(v)=="table" then table.insert(names,n) end end
        table.sort(names,function(a,b) return a:lower()<b:lower() end)
        for i,n in ipairs(names) do
            local row = makeButton(list,n,UDim2.new(1,0,0,30),UDim2.new())
            row.LayoutOrder=i; row.TextTruncate=Enum.TextTruncate.AtEnd
            row.Activated:Connect(function() selected=n; nameBox.Text=n; showList(false) end)
        end
        list.Size = UDim2.new(1,-4,0,math.min(108,math.max(38,#names*34+4)))
        showList(expanded==true)
    end
    local function persist()
        if not persistent or not canWrite then return false end
        local ok,err = pcall(function()
            local encoded = HttpService:JSONEncode({schema=1,profiles=profiles})
            writefile(path,encoded)
            assert(readfile(path)==encoded,"Config verification failed")
        end)
        if not ok then warn("[XL Cent] Config save failed: "..tostring(err)) end
        return ok
    end
    picker.Activated:Connect(function() if not expanded then rebuild(); list.CanvasPosition=Vector2.zero end; showList(not expanded) end)
    save.Activated:Connect(function()
        local n = nameBox.Text:match("^%s*(.-)%s*$")
        if n=="" or #n>64 or n:find("%c") then feedback(save,"Invalid Name","Save"); return end
        local snapshot = {}
        for _,entry in ipairs(configControls) do snapshot[entry.key]=entry.value end
        profiles[n]=snapshot; selected=n; showList(false); rebuild()
        feedback(save,persist() and "Saved" or "Saved (Session Only)","Save")
    end)
    load.Activated:Connect(function()
        local data = selected and profiles[selected]
        if type(data)~="table" then return end
        for _,entry in ipairs(configControls) do
            local v = data[entry.key]
            if v==nil and entry.migrate and entry.legacyKey then v=entry.migrate(data[entry.legacyKey]) end
            if v~=nil and type(v)==type(entry.value) then
                local ok,err = pcall(entry.apply,v)
                if not ok then warn("[XL Cent] Config setting failed: "..entry.key..": "..tostring(err)) end
            end
        end
        feedback(load,"Loaded","Load")
    end)
    delete.Activated:Connect(function()
        if not selected or not profiles[selected] then return end
        local n=selected
        profiles[n]=nil; selected=nil; nameBox.Text=""; showList(false); rebuild()
        feedback(delete,persist() and "Deleted" or "Deleted (Session Only)","Delete")
    end)
    track(page:GetPropertyChangedSignal("Visible"):Connect(function() if not page.Visible then showList(false) end end))
    rebuild()
end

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
    clearContact()
    FlingEnabled = false
    flingSwitch(false,false)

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
    if modalTween then modalTween:Cancel() end
    if closeColorPicker then closeColorPicker() end
    if extraCleanup then local success,err=pcall(extraCleanup); if not success then warn("[XL Cent] Extra cleanup: "..tostring(err)) end end
    Flying,Noclip,InfiniteJump,FlingEnabled = false,false,false,false
    clearContact()
    for _,connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
    AntiFling = false
    clearAnti()
    V.esp,V.chams = false,false
    clearVisuals()
    worldVisualFolder:Destroy()
    detach()
end
GUI.Destroying:Connect(cleanup)

Pages.Movement.Visible = true
Active = "Movement"
local firstTab = Sidebar:FindFirstChildOfClass("TextButton")
if firstTab then firstTab.BackgroundColor3 = Color3.fromRGB(28,105,66) end

-- Show the complete window before optional animation; never leave it hidden.
Main.Visible = true
Mini.Visible = false
local animationOK, animationError = pcall(animateWindow,true)
if not animationOK then
    transitioning = false
    Main.Position = windowPosition
    scale.Scale = fitScale
    warn("[XL Cent] Opening animation failed: " .. tostring(animationError))
end
loadControls()
print("XL Cent "..VERSION.." loaded.")
end, function(err)
    return tostring(err)
end)
if not ok then
    warn("[XL Cent v1.8.0] Startup failed: " .. startupError)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "XL Cent startup error",
            Text = startupError,
            Duration = 15,
        })
    end)
end
