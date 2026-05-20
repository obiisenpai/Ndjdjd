-- Switch Hub | Pro by Obiito
-- UI Script for Roblox

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- =============================================
-- GLOBAL STATE
-- =============================================
_G.AutoAttack = false
_G.SaveSettings = true
_G.LoadingFastServer = true
_G.HubOpen = true
_G.AttackModsOpen = false

-- =============================================
-- FAST ATTACK BACKEND (from Attack module)
-- =============================================
local v1 = next
local v2 = {
    ReplicatedStorage:FindFirstChild("Util"),
    ReplicatedStorage:FindFirstChild("Common"),
    ReplicatedStorage:FindFirstChild("Remotes"),
    ReplicatedStorage:FindFirstChild("Assets"),
    ReplicatedStorage:FindFirstChild("FX"),
}
local v3 = nil
local u4 = nil
local u5 = nil

for _, folder in ipairs(v2) do
    if folder then
        local function processChild(child)
            if child:IsA("RemoteEvent") and child:GetAttribute("Id") then
                u5 = child:GetAttribute("Id")
                u4 = child
            end
        end
        for _, child in ipairs(folder:GetChildren()) do
            processChild(child)
        end
        folder.ChildAdded:Connect(processChild)
    end
end

task.spawn(function()
    while task.wait(0.0001) do
        if _G.AutoAttack then
            local _Character = LocalPlayer.Character
            local v13 = _Character and _Character:FindFirstChild("HumanoidRootPart")
            if not v13 then continue end

            local u17 = {}
            for _, container in ipairs({workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("Characters")}) do
                if container then
                    for _, v22 in ipairs(container:GetChildren()) do
                        local _HumanoidRootPart = v22:FindFirstChild("HumanoidRootPart")
                        local _Humanoid = v22:FindFirstChild("Humanoid")
                        if v22 ~= _Character and _HumanoidRootPart and _Humanoid
                            and _Humanoid.Health > 0
                            and (_HumanoidRootPart.Position - v13.Position).Magnitude <= 60 then
                            for _, v28 in ipairs(v22:GetChildren()) do
                                if v28:IsA("BasePart") and (_HumanoidRootPart.Position - v13.Position).Magnitude <= 60 then
                                    u17[#u17 + 1] = {v22, v28}
                                end
                            end
                        end
                    end
                end
            end

            local _Tool = _Character:FindFirstChildOfClass("Tool")
            if #u17 > 0 and _Tool and (_Tool:GetAttribute("WeaponType") == "Melee" or _Tool:GetAttribute("WeaponType") == "Sword") then
                pcall(function()
                    if ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net") then
                        require(ReplicatedStorage.Modules.Net):RemoteEvent("RegisterHit", true)
                        ReplicatedStorage.Modules.Net["RE/RegisterAttack"]:FireServer()
                        local _Head = u17[1][1]:FindFirstChild("Head")
                        if _Head then
                            ReplicatedStorage.Modules.Net["RE/RegisterHit"]:FireServer(
                                _Head, u17, {},
                                tostring(LocalPlayer.UserId):sub(2, 4) .. tostring(coroutine.running()):sub(11, 15)
                            )
                            if u4 then
                                cloneref(u4):FireServer(
                                    string.gsub("RE/RegisterHit", ".", function(p31)
                                        return string.char(bit32.bxor(string.byte(p31), math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1))
                                    end),
                                    bit32.bxor(u5 + 909090, ReplicatedStorage.Modules.Net.seed:InvokeServer() * 2),
                                    _Head, u17
                                )
                            end
                        end
                    end
                end)
            end
        end
    end
end)

-- =============================================
-- FAST SERVER LOADER
-- =============================================
local function applyFastServer()
    if not _G.LoadingFastServer then return end
    pcall(function()
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                v.Enabled = false
            end
        end
    end)
end

-- =============================================
-- SAVE SETTINGS
-- =============================================
local SETTINGS_KEY = "SwitchHub_Settings"

local function saveSettings()
    if not _G.SaveSettings then return end
    pcall(function()
        local data = {
            AutoAttack = _G.AutoAttack,
            SaveSettings = _G.SaveSettings,
            LoadingFastServer = _G.LoadingFastServer,
        }
        -- Use writefile if available (exploit environment)
        if writefile then
            writefile(SETTINGS_KEY .. ".json", game:GetService("HttpService"):JSONEncode(data))
        end
    end)
end

local function loadSettings()
    pcall(function()
        if isfile and isfile(SETTINGS_KEY .. ".json") then
            local data = game:GetService("HttpService"):JSONDecode(readfile(SETTINGS_KEY .. ".json"))
            _G.AutoAttack = data.AutoAttack or false
            _G.SaveSettings = data.SaveSettings ~= nil and data.SaveSettings or true
            _G.LoadingFastServer = data.LoadingFastServer ~= nil and data.LoadingFastServer or true
        end
    end)
end

loadSettings()

-- =============================================
-- GUI CREATION
-- =============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SwitchHubGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = PlayerGui

-- =============================================
-- PART 1: INTRO SCREEN
-- =============================================
local IntroFrame = Instance.new("Frame")
IntroFrame.Name = "IntroFrame"
IntroFrame.Size = UDim2.new(1, 0, 1, 0)
IntroFrame.Position = UDim2.new(0, 0, 0, 0)
IntroFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
IntroFrame.BackgroundTransparency = 1
IntroFrame.ZIndex = 100
IntroFrame.Parent = ScreenGui

-- Vignette white glow overlay (4 corners)
local function createVignetteCorner(parent, anchorPoint, position)
    local glow = Instance.new("ImageLabel")
    glow.Name = "CornerGlow"
    glow.Size = UDim2.new(0.7, 0, 0.7, 0)
    glow.Position = position
    glow.AnchorPoint = anchorPoint
    glow.BackgroundTransparency = 1
    glow.Image = "rbxassetid://6015897843" -- radial gradient
    glow.ImageColor3 = Color3.fromRGB(255, 255, 255)
    glow.ImageTransparency = 0.3
    glow.ScaleType = Enum.ScaleType.Stretch
    glow.ZIndex = 101
    glow.Parent = parent
    return glow
end

createVignetteCorner(IntroFrame, Vector2.new(0, 0), UDim2.new(0, 0, 0, 0))
createVignetteCorner(IntroFrame, Vector2.new(1, 0), UDim2.new(1, 0, 0, 0))
createVignetteCorner(IntroFrame, Vector2.new(0, 1), UDim2.new(0, 0, 1, 0))
createVignetteCorner(IntroFrame, Vector2.new(1, 1), UDim2.new(1, 0, 1, 0))

-- Center blur overlay
local CenterOverlay = Instance.new("Frame")
CenterOverlay.Name = "CenterOverlay"
CenterOverlay.Size = UDim2.new(1, 0, 1, 0)
CenterOverlay.Position = UDim2.new(0, 0, 0, 0)
CenterOverlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CenterOverlay.BackgroundTransparency = 0.75
CenterOverlay.ZIndex = 101
CenterOverlay.Parent = IntroFrame

-- Main title: "Switch Hub"
local IntroTitle = Instance.new("TextLabel")
IntroTitle.Name = "IntroTitle"
IntroTitle.Size = UDim2.new(0, 500, 0, 100)
IntroTitle.Position = UDim2.new(0.5, 0, 0.5, -30)
IntroTitle.AnchorPoint = Vector2.new(0.5, 0.5)
IntroTitle.BackgroundTransparency = 1
IntroTitle.Text = "Switch Hub"
IntroTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
IntroTitle.TextSize = 72
IntroTitle.Font = Enum.Font.Antique
IntroTitle.TextStrokeTransparency = 0.5
IntroTitle.TextStrokeColor3 = Color3.fromRGB(200, 200, 200)
IntroTitle.ZIndex = 102
IntroTitle.TextTransparency = 1
IntroTitle.Parent = IntroFrame

-- Sub-text: "@furina"
local IntroSubText = Instance.new("TextLabel")
IntroSubText.Name = "IntroSubText"
IntroSubText.Size = UDim2.new(0, 200, 0, 30)
IntroSubText.Position = UDim2.new(0.5, 80, 0.5, 40)
IntroSubText.AnchorPoint = Vector2.new(0.5, 0.5)
IntroSubText.BackgroundTransparency = 1
IntroSubText.Text = "@furina"
IntroSubText.TextColor3 = Color3.fromRGB(255, 255, 255)
IntroSubText.TextSize = 18
IntroSubText.Font = Enum.Font.Antique
IntroSubText.ZIndex = 102
IntroSubText.TextTransparency = 1
IntroSubText.Parent = IntroFrame

-- Intro Animation
local function playIntro(callback)
    IntroFrame.Visible = true
    local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    -- Fade in
    TweenService:Create(IntroTitle, tweenInfo, {TextTransparency = 0}):Play()
    TweenService:Create(IntroSubText, tweenInfo, {TextTransparency = 0}):Play()
    TweenService:Create(CenterOverlay, tweenInfo, {BackgroundTransparency = 0.75}):Play()

    task.wait(2)

    -- Fade out
    local fadeOut = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    TweenService:Create(IntroTitle, fadeOut, {TextTransparency = 1}):Play()
    TweenService:Create(IntroSubText, fadeOut, {TextTransparency = 1}):Play()
    TweenService:Create(CenterOverlay, fadeOut, {BackgroundTransparency = 1}):Play()

    task.wait(0.6)
    IntroFrame.Visible = false
    if callback then callback() end
end

-- =============================================
-- PART 2 & 3: MAIN UI
-- =============================================
local MainContainer = Instance.new("Frame")
MainContainer.Name = "MainContainer"
MainContainer.Size = UDim2.new(1, 0, 1, 0)
MainContainer.Position = UDim2.new(0, 0, 0, 0)
MainContainer.BackgroundTransparency = 1
MainContainer.Visible = false
MainContainer.Parent = ScreenGui

-- TOP TOGGLE BUTTON (Capsule)
local TopToggle = Instance.new("Frame")
TopToggle.Name = "TopToggle"
TopToggle.Size = UDim2.new(0, 120, 0, 34)
TopToggle.Position = UDim2.new(0.5, -60, 0, 8)
TopToggle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
TopToggle.BackgroundTransparency = 0.4
TopToggle.ZIndex = 10
TopToggle.Parent = MainContainer

local TopToggleCorner = Instance.new("UICorner")
TopToggleCorner.CornerRadius = UDim.new(1, 0)
TopToggleCorner.Parent = TopToggle

local TopToggleStroke = Instance.new("UIStroke")
TopToggleStroke.Color = Color3.fromRGB(255, 255, 255)
TopToggleStroke.Thickness = 1.2
TopToggleStroke.Parent = TopToggle

local TopToggleGear = Instance.new("TextLabel")
TopToggleGear.Size = UDim2.new(0, 28, 1, 0)
TopToggleGear.Position = UDim2.new(0, 8, 0, 0)
TopToggleGear.BackgroundTransparency = 1
TopToggleGear.Text = "⚙"
TopToggleGear.TextColor3 = Color3.fromRGB(255, 255, 255)
TopToggleGear.TextSize = 16
TopToggleGear.Font = Enum.Font.GothamBold
TopToggleGear.ZIndex = 11
TopToggleGear.Parent = TopToggle

local TopToggleLabel = Instance.new("TextLabel")
TopToggleLabel.Name = "OnOffLabel"
TopToggleLabel.Size = UDim2.new(1, -44, 1, 0)
TopToggleLabel.Position = UDim2.new(0, 36, 0, 0)
TopToggleLabel.BackgroundTransparency = 1
TopToggleLabel.Text = "On"
TopToggleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TopToggleLabel.TextSize = 14
TopToggleLabel.Font = Enum.Font.GothamSemibold
TopToggleLabel.TextXAlignment = Enum.TextXAlignment.Left
TopToggleLabel.ZIndex = 11
TopToggleLabel.Parent = TopToggle

local TopToggleButton = Instance.new("TextButton")
TopToggleButton.Size = UDim2.new(1, 0, 1, 0)
TopToggleButton.BackgroundTransparency = 1
TopToggleButton.Text = ""
TopToggleButton.ZIndex = 12
TopToggleButton.Parent = TopToggle

-- MAIN FRAME
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 480, 0, 220)
MainFrame.Position = UDim2.new(0.5, -240, 0.5, -110)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
MainFrame.BackgroundTransparency = 0.35
MainFrame.ZIndex = 5
MainFrame.Parent = MainContainer

