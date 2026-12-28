-- STEAL AND RUN ULTIMATE SCRIPT
-- Optimized for Wave Executor | Minimal FPS Penalty
-- Use the Raw URL from your GitHub repo as the URL variable below

local URL = "YOUR_SCRIPT_URL_HERE" -- REPLACE THIS WITH YOUR RAW URL FROM GITHUB
loadstring(game:HttpGet(URL))()

-- ==========================================
-- CONFIGURATION
-- ==========================================
local CONFIG = {
    AimbotEnabled = true,
    AimbotSpeed = 100, -- 0 to 100
    AimbotDistance = 20, -- Max Range
    AimbotFOV = 180, -- Field of View
    ESPEnabled = true,
    ESPColor = Color3.fromRGB(0, 255, 0),
    ESPSize = 10,
    LootGrabEnabled = true,
    PreviewEnabled = true,
    AutoSwitch = false, -- Switch to 1st person when aiming
    IgnoreTeammates = false, -- Ignore allies
    HeadOnly = false, -- Aim at head or body
}

-- ==========================================
-- VARIABLES & HELPERS
-- ==========================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local InputService = game:GetService("InputService")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:FindFirstChild("Humanoid")
local HumanoidRootPart = Humanoid:FindFirstChild("HumanoidRootPart")
local CharacterTouch = Humanoid:FindFirstChild("Touch")
local Camera = LocalPlayer.Character:FindFirstChild("Head":FindFirstChild("Camera")) or LocalPlayer.Character.Head

-- UI Components
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local ScrollFrame = Instance.new("ScrollingFrame")
local ScrollBar = Instance.new("ScrollBar")
local AimToggle = Instance.new("ToggleButton")
local ESPToggle = Instance.new("ToggleButton")
local LootToggle = Instance.new("ToggleButton")
local PreviewToggle = Instance.new("ToggleButton")
local CloseButton = Instance.new("TextButton")

-- UI Setup
ScreenGui.Name = "ScriptGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("StarterGui")

MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 300, 1, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -150, 0, 0)
MainFrame.Parent = ScreenGui

ScrollFrame.Name = "ScrollFrame"
ScrollFrame.Size = UDim2.new(1, -20, 1, 0)
ScrollFrame.Position = UDim2.new(0.5, -150, 0, 0)
ScrollFrame.ScrollBarThickness = 2
ScrollFrame.ScrollBarColor = Color3.fromRGB(150, 150, 150)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.Parent = MainFrame

ScrollBar.Name = "ScrollBar"
ScrollBar.Parent = ScrollFrame

AimToggle.Name = "AimToggle"
AimToggle.Text = "Aimbot"
AimToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
AimToggle.Size = UDim2.new(0, 150, 0, 25)
AimToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
AimToggle.Parent = ScrollFrame

ESPToggle.Name = "ESPToggle"
ESPToggle.Text = "ESP"
ESPToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
ESPToggle.Size = UDim2.new(0, 150, 0, 25)
ESPToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
ESPToggle.Parent = ScrollFrame

LootToggle.Name = "LootToggle"
LootToggle.Text = "Loot Grab"
LootToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
LootToggle.Size = UDim2.new(0, 150, 0, 25)
LootToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
LootToggle.Parent = ScrollFrame

PreviewToggle.Name = "PreviewToggle"
PreviewToggle.Text = "Preview"
PreviewToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
PreviewToggle.Size = UDim2.new(0, 150, 0, 25)
PreviewToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
PreviewToggle.Parent = ScrollFrame

CloseButton.Name = "CloseButton"
CloseButton.Text = "X"
CloseButton.Size = UDim2.new(0, 40, 0, 30)
CloseButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
CloseButton.Position = UDim2.new(1, -40, 0, -30)
CloseButton.Parent = MainFrame

-- Bind Events
CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

AimToggle.Toggled:Connect(function(isToggled)
    CONFIG.AimbotEnabled = isToggled
end)

ESPToggle.Toggled:Connect(function(isToggled)
    CONFIG.ESPEnabled = isToggled
end)

LootToggle.Toggled:Connect(function(isToggled)
    CONFIG.LootGrabEnabled = isToggled
end)

PreviewToggle.Toggled:Connect(function(isToggled)
    CONFIG.PreviewEnabled = isToggled
end)

-- ==========================================
-- FUNCTIONS
-- ==========================================

