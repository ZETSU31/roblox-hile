-- // ZETSU V26 - MODERN UI EDITION (FIXED CHAMS, ENHANCED ANTI-KILL, AUTO HACK ATM) // --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager") 
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- // AYARLAR & CONFIG SİSTEMİ // --
local ConfigName = "ZetsuV26_Config.json"

local DefaultSettings = {
    Aimbot = false,
    SilentAim = false,
    WallBang = false,
    AimKey = Enum.UserInputType.MouseButton2,
    FOV = 150,
    WallCheck = true,
    Prediction = 0.165,
    Hitbox = "Head",
    Smoothness = 0.5,
    BoxESP = false, 
    HealthESP = false,
    SkeletonESP = false,
    PlayerItemESP = false,
    NameESP = false, 
    Charms = false, 
    Tracers = false, 
    MegaSpeed = false, 
    SpeedVal = 100,
    InfJump = false,
    AntiKill = false,
    AntiKillOffset = 7,
    UndergroundOffset = 7,
    AutoFinish = false,
    AutoATM = false,
    AutoBox = false,
    AutoMop = false,
    FarmSpeed = 1,
    FriendsOnly = true,
    CustomFriends = {},
    AntiRagdoll = false, 
    AntiAim = false, 
    AntiAimSpeed = 60, 
    ModGuns = false, 
    FireRateVal = 0.05, 
    RecoilVal = 0, 
    KillAura = false, 
    KillAuraRange = 15, 
    MenuR = 25, MenuG = 25, MenuB = 30,
    FOVR = 255, FOVG = 215, FOVB = 0
}

if not _G.ZetsuSettings then
    _G.ZetsuSettings = {}
    for k, v in pairs(DefaultSettings) do _G.ZetsuSettings[k] = v end
end
local Settings = _G.ZetsuSettings
local IsBinding = false
_G.SilentAimTarget = nil 

-- // NOCLIP / YERİN ALTINA GİRME VE SABİTLENME SİSTEMİ (Z TUŞU) // --
local InGround = false
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Z then
        InGround = not InGround
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            root.Velocity = Vector3.new(0,0,0)
            local offsetValue = tonumber(Settings.UndergroundOffset) or 7
            if InGround then
                root.CFrame = root.CFrame * CFrame.new(0, -offsetValue, 0)
                root.Anchored = true 
            else
                root.CFrame = root.CFrame * CFrame.new(0, offsetValue, 0)
                root.Anchored = false 
            end
        end
    end
end)

RunService.Stepped:Connect(function()
    if InGround and LocalPlayer.Character then
        for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end
end)

-- // CONFIG FONKSİYONLARI // --
local function SaveConfig()
    if writefile then
        pcall(function()
            local saveTable = {}
            for k, v in pairs(Settings) do
                if typeof(v) == "EnumItem" then saveTable[k] = "ENUM|" .. tostring(v.EnumType) .. "|" .. v.Name
                else saveTable[k] = v end
            end
            writefile(ConfigName, HttpService:JSONEncode(saveTable))
        end)
    end
end

local function LoadConfig()
    if isfile and isfile(ConfigName) and readfile then
        local success, data = pcall(function() return HttpService:JSONDecode(readfile(ConfigName)) end)
        if success and data then
            for k, v in pairs(data) do 
                if type(v) == "string" and string.sub(v, 1, 5) == "ENUM|" then
                    local parts = string.split(v, "|")
                    pcall(function() Settings[k] = Enum[parts[2]][parts[3]] end)
                else Settings[k] = v end
            end
        end
    end
end

LoadConfig()

-- // GUI YERLEŞTİRİCİ // --
local TARGET_GUI = LocalPlayer:WaitForChild("PlayerGui")
pcall(function()
    if gethui then TARGET_GUI = gethui() 
    elseif CoreGui then TARGET_GUI = CoreGui end
end)

-- // YARDIMCI FONKSİYONLAR // --
local function IsFriend(plr)
    if not Settings.FriendsOnly then return false end
    if table.find(Settings.CustomFriends, plr.Name) then return true end
    if LocalPlayer:IsFriendsWith(plr.UserId) then return true end
    return false
end

