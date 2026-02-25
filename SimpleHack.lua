-- Simple Hack - ESP, Aimbot, Wallhack, Wallbang
-- Rayfield UI ile

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- State
local ESPObjects = {}
local FOVCircle = nil
local AimbotTarget = nil
local Connections = {}

-- Settings
local Settings = {
    ESP = {
        Enabled = false,
        Box = true,
        Name = true,
        Distance = true,
        Health = true,
        Tracer = true,
        TeamCheck = false
    },
    Aimbot = {
        Enabled = false,
        FOV = 150,
        Smoothness = 0.15,
        TargetPart = "Head",
        VisibleCheck = true,
        TeamCheck = true,
        ShowFOV = true
    },
    Wallhack = {
        Enabled = false,
        Wallbang = false
    }
}

-- Get character
local function GetRoot(player)
    local char = player and player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- Create ESP
local function CreateESP(player)
    if player == LocalPlayer then return nil end
    
    local esp = {
        Box = Drawing.new("Square"),
        Tracer = Drawing.new("Line"),
        Name = Drawing.new("Text"),
        Distance = Drawing.new("Text"),
        HealthBar = Drawing.new("Square"),
        HealthBarBG = Drawing.new("Square")
    }
    
    esp.Box.Visible = false
    esp.Box.Thickness = 1
    esp.Box.Filled = false
    esp.Box.Color = Color3.fromRGB(255, 255, 255)
    
    esp.Tracer.Visible = false
    esp.Tracer.Thickness = 1
    esp.Tracer.Color = Color3.fromRGB(255, 255, 255)
    
    esp.Name.Visible = false
    esp.Name.Size = 14
    esp.Name.Center = true
    esp.Name.Outline = true
    esp.Name.Color = Color3.fromRGB(255, 255, 255)
    
    esp.Distance.Visible = false
    esp.Distance.Size = 12
    esp.Distance.Center = true
    esp.Distance.Outline = true
    esp.Distance.Color = Color3.fromRGB(200, 200, 200)
    
    esp.HealthBar.Visible = false
    esp.HealthBar.Filled = true
    esp.HealthBarBG.Visible = false
    esp.HealthBarBG.Filled = true
    esp.HealthBarBG.Color = Color3.fromRGB(50, 50, 50)
    
    return esp
end

-- Update ESP
local function UpdateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if Settings.ESP.TeamCheck and player.Team == LocalPlayer.Team then
                if ESPObjects[player] then
                    local esp = ESPObjects[player]
                    esp.Box.Visible = false
                    esp.Tracer.Visible = false
                    esp.Name.Visible = false
                    esp.Distance.Visible = false
                    esp.HealthBar.Visible = false
                    esp.HealthBarBG.Visible = false
                end
            else
                local char = player.Character
                if char then
                    local root = char:FindFirstChild("HumanoidRootPart")
                    local head = char:FindFirstChild("Head")
                    local humanoid = char:FindFirstChildOfClass("Humanoid")
                    
                    if root and head and humanoid then
                        if not ESPObjects[player] then
                            ESPObjects[player] = CreateESP(player)
                        end
                        
                        local esp = ESPObjects[player]
                        local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
                        local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                        local legPos = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                        
                        if onScreen then
                            local height = math.abs(headPos.Y - legPos.Y)
                            local width = height * 0.6
                            
                            -- Box
                            if Settings.ESP.Box then
                                esp.Box.Visible = true
                                esp.Box.Size = Vector2.new(width, height)
                                esp.Box.Position = Vector2.new(pos.X - width/2, pos.Y - height/2)
                                esp.Box.Color = player.Team and player.Team.TeamColor.Color or Color3.fromRGB(255, 255, 255)
                            else
                                esp.Box.Visible = false
                            end
                            
                            -- Tracer
                            if Settings.ESP.Tracer then
                                esp.Tracer.Visible = true
                                esp.Tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                                esp.Tracer.To = Vector2.new(pos.X, pos.Y)
                            else
                                esp.Tracer.Visible = false
                            end
                            
                            -- Name
                            if Settings.ESP.Name then
                                esp.Name.Visible = true
                                esp.Name.Position = Vector2.new(pos.X, pos.Y - height/2 - 15)
                                esp.Name.Text = player.Name
                            else
                                esp.Name.Visible = false
                            end
                            
                            -- Distance
                            if Settings.ESP.Distance then
                                esp.Distance.Visible = true
                                local dist = (root.Position - Camera.CFrame.Position).Magnitude
                                esp.Distance.Position = Vector2.new(pos.X, pos.Y + height/2 + 5)
                                esp.Distance.Text = string.format("%.0f studs", dist)
                            else
                                esp.Distance.Visible = false
                            end
                            
                            -- Health
                            if Settings.ESP.Health then
                                esp.HealthBarBG.Visible = true
                                esp.HealthBar.Visible = true
                                local hp = humanoid.Health / humanoid.MaxHealth
                                local barHeight = height * hp
                                esp.HealthBarBG.Size = Vector2.new(4, height)
                                esp.HealthBarBG.Position = Vector2.new(pos.X - width/2 - 8, pos.Y - height/2)
                                esp.HealthBar.Size = Vector2.new(4, barHeight)
                                esp.HealthBar.Position = Vector2.new(pos.X - width/2 - 8, pos.Y + height/2 - barHeight)
                                esp.HealthBar.Color = Color3.fromRGB(255 * (1-hp), 255 * hp, 0)
                            else
                                esp.HealthBar.Visible = false
                                esp.HealthBarBG.Visible = false
                            end
                        else
                            esp.Box.Visible = false
                            esp.Tracer.Visible = false
                            esp.Name.Visible = false
                            esp.Distance.Visible = false
                            esp.HealthBar.Visible = false
                            esp.HealthBarBG.Visible = false
                        end
                    end
                end
            end
        end
    end