local MainFrameCorner = Instance.new("UICorner")
MainFrameCorner.CornerRadius = UDim.new(0, 12)
MainFrameCorner.Parent = MainFrame

local MainFrameStroke = Instance.new("UIStroke")
MainFrameStroke.Color = Color3.fromRGB(80, 80, 100)
MainFrameStroke.Thickness = 1
MainFrameStroke.Parent = MainFrame

-- Background decorative stripes
local function createStripe(parent, pos, rot, transparency)
    local stripe = Instance.new("Frame")
    stripe.Size = UDim2.new(0, 3, 2, 0)
    stripe.Position = pos
    stripe.Rotation = rot
    stripe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    stripe.BackgroundTransparency = transparency or 0.88
    stripe.BorderSizePixel = 0
    stripe.ZIndex = 6
    stripe.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = stripe
    return stripe
end

createStripe(MainFrame, UDim2.new(0, 60, -0.5, 0), -30, 0.88)
createStripe(MainFrame, UDim2.new(0, 100, -0.5, 0), -30, 0.90)
createStripe(MainFrame, UDim2.new(0, 140, -0.5, 0), -30, 0.92)
createStripe(MainFrame, UDim2.new(0, 300, -0.5, 0), -30, 0.90)
createStripe(MainFrame, UDim2.new(0, 340, -0.5, 0), -30, 0.88)
createStripe(MainFrame, UDim2.new(0, 380, -0.5, 0), -30, 0.92)

