
-- Universal Menu | LocalScript
-- StarterPlayer > StarterPlayerScripts > LocalScript
 
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
 
-- ============ СОСТОЯНИЕ ============
local State = {
    Fly = false,
    FlySpeed = 60,
    ESP = false,
    ESPColor = Color3.fromRGB(0, 255, 127),
    Speed = false,
    WalkSpeed = 60,
    Jump = false,
    JumpPower = 120,
    GodMode = false,
    Noclip = false,
    Visible = true,
}
 
-- ============ GUI ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UniversalMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
 
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 320, 0, 420)
Main.Position = UDim2.new(0.5, -160, 0.5, -210)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true -- перетаскивание мышью
Main.Parent = ScreenGui
 
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main
 
local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(0, 170, 255)
Stroke.Thickness = 1.5
Stroke.Transparency = 0.4
Stroke.Parent = Main
 
-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 44)
Title.BackgroundTransparency = 1
Title.Text = "⚡ UNIVERSAL MENU"
Title.TextColor3 = Color3.fromRGB(0, 200, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.Parent = Main
 
local Sub = Instance.new("TextLabel")
Sub.Size = UDim2.new(1, 0, 0, 18)
Sub.Position = UDim2.new(0, 0, 0, 40)
Sub.BackgroundTransparency = 1
Sub.Text = "нажми RightShift — скрыть/показать"
Sub.TextColor3 = Color3.fromRGB(140, 140, 160)
Sub.Font = Enum.Font.Gotham
Sub.TextSize = 11
Sub.Parent = Main
 
-- Контейнер кнопок
local List = Instance.new("Frame")
List.Position = UDim2.new(0, 12, 0, 66)
List.Size = UDim2.new(1, -24, 1, -78)
List.BackgroundTransparency = 1
List.Parent = Main
 
local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 8)
UIList.SortOrder = Enum.SortOrder.LayoutOrder
UIList.Parent = List
 
-- ============ ФУНКЦИЯ КНОПОК ============
local function makeToggle(name, order, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 40)
    Btn.BackgroundColor3 = Color3.fromRGB(30, 30, 44)
    Btn.Text = ""
    Btn.AutoButtonColor = false
    Btn.LayoutOrder = order
    Btn.Parent = List
 
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = Btn
 
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -70, 1, 0)
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(230, 230, 240)
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 15
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Btn
 
    -- индикатор-переключатель
    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.new(0, 40, 0, 18)
    Dot.Position = UDim2.new(1, -52, 0.5, -9)
    Dot.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    Dot.Parent = Btn
    local dc = Instance.new("UICorner")
    dc.CornerRadius = UDim.new(1, 0)
    dc.Parent = Dot
 
    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 14, 0, 14)
    Knob.Position = UDim2.new(0, 2, 0.5, -7)
    Knob.BackgroundColor3 = Color3.fromRGB(160, 160, 180)
    Knob.Parent = Dot
    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = Knob
 
    local on = false
    Btn.MouseButton1Click:Connect(function()
        on = not on
        local tween = game:GetService("TweenService")
        if on then
            tween:Create(Dot, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(0, 170, 255)}):Play()
            tween:Create(Knob, TweenInfo.new(0.2), {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.new(1,1,1)}):Play()
            tween:Create(Stroke2 and Stroke2 or Btn, TweenInfo.new(0), {}):Play()
        else
            tween:Create(Dot, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60, 60, 80)}):Play()
            tween:Create(Knob, TweenInfo.new(0.2), {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(160, 160, 180)}):Play()
        end
        callback(on)
    end)
    return Btn
end
 
-- ============ FLY ============
local flyConn
local function setFly(on)
    State.Fly = on
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
 
    if on then
        hum.PlatformStand = true
        flyConn = RunService.RenderStepped:Connect(function(dt)
            local c = LocalPlayer.Character
            local root = c and c:FindFirstChild("HumanoidRootPart")
            if not root then return end
            local move = Vector3.zero
            local cam = workspace.CurrentCamera.CFrame
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0,1,0) end
            root.AssemblyLinearVelocity = move.Magnitude > 0 and move.Unit * State.FlySpeed or Vector3.zero
        end)
    else
        if flyConn then flyConn:Disconnect() flyConn = nil end
        hum.PlatformStand = false
    end