local function IsVisible(targetPart)
    if Settings.WallBang then return true end 
    if not Settings.WallCheck then return true end
    local char = LocalPlayer.Character
    if not char then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char, Camera}
    local ray = workspace:Raycast(Camera.CFrame.Position, (targetPart.Position - Camera.CFrame.Position).Unit * (targetPart.Position - Camera.CFrame.Position).Magnitude, params)
    return ray == nil or ray.Instance:IsDescendantOf(targetPart.Parent)
end

local function FireProximityPrompt(Obj)
    if Obj:IsA("ProximityPrompt") then
        fireproximityprompt(Obj, 1, true)
    else
        for _, v in pairs(Obj:GetDescendants()) do
            if v:IsA("ProximityPrompt") then fireproximityprompt(v, 1, true) end
        end
    end
end

-- // ESP SİSTEMİ (CHAMS DÜZELTİLDİ) // --
local SkeletonBones = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
    {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"}, {"Torso", "Left Leg"}, {"Torso", "Right Leg"}
}

local PlayerHighlights = {}

local function CreateESP(plr)
    local Box = Drawing.new("Square"); Box.Thickness = 1; Box.Filled = false
    local HealthBar = Drawing.new("Square"); HealthBar.Thickness = 1; HealthBar.Filled = true
    local ItemText = Drawing.new("Text"); ItemText.Size = 14; ItemText.Center = true; ItemText.Outline = true; ItemText.Color = Color3.fromRGB(255, 255, 255)
    local NameText = Drawing.new("Text"); NameText.Size = 16; NameText.Center = true; NameText.Outline = true; NameText.Color = Color3.fromRGB(255, 255, 255)
    local TracerLine = Drawing.new("Line"); TracerLine.Thickness = 1
    local SkeletonLines = {}
    
    local Highlight = Instance.new("Highlight")
    Highlight.FillColor = Color3.fromRGB(255, 0, 0)
    Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    Highlight.FillTransparency = 0.5
    Highlight.OutlineTransparency = 0.1
    Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    PlayerHighlights[plr] = Highlight
    
    for _, _ in pairs(SkeletonBones) do
        local line = Drawing.new("Line"); line.Thickness = 1; line.Color = Color3.fromRGB(255, 255, 255)
        table.insert(SkeletonLines, line)
    end

    local connection
    connection = RunService.RenderStepped:Connect(function()
        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and plr ~= LocalPlayer then
            local Root = plr.Character.HumanoidRootPart
            local Hum = plr.Character:FindFirstChild("Humanoid")
            local Pos, OnScreen = Camera:WorldToViewportPoint(Root.Position)
            
            if OnScreen and Hum and Hum.Health > 0 then
                local col = IsFriend(plr) and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(255, 215, 0)
                local SizeY = (Camera:WorldToViewportPoint(Root.Position + Vector3.new(0, 3, 0)).Y - Camera:WorldToViewportPoint(Root.Position + Vector3.new(0, -3.5, 0)).Y)
                local BoxSize = Vector2.new(SizeY / 1.5, SizeY)
                
                Box.Visible = Settings.BoxESP; Box.Color = col; Box.Size = BoxSize; Box.Position = Vector2.new(Pos.X - BoxSize.X / 2, Pos.Y - BoxSize.Y / 2)
                HealthBar.Visible = Settings.HealthESP; HealthBar.Color = Color3.fromRGB(0, 255, 0); HealthBar.Size = Vector2.new(2, (BoxSize.Y * (Hum.Health / Hum.MaxHealth))); HealthBar.Position = Vector2.new(Box.Position.X - 5, Box.Position.Y + (BoxSize.Y - HealthBar.Size.Y))

                NameText.Visible = Settings.NameESP
                if Settings.NameESP then
                    NameText.Text = plr.Name .. " [" .. math.floor(Hum.Health) .. "]"
                    NameText.Position = Vector2.new(Pos.X, Box.Position.Y - 20)
                    NameText.Color = col
                end

                TracerLine.Visible = Settings.Tracers
                if Settings.Tracers then
                    TracerLine.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    TracerLine.To = Vector2.new(Pos.X, Pos.Y + (BoxSize.Y / 2))
                    TracerLine.Color = col
                end

                if Settings.Charms then
                    if Highlight.Parent ~= plr.Character then Highlight.Parent = plr.Character end
                    Highlight.FillColor = col
                else
                    if Highlight.Parent ~= nil then Highlight.Parent = nil end
                end

                if Settings.PlayerItemESP then
                    local tool = plr.Character:FindFirstChildOfClass("Tool")
                    if tool then
                        local displayName = tool.Name
                        if tool.ToolTip and tool.ToolTip ~= "" then displayName = tool.ToolTip end
                        ItemText.Text = displayName
                        ItemText.Position = Vector2.new(Pos.X, Box.Position.Y + BoxSize.Y + 2)
                        ItemText.Visible = true
                    else ItemText.Visible = false end
                else ItemText.Visible = false end

                if Settings.SkeletonESP then
                    for i, bone in pairs(SkeletonBones) do
                        local p1_instance = plr.Character:FindFirstChild(bone[1])
                        local p2_instance = plr.Character:FindFirstChild(bone[2])
                        if p1_instance and p2_instance then
                            local p1, v1 = Camera:WorldToViewportPoint(p1_instance.Position)
                            local p2, v2 = Camera:WorldToViewportPoint(p2_instance.Position)
                            if v1 and v2 then SkeletonLines[i].Visible = true; SkeletonLines[i].From = Vector2.new(p1.X, p1.Y); SkeletonLines[i].To = Vector2.new(p2.X, p2.Y); SkeletonLines[i].Color = col
                            else SkeletonLines[i].Visible = false end
                        else SkeletonLines[i].Visible = false end
                    end
                else for _, line in pairs(SkeletonLines) do line.Visible = false end end
            else 
                Box.Visible = false; HealthBar.Visible = false; ItemText.Visible = false; NameText.Visible = false; TracerLine.Visible = false; if Highlight.Parent ~= nil then Highlight.Parent = nil end
                for _, line in pairs(SkeletonLines) do line.Visible = false end
            end
        else
            Box.Visible = false; HealthBar.Visible = false; ItemText.Visible = false; NameText.Visible = false; TracerLine.Visible = false; if Highlight.Parent ~= nil then Highlight.Parent = nil end
            for _, line in pairs(SkeletonLines) do line.Visible = false end
            if not plr.Parent then 
                connection:Disconnect(); Box:Remove(); HealthBar:Remove(); ItemText:Remove(); NameText:Remove(); TracerLine:Remove(); Highlight:Destroy()
                PlayerHighlights[plr] = nil
                for _, line in pairs(SkeletonLines) do line:Remove() end 
            end
        end
    end)