end

-- Get closest player for aimbot
local function GetClosestPlayer()
    local closest = nil
    local closestDist = Settings.Aimbot.FOV
    local mousePos = UserInputService:GetMouseLocation()
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if Settings.Aimbot.TeamCheck and player.Team == LocalPlayer.Team then
                -- Skip teammate
            else
                local char = player.Character
                if char then
                    local targetPart = char:FindFirstChild(Settings.Aimbot.TargetPart)
                    if targetPart then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                        if onScreen then
                            local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                            if dist < closestDist then
                                closestDist = dist
                                closest = targetPart
                            end
                        end
                    end
                end
            end
        end
    end
    
    return closest
end

-- Aimbot
local function UpdateAimbot()
    if not Settings.Aimbot.Enabled then
        AimbotTarget = nil
        if FOVCircle then FOVCircle.Visible = false end
        return
    end
    
    -- FOV Circle
    if Settings.Aimbot.ShowFOV then
        if not FOVCircle then
            FOVCircle = Drawing.new("Circle")
            FOVCircle.Thickness = 1
            FOVCircle.NumSides = 64
            FOVCircle.Filled = false
        end
        local mousePos = UserInputService:GetMouseLocation()
        FOVCircle.Visible = true
        FOVCircle.Position = mousePos
        FOVCircle.Radius = Settings.Aimbot.FOV
        FOVCircle.Color = AimbotTarget and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
    elseif FOVCircle then
        FOVCircle.Visible = false
    end
    
    -- Aim
    if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        if not AimbotTarget then
            AimbotTarget = GetClosestPlayer()
        end
        
        if AimbotTarget and AimbotTarget.Parent then
            local screenPos = Camera:WorldToViewportPoint(AimbotTarget.Position)
            local mousePos = UserInputService:GetMouseLocation()
            local moveVec = (Vector2.new(screenPos.X, screenPos.Y) - mousePos) * Settings.Aimbot.Smoothness
            mousemoverel(moveVec.X, moveVec.Y)
        else
            AimbotTarget = nil
        end
    else
        AimbotTarget = nil
    end
end