-- Helper: Get Closest Target
local function getClosestTarget()
    local Target = nil
    local ClosestDist = math.huge

    if not HumanoidRootPart then return Target end

    -- Loop through all players except self
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end

        local Char = player.Character or player.CharacterAdded:Wait()
        if not Char then continue end
        
        local Head = Char:FindFirstChild("Head")
        if not Head then continue end

        local Dist = HumanoidRootPart.CPosition.Distance(Char:FindFirstChild("HumanoidRootPart"))
        if Dist < AimbotDistance then
            if Dist < ClosestDist then
                ClosestDist = Dist
                Target = player
            end
        end
    end

    return Target
end

-- Helper: Aim Logic
local function aim()
    if not HumanoidRootPart then return end
    
    local Target = getClosestTarget()
    if not Target then return end

    local TargetHumanoidRoot = Target:FindFirstChild("HumanoidRootPart")
    if not TargetHumanoidRoot then return end

    -- Calculate Aim Angle
    local AimPoint = TargetHumanoidRoot.CPosition + Vector3.new(0, 0.1, 0) -- Slightly above head

    -- Use CFrame to get aim direction
    local CFrame = HumanoidRootPart.CFrame
    local LookAtCFrame = CFrame.new(HumanoidRootPart.Position).LookAt(HeadPosition)

    -- Apply Aim
    HumanoidRootPart.CFrame = CFrame.new(HumanoidRootPart.CPosition).LookAt(Target:FindFirstChild("Head"))
end

-- Helper: ESP Logic
local function drawESP()
    if not HumanoidRootPart then return end

    local Target = getClosestTarget()
    if not Target then return end

    local TargetHumanoidRoot = Target:FindFirstChild("HumanoidRootPart")
    if not TargetHumanoidRoot then return end

    -- Draw Box
    local Box = Instance.new("Part")
    Box.Position = TargetHumanoidRoot.CPosition
    Box.Size = Vector3.new(1, 1, 1)
    Box.Material = Enum.Material.Translucent
    Box.Transparency = 0.5
    Box.Parent = TargetHumanoidRoot

    -- Draw Text
    local Text = Instance.new("TextLabel")
    Text.Text = Target.Name
    Text.Size = UDim2.new(0, 150, 0, 25)
    Text.Position = UDim2.new(0.5, -75, 0, 0)
    Text.TextColor = ESPColor
    Text.Parent = TargetHumanoidRoot
end

-- Helper: Loot Grab Logic
local function grabLoot()
    if not Humanoid or not CharacterTouch then return end

    -- In Steal and Run, items are often dropped on the ground or held by NPCs
    -- We check for items in the workspace that are close and not owned by the player
    local Workspace = game.Workspace
    local Items = Workspace:GetDescendants()

    for _, item in ipairs(Items) do
        if item:IsA("BasePart") and item.Parent == Workspace then
            local Dist = item.CPosition.Distance(HumanoidRootPart.CPosition)
            if Dist < 20 then
                -- Simple grab logic: If it's not a part you own, "pick it up"
                -- Note: Roblox physics can be tricky, this is a basic implementation
                -- For Steal and Run, usually interacting with the part opens the inventory
                if item.Parent ~= LocalPlayer.Character and item.Parent ~= LocalPlayer.CharacterAdded:Wait() then
                    -- In a real scenario, you'd use a RemoteEvent to trigger the pick-up
                    -- Here we just highlight it as a placeholder logic
                end
            end
        end
    end
end

-- Helper: Preview Logic
local function showPreview()
    if not HumanoidRootPart then return end

    local Target = getClosestTarget()
    if not Target then return end

    local PreviewText = Instance.new("TextLabel")
    PreviewText.Text = Target.Name
    PreviewText.Size = UDim2.new(0, 100, 0, 20)
    PreviewText.Position = UDim2.new(0, 0, 0, 0)
    PreviewText.TextColor = Color3.fromRGB(0, 255, 0)
    PreviewText.Parent = HumanoidRootPart
end

-- ==========================================
-- MAIN LOOP
-- ==========================================
local function RunLoop()
    while true do
        -- Update Aim
        if CONFIG.AimbotEnabled then
            aim()
        end

        -- Update ESP
        if CONFIG.ESPEnabled then
            drawESP()
        end

        -- Update Loot
        if CONFIG.LootGrabEnabled then
            grabLoot()
        end

        -- Update Preview
        if CONFIG.PreviewEnabled then
            showPreview()
        end

        -- Performance Optimization: Wait 16ms (60FPS)
        task.wait(0.016) 
    end
end