end
for _, v in pairs(Players:GetPlayers()) do CreateESP(v) end
Players.PlayerAdded:Connect(CreateESP)

-- // YENİ MODERN UI (GRACHE STYLE) // --
if TARGET_GUI:FindFirstChild("Zetsu_V26") then TARGET_GUI.Zetsu_V26:Destroy() end

local ScreenGui = Instance.new("ScreenGui", TARGET_GUI); ScreenGui.Name = "Zetsu_V26"; ScreenGui.ResetOnSpawn = false
local Main = Instance.new("Frame", ScreenGui); Main.Size = UDim2.new(0, 650, 0, 400); Main.AnchorPoint = Vector2.new(0.5, 0.5); Main.Position = UDim2.new(0.5, 0, 0.5, 0); Main.BackgroundColor3 = Color3.fromRGB(18, 18, 22); Main.Active = true; Main.Draggable = true; Main.BorderSizePixel = 0
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

-- Sidebar
local Sidebar = Instance.new("Frame", Main); Sidebar.Size = UDim2.new(0, 180, 1, 0); Sidebar.BackgroundColor3 = Color3.fromRGB(24, 24, 28); Sidebar.BorderSizePixel = 0
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)
local SideFix = Instance.new("Frame", Sidebar); SideFix.Size = UDim2.new(0, 10, 1, 0); SideFix.Position = UDim2.new(1, -10, 0, 0); SideFix.BackgroundColor3 = Color3.fromRGB(24, 24, 28); SideFix.BorderSizePixel = 0

