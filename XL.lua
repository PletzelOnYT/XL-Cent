-- XL Cent v1.22.0: Standalone local movement preferences
local startupGui
local ok, startupError = xpcall(function()
-- XL Cent v1.22.0
-- Movement testing interface for your own Roblox experience.
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- Standalone local movement, visual diagnostics and touch-fling testing.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local VERSION = "v1.22.0"

local Speed = 16
local Jump = 50
local FlySpeed = 50
local movementPreferences = {}
local movementApplied = setmetatable({}, {__mode = "k"})
local studioMovementTest = RunService:IsStudio()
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

local function movementRestricted(hum)
    return Player:GetAttribute("XLMovementRestricted") == true
        or hum:GetAttribute("XLMovementRestricted") == true
end

local function applyMovementPreference(hum, setting, value, enforce)
    if not hum or not hum.Parent or hum.Health <= 0 or movementRestricted(hum) then return end
    local state = movementApplied[hum]
    if not state then
        state = {original = {WalkSpeed=hum.WalkSpeed, JumpPower=hum.JumpPower, UseJumpPower=hum.UseJumpPower}, values={}}
        movementApplied[hum] = state
    end
    if not enforce and state.values[setting] == value then return end
    if setting == "JumpPower" and not hum.UseJumpPower then hum.UseJumpPower = true end
    if hum[setting] ~= value then hum[setting] = value end
    state.values[setting] = value
end

local function updateMovement(setting, value)
    movementPreferences[setting] = value
    local hum = getHumanoid()
    if hum then applyMovementPreference(hum, setting, value, true) end
end

local function restoreLocalMovement(hum)
    local state = hum and movementApplied[hum]
    if not state then return end
    movementApplied[hum] = nil
    if not hum.Parent or movementRestricted(hum) then return end
    if state.values.WalkSpeed ~= nil and hum.WalkSpeed == state.values.WalkSpeed then
        hum.WalkSpeed = state.original.WalkSpeed
    end
    if state.values.JumpPower ~= nil and hum.JumpPower == state.values.JumpPower then
        hum.JumpPower = state.original.JumpPower
        if hum.UseJumpPower then hum.UseJumpPower = state.original.UseJumpPower end
    end
end


-- The live GUI owns the session. A repeated startup must not replace it,
-- discard settings, or disconnect the existing runtime on a character respawn.
local playerGui = Player:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("XLCent")
if previous and previous:IsA("ScreenGui")
    and previous:GetAttribute("XLSessionVersion") == VERSION then
    print("[XL Cent] Duplicate startup ignored; existing session retained.")
    return
end
if previous then previous:Destroy() end
local GUI = Instance.new("ScreenGui")
startupGui = GUI
GUI.Name = "XLCent"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 50
GUI.Enabled = true
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI:SetAttribute("XLSessionVersion", VERSION)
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
corner(Mini,8)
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

local function clampMini(x,y)
    local bounds = GUI.AbsoluteSize
    if bounds.X <= 0 or bounds.Y <= 0 then return end
    local size = Mini.AbsoluteSize
    local maxX = math.max(0,bounds.X-size.X)
    local maxY = math.max(0,bounds.Y-size.Y)
    Mini.Position = UDim2.fromOffset(math.clamp(x,0,maxX),math.clamp(y,0,maxY))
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
    local bounds = GUI.AbsoluteSize
    if bounds.X > 0 and bounds.Y > 0 then
        clampMini(Mini.Position.X.Scale*bounds.X+Mini.Position.X.Offset,
            Mini.Position.Y.Scale*bounds.Y+Mini.Position.Y.Offset)
    end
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
-- Track the initiating pointer so a drag never opens the window.
do
    local pointer, origin, originX, originY
    local moved = false
    Mini.Active = true
    Mini.InputBegan:Connect(function(input)
        if pointer or transitioning or not Mini.Visible then return end
        if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        pointer = input
        origin = input.Position
        local bounds = GUI.AbsoluteSize
        originX = Mini.Position.X.Scale*bounds.X+Mini.Position.X.Offset
        originY = Mini.Position.Y.Scale*bounds.Y+Mini.Position.Y.Offset
        moved = false
    end)
    local function movePointer(input)
        local delta = input.Position-origin
        if not moved and Vector2.new(delta.X,delta.Y).Magnitude >= 7 then moved = true end
        if moved then clampMini(originX+delta.X,originY+delta.Y) end
    end
    track(UIS.InputChanged:Connect(function(input)
        if not pointer then return end
        if input == pointer or (pointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
            movePointer(input)
        end
    end))
    track(UIS.InputEnded:Connect(function(input)
        if input ~= pointer then return end
        movePointer(input)
        local wasDrag = moved
        pointer = nil
        if not wasDrag and not transitioning and Mini.Visible and input.UserInputState ~= Enum.UserInputState.Cancel then
            animateWindow(true)
        end
    end))
    track(UIS.WindowFocusReleased:Connect(function() pointer = nil; moved = false end))
    Mini.Activated:Connect(function(input)
        if input and input.UserInputType == Enum.UserInputType.Gamepad1 and not transitioning then animateWindow(true) end
    end)
end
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

local Categories = {"Movement","Troll","Tools","Visuals","Aim","Config"}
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

local function numberField(parent,name,minimum,maximum,initial,callback,formatter)
    local holder = glass(parent,UDim2.new(1,-4,0,64),UDim2.new())
    holder.BackgroundTransparency = 0.25
    order(parent,holder)

    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(12,3)
    label.Size = UDim2.new(1,-24,0,21)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local box = Instance.new("TextBox")
    box.Name = "NumericInput"
    box.Position = UDim2.fromOffset(12,25)
    box.Size = UDim2.new(1,-24,0,34)
    box.BackgroundColor3 = Color3.fromRGB(35,35,38)
    box.BorderSizePixel = 0
    box.TextColor3 = Color3.new(1,1,1)
    box.PlaceholderColor3 = Color3.fromRGB(170,170,175)
    box.PlaceholderText = maximum == math.huge and "Any non-negative number" or (tostring(minimum).." - "..tostring(maximum))
    box.Font = Enum.Font.GothamMedium
    box.TextSize = 14
    box.ClearTextOnFocus = false
    box.MultiLine = false
    box.Parent = holder
    corner(box,7)
    stroke(box,0.82)

    local value = initial
    local entry
    local function display(v)
        -- Preserve the range sentinel in config storage; keep the field numeric.
        if formatter and formatter(v) == "Unlimited" then return tostring(maximum) end
        return tostring(v)
    end
    if formatter and formatter(maximum) == "Unlimited" then
        label.Text = name.." ("..tostring(maximum).." = unlimited)"
    end
    local function setValue(v)
        if type(v) ~= "number" or v ~= v or math.abs(v) == math.huge then
            box.Text = display(value)
            return
        end
        value = math.clamp(v,minimum,maximum)
        box.Text = display(value)
        if entry then entry.value = value end
        callback(value)
    end
    box.Text = display(initial)
    box.Focused:Connect(function()
        box.CursorPosition = #box.Text+1
        box.SelectionStart = 1
    end)
    box.FocusLost:Connect(function()
        local raw = box.Text:match("^%s*(.-)%s*$")
        local v = tonumber(raw)
        if not v and formatter and formatter(maximum) == "Unlimited" and (raw:lower()=="unlimited" or raw:lower()=="inf") then v=maximum end
        setValue(v)
    end)
    entry = registerSetting(parent,name,initial,setValue)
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
    return set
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
    -- Apply explicit preferences once per character. Only Studio test sessions
    -- continuously enforce them; live server movement restrictions take priority.
    for setting,value in pairs(movementPreferences) do
        applyMovementPreference(hum, setting, value, studioMovementTest)
    end
    if Flying then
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


-- Named session waypoints store positions, never old character rotations.
do
    section(movement,"WAYPOINTS")
    local waypoints, selected, serial = {}, nil, 0
    local expanded = false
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
    nameBox.MultiLine = false
    nameBox.PlaceholderText = "Waypoint Name (optional)"
    nameBox.Text = ""
    nameBox.Parent = movement
    corner(nameBox,9); stroke(nameBox,0.88); order(movement,nameBox)
    local setButton = makeButton(movement,"Set Waypoint",UDim2.new(1,-4,0,42),UDim2.new())
    order(movement,setButton)
    local dropdown = makeButton(movement,"",UDim2.new(1,-4,0,42),UDim2.new())
    local updateCaption = dropdownCaption(dropdown,"Select Waypoint")
    order(movement,dropdown)
    local list = Instance.new("ScrollingFrame")
    list.Name = "WaypointList"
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
    corner(list,9); order(movement,list)
    local pad = Instance.new("UIPadding",list)
    pad.PaddingLeft = UDim.new(0,4); pad.PaddingRight = UDim.new(0,7)
    pad.PaddingTop = UDim.new(0,4); pad.PaddingBottom = UDim.new(0,4)
    local layout = Instance.new("UIListLayout",list)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0,4)
    local returnButton = makeButton(movement,"Teleport to Waypoint",UDim2.new(1,-4,0,42),UDim2.new())
    order(movement,returnButton)
    local deleteButton = makeButton(movement,"Delete Waypoint",UDim2.new(1,-4,0,42),UDim2.new())
    order(movement,deleteButton)
    local revisions = {}
    local function feedback(button,message,normal)
        local revision = (revisions[button] or 0) + 1
        revisions[button] = revision
        button.Text = message
        task.delay(1.8,function()
            if not closed and button.Parent and revisions[button] == revision then
                button.Text = normal
            end
        end)
    end
    local function liveCharacter()
        local char = Player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not char or not char.Parent or not hum or hum.Health <= 0
            or not root or not root:IsA("BasePart") then return end
        return char,hum,root
    end
    local function setExpanded(value)
        expanded = value
        list.Visible = value
        updateCaption(selected or "Select Waypoint",expanded)
    end
    local function rebuild()
        for _,child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        local names = {}
        for name in pairs(waypoints) do table.insert(names,name) end
        table.sort(names,function(a,b)
            local aa,bb = a:lower(),b:lower()
            if aa == bb then return a < b end
            return aa < bb
        end)
        for index,name in ipairs(names) do
            local row = makeButton(list,name,UDim2.new(1,0,0,42),UDim2.new())
            row.LayoutOrder = index
            row.TextTruncate = Enum.TextTruncate.AtEnd
            if name == selected then row.BackgroundColor3 = Color3.fromRGB(28,105,66) end
            row.Activated:Connect(function()
                if closed or not waypoints[name] then return end
                selected = name
                setExpanded(false)
            end)
        end
        list.Size = UDim2.new(1,-4,0,math.min(146,math.max(50,#names*46+4)))
        updateCaption(selected or "Select Waypoint",expanded)
    end
    track(setButton.Activated:Connect(function()
        if closed then return end
        local char,hum,root = liveCharacter()
        if not char then feedback(setButton,"Character not ready","Set Waypoint"); return end
        local name = nameBox.Text:match("^%s*(.-)%s*$")
        if name == "" then
            repeat
                serial = serial + 1
                name = "Waypoint " .. serial
            until not waypoints[name]
        end
        local replacing = waypoints[name] ~= nil
        waypoints[name] = root.Position
        selected = name
        nameBox.Text = ""
        setExpanded(false)
        rebuild()
        feedback(setButton,replacing and "Waypoint Updated!" or "Waypoint Saved!","Set Waypoint")
    end))
    track(dropdown.Activated:Connect(function()
        if closed then return end
        if not expanded then
            if not next(waypoints) then feedback(setButton,"Set a waypoint first","Set Waypoint"); return end
            rebuild()
            list.CanvasPosition = Vector2.zero
        end
        setExpanded(not expanded)
    end))
    track(returnButton.Activated:Connect(function()
        if closed then return end
        local normal = "Teleport to Waypoint"
        local destination = selected and waypoints[selected]
        if not destination then feedback(returnButton,"Select a waypoint first",normal); return end
        local char,hum,root = liveCharacter()
        if not char then feedback(returnButton,"Character not ready",normal); return end
        if movementRestricted(hum) or hum.SeatPart or root.Anchored or FlingEnabled then
            feedback(returnButton,"Movement unavailable",normal); return
        end
        local ok = pcall(function()
            -- Translate the current model pivot by the root's positional delta.
            -- Do not restore a saved rotation or alter camera, AutoRotate or shift lock.
            local delta = destination - root.Position
            char:PivotTo(char:GetPivot() + delta)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            if boundRoot == root and lift and lift.Parent == root then
                flightVelocity = Vector3.zero
                lift.Velocity = Vector3.zero
            end
        end)
        setExpanded(false)
        feedback(returnButton,ok and "Returned to Waypoint" or "Teleport failed",normal)
    end))
    track(deleteButton.Activated:Connect(function()
        if closed then return end
        if not selected or not waypoints[selected] then feedback(deleteButton,"Select a waypoint first","Delete Waypoint"); return end
        waypoints[selected] = nil
        selected = nil
        setExpanded(false)
        rebuild()
        feedback(deleteButton,"Waypoint Deleted!","Delete Waypoint")
    end))
    track(movement:GetPropertyChangedSignal("Visible"):Connect(function()
        if not movement.Visible then setExpanded(false) end
    end))
    track(Main:GetPropertyChangedSignal("Visible"):Connect(function()
        if not Main.Visible then setExpanded(false) end
    end))
end

section(movement,"SETTINGS")
-- Accept finite non-negative movement inputs without an XL Cent upper cap.
-- Roblox and the experience still determine actual movement and physics limits.
do
    local walkMin,walkMax = 0, math.huge
    local jumpMin,jumpMax = 0, math.huge
    local flyMin,flyMax = 0, math.huge
    numberField(movement,"Walk Speed",walkMin,walkMax,16,function(v) Speed=v; updateMovement("WalkSpeed",v) end)
    configControls[#configControls].legacyKey = movement.Name .. "/Speed Multiplier"
    configControls[#configControls].migrate = function(v)
        if type(v)=="number" and v==v and math.abs(v)~=math.huge then
            local converted=v*16
            if math.abs(converted)~=math.huge then return math.clamp(converted,walkMin,walkMax) end
        end
    end
    numberField(movement,"Jump Power",jumpMin,jumpMax,50,function(v) Jump=v; updateMovement("JumpPower",v) end)
    configControls[#configControls].legacyKey = movement.Name .. "/Jump Multiplier"
    configControls[#configControls].migrate = function(v)
        if type(v)=="number" and v==v and math.abs(v)~=math.huge then
            local converted=v*50
            if math.abs(converted)~=math.huge then return math.clamp(converted,jumpMin,jumpMax) end
        end
    end
    numberField(movement,"Fly Speed",flyMin,flyMax,50,function(v) FlySpeed=v end)
end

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
local flingDeathConnection
local flingBoundCharacter, flingBoundHumanoid
local flingRemovingCharacter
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
    flingBoundCharacter, flingBoundHumanoid = nil, nil
    if flingThread then
        pcall(task.cancel, flingThread)
        flingThread = nil
    end
    if flingAddedConnection then
        flingAddedConnection:Disconnect()
        flingAddedConnection = nil
    end
    if flingDeathConnection then
        flingDeathConnection:Disconnect()
        flingDeathConnection = nil
    end
    if pendingRoot and pendingRoot.Parent then
        pcall(function()
            pendingRoot.AssemblyLinearVelocity = pendingVelocity or Vector3.zero
            pendingRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    pendingRoot, pendingVelocity = nil, nil
    for part, saved in pairs(flingProperties) do
        if part.Parent then
            pcall(function() part.CustomPhysicalProperties = saved.value end)
        end
    end
    table.clear(flingProperties)
end
local function bindContact()
    clearContact()
    if closed or not FlingEnabled then return end
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or char == flingRemovingCharacter or not char.Parent or not hum or hum.Health <= 0 then
        return
    end
    flingBoundCharacter, flingBoundHumanoid = char, hum
    -- Death releases the old character without changing the user's toggle.
    flingDeathConnection = hum.Died:Connect(clearContact)
    local generation = flingGeneration
    local function active()
        return not closed and FlingEnabled and generation == flingGeneration
            and Player.Character == char and char.Parent ~= nil
            and hum.Parent == char and hum.Health > 0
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
local function refreshContactBinding()
    if closed or not FlingEnabled then return end
    local char = Player.Character
    if char ~= flingRemovingCharacter then flingRemovingCharacter = nil end
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or char == flingRemovingCharacter or not char.Parent or not hum or hum.Health <= 0 then
        if flingBoundCharacter then clearContact() end
        return
    end
    if flingBoundCharacter ~= char or flingBoundHumanoid ~= hum then bindContact() end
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
numberField(visuals,"ESP Range (studs)",25,1000,1000,function(v) V.espRange=v end,function(v) return v>=999.5 and "Unlimited" or string.format("%.0f",v) end)
section(visuals,"CHAMS")
toggle(visuals,"Chams",false,function(v) V.chams=v; updateVisuals() end)
toggle(visuals,"Chams through walls",true,function(v) V.chamsThrough=v end)
colorSetting(visuals,"Chams Color",V.chamsColor,function(v) V.chamsColor=v; updateVisuals() end)
numberField(visuals,"Fill Opacity",0,1,0.35,function(v) V.fillOpacity=v end)
numberField(visuals,"Outline Opacity",0,1,1,function(v) V.outlineOpacity=v end)
numberField(visuals,"Chams Range (studs)",25,1000,1000,function(v) V.chamsRange=v end,function(v) return v>=999.5 and "Unlimited" or string.format("%.0f",v) end)


-- Part inspection and visual diagnostics using public Roblox APIs only.
do
    local page = Pages.Visuals
    local enabled, query, color = false, "", V.espColor
    local generation, disposed = 0, false
    local entries = {}
    local exactPart, picked
    local selecting, candidate, pointer, origin, pointerStarted, pointerMoved = false, nil, nil, nil, 0, false
    local pickerPanel, pickerHint
    local function resetPointer() pointer=nil; origin=nil; pointerMoved=false end
    local function stopPicking()
        selecting=false; candidate=nil; resetPointer()
        if pickerPanel then pickerPanel.Visible=false end
    end
    local maximum = 100
    local folder = Instance.new("Folder")
    folder.Name = "XLPartDiagnostics"
    folder.Parent = worldVisualFolder
    section(page,"PART ESP")
    local status = Instance.new("TextLabel")
    local function trim(s) return tostring(s):match("^%s*(.-)%s*$") end
    local function assetNumber(s)
        s = trim(s):lower()
        return s:match("^(%d+)$") or s:match("^rbxassetid://(%d+)$") or s:match("[?&]id=(%d+)")
    end
    local function meshId(part)
        if part:IsA("MeshPart") then return part.MeshId end
        local mesh = part:FindFirstChildOfClass("SpecialMesh")
        return mesh and mesh.MeshId or nil
    end
    local function matches(part, text)
        if text == "" or not part:IsA("BasePart") or part:IsA("Terrain") then return false end
        if part:IsDescendantOf(worldVisualFolder) then return false end
        local q = text:lower()
        if part.Name:lower() == q or part:GetFullName():lower() == q then return true end
        for _,name in ipairs({"PartId","ObjectId"}) do
            local value = part:GetAttribute(name)
            if (type(value)=="string" or type(value)=="number") and tostring(value):lower()==q then return true end
        end
        local id = assetNumber(text)
        local mesh = meshId(part)
        return id ~= nil and mesh ~= nil and id == assetNumber(mesh)
    end
    local function remove(part)
        local item = entries[part]
        if not item then return end
        item.box:Destroy(); item.label:Destroy(); entries[part] = nil
    end
    local function clear()
        for part in pairs(entries) do remove(part) end
    end
    local function add(part)
        if entries[part] then return end
        local box = Instance.new("SelectionBox")
        box.Name = "PartOutline"
        box.Adornee = part
        box.Color3 = color
        box.LineThickness = 0.035
        box.SurfaceTransparency = 1
        box.Parent = folder
        local label = Instance.new("BillboardGui")
        label.Name = "PartLabel"
        label.Adornee = part
        label.Size = UDim2.fromOffset(155,30)
        label.StudsOffset = Vector3.new(0,2,0)
        label.AlwaysOnTop = true
        label.Parent = folder
        local text = Instance.new("TextLabel")
        text.Size = UDim2.fromScale(1,1)
        text.BackgroundTransparency = 1
        text.Text = part.Name
        text.TextTruncate = Enum.TextTruncate.AtEnd
        text.TextColor3 = color
        text.TextStrokeTransparency = 0.3
        text.Font = Enum.Font.GothamBold
        text.TextSize = 13
        text.Parent = label
        entries[part] = {box=box,label=label,text=text}
    end
    local function scan(token)
        if disposed or not enabled or query=="" or token~=generation then return end
        local wanted, count = {}, 0
        local objects = workspace:GetDescendants()
        for i,part in ipairs(objects) do
            if disposed or token~=generation then return end
            if part:IsDescendantOf(workspace) and matches(part,query) then
                if count < maximum then wanted[part]=true end
                count = count + 1
            end
            if i%300==0 then task.wait() end
        end
        if disposed or token~=generation then return end
        for part in pairs(entries) do if not wanted[part] then remove(part) end end
        for part in pairs(wanted) do
            if part:IsDescendantOf(workspace) then
                add(part)
                entries[part].text.Text = part.Name
            end
        end
        status.Text = tostring(math.min(count,maximum)).." matches shown"..(count>maximum and " (100 cap)" or "")
    end
    local function restart()
        generation = generation + 1
        local token = generation
        clear()
        if enabled and exactPart then
            if exactPart:IsDescendantOf(workspace) then
                add(exactPart)
                status.Text="Selected: "..exactPart.Name
            else
                exactPart=nil
                status.Text="Selected part is no longer loaded"
            end
            return
        end
        if not enabled or query=="" then status.Text = enabled and "Enter a part identifier" or "Part ESP off"; return end
        status.Text = "Searching loaded parts..."
        task.spawn(function()
            while not disposed and token==generation and enabled do
                scan(token)
                task.wait(3)
            end
        end)
    end
    local field = Instance.new("TextBox")
    field.Name = "PartIdentifier"
    field.Size = UDim2.new(1,-4,0,42)
    field.BackgroundColor3 = Color3.fromRGB(35,35,38)
    field.BorderSizePixel = 0
    field.TextColor3 = Color3.new(1,1,1)
    field.PlaceholderColor3 = Color3.fromRGB(170,170,175)
    field.PlaceholderText = "Part name / path / mesh ID"
    field.Font = Enum.Font.GothamMedium
    field.TextSize = 13
    field.ClearTextOnFocus = false
    field.MultiLine = false
    field.Text = ""
    field.Parent = page
    corner(field,9); stroke(field,0.82); order(page,field)
    local entry
    local function setQuery(value)
        if type(value)~="string" then return end
        value = trim(value)
        if #value>512 then field.Text=query; return end
        exactPart=nil
        field.PlaceholderText="Part name / path / mesh ID"
        query=value; field.Text=value
        if entry then entry.value=value end
        restart()
    end
    entry=registerSetting(page,"Part Identifier","",setQuery)
    field.FocusLost:Connect(function() setQuery(field.Text) end)
    local setEnabled=toggle(page,"Part ESP",false,function(v) enabled=v; restart() end)
    local pick=makeButton(page,"Pick Center Part",UDim2.new(1,-4,0,42),UDim2.new()); order(page,pick)
    local mode=makeButton(page,"Use Picked Mesh ID",UDim2.new(1,-4,0,42),UDim2.new()); order(page,mode)
    local direct=makeButton(page,"Select Part (Double Tap)",UDim2.new(1,-4,0,42),UDim2.new()); order(page,direct)
    pickerPanel=glass(GUI,UDim2.new(1,-24,0,102),UDim2.new(0.5,0,0,10))
    pickerPanel.Name="PartSelectionPanel"
    pickerPanel.AnchorPoint=Vector2.new(0.5,0)
    pickerPanel.ZIndex=20
    pickerPanel.Active=true
    local limit=Instance.new("UISizeConstraint",pickerPanel)
    limit.MaxSize=Vector2.new(360,102)
    pickerHint=Instance.new("TextLabel",pickerPanel)
    pickerHint.Size=UDim2.new(1,-16,0,46)
    pickerHint.Position=UDim2.fromOffset(8,4)
    pickerHint.BackgroundTransparency=1
    pickerHint.TextColor3=Color3.new(1,1,1)
    pickerHint.Font=Enum.Font.GothamMedium
    pickerHint.TextSize=14
    pickerHint.TextWrapped=true
    pickerHint.ZIndex=21
    local cancel=makeButton(pickerPanel,"Cancel",UDim2.new(1,-16,0,44),UDim2.fromOffset(8,52))
    cancel.ZIndex=21
    pickerPanel.Visible=false
    local function blocked(pos)
        for _,obj in ipairs(playerGui:GetGuiObjectsAtPosition(pos.X,pos.Y)) do
            if obj:IsDescendantOf(GUI) or obj:IsA("GuiButton") or obj:IsA("TextBox") or obj:IsA("ScrollingFrame") then return true end
        end
        return false
    end
    local function hitPart(pos)
        local camera=workspace.CurrentCamera
        if not camera then return nil end
        local ray=camera:ScreenPointToRay(pos.X,pos.Y)
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        local exclude={worldVisualFolder}
        if Player.Character then table.insert(exclude,Player.Character) end
        params.FilterDescendantsInstances=exclude
        local hit=workspace:Raycast(ray.Origin,ray.Direction*1000,params)
        local part=hit and hit.Instance
        if part and part:IsA("BasePart") and not part:IsA("Terrain") and part:IsDescendantOf(workspace) then return part end
        return nil
    end
    local function selectAt(pos)
        local part=hitPart(pos)
        if not part then
            candidate=nil; pickerHint.Text="No part hit. Tap a visible part twice."
            return
        end
        if part~=candidate then
            candidate=part; pickerHint.Text="Tap again to select: "..part.Name
            return
        end
        stopPicking()
        picked=part
        setQuery("")
        exactPart=part
        field.PlaceholderText="Exact part selected (this session)"
        local id=meshId(part)
        mode.Text=(id and assetNumber(id)) and "Use Mesh ID: "..assetNumber(id) or "Picked part has no mesh ID"
        setEnabled(true,true)
    end
    direct.Activated:Connect(function()
        if disposed or selecting or transitioning then return end
        selecting=true; candidate=nil; resetPointer()
        pickerHint.Text="Tap or click the same part twice"
        pickerPanel.Visible=true
        animateWindow(false)
    end)
    cancel.Activated:Connect(stopPicking)
    track(Main:GetPropertyChangedSignal("Visible"):Connect(function()
        if Main.Visible and selecting then stopPicking() end
    end))
    track(UIS.InputBegan:Connect(function(input,processed)
        if not selecting or Main.Visible or transitioning then return end
        local kind=input.UserInputType
        if kind~=Enum.UserInputType.Touch and kind~=Enum.UserInputType.MouseButton1 then return end
        if pointer then pointerMoved=true; return end
        if processed or UIS:GetFocusedTextBox() then return end
        local pos=Vector2.new(input.Position.X,input.Position.Y)
        if blocked(pos) then return end
        pointer=input; origin=pos; pointerStarted=os.clock(); pointerMoved=false
    end))
    track(UIS.InputChanged:Connect(function(input)
        if not pointer then return end
        if input~=pointer and not (pointer.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
        local pos=Vector2.new(input.Position.X,input.Position.Y)
        if (pos-origin).Magnitude>12 then pointerMoved=true end
    end))
    track(UIS.InputEnded:Connect(function(input,processed)
        if input~=pointer then return end
        local pos=Vector2.new(input.Position.X,input.Position.Y)
        local valid=selecting and not Main.Visible and not processed and not pointerMoved and (pos-origin).Magnitude<=12 and os.clock()-pointerStarted<=0.65 and input.UserInputState~=Enum.UserInputState.Cancel
        resetPointer()
        if valid and not blocked(pos) then selectAt(pos) end
    end))
    track(UIS.WindowFocusReleased:Connect(function() resetPointer(); candidate=nil; if selecting then pickerHint.Text="Tap or click the same part twice" end end))
    pick.Activated:Connect(function()
        local camera=workspace.CurrentCamera
        if not camera then status.Text="No camera"; return end
        local center=camera.ViewportSize/2
        local ray=camera:ViewportPointToRay(center.X,center.Y)
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        local exclude={worldVisualFolder}
        if Player.Character then table.insert(exclude,Player.Character) end
        params.FilterDescendantsInstances=exclude
        local hit=workspace:Raycast(ray.Origin,ray.Direction*1000,params)
        if not hit or not hit.Instance:IsA("BasePart") or hit.Instance:IsA("Terrain") then picked=nil; status.Text="No selectable part at screen center"; return end
        picked=hit.Instance
        setQuery(picked:GetFullName())
        local id=meshId(picked)
        mode.Text=(id and assetNumber(id)) and "Use Mesh ID: "..assetNumber(id) or "Picked part has no mesh ID"
        if not enabled then status.Text="Picked: "..picked.Name end
    end)
    mode.Activated:Connect(function()
        if not picked or not picked:IsDescendantOf(workspace) then status.Text="Pick a part first"; return end
        local id=meshId(picked)
        if id and assetNumber(id) then setQuery(assetNumber(id)) else status.Text="No mesh asset ID; use the part path" end
    end)
    colorSetting(page,"Part ESP Color",color,function(v)
        color=v
        for _,item in pairs(entries) do item.box.Color3=v; item.text.TextColor3=v end
    end)
    status.Size=UDim2.new(1,-4,0,30)
    status.BackgroundTransparency=1
    status.TextColor3=Color3.fromRGB(170,175,180)
    status.TextSize=12
    status.Font=Enum.Font.GothamMedium
    status.TextWrapped=true
    status.Text="Part ESP off"
    status.Parent=page; order(page,status)
    track(workspace.DescendantRemoving:Connect(function(part)
        remove(part)
        if part==candidate then candidate=nil; if selecting then pickerHint.Text="Part unloaded. Tap another part twice." end end
        if part==exactPart then
            exactPart=nil
            field.PlaceholderText="Part name / path / mesh ID"
            status.Text="Selected part is no longer loaded"
        end
        if part==picked then picked=nil end
    end))
    GUI.Destroying:Connect(function()
        disposed=true; selecting=false; candidate=nil; resetPointer(); generation=generation+1; clear(); folder:Destroy()
    end)
end

-- Aim camera assist for permitted Roblox experiences. No automatic firing.
do
    local page = Pages.Aim
    local A = {enabled=false, range=500, radius=150, smooth=5, part="Head", team=true, visible=true}
    local locked
    local function resetLock() locked=nil end
    section(page,"AIM")
    toggle(page,"Aimbot",false,function(v) A.enabled=v; resetLock() end)
    numberField(page,"Lock Distance (studs)",1,10000,A.range,function(v) A.range=v; resetLock() end)
    numberField(page,"Aim Radius (pixels)",10,2000,A.radius,function(v) A.radius=v; resetLock() end)
    local options = {"Head","Upper Torso","Lower Torso","Humanoid Root","Left Arm","Right Arm","Left Leg","Right Leg"}
    local parts = {
        ["Head"]={"Head"}, ["Upper Torso"]={"UpperTorso","Torso"},
        ["Lower Torso"]={"LowerTorso","Torso"}, ["Humanoid Root"]={"HumanoidRootPart"},
        ["Left Arm"]={"LeftUpperArm","Left Arm"}, ["Right Arm"]={"RightUpperArm","Right Arm"},
        ["Left Leg"]={"LeftUpperLeg","Left Leg"}, ["Right Leg"]={"RightUpperLeg","Right Leg"}
    }
    local picker=makeButton(page,"",UDim2.new(1,-4,0,42),UDim2.new()); order(page,picker)
    local caption=dropdownCaption(picker,"Body Part: "..A.part)
    local list=Instance.new("ScrollingFrame")
    list.Size=UDim2.new(1,-4,0,112)
    list.BackgroundColor3=Color3.fromRGB(21,22,24)
    list.BorderSizePixel=0; list.ScrollBarThickness=3; list.ScrollBarImageColor3=GREEN
    list.ScrollingDirection=Enum.ScrollingDirection.Y
    list.AutomaticCanvasSize=Enum.AutomaticSize.Y; list.CanvasSize=UDim2.new()
    list.ClipsDescendants=true; list.Visible=false; list.Parent=page
    corner(list,9); order(page,list)
    local pad=Instance.new("UIPadding",list)
    pad.PaddingLeft=UDim.new(0,4); pad.PaddingRight=UDim.new(0,7)
    pad.PaddingTop=UDim.new(0,4); pad.PaddingBottom=UDim.new(0,4)
    local layout=Instance.new("UIListLayout",list)
    layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Padding=UDim.new(0,4)
    local partEntry
    local function showList(v)
        list.Visible=v; caption("Body Part: "..A.part,v)
    end
    local function choose(v)
        if not parts[v] then return end
        A.part=v; partEntry.value=v; resetLock(); showList(false)
    end
    partEntry=registerSetting(page,"Body Part",A.part,choose)
    for i,name in ipairs(options) do
        local row=makeButton(list,name,UDim2.new(1,0,0,34),UDim2.new())
        row.LayoutOrder=i; row.Activated:Connect(function() choose(name) end)
    end
    picker.Activated:Connect(function()
        if not list.Visible then list.CanvasPosition=Vector2.zero end
        showList(not list.Visible)
    end)

    -- Dedicated smoothness slider: 1 is immediate, 30 is most gradual.
    local holder=glass(page,UDim2.new(1,-4,0,64),UDim2.new())
    holder.BackgroundTransparency=0.25; order(page,holder)
    local label=Instance.new("TextLabel",holder)
    label.Position=UDim2.fromOffset(12,3); label.Size=UDim2.new(1,-24,0,22)
    label.BackgroundTransparency=1; label.TextColor3=Color3.new(1,1,1)
    label.Font=Enum.Font.GothamMedium; label.TextSize=13; label.TextXAlignment=Enum.TextXAlignment.Left
    local bar=Instance.new("Frame",holder)
    bar.Position=UDim2.fromOffset(20,39); bar.Size=UDim2.new(1,-40,0,6)
    bar.BackgroundColor3=Color3.fromRGB(54,54,59); bar.BorderSizePixel=0; corner(bar,3)
    local fill=Instance.new("Frame",bar)
    fill.BackgroundColor3=GREEN; fill.BorderSizePixel=0; corner(fill,3)
    local knob=Instance.new("Frame",bar)
    knob.AnchorPoint=Vector2.new(0.5,0.5); knob.Size=UDim2.fromOffset(18,18)
    knob.BackgroundColor3=Color3.fromRGB(242,246,244); knob.BorderSizePixel=0; corner(knob,9)
    local hit=Instance.new("TextButton",holder)
    hit.Position=UDim2.fromOffset(8,25); hit.Size=UDim2.new(1,-16,0,34)
    hit.BackgroundTransparency=1; hit.Text=""; hit.AutoButtonColor=false; hit.ZIndex=3
    local smoothEntry
    local function setSmooth(v)
        if type(v)~="number" or v~=v or math.abs(v)==math.huge then return end
        A.smooth=math.clamp(math.floor(v+0.5),1,30)
        local fraction=(A.smooth-1)/29
        fill.Size=UDim2.fromScale(fraction,1); knob.Position=UDim2.fromScale(fraction,0.5)
        label.Text="Smoothness: "..A.smooth..(A.smooth==1 and " (Instant)" or "")
        if smoothEntry then smoothEntry.value=A.smooth end
    end
    smoothEntry=registerSetting(page,"Smoothness",A.smooth,setSmooth); setSmooth(A.smooth)
    local pointer
    local function endDrag()
        if pointer then pointer=nil; page.ScrollingEnabled=true end
    end
    local function move(input)
        if bar.AbsoluteSize.X<=0 then return end
        local fraction=math.clamp((input.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
        setSmooth(1+29*fraction)
    end
    hit.InputBegan:Connect(function(input)
        if pointer or (input.UserInputType~=Enum.UserInputType.Touch and input.UserInputType~=Enum.UserInputType.MouseButton1) then return end
        pointer=input; page.ScrollingEnabled=false; move(input)
    end)
    track(UIS.InputChanged:Connect(function(input)
        if pointer and (input==pointer or (pointer.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then move(input) end
    end))
    track(UIS.InputEnded:Connect(function(input)
        if input==pointer then endDrag() end
    end))
    track(UIS.WindowFocusReleased:Connect(endDrag))
    track(page:GetPropertyChangedSignal("Visible"):Connect(function()
        if not page.Visible then endDrag(); showList(false) end
    end))
    track(Main:GetPropertyChangedSignal("Visible"):Connect(function() if not Main.Visible then endDrag() end end))
    toggle(page,"Team Check",true,function(v) A.team=v; resetLock() end)
    toggle(page,"Visibility Check",true,function(v) A.visible=v; resetLock() end)

    local function candidate(p,cam,origin,center,rayParams)
        if p==Player or not p.Parent then return end
        if A.team and not Player.Neutral and not p.Neutral and Player.Team and Player.Team==p.Team then return end
        local char=p.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health<=0 then return end
        local part
        for _,name in ipairs(parts[A.part]) do
            local obj=char:FindFirstChild(name)
            if obj and obj:IsA("BasePart") then part=obj; break end
        end
        if not part or (part.Position-origin).Magnitude>A.range then return end
        local projected,onScreen=cam:WorldToViewportPoint(part.Position)
        if not onScreen or projected.Z<=0 then return end
        local dist=(Vector2.new(projected.X,projected.Y)-center).Magnitude
        if dist>A.radius then return end
        if A.visible then
            local start=cam.CFrame.Position
            local result=workspace:Raycast(start,part.Position-start,rayParams)
            if result and not result.Instance:IsDescendantOf(char) then return end
        end
        return part,dist
    end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude; params.IgnoreWater=true
    local binding="XLCentAimCamera"
    RunService:BindToRenderStep(binding,Enum.RenderPriority.Camera.Value+1,function(dt)
        if closed or not A.enabled or UIS:GetFocusedTextBox() then resetLock(); return end
        local cam=workspace.CurrentCamera
        local character=Player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        if not cam or not root or not humanoid or humanoid.Health<=0 or cam.CameraType==Enum.CameraType.Scriptable then resetLock(); return end
        params.FilterDescendantsInstances={character}
        local center=cam.ViewportSize/2
        local target=locked and candidate(locked,cam,root.Position,center,params)
        if not target then
            locked=nil
            local best=math.huge
            for _,p in ipairs(Players:GetPlayers()) do
                local part,dist=candidate(p,cam,root.Position,center,params)
                if part and dist<best then target=part; best=dist; locked=p end
            end
        end
        if not target then return end
        local pos=cam.CFrame.Position
        local delta=target.Position-pos
        if delta.Magnitude<0.001 then return end
        local up=Vector3.yAxis
        if math.abs(delta.Unit:Dot(up))>0.999 then up=Vector3.xAxis end
        local desired=CFrame.lookAt(pos,target.Position,up)
        local alpha=A.smooth==1 and 1 or 1-(1-1/A.smooth)^math.max(0,dt*60)
        cam.CFrame=cam.CFrame:Lerp(desired,alpha)
    end)
    GUI.Destroying:Connect(function()
        A.enabled=false; resetLock(); endDrag(); RunService:UnbindFromRenderStep(binding)
    end)
    track(Player.CharacterRemoving:Connect(resetLock))
end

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
            -- Fling is manual-only; loading a profile leaves the current toggle alone.
            if entry.key == troll.Name .. "/Fling" then v = nil end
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
    refreshContactBinding()
    antiElapsed = antiElapsed + dt
    visualElapsed = visualElapsed + dt
    if AntiFling and antiElapsed >= 0.35 then antiElapsed = 0; updateAnti() end
    if (V.esp or V.chams) and visualElapsed >= 0.10 then visualElapsed = 0; updateVisuals() end
end))

track(Player.CharacterRemoving:Connect(function(character)
    flingRemovingCharacter = character
    clearAnti()
    clearContact()
    detach()
end))
track(Player.CharacterAdded:Connect(function(character)
    if character ~= flingRemovingCharacter then flingRemovingCharacter = nil end
    -- The heartbeat also retries if the new Humanoid is not ready yet.
    refreshContactBinding()
end))
track(RunService.PreSimulation:Connect(function(dt)
    if not closed then updatePhysics(dt) end
end))
track(RunService.RenderStepped:Connect(resize))
cleanup = function()
    if closed then return end
    closed = true
    for hum in pairs(movementApplied) do restoreLocalMovement(hum) end
    print("[XL Cent] GUI destroyed; session closed.")
    transitionId += 1
    if windowTween then windowTween:Cancel() end
    if scaleTween then scaleTween:Cancel() end
    if modalTween then modalTween:Cancel() end
    if closeColorPicker then closeColorPicker() end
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
    if startupGui then pcall(function() startupGui:Destroy() end) end
    warn("[XL Cent v1.22.0] Startup failed: " .. startupError)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "XL Cent startup error",
            Text = startupError,
            Duration = 15,
        })
    end)
end