-- 4-pointed star logo (bottom right)
local StarLogo = Instance.new("TextLabel")
StarLogo.Size = UDim2.new(0, 60, 0, 60)
StarLogo.Position = UDim2.new(1, -10, 1, -5)
StarLogo.AnchorPoint = Vector2.new(1, 1)
StarLogo.BackgroundTransparency = 1
StarLogo.Text = "✦"
StarLogo.TextColor3 = Color3.fromRGB(255, 255, 255)
StarLogo.TextTransparency = 0.6
StarLogo.TextSize = 42
StarLogo.Font = Enum.Font.GothamBold
StarLogo.ZIndex = 7
StarLogo.Parent = MainFrame

-- Header title
local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Size = UDim2.new(1, -20, 0, 28)
HeaderTitle.Position = UDim2.new(0, 14, 0, 8)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "Switch Hub  |  Pro by Obiito"
HeaderTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
HeaderTitle.TextSize = 13
HeaderTitle.Font = Enum.Font.GothamSemibold
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.ZIndex = 8
HeaderTitle.Parent = MainFrame

-- SIDEBAR
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 110, 1, -44)
Sidebar.Position = UDim2.new(0, 8, 0, 36)
Sidebar.BackgroundTransparency = 1
Sidebar.ZIndex = 8
Sidebar.Parent = MainFrame