local TitleArea = Instance.new("Frame", Sidebar); TitleArea.Size = UDim2.new(1, 0, 0, 60); TitleArea.BackgroundTransparency = 1
local TitleText = Instance.new("TextLabel", TitleArea); TitleText.Size = UDim2.new(1, -20, 0, 30); TitleText.Position = UDim2.new(0, 20, 0, 10); TitleText.Text = "Zetsu |-| Ultimate"; TitleText.TextColor3 = Color3.fromRGB(255, 255, 255); TitleText.Font = Enum.Font.GothamBold; TitleText.TextSize = 14; TitleText.TextXAlignment = Enum.TextXAlignment.Left; TitleText.BackgroundTransparency = 1
local SubText = Instance.new("TextLabel", TitleArea); SubText.Size = UDim2.new(1, -20, 0, 15); SubText.Position = UDim2.new(0, 20, 0, 32); SubText.Text = "Satoshi Nakamoto"; SubText.TextColor3 = Color3.fromRGB(150, 150, 150); SubText.Font = Enum.Font.Gotham; SubText.TextSize = 11; SubText.TextXAlignment = Enum.TextXAlignment.Left; SubText.BackgroundTransparency = 1

local UserArea = Instance.new("Frame", Sidebar); UserArea.Size = UDim2.new(1, 0, 0, 60); UserArea.Position = UDim2.new(0, 0, 1, -60); UserArea.BackgroundTransparency = 1
local Avatar = Instance.new("ImageLabel", UserArea); Avatar.Size = UDim2.new(0, 30, 0, 30); Avatar.Position = UDim2.new(0, 20, 0, 15); Avatar.Image = "rbxthumb://type=AvatarHeadShot&id="..LocalPlayer.UserId.."&w=420&h=420"; Avatar.BackgroundColor3 = Color3.fromRGB(40,40,45)
Instance.new("UICorner", Avatar).CornerRadius = UDim.new(1, 0)
local UserName = Instance.new("TextLabel", UserArea); UserName.Size = UDim2.new(1, -60, 0, 15); UserName.Position = UDim2.new(0, 60, 0, 15); UserName.Text = LocalPlayer.Name; UserName.TextColor3 = Color3.fromRGB(255, 255, 255); UserName.Font = Enum.Font.GothamBold; UserName.TextSize = 12; UserName.TextXAlignment = Enum.TextXAlignment.Left; UserName.BackgroundTransparency = 1
local UserSub = Instance.new("TextLabel", UserArea); UserSub.Size = UDim2.new(1, -60, 0, 15); UserSub.Position = UDim2.new(0, 60, 0, 30); UserSub.Text = "@"..LocalPlayer.Name; UserSub.TextColor3 = Color3.fromRGB(120, 120, 120); UserSub.Font = Enum.Font.Gotham; UserSub.TextSize = 10; UserSub.TextXAlignment = Enum.TextXAlignment.Left; UserSub.BackgroundTransparency = 1

local TabContainer = Instance.new("Frame", Sidebar); TabContainer.Size = UDim2.new(1, 0, 1, -120); TabContainer.Position = UDim2.new(0, 0, 0, 60); TabContainer.BackgroundTransparency = 1
local TabListLayout = Instance.new("UIListLayout", TabContainer); TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder; TabListLayout.Padding = UDim.new(0, 5); TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Content Area
local ContentArea = Instance.new("Frame", Main); ContentArea.Size = UDim2.new(1, -190, 1, -20); ContentArea.Position = UDim2.new(0, 190, 0, 10); ContentArea.BackgroundTransparency = 1
local ContentTitle = Instance.new("TextLabel", ContentArea); ContentTitle.Size = UDim2.new(1, 0, 0, 30); ContentTitle.Text = "Home"; ContentTitle.TextColor3 = Color3.fromRGB(255, 255, 255); ContentTitle.Font = Enum.Font.GothamBold; ContentTitle.TextSize = 18; ContentTitle.TextXAlignment = Enum.TextXAlignment.Left; ContentTitle.BackgroundTransparency = 1
local ItemsFrame = Instance.new("ScrollingFrame", ContentArea); ItemsFrame.Size = UDim2.new(1, -10, 1, -40); ItemsFrame.Position = UDim2.new(0, 0, 0, 40); ItemsFrame.BackgroundTransparency = 1; ItemsFrame.ScrollBarThickness = 2; ItemsFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
local ItemsLayout = Instance.new("UIListLayout", ItemsFrame); ItemsLayout.SortOrder = Enum.SortOrder.LayoutOrder; ItemsLayout.Padding = UDim.new(0, 8)

