--[[
    สคริปต์: Aimbot & ESP ขั้นสูง + GUI ปรับค่า
    รองรับ: Delta Executor
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- ===== ตั้งค่าเริ่มต้น =====
local Settings = {
    Aimbot = {
        เปิดใช้งาน = true,
        เช็คทีม = true,
        เช็คการบัง = true,
        ระยะเล็ง = 150,
        ความนุ่มนวล = 0.3,
        ส่วนที่เล็ง = "Head"
    },
    ESP = {
        เปิดใช้งาน = true,
        แสดงกรอบ = true,
        แสดงเส้นนำ = true,
        แสดงชื่อ = true,
        เช็คทีม = true,
        สีรุ้ง = true,
        ความเร็วรุ้ง = 0.5
    }
}

-- ===== สร้าง GUI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

-- พื้นหลังหลัก
local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 300, 0, 400)
MainFrame.Position = UDim2.new(0, 10, 0, 10)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
MainFrame.BackgroundTransparency = 0.1
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true

-- มุมโค้งมน
local UICorner = Instance.new("UICorner")
UICorner.Parent = MainFrame
UICorner.CornerRadius = UDim.new(0, 8)

-- หัวข้อ
local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.Size = UDim2.new(1, 0, 0, 35)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
Title.Text = "🔫 Aimbot + ESP"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 16
Title.Font = Enum.Font.GothamBold
Title.BorderSizePixel = 0

-- ===== ฟังก์ชันสร้างปุ่ม Toggle =====
local function CreateToggle(parent, y, label, getValue, setValue)
    local Frame = Instance.new("Frame")
    Frame.Parent = parent
    Frame.Size = UDim2.new(1, -20, 0, 30)
    Frame.Position = UDim2.new(0, 10, 0, y)
    Frame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    Frame.BackgroundTransparency = 0.5
    Frame.BorderSizePixel = 0
    
    local Label = Instance.new("TextLabel")
    Label.Parent = Frame
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Position = UDim2.new(0, 5, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = label
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 13
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    
    local Button = Instance.new("TextButton")
    Button.Parent = Frame
    Button.Size = UDim2.new(0, 50, 0, 22)
    Button.Position = UDim2.new(0.75, 0, 0.5, -11)
    Button.BackgroundColor3 = getValue() and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    Button.Text = getValue() and "ON" or "OFF"
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.TextSize = 12
    Button.Font = Enum.Font.GothamBold
    Button.BorderSizePixel = 0
    
    local Corner = Instance.new("UICorner")
    Corner.Parent = Button
    Corner.CornerRadius = UDim.new(0, 4)
    
    Button.MouseButton1Click:Connect(function()
        local newVal = not getValue()
        setValue(newVal)
        Button.BackgroundColor3 = newVal and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        Button.Text = newVal and "ON" or "OFF"
    end)
    
    return Frame
end

-- ===== ฟังก์ชันสร้าง Slider =====
local function CreateSlider(parent, y, label, min, max, getValue, setValue, format)
    local Frame = Instance.new("Frame")
    Frame.Parent = parent
    Frame.Size = UDim2.new(1, -20, 0, 45)
    Frame.Position = UDim2.new(0, 10, 0, y)
    Frame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    Frame.BackgroundTransparency = 0.5
    Frame.BorderSizePixel = 0
    
    local Label = Instance.new("TextLabel")
    Label.Parent = Frame
    Label.Size = UDim2.new(0.6, 0, 0.4, 0)
    Label.Position = UDim2.new(0, 5, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = label
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 12
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    
    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Parent = Frame
    ValueLabel.Size = UDim2.new(0.35, 0, 0.4, 0)
    ValueLabel.Position = UDim2.new(0.62, 0, 0, 0)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Text = format and format(getValue()) or tostring(getValue())
    ValueLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
    ValueLabel.TextSize = 12
    ValueLabel.Font = Enum.Font.Gotham
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
    
    local Slider = Instance.new("Frame")
    Slider.Parent = Frame
    Slider.Size = UDim2.new(0.9, 0, 0, 4)
    Slider.Position = UDim2.new(0.05, 0, 0.75, 0)
    Slider.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    Slider.BorderSizePixel = 0
    
    local Fill = Instance.new("Frame")
    Fill.Parent = Slider
    Fill.Size = UDim2.new((getValue() - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    Fill.BorderSizePixel = 0
    
    local function UpdateSlider(val)
        val = math.clamp(val, min, max)
        setValue(val)
        Fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
        ValueLabel.Text = format and format(val) or tostring(math.round(val))
    end
    
    Slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local x = (input.Position.X - Slider.AbsolutePosition.X) / Slider.AbsoluteSize.X
            local val = min + (max - min) * math.clamp(x, 0, 1)
            UpdateSlider(val)
        end
    end)
    
    Slider.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                local x = (input.Position.X - Slider.AbsolutePosition.X) / Slider.AbsoluteSize.X
                local val = min + (max - min) * math.clamp(x, 0, 1)
                UpdateSlider(val)
            end
        end
    end)
    
    return Frame
end

-- ===== สร้างปุ่มปรับค่าใน GUI =====
local yOffset = 40

-- Aimbot Section
CreateToggle(MainFrame, yOffset, "🔫 Aimbot", function() return Settings.Aimbot.เปิดใช้งาน end, function(v) Settings.Aimbot.เปิดใช้งาน = v end)
yOffset = yOffset + 35

CreateToggle(MainFrame, yOffset, "  เช็คทีม", function() return Settings.Aimbot.เช็คทีม end, function(v) Settings.Aimbot.เช็คทีม = v end)
yOffset = yOffset + 35

CreateToggle(MainFrame, yOffset, "  เช็คการบัง", function() return Settings.Aimbot.เช็คการบัง end, function(v) Settings.Aimbot.เช็คการบัง = v end)
yOffset = yOffset + 35

CreateSlider(MainFrame, yOffset, "📏 ระยะเล็ง", 50, 400, function() return Settings.Aimbot.ระยะเล็ง end, function(v) Settings.Aimbot.ระยะเล็ง = v end)
yOffset = yOffset + 50

CreateSlider(MainFrame, yOffset, "🎯 ความนุ่มนวล", 0, 1, function() return Settings.Aimbot.ความนุ่มนวล end, function(v) Settings.Aimbot.ความนุ่มนวล = v end, function(v) return string.format("%.2f", v) end)
yOffset = yOffset + 50

-- ESP Section
CreateToggle(MainFrame, yOffset, "👁️ ESP", function() return Settings.ESP.เปิดใช้งาน end, function(v) Settings.ESP.เปิดใช้งาน = v end)
yOffset = yOffset + 35

CreateToggle(MainFrame, yOffset, "  กรอบ", function() return Settings.ESP.แสดงกรอบ end, function(v) Settings.ESP.แสดงกรอบ = v end)
yOffset = yOffset + 35

CreateToggle(MainFrame, yOffset, "  เส้นนำ", function() return Settings.ESP.แสดงเส้นนำ end, function(v) Settings.ESP.แสดงเส้นนำ = v end)
yOffset = yOffset + 35

CreateToggle(MainFrame, yOffset, "  ชื่อ", function() return Settings.ESP.แสดงชื่อ end, function(v) Settings.ESP.แสดงชื่อ = v end)
yOffset = yOffset + 35

CreateToggle(MainFrame, yOffset, "🌈 สีรุ้ง", function() return Settings.ESP.สีรุ้ง end, function(v) Settings.ESP.สีรุ้ง = v end)
yOffset = yOffset + 35

CreateSlider(MainFrame, yOffset, "⚡ ความเร็วรุ้ง", 0.1, 2, function() return Settings.ESP.ความเร็วรุ้ง end, function(v) Settings.ESP.ความเร็วรุ้ง = v end, function(v) return string.format("%.2f", v) end)
yOffset = yOffset + 50

-- ===== ฟังก์ชันสีรุ้ง =====
local function รับสีรุ้ง(ค่าเพิ่ม)
    local hue = (tick() * Settings.ESP.ความเร็วรุ้ง + (ค่าเพิ่ม or 0)) % 1
    return Color3.fromHSV(hue, 0.8, 1)
end

local function อยู่บนจอ(ตำแหน่ง)
    local เวกเตอร์ = Camera:WorldToScreenPoint(ตำแหน่ง)
    return เวกเตอร์.Z > 0 and เวกเตอร์.X > 0 and เวกเตอร์.X < Camera.ViewportSize.X 
        and เวกเตอร์.Y > 0 and เวกเตอร์.Y < Camera.ViewportSize.Y
end

-- ===== สร้างวงเล็ง FOV =====
local วงเล็ง = Drawing.new("Circle")
วงเล็ง.Visible = false
วงเล็ง.Thickness = 1
วงเล็ง.NumSides = 64
วงเล็ง.Radius = Settings.Aimbot.ระยะเล็ง
วงเล็ง.Transparency = 0.5
วงเล็ง.Filled = false

-- ===== ตัวแปรเก็บเส้น ESP =====
local espObjects = {}

-- ===== ฟังก์ชันสร้าง ESP =====
local function สร้างESP(ผู้เล่น)
    if espObjects[ผู้เล่น] then
        for _, obj in pairs(espObjects[ผู้เล่น]) do
            obj:Remove()
        end
        espObjects[ผู้เล่น] = nil
    end
    
    local ชุด = {}
    local สี = รับสีรุ้ง()
    
    if Settings.ESP.แสดงกรอบ then
        local กรอบ = Drawing.new("Square")
        กรอบ.Thickness = 1.5
        กรอบ.Filled = false
        กรอบ.Visible = true
        กรอบ.Color = สี
        table.insert(ชุด, กรอบ)
    end
    
    if Settings.ESP.แสดงเส้นนำ then
        local เส้น = Drawing.new("Line")
        เส้น.Thickness = 1.5
        เส้น.Visible = true
        เส้น.Color = สี
        table.insert(ชุด, เส้น)
    end
    
    if Settings.ESP.แสดงชื่อ then
        local ชื่อ = Drawing.new("Text")
        ชื่อ.Size = 14
        ชื่อ.Center = true
        ชื่อ.Outlined = true
        ชื่อ.Visible = true
        ชื่อ.Color = สี
        table.insert(ชุด, ชื่อ)
    end
    
    espObjects[ผู้เล่น] = ชุด
end

-- ===== อัปเดตตำแหน่ง ESP =====
local function