-- Custom Tab button
local CustomTab = Instance.new("Frame")
CustomTab.Size = UDim2.new(1, 0, 0, 34)
CustomTab.Position = UDim2.new(0, 0, 0, 0)
CustomTab.BackgroundColor3 = Color3.fromRGB(90, 90, 110)
CustomTab.BackgroundTransparency = 0.5
CustomTab.ZIndex = 9
CustomTab.Parent = Sidebar

local CustomTabCorner = Instance.new("UICorner")
CustomTabCorner.CornerRadius = UDim.new(0, 7)
CustomTabCorner.Parent = CustomTab

local CustomTabIcon = Instance.new("TextLabel")
CustomTabIcon.Size = UDim2.new(0, 22, 1, 0)
CustomTabIcon.Position = UDim2.new(0, 6, 0, 0)
CustomTabIcon.BackgroundTransparency = 1
CustomTabIcon.Text = "🔗"
CustomTabIcon.TextSize = 13
CustomTabIcon.Font = Enum.Font.GothamBold
CustomTabIcon.ZIndex = 10
CustomTabIcon.Parent = CustomTab

local CustomTabLabel = Instance.new("TextLabel")
CustomTabLabel.Size = UDim2.new(1, -30, 1, 0)
CustomTabLabel.Position = UDim2.new(0, 28, 0, 0)
CustomTabLabel.BackgroundTransparency = 1
CustomTabLabel.Text = "Custom  |"
CustomTabLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
CustomTabLabel.TextSize = 13
CustomTabLabel.Font = Enum.Font.GothamSemibold
CustomTabLabel.TextXAlignment = Enum.TextXAlignment.Left
CustomTabLabel.ZIndex = 10
CustomTabLabel.Parent = CustomTab