-- UI Element Builders
local function AddToggle(name, setting)
    local f = Instance.new("Frame", ItemsFrame); f.Size = UDim2.new(1, 0, 0, 40); f.BackgroundColor3 = Color3.fromRGB(32, 32, 36); Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", f); l.Size = UDim2.new(0.7, 0, 1, 0); l.Position = UDim2.new(0, 15, 0, 0); l.Text = name; l.TextColor3 = Color3.fromRGB(220, 220, 220); l.Font = Enum.Font.GothamSemibold; l.TextSize = 13; l.TextXAlignment = Enum.TextXAlignment.Left; l.BackgroundTransparency = 1
    local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(0, 36, 0, 20); btn.Position = UDim2.new(1, -50, 0.5, -10); btn.Text = ""; btn.BackgroundColor3 = Settings[setting] and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(60, 60, 65); Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    local indicator = Instance.new("Frame", btn); indicator.Size = UDim2.new(0, 16, 0, 16); indicator.Position = Settings[setting] and UDim2.new(1, -18, 0, 2) or UDim2.new(0, 2, 0, 2); indicator.BackgroundColor3 = Color3.fromRGB(255,255,255); Instance.new("UICorner", indicator).CornerRadius = UDim.new(1,0)
    
    btn.MouseButton1Click:Connect(function() 
        Settings[setting] = not Settings[setting]
        btn.BackgroundColor3 = Settings[setting] and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(60, 60, 65)
        indicator.Position = Settings[setting] and UDim2.new(1, -18, 0, 2) or UDim2.new(0, 2, 0, 2)
    end)
end

local function AddInput(name, setting)
    local f = Instance.new("Frame", ItemsFrame); f.Size = UDim2.new(1, 0, 0, 40); f.BackgroundColor3 = Color3.fromRGB(32, 32, 36); Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", f); l.Size = UDim2.new(0.5, 0, 1, 0); l.Position = UDim2.new(0, 15, 0, 0); l.Text = name; l.TextColor3 = Color3.fromRGB(220, 220, 220); l.Font = Enum.Font.GothamSemibold; l.TextSize = 13; l.TextXAlignment = Enum.TextXAlignment.Left; l.BackgroundTransparency = 1
    local b = Instance.new("TextBox", f); b.Size = UDim2.new(0, 100, 0, 24); b.Position = UDim2.new(1, -115, 0.5, -12); b.BackgroundColor3 = Color3.fromRGB(20, 20, 24); b.Text = tostring(Settings[setting]); b.TextColor3 = Color3.fromRGB(255, 255, 255); b.Font = Enum.Font.Gotham; b.TextSize = 12; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.FocusLost:Connect(function() Settings[setting] = tonumber(b.Text) or b.Text end)
end

local function AddKeybind(name, setting)
    local f = Instance.new("Frame", ItemsFrame); f.Size = UDim2.new(1, 0, 0, 40); f.BackgroundColor3 = Color3.fromRGB(32, 32, 36); Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", f); l.Size = UDim2.new(0.5, 0, 1, 0); l.Position = UDim2.new(0, 15, 0, 0); l.Text = name; l.TextColor3 = Color3.fromRGB(220, 220, 220); l.Font = Enum.Font.GothamSemibold; l.TextSize = 13; l.TextXAlignment = Enum.TextXAlignment.Left; l.BackgroundTransparency = 1
    local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(0, 100, 0, 24); btn.Position = UDim2.new(1, -115, 0.5, -12); btn.BackgroundColor3 = Color3.fromRGB(20, 20, 24); btn.Text = (typeof(Settings[setting]) == "EnumItem" and Settings[setting].Name or tostring(Settings[setting])); btn.TextColor3 = Color3.fromRGB(255, 255, 255); btn.Font = Enum.Font.Gotham; btn.TextSize = 12; Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function() btn.Text = "..."; IsBinding = true; local c; c = UserInputService.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Keyboard or i.UserInputType.MouseButton1 or i.UserInputType.MouseButton2 then Settings[setting] = (i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode or i.UserInputType); btn.Text = (typeof(Settings[setting]) == "EnumItem" and Settings[setting].Name or tostring(Settings[setting])); IsBinding = false; c:Disconnect() end end) end)