-- Wallhack/Wallbang
local function UpdateWallhack()
    if not Settings.Wallhack.Enabled then return end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            for _, part in pairs(player.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    if Settings.Wallhack.Wallbang then
                        part.CanCollide = false
                    end
                end
            end
        end
    end
end

-- GUI
local Window = Rayfield:CreateWindow({
    Name = "Simple Hack",
    LoadingTitle = "Yukleniyor...",
    LoadingSubtitle = "ESP, Aimbot, Wallhack",
    ConfigurationSaving = {Enabled = true, FolderName = "SimpleHack", FileName = "Settings"},
    KeySystem = false
})

-- ESP Tab
local ESPTab = Window:CreateTab("ESP", 4483362458)

ESPTab:CreateToggle({
    Name = "ESP Aktif",
    CurrentValue = false,
    Flag = "ESP",
    Callback = function(v)
        Settings.ESP.Enabled = v
        if not v then
            for _, esp in pairs(ESPObjects) do
                esp.Box.Visible = false
                esp.Tracer.Visible = false
                esp.Name.Visible = false
                esp.Distance.Visible = false
                esp.HealthBar.Visible = false
                esp.HealthBarBG.Visible = false
            end
        end
    end
})

ESPTab:CreateToggle({
    Name = "Kutu (Box)",
    CurrentValue = true,
    Flag = "ESPBox",
    Callback = function(v) Settings.ESP.Box = v end
})

ESPTab:CreateToggle({
    Name = "Isim (Name)",
    CurrentValue = true,
    Flag = "ESPName",
    Callback = function(v) Settings.ESP.Name = v end
})

ESPTab:CreateToggle({
    Name = "Mesafe (Distance)",
    CurrentValue = true,
    Flag = "ESPDistance",
    Callback = function(v) Settings.ESP.Distance = v end
})

ESPTab:CreateToggle({
    Name = "Can (Health)",
    CurrentValue = true,
    Flag = "ESPHealth",
    Callback = function(v) Settings.ESP.Health = v end
})

ESPTab:CreateToggle({
    Name = "Cizgi (Tracer)",
    CurrentValue = true,
    Flag = "ESPTracer",
    Callback = function(v) Settings.ESP.Tracer = v end
})

ESPTab:CreateToggle({
    Name = "Takim Kontrolu",
    CurrentValue = false,
    Flag = "ESPTeam",
    Callback = function(v) Settings.ESP.TeamCheck = v end
})

-- Aimbot Tab
local AimbotTab = Window:CreateTab("Aimbot", 4483362458)

AimbotTab:CreateToggle({
    Name = "Aimbot Aktif (Sag Tik)",
    CurrentValue = false,
    Flag = "Aimbot",
    Callback = function(v)
        Settings.Aimbot.Enabled = v
        if not v and FOVCircle then FOVCircle.Visible = false end
    end
})

AimbotTab:CreateSlider({
    Name = "FOV",
    Range = {20, 500},
    Increment = 10,
    Suffix = "",
    CurrentValue = 150,
    Flag = "AimbotFOV",
    Callback = function(v) Settings.Aimbot.FOV = v end
})

AimbotTab:CreateSlider({
    Name = "Yumusaklik (Smoothness)",
    Range = {0, 1},
    Increment = 0.01,
    Suffix = "",
    CurrentValue = 0.15,
    Flag = "AimbotSmooth",
    Callback = function(v) Settings.Aimbot.Smoothness = v end
})

AimbotTab:CreateDropdown({
    Name = "Hedef Bolum",
    Options = {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"},
    CurrentOption = "Head",
    Flag = "AimbotPart",
    Callback = function(v) Settings.Aimbot.TargetPart = v end
})

AimbotTab:CreateToggle({
    Name = "FOV Dairesi",
    CurrentValue = true,
    Flag = "ShowFOV",
    Callback = function(v) Settings.Aimbot.ShowFOV = v end
})

AimbotTab:CreateToggle({
    Name = "Takim Kontrolu",
    CurrentValue = true,
    Flag = "AimbotTeam",
    Callback = function(v) Settings.Aimbot.TeamCheck = v end
})

-- Wallhack Tab
local WallTab = Window:CreateTab("Wallhack", 4483362458)

WallTab:CreateToggle({
    Name = "Wallhack Aktif",
    CurrentValue = false,
    Flag = "Wallhack",
    Callback = function(v) Settings.Wallhack.Enabled = v end
})

WallTab:CreateToggle({
    Name = "Wallbang (Duvar Arkasi Vurma)",
    CurrentValue = false,
    Flag = "Wallbang",
    Callback = function(v) Settings.Wallhack.Wallbang = v end
})

-- Main Loop
Connections.Main = RunService.Heartbeat:Connect(function()
    if Settings.ESP.Enabled then
        UpdateESP()
    end
    UpdateAimbot()
    UpdateWallhack()
end)

-- Cleanup
Players.PlayerRemoving:Connect(function(player)
    if ESPObjects[player] then
        local esp = ESPObjects[player]
        esp.Box:Remove()
        esp.Tracer:Remove()
        esp.Name:Remove()
        esp.Distance:Remove()
        esp.HealthBar:Remove()
        esp.HealthBarBG:Remove()
        ESPObjects[player] = nil
    end
end)

Rayfield:Notify({
    Title = "Simple Hack",
    Content = "Yuklendi!",
    Duration = 3
})

print("Simple Hack Yuklendi")