-- CONTENT AREA
local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -130, 1, -44)
ContentArea.Position = UDim2.new(0, 124, 0, 36)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 8
ContentArea.Parent = MainFrame

-- ===== STATS ROW (FPS + Ping) =====
local StatsRow = Instance.new("Frame")
StatsRow.Size = UDim2.new(1, 0, 0, 68)
StatsRow.Position = UDim2.new(0, 0, 0, 0)
StatsRow.BackgroundTransparency = 1
StatsRow.ZIndex = 9
StatsRow.Parent = ContentArea

-- FPS Block
local FpsBlock = Instance.new("Frame")
FpsBlock.Size = UDim2.new(0.62, -4, 1, 0)
FpsBlock.Position = UDim2.new(0, 0, 0, 0)
FpsBlock.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
FpsBlock.BackgroundTransparency = 0.3
FpsBlock.ZIndex = 9
FpsBlock.Parent = StatsRow

local FpsBlockCorner = Instance.new("UICorner")
FpsBlockCorner.CornerRadius = UDim.new(0, 8)
FpsBlockCorner.Parent = FpsBlock

local FpsIcon = Instance.new("TextLabel")
FpsIcon.Size = UDim2.new(0, 36, 1, 0)
FpsIcon.Position = UDim2.new(0, 6, 0, 0)
FpsIcon.BackgroundTransparency = 1
FpsIcon.Text = "🔗"
FpsIcon.TextSize = 22
FpsIcon.Font = Enum.Font.GothamBold
FpsIcon.ZIndex = 10
FpsIcon.Parent = FpsBlock

local FpsLabelSmall = Instance.new("TextLabel")
FpsLabelSmall.Size = UDim2.new(1, -46, 0, 18)
FpsLabelSmall.Position = UDim2.new(0, 44, 0, 8)
FpsLabelSmall.BackgroundTransparency = 1
FpsLabelSmall.Text = "Fps..."
FpsLabelSmall.TextColor3 = Color3.fromRGB(200, 200, 200)
FpsLabelSmall.TextSize = 11
FpsLabelSmall.Font = Enum.Font.Gotham
FpsLabelSmall.TextXAlignment = Enum.TextXAlignment.Left
FpsLabelSmall.ZIndex = 10
FpsLabelSmall.Parent = FpsBlock