end

local function AddButton(name, callback)
    local f = Instance.new("Frame", ItemsFrame); f.Size = UDim2.new(1, 0, 0, 40); f.BackgroundColor3 = Color3.fromRGB(32, 32, 36); Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(1, 0, 1, 0); btn.Text = name; btn.TextColor3 = Color3.fromRGB(255, 255, 255); btn.Font = Enum.Font.GothamSemibold; btn.TextSize = 13; btn.BackgroundTransparency = 1
    btn.MouseButton1Click:Connect(callback)
end

local Tabs = {}
local CurrentTabBtn = nil

function LoadTab(name, btnInstance)
    ContentTitle.Text = name
    if CurrentTabBtn then CurrentTabBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 28) end
    if btnInstance then btnInstance.BackgroundColor3 = Color3.fromRGB(45, 45, 55); CurrentTabBtn = btnInstance end
    
    for _, v in pairs(ItemsFrame:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
    
    if name == "Blatant" then
        AddToggle("Enable Aimbot", "Aimbot"); AddToggle("Silent Aim", "SilentAim"); AddToggle("Wall Bang", "WallBang"); AddKeybind("Aim Key", "AimKey"); AddInput("FOV Radius", "FOV"); AddToggle("Wall Check", "WallCheck"); AddInput("Aim Smoothness", "Smoothness"); AddInput("Prediction", "Prediction")
        local f = Instance.new("Frame", ItemsFrame); f.Size = UDim2.new(1, 0, 0, 40); f.BackgroundColor3 = Color3.fromRGB(32, 32, 36); Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
        local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(1, 0, 1, 0); btn.Text = "Target Hitbox: " .. Settings.Hitbox; btn.TextColor3 = Color3.fromRGB(255, 255, 255); btn.BackgroundTransparency = 1; btn.Font = Enum.Font.GothamSemibold; btn.TextSize = 13
        btn.MouseButton1Click:Connect(function() Settings.Hitbox = (Settings.Hitbox == "Head" and "UpperTorso" or "Head"); btn.Text = "Target Hitbox: " .. Settings.Hitbox end)
        AddToggle("Ignore Friends", "FriendsOnly")
    elseif name == "Ability" then
        AddToggle("Kill Aura (Melee ESP)", "KillAura"); AddInput("Kill Aura Range", "KillAuraRange")
        AddToggle("Anti Aim (Spinbot)", "AntiAim"); AddInput("Anti Aim Speed", "AntiAimSpeed")
        AddToggle("Enable Gun Mods", "ModGuns"); AddInput("Fire Rate Modifier", "FireRateVal"); AddInput("Recoil Modifier", "RecoilVal")
        AddToggle("Mega Speed", "MegaSpeed"); AddInput("Speed Power", "SpeedVal"); AddToggle("Infinite Jump", "InfJump")
        AddToggle("Anti Ragdoll", "AntiRagdoll")
    elseif name == "Visuals" then
        AddToggle("Box ESP", "BoxESP"); AddToggle("Name ESP", "NameESP"); AddToggle("Health ESP", "HealthESP"); AddToggle("Skeleton ESP", "SkeletonESP"); AddToggle("Player Item ESP", "PlayerItemESP")
        AddToggle("Charms (Highlight)", "Charms"); AddToggle("Tracers", "Tracers")
    elseif name == "Farm" then
        AddToggle("Auto ATM Hack (Minigame Bypass)", "AutoATM"); AddToggle("Auto Kutu Taşıma", "AutoBox"); AddToggle("Auto Yerleri Moplama", "AutoMop")
        AddInput("Farm Hızı (Saniye)", "FarmSpeed")
    elseif name == "Misc" then
        AddToggle("Auto Finish (Hold X)", "AutoFinish"); 
        AddToggle("Anti Kill (Drop & Anchor)", "AntiKill"); 
        AddInput("Anti Kill Offset (Studs)", "AntiKillOffset");
        AddInput("Underground Offset (Z Key)", "UndergroundOffset")
        AddButton("Save Configuration", function() SaveConfig(); ContentTitle.Text = "Saved!"; task.wait(1); ContentTitle.Text = name end)
    end
    
    ItemsFrame.CanvasSize = UDim2.new(0, 0, 0, ItemsLayout.AbsoluteContentSize.Y + 10)
end

local function SideBtn(icon, name)
    local b = Instance.new("TextButton", TabContainer); b.Size = UDim2.new(0.9, 0, 0, 36); b.BackgroundColor3 = Color3.fromRGB(24, 24, 28); b.Text = "   " .. icon .. "   " .. name; b.TextColor3 = Color3.fromRGB(220, 220, 220); b.Font = Enum.Font.GothamSemibold; b.TextSize = 13; b.TextXAlignment = Enum.TextXAlignment.Left; b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function() LoadTab(name, b) end)
    if not CurrentTabBtn then LoadTab(name, b) end
