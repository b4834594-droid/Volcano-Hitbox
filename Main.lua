-- 🌋 Volcano Hitbox Expander (Players Only)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local hitboxSize = 0
local hitboxTransparency = 0.5
local checkTeam = false
local updateInterval = 0.5
local lastUpdate = 0

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "VolcanoHitboxExpander"
screenGui.ResetOnSpawn = false
screenGui.Parent = game.CoreGui

-- UI Helpers
local function addUICorner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = obj
end

local function addUIStroke(obj, t, col)
    local s = Instance.new("UIStroke")
    s.Thickness = t
    s.Color = col
    s.Parent = obj
end

-- 🌋 Toggle Button
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 45, 0, 45)
toggleButton.Position = UDim2.new(0.02, 0, 0.3, 0)
toggleButton.Text = "🌋"
toggleButton.TextSize = 22
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextColor3 = Color3.new(1,1,1)
toggleButton.BackgroundColor3 = Color3.fromRGB(255,120,0)
toggleButton.Parent = screenGui
addUICorner(toggleButton, 8)
addUIStroke(toggleButton, 2, Color3.new(0,0,0))

-- Menu
local menu = Instance.new("Frame")
menu.Size = UDim2.new(0, 300, 0, 260)
menu.Position = UDim2.new(0.5, -150, 0.5, -130)
menu.BackgroundColor3 = Color3.fromRGB(20,20,20)
menu.Visible = false
menu.Parent = screenGui
addUICorner(menu, 12)
addUIStroke(menu, 2, Color3.fromRGB(255,120,0))

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,35)
title.Text = "🌋 Volcano Hitbox Expander"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.BackgroundTransparency = 1
title.Parent = menu

-- UI Creators
local function createBox(pos, text)
    local b = Instance.new("TextBox")
    b.Size = UDim2.new(0.8,0,0,25)
    b.Position = pos
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(40,40,40)
    b.Font = Enum.Font.Gotham
    b.TextSize = 14
    b.Parent = menu
    addUICorner(b,6)
    addUIStroke(b,1,Color3.new(1,1,1))
    return b
end

local function createButton(pos, text)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.6,0,0,28)
    b.Position = pos
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(40,40,40)
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 13
    b.Parent = menu
    addUICorner(b,6)
    addUIStroke(b,1,Color3.new(1,1,1))
    return b
end

-- Inputs
local hitboxInput = createBox(UDim2.new(0.1,0,0,50), "0")
local transparencyInput = createBox(UDim2.new(0.1,0,0,90), "0.5")
local teamBtn = createButton(UDim2.new(0.2,0,0,135), "Team Check: OFF")

-- Drag
local function drag(obj)
    local d, start, pos
    obj.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            d = true
            start = i.Position
            pos = obj.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then d = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if d and i.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = i.Position - start
            obj.Position = UDim2.new(pos.X.Scale, pos.X.Offset + delta.X, pos.Y.Scale, pos.Y.Offset + delta.Y)
        end
    end)
end

drag(toggleButton)
drag(menu)

-- Hitbox Logic
local function shouldAffect(plr)
    if plr == player then return false end
    if not checkTeam then return true end
    if not player.Team then return true end
    return plr.Team ~= player.Team
end

local function restore(char)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.Size = Vector3.new(2,2,1)
        hrp.Transparency = 1
        hrp.CanCollide = false
    end
end

local function apply(char)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
        hrp.Transparency = hitboxTransparency
        hrp.CanCollide = false
    end
end

local function updateAll()
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            if shouldAffect(plr) then
                apply(plr.Character)
            else
                restore(plr.Character)
            end
        end
    end
end

-- Events
toggleButton.MouseButton1Click:Connect(function()
    menu.Visible = not menu.Visible
end)

hitboxInput.FocusLost:Connect(function()
    local v = tonumber(hitboxInput.Text)
    if v and v >= 0 and v <= 50 then
        hitboxSize = v
        updateAll()
    end
end)

transparencyInput.FocusLost:Connect(function()
    local v = tonumber(transparencyInput.Text)
    if v and v >= 0 and v <= 1 then
        hitboxTransparency = v
        updateAll()
    end
end)

teamBtn.MouseButton1Click:Connect(function()
    checkTeam = not checkTeam
    teamBtn.Text = "Team Check: "..(checkTeam and "ON" or "OFF")
    updateAll()
end)

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        updateAll()
    end)
end)

RunService.Heartbeat:Connect(function(dt)
    lastUpdate += dt
    if lastUpdate >= updateInterval then
        updateAll()
        lastUpdate = 0
    end
end)
