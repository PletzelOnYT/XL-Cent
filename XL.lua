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
    clearContact()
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
    if modalTween then modalTween:Cancel() end
    Flying,Noclip,InfiniteJump,FlingEnabled = false,false,false,false
    clearContact()
    for _,connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
    AntiFling = false
    clearAnti()
    V.esp,V.chams = false,false
    clearVisuals()
    detach()
end
GUI.Destroying:Connect(cleanup)

Pages.Movement.Visible = true
Active = "Movement"
local firstTab = Sidebar:FindFirstChildOfClass("TextButton")
if firstTab then firstTab.BackgroundColor3 = Color3.fromRGB(28,105,66) end

animateWindow(true)
print("XL Cent "..VERSION.." loaded.")
