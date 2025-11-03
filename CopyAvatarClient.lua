-- CopyAvatarClient.lua
-- Script client: GUI -> nhập tên -> copy avatar (local only)
-- Chạy bằng executor client (Delta, Synapse, v.v.)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- 🧱 GUI Setup
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CopyAvatarGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,320,0,120)
frame.Position = UDim2.new(0.5,-160,0.5,-60)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.BackgroundTransparency = 0.2
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,24)
title.Position = UDim2.new(0,0,0,0)
title.Text = "Copy Avatar Script"
title.Font = Enum.Font.SourceSansBold
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextSize = 20
title.Parent = frame

local nameLabel = Instance.new("TextLabel")
nameLabel.Size = UDim2.new(0,60,0,24)
nameLabel.Position = UDim2.new(0,8,0,36)
nameLabel.Text = "Name:"
nameLabel.TextSize = 18
nameLabel.TextColor3 = Color3.fromRGB(255,255,255)
nameLabel.BackgroundTransparency = 1
nameLabel.Parent = frame

local nameBox = Instance.new("TextBox")
nameBox.Size = UDim2.new(0,200,0,24)
nameBox.Position = UDim2.new(0,72,0,36)
nameBox.PlaceholderText = "Nhập tên người chơi"
nameBox.ClearTextOnFocus = false
nameBox.BackgroundColor3 = Color3.fromRGB(45,45,45)
nameBox.TextColor3 = Color3.fromRGB(255,255,255)
nameBox.Parent = frame

local copyBtn = Instance.new("TextButton")
copyBtn.Size = UDim2.new(0,140,0,34)
copyBtn.Position = UDim2.new(0.5,-70,0,70)
copyBtn.Text = "Copy Avatar"
copyBtn.BackgroundColor3 = Color3.fromRGB(50,150,255)
copyBtn.TextColor3 = Color3.fromRGB(255,255,255)
copyBtn.Font = Enum.Font.SourceSansBold
copyBtn.TextSize = 18
copyBtn.Parent = frame

-- 🔔 Toast message
local function toast(msg)
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1,0,0,20)
    t.Position = UDim2.new(0,0,1,-20)
    t.BackgroundTransparency = 1
    t.Text = msg
    t.TextSize = 16
    t.TextColor3 = Color3.fromRGB(255,255,0)
    t.Parent = frame
    task.delay(3, function() pcall(function() t:Destroy() end) end)
end

-- 🧍‍♂️ Hide local character
local function hideOriginalLocally(char)
    for _, part in pairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            pcall(function() part.LocalTransparencyModifier = 1 end)
        elseif part:IsA("Decal") or part:IsA("Texture") then
            pcall(function() part.Transparency = 1 end)
        elseif part:IsA("Accessory") then
            local handle = part:FindFirstChildWhichIsA("BasePart")
            if handle then
                pcall(function() handle.LocalTransparencyModifier = 1 end)
            end
        end
    end
end

-- 👕 Copy avatar logic
local function copyAvatarByName(name)
    if not name or name == "" then
        toast("⚠️ Nhập tên người chơi!")
        return
    end

    local ok, userId = pcall(function()
        return Players:GetUserIdFromNameAsync(name)
    end)
    if not ok or not userId then
        toast("❌ Không tìm thấy người chơi: " .. tostring(name))
        return
    end

    toast("🔍 Đang tải avatar của " .. name .. "...")
    local success, humDesc = pcall(function()
        return Players:GetHumanoidDescriptionFromUserId(userId)
    end)
    if not success or not humDesc then
        toast("❌ Lỗi khi lấy HumanoidDescription.")
        return
    end

    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        toast("⚠️ Không tìm thấy Humanoid của bạn.")
        return
    end

    -- Clone để chỉ hiển thị local
    local clone = char:Clone()
    for _,v in pairs(clone:GetDescendants()) do
        if v:IsA("Script") or v:IsA("LocalScript") or v:IsA("ModuleScript") then
            v:Destroy()
        end
    end
    clone.Parent = workspace
    local cloneHum = clone:FindFirstChildOfClass("Humanoid")
    if cloneHum then
        pcall(function() cloneHum:ApplyDescription(humDesc) end)
    end
    hideOriginalLocally(char)
    workspace.CurrentCamera.CameraSubject = cloneHum or humanoid
    toast("✅ Copy thành công (chỉ mình thấy).")
end

-- 📲 Button click
copyBtn.MouseButton1Click:Connect(function()
    copyAvatarByName(nameBox.Text)
end)

toast("🟢 Script đã sẵn sàng — nhập tên rồi bấm Copy Avatar!")
