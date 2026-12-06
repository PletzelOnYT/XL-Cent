-- XL Cent v1.4
-- Movement testing interface for your own Roblox experience.
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- Standalone local movement, visual diagnostics and touch-fling testing.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local VERSION = "v1.4"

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