end

SideBtn("⚔️", "Blatant"); SideBtn("⚡", "Ability"); SideBtn("👁️", "Visuals"); SideBtn("💰", "Farm"); SideBtn("⚙️", "Misc")

-- // ÖZELLİKLERİN ÇALIŞMA DÖNGÜLERİ // --
task.spawn(function()
    while task.wait(Settings.FarmSpeed or 1) do
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then continue end

        -- Auto ATM Hack with Minigame bypass concept (spams prompts rapidly to bypass standard holds/clicks)
        if Settings.AutoATM then
            for _, obj in pairs(workspace:GetDescendants()) do
                if (obj:IsA("Model") or obj:IsA("BasePart")) and (string.find(string.lower(obj.Name), "atm") or string.find(string.lower(obj.Name), "register") or string.find(string.lower(obj.Name), "cash")) then
                    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt then
                        root.CFrame = obj:IsA("Model") and (obj.PrimaryPart and obj.PrimaryPart.CFrame or obj:GetModelCFrame()) or obj.CFrame
                        task.wait(0.1)
                        FireProximityPrompt(prompt)
                        -- Simulate auto minigame success by firing repeatedly
                        task.wait(0.1)
                        FireProximityPrompt(prompt)
                        break
                    end
                end
            end
        end

        if Settings.AutoBox then
            for _, obj in pairs(workspace:GetDescendants()) do
                if string.find(string.lower(obj.Name), "box") or string.find(string.lower(obj.Name), "crate") then
                    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt then
                        root.CFrame = obj:IsA("Model") and (obj.PrimaryPart and obj.PrimaryPart.CFrame or obj:GetModelCFrame()) or obj.CFrame; task.wait(0.2); FireProximityPrompt(prompt); break
                    end
                end
            end
        end

        if Settings.AutoMop then
            for _, obj in pairs(workspace:GetDescendants()) do
                if (string.find(string.lower(obj.Name), "spill") or string.find(string.lower(obj.Name), "dirt") or string.find(string.lower(obj.Name), "mess")) and obj:IsA("BasePart") then
                    root.CFrame = obj.CFrame * CFrame.new(0, 3, 0); task.wait(0.2)
                    local mopTool = LocalPlayer.Backpack:FindFirstChild("Mop"); if mopTool then char.Humanoid:EquipTool(mopTool) end
                    FireProximityPrompt(obj); break
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait() do
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChild("Humanoid")
        if not char or not hum or not root then continue end

        if Settings.AntiRagdoll then
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum.PlatformStand = false
        end

        if Settings.KillAura then
            local tool = char:FindFirstChildOfClass("Tool")
            if tool and tool:FindFirstChild("Handle") then
                for _, v in pairs(Players:GetPlayers()) do
                    if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") and v.Character.Humanoid.Health > 0 and not IsFriend(v) then
                        local dist = (root.Position - v.Character.HumanoidRootPart.Position).Magnitude
                        if dist <= (tonumber(Settings.KillAuraRange) or 15) then
                            firetouchinterest(tool.Handle, v.Character.HumanoidRootPart, 0)
                            task.wait()
                            firetouchinterest(tool.Handle, v.Character.HumanoidRootPart, 1)
                        end
                    end
                end
            end
        end

        if Settings.ModGuns then
            for _, tool in pairs(char:GetChildren()) do
                if tool:IsA("Tool") then
                    for _, v in pairs(tool:GetDescendants()) do
                        if v:IsA("NumberValue") or v:IsA("IntValue") then
                            local n = string.lower(v.Name)
                            if string.find(n, "fire") or string.find(n, "rate") or string.find(n, "cooldown") then
                                v.Value = Settings.FireRateVal
                            elseif string.find(n, "recoil") or string.find(n, "spread") then
                                v.Value = Settings.RecoilVal
                            end
                        end
                    end
                end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if Settings.AntiAim and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(Settings.AntiAimSpeed), 0)
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Space and Settings.InfJump then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then char.HumanoidRootPart.Velocity = Vector3.new(char.HumanoidRootPart.Velocity.X, 50, char.HumanoidRootPart.Velocity.Z) end
    end