end
 
-- ============ ESP ============
local espFolder = Instance.new("Folder")
espFolder.Name = "ESP_Highlights"
espFolder.Parent = ScreenGui
 
local function clearESP()
    espFolder:ClearAllChildren()
end
 
local function addESP(char)
    if char == LocalPlayer.Character then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = State.ESPColor
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.6
    hl.Adornee = char
    hl.Parent = espFolder
end
 
local function setESP(on)
    State.ESP = on
    if not on then clearESP() return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then addESP(p.Character) end
        p.CharacterAdded:Connect(function(c)
            if State.ESP then addESP(c) end
        end)
    end
    Players.PlayerAdded:Connect(function(p)
        p.CharacterAdded:Connect(function(c)
            if State.ESP then addESP(c) end
        end)
    end)
end
 
-- ============ ПРОЧИЕ ФУНКЦИИ ============
local function getHum()
    local c = LocalPlayer.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end
 
local noclipConn
local function setNoclip(on)
    if on then
        noclipConn = RunService.Stepped:Connect(function()
            local c = LocalPlayer.Character
            if c then
                for _, part in ipairs(c:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    elseif noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
end
 
-- ============ КНОПКИ МЕНЮ ============
makeToggle("✈ Fly (WASD + Space/Ctrl)", 1, setFly)
makeToggle("👁 ESP (подсветка игроков)", 2, setESP)
makeToggle("🏃 Speed Hack", 3, function(on)
    State.Speed = on
    local h = getHum()
    if h then h.WalkSpeed = on and State.WalkSpeed or 16 end
end)
makeToggle("🦘 Jump Power", 4, function(on)
    State.Jump = on
    local h = getHum()
    if h then
        h.UseJumpPower = true
        h.JumpPower = on and State.JumpPower or 50
    end
end)
makeToggle("🛡 God Mode", 5, function(on)
    State.GodMode = on
    local h = getHum()
    if h then h.MaxHealth = on and math.huge or 100 h.Health = on and math.huge or 100 end
end)
makeToggle("🚪 Noclip (сквозь стены)", 6, setNoclip)
 
-- Слайдер скорости полёта
local FlySpeedLabel = Instance.new("TextLabel")
FlySpeedLabel.Size = UDim2.new(1, 0, 0, 22)
FlySpeedLabel.BackgroundTransparency = 1
FlySpeedLabel.Text = "Fly Speed: 60"
FlySpeedLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
FlySpeedLabel.Font = Enum.Font.Gotham
FlySpeedLabel.TextSize = 13
FlySpeedLabel.LayoutOrder = 7
FlySpeedLabel.Parent = List
 
local Slider = Instance.new("TextBox")
Slider.Size = UDim2.new(1, 0, 0, 30)
Slider.BackgroundColor3 = Color3.fromRGB(30, 30, 44)
Slider.Text = "60"
Slider.PlaceholderText = "скорость 10–300"
Slider.TextColor3 = Color3.fromRGB(230, 230, 240)
Slider.Font = Enum.Font.Gotham
Slider.TextSize = 14
Slider.LayoutOrder = 8
Slider.Parent = List
local sc = Instance.new("UICorner")
sc.CornerRadius = UDim.new(0, 8)
sc.Parent = Slider
 
Slider.FocusLost:Connect(function(enter)
    if not enter then return end
    local n = tonumber(Slider.Text)
    if n then
        State.FlySpeed = math.clamp(n, 10, 300)
        FlySpeedLabel.Text = "Fly Speed: " .. State.FlySpeed
    end
    Slider.Text = tostring(State.FlySpeed)
end)
 
-- ============ СКРЫТИЕ МЕНЮ ============
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        State.Visible = not State.Visible
        Main.Visible = State.Visible
    end
end)