local FpsNumber = Instance.new("TextLabel")
FpsNumber.Name = "FpsNumber"
FpsNumber.Size = UDim2.new(1, -46, 0, 38)
FpsNumber.Position = UDim2.new(0, 44, 0, 22)
FpsNumber.BackgroundTransparency = 1
FpsNumber.Text = "00"
FpsNumber.TextColor3 = Color3.fromRGB(255, 255, 255)
FpsNumber.TextSize = 34
FpsNumber.Font = Enum.Font.GothamBold
FpsNumber.TextXAlignment = Enum.TextXAlignment.Left
FpsNumber.ZIndex = 10
FpsNumber.Parent = FpsBlock

-- Ping Block
local PingBlock = Instance.new("Frame")
PingBlock.Size = UDim2.new(0.38, -4, 1, 0)
PingBlock.Position = UDim2.new(0.62, 4, 0, 0)
PingBlock.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
PingBlock.BackgroundTransparency = 0.3
PingBlock.ZIndex = 9
PingBlock.Parent = StatsRow

local PingBlockCorner = Instance.new("UICorner")
PingBlockCorner.CornerRadius = UDim.new(0, 8)
PingBlockCorner.Parent = PingBlock

local PingIcon = Instance.new("TextLabel")
PingIcon.Size = UDim2.new(1, 0, 0, 36)
PingIcon.Position = UDim2.new(0, 0, 0, 4)
PingIcon.BackgroundTransparency = 1
PingIcon.Text = "⚙🔧"
PingIcon.TextSize = 18
PingIcon.Font = Enum.Font.GothamBold
PingIcon.ZIndex = 10
PingIcon.Parent = PingBlock

local PingLabelSmall = Instance.new("TextLabel")
PingLabelSmall.Size = UDim2.new(1, -8, 0, 14)
PingLabelSmall.Position = UDim2.new(0, 4, 1, -28)
PingLabelSmall.BackgroundTransparency = 1
PingLabelSmall.Text = "Ping..."
PingLabelSmall.TextColor3 = Color3.fromRGB(200, 200, 200)
PingLabelSmall.TextSize = 10
PingLabelSmall.Font = Enum.Font.Gotham
PingLabelSmall.TextXAlignment = Enum.TextXAlignment.Center
PingLabelSmall.ZIndex = 10
PingLabelSmall.Parent = PingBlock

local PingNumber = Instance.new("TextLabel")
PingNumber.Name = "PingNumber"
PingNumber.Size = UDim2.new(1, -8, 0, 16)
PingNumber.Position = UDim2.new(0, 4, 1, -14)
PingNumber.BackgroundTransparency = 1
PingNumber.Text = "0000"
PingNumber.TextColor3 = Color3.fromRGB(255, 255, 255)
PingNumber.TextSize = 14
PingNumber.Font = Enum.Font.GothamBold
PingNumber.TextXAlignment = Enum.TextXAlignment.Center
PingNumber.ZIndex = 10
PingNumber.Parent = PingBlock

-- ===== TOGGLE LIST =====
local ToggleList = Instance.new("Frame")
ToggleList.Size = UDim2.new(1, 0, 1, -76)
ToggleList.Position = UDim2.new(0, 0, 0, 74)
ToggleList.BackgroundTransparency = 1
ToggleList.ZIndex = 9
ToggleList.Parent = ContentArea

local ToggleListLayout = Instance.new("UIListLayout")
ToggleListLayout.FillDirection = Enum.FillDirection.Vertical
ToggleListLayout.Padding = UDim.new(0, 5)
ToggleListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ToggleListLayout.Parent = ToggleList