end)

-- ANTI KILL SİSTEMİ (Z TUŞU MANTIĞI EKLENDİ)
local isAntiKillActive = false
task.spawn(function()
    while task.wait(0.1) do
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChild("Humanoid")
        
        if Settings.AntiKill and hum and root then
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            if hum.Health < 25 and hum.Health > 0 and not isAntiKillActive then
                isAntiKillActive = true
                root.Velocity = Vector3.new(0, 0, 0) 
                local offsetValue = tonumber(Settings.AntiKillOffset) or 7
                
                -- Yerin altına gir ve sabitlen (Z tuşu mantığı)
                root.CFrame = root.CFrame * CFrame.new(0, -offsetValue, 0) 
                root.Anchored = true
                
                -- Can dolmasını bekle
                repeat task.wait(0.5) until not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Humanoid") or LocalPlayer.Character.Humanoid.Health >= 40 or LocalPlayer.Character.Humanoid.Health <= 0
                
                -- Can dolduysa yukarı çık ve kilidi aç
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, offsetValue, 0)
                    LocalPlayer.Character.HumanoidRootPart.Anchored = false
                end
                isAntiKillActive = false
            end
        end
    end
end)

task.spawn(function()
    local xIsHeld = false
    while task.wait(0.1) do
        if Settings.AutoFinish then
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.X, false, game)
            xIsHeld = true
        elseif xIsHeld then
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.X, false, game)
            xIsHeld = false
        end
    end
end)

local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2; FOVCircle.Visible = false

RunService.RenderStepped:Connect(function()
    FOVCircle.Color = Color3.fromRGB(Settings.FOVR, Settings.FOVG, Settings.FOVB)
    FOVCircle.Visible = (Settings.Aimbot or Settings.SilentAim); FOVCircle.Radius = Settings.FOV; FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local isPressed = false
    if typeof(Settings.AimKey) == "EnumItem" then
        isPressed = (Settings.AimKey.Name:find("MouseButton") and UserInputService:IsMouseButtonPressed(Settings.AimKey)) or UserInputService:IsKeyDown(Settings.AimKey)
    end

    local targetPart, dist = nil, Settings.FOV
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and not IsFriend(v) and v.Character and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 and not v.Character:FindFirstChildOfClass("ForceField") then
            local part = v.Character:FindFirstChild(Settings.Hitbox)
            if part then
                local pos, vis = Camera:WorldToViewportPoint(part.Position)
                if vis or Settings.WallBang then 
                    local mag = (Vector2.new(pos.X, pos.Y) - FOVCircle.Position).Magnitude
                    if mag < dist and IsVisible(part) then 
                        targetPart = part
                        dist = mag 
                    end
                end
            end
        end
    end

    if Settings.SilentAim and targetPart then _G.SilentAimTarget = targetPart else _G.SilentAimTarget = nil end

    if Settings.Aimbot and isPressed and not IsBinding and targetPart then
        local targetVelocity = targetPart.Parent.HumanoidRootPart.Velocity
        local predPos = targetPart.Position + (targetVelocity * Settings.Prediction)
        local targetCFrame = CFrame.new(Camera.CFrame.Position, predPos)
        local smoothFactor = math.clamp(Settings.Smoothness, 0.01, 1)
        Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, smoothFactor)
    end

    if Settings.MegaSpeed and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum and hum.MoveDirection.Magnitude > 0 then LocalPlayer.Character.HumanoidRootPart.CFrame += (hum.MoveDirection * (Settings.SpeedVal / 100)) end
    end
end)

UserInputService.InputBegan:Connect(function(i, g) if not g and i.KeyCode == Enum.KeyCode.Insert then Main.Visible = not Main.Visible end end)