-- Toggle Switch Factory
local function createToggleSwitch(parent, labelText, defaultOn, layoutOrder, hasSettingsBtn)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 28)
    row.BackgroundTransparency = 1
    row.ZIndex = 10
    row.LayoutOrder = layoutOrder
    row.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -90, 1, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 13
    label.Font = Enum.Font.GothamSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 10
    label.Parent = row

    -- Toggle pill background
    local toggleBg = Instance.new("Frame")
    toggleBg.Size = UDim2.new(0, 40, 0, 20)
    toggleBg.Position = UDim2.new(1, hasSettingsBtn and -68 or -44, 0.5, -10)
    toggleBg.BackgroundColor3 = defaultOn and Color3.fromRGB(80, 200, 80) or Color3.fromRGB(130, 130, 140)
    toggleBg.ZIndex = 10
    toggleBg.Parent = row

    local toggleBgCorner = Instance.new("UICorner")
    toggleBgCorner.CornerRadius = UDim.new(1, 0)
    toggleBgCorner.Parent = toggleBg

    local toggleDot = Instance.new("Frame")
    toggleDot.Size = UDim2.new(0, 16, 0, 16)
    toggleDot.Position = defaultOn and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    toggleDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    toggleDot.ZIndex = 11
    toggleDot.Parent = toggleBg

    local toggleDotCorner = Instance.new("UICorner")
    toggleDotCorner.CornerRadius = UDim.new(1, 0)
    toggleDotCorner.Parent = toggleDot

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(1, 0, 1, 0)
    toggleBtn.BackgroundTransparency = 1
    toggleBtn.Text = ""
    toggleBtn.ZIndex = 12
    toggleBtn.Parent = toggleBg

    -- Settings "..." button
    local settingsBtn = nil
    if hasSettingsBtn then
        settingsBtn = Instance.new("TextButton")
        settingsBtn.Size = UDim2.new(0, 22, 0, 22)
        settingsBtn.Position = UDim2.new(1, -22, 0.5, -11)
        settingsBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
        settingsBtn.BackgroundTransparency = 0.3
        settingsBtn.Text = "···"
        settingsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        settingsBtn.TextSize = 11
        settingsBtn.Font = Enum.Font.GothamBold
        settingsBtn.ZIndex = 12
        settingsBtn.Parent = row

        local sBtnCorner = Instance.new("UICorner")
        sBtnCorner.CornerRadius = UDim.new(0, 5)
        sBtnCorner.Parent = settingsBtn
    end

    local isOn = defaultOn

    local function updateVisual()
        TweenService:Create(toggleBg, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
            BackgroundColor3 = isOn and Color3.fromRGB(80, 200, 80) or Color3.fromRGB(130, 130, 140)
        }):Play()
        TweenService:Create(toggleDot, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
            Position = isOn and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        }):Play()
    end

    return {
        row = row,
        toggleBtn = toggleBtn,
        settingsBtn = settingsBtn,
        updateVisual = updateVisual,
        isOn = function() return isOn end,
        setOn = function(val)
            isOn = val
            updateVisual()
        end,
        toggle = function()
            isOn = not isOn
            updateVisual()
            return isOn
        end
    }
end

-- Toggle 1: Attack mods
local attackToggle = createToggleSwitch(ToggleList, "Attack mods", _G.AutoAttack, 1, true)
attackToggle.toggleBtn.MouseButton1Click:Connect(function()
    _G.AutoAttack = attackToggle.toggle()
    saveSettings()
end)

-- Toggle 2: Save settings
local saveToggle = createToggleSwitch(ToggleList, "Save settings", _G.SaveSettings, 2, false)
saveToggle.toggleBtn.MouseButton1Click:Connect(function()
    _G.SaveSettings = saveToggle.toggle()
    saveSettings()
end)

-- Toggle 3: Loading fast server
local fastServerToggle = createToggleSwitch(ToggleList, "Loading fast server", _G.LoadingFastServer, 3, false)
fastServerToggle.toggleBtn.MouseButton1Click:Connect(function()
    _G.LoadingFastServer = fastServerToggle.toggle()
    if _G.LoadingFastServer then
        applyFastServer()
    end
    saveSettings()
end)

-- Attack mods settings button (··· popup)
local AttackSettingsPopup = Instance.new("Frame")
AttackSettingsPopup.Name = "AttackSettingsPopup"
AttackSettingsPopup.Size = UDim2.new(0, 180, 0, 70)
AttackSettingsPopup.Position = UDim2.new(1, -185, 0, 30)
AttackSettingsPopup.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
AttackSettingsPopup.BackgroundTransparency = 0.15
AttackSettingsPopup.ZIndex = 20
AttackSettingsPopup.Visible = false
AttackSettingsPopup.Parent = MainFrame

local AttackSettingsCorner = Instance.new("UICorner")
AttackSettingsCorner.CornerRadius = UDim.new(0, 8)
AttackSettingsCorner.Parent = AttackSettingsPopup

local AttackSettingsStroke = Instance.new("UIStroke")
AttackSettingsStroke.Color = Color3.fromRGB(80, 80, 100)
AttackSettingsStroke.Thickness = 1
AttackSettingsStroke.Parent = AttackSettingsPopup

local AttackPopupTitle = Instance.new("TextLabel")
AttackPopupTitle.Size = UDim2.new(1, -10, 0, 24)
AttackPopupTitle.Position = UDim2.new(0, 8, 0, 4)
AttackPopupTitle.BackgroundTransparency = 1
AttackPopupTitle.Text = "Attack Mods Settings"
AttackPopupTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
AttackPopupTitle.TextSize = 12
AttackPopupTitle.Font = Enum.Font.GothamSemibold
AttackPopupTitle.TextXAlignment = Enum.TextXAlignment.Left
AttackPopupTitle.ZIndex = 21
AttackPopupTitle.Parent = AttackSettingsPopup

local FastAttackRow = createToggleSwitch(AttackSettingsPopup, "Fast Attack", _G.AutoAttack, 1, false)
FastAttackRow.row.Size = UDim2.new(1, -16, 0, 28)
FastAttackRow.row.Position = UDim2.new(0, 8, 0, 32)
FastAttackRow.toggleBtn.MouseButton1Click:Connect(function()
    _G.AutoAttack = FastAttackRow.toggle()
    attackToggle.setOn(_G.AutoAttack)
    saveSettings()
end)

if attackToggle.settingsBtn then
    attackToggle.settingsBtn.MouseButton1Click:Connect(function()
        AttackSettingsPopup.Visible = not AttackSettingsPopup.Visible
    end)
end

-- =============================================
-- DRAGGABLE MAIN FRAME
-- =============================================
local dragging = false
local dragStart = nil
local startPos = nil

MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
    end
end)

MainFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- Top toggle: show/hide main frame
TopToggleButton.MouseButton1Click:Connect(function()
    _G.HubOpen = not _G.HubOpen
    MainFrame.Visible = _G.HubOpen
    TopToggleLabel.Text = _G.HubOpen and "On" or "Off"
    if _G.HubOpen then
        TopToggleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    else
        TopToggleLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    end
end)

-- =============================================
-- FPS & PING UPDATE LOOP
-- =============================================
local fpsHistory = {}
local lastTime = tick()

RunService.RenderStepped:Connect(function()
    local now = tick()
    local dt = now - lastTime
    lastTime = now
    local fps = math.floor(1 / dt)
    table.insert(fpsHistory, fps)
    if #fpsHistory > 10 then table.remove(fpsHistory, 1) end
    local avgFps = 0
    for _, v in ipairs(fpsHistory) do avgFps = avgFps + v end
    avgFps = math.floor(avgFps / #fpsHistory)
    FpsNumber.Text = tostring(avgFps)
end)

task.spawn(function()
    while task.wait(1) do
        local ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        PingNumber.Text = tostring(ping)
    end
end)

-- =============================================
-- FAST SERVER: apply on start if enabled
-- =============================================
if _G.LoadingFastServer then
    applyFastServer()
end

-- =============================================
-- LAUNCH SEQUENCE
-- =============================================
task.spawn(function()
    playIntro(function()
        MainContainer.Visible = true
        local appear = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        MainFrame.BackgroundTransparency = 1
        TweenService:Create(MainFrame, appear, {BackgroundTransparency = 0.35}):Play()
    end)
end)
