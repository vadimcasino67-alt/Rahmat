-- RAHMAT Universal Menu v3
-- StarterPlayer > StarterPlayerScripts > LocalScript
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
 
-- ============ СОСТОЯНИЕ ============
local State = {
	Fly = false, FlySpeed = 60,
	ESP = false, ESPBoxes = true, ESPNames = true, ESPHealth = true,
	ESPColor = Color3.fromRGB(170, 120, 255),
	Speed = false, WalkSpeed = 60,
	Jump = false, JumpPower = 120,
	Noclip = false,
	MenuScale = 1,
	Minimized = false,
	Spin = false,
}
local CurrentTab = "Movement"
local Connections = {}
 
local function char() return LocalPlayer.Character end
local function root()
	local c = char()
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function humanoid()
	local c = char()
	return c and c:FindFirstChildOfClass("Humanoid")
end
 
-- ============ GUI ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RAHMATMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
 
local function baseSize()
	local vp = Camera.ViewportSize
	local isSmall = math.min(vp.X, vp.Y) < 600
	local w = isSmall and math.min(vp.X * 0.74, 280) or 300
	local h = isSmall and math.min(vp.Y * 0.56, 400) or 420
	return w * State.MenuScale, h * State.MenuScale
end
 
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.BackgroundColor3 = Color3.fromRGB(18, 14, 30)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = ScreenGui
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = Main
local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(120, 80, 220)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.4
mainStroke.Parent = Main
 
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 38)
TitleBar.BackgroundColor3 = Color3.fromRGB(28, 20, 48)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Main
local tbCorner = Instance.new("UICorner")
tbCorner.CornerRadius = UDim.new(0, 14)
tbCorner.Parent = TitleBar
 
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -70, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "RAHMAT"
Title.TextColor3 = Color3.fromRGB(190, 150, 255)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar
 
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -60, 0.5, -13)
MinBtn.Text = "–"
MinBtn.TextColor3 = Color3.fromRGB(230, 230, 230)
MinBtn.BackgroundColor3 = Color3.fromRGB(50, 38, 80)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = TitleBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(1, 0)
 
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -30, 0.5, -13)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 120, 120)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)
 
-- Круглая кнопка для свёрнутого меню
local Bubble = Instance.new("TextButton")
Bubble.Size = UDim2.new(0, 54, 0, 54)
Bubble.Position = UDim2.new(0, 20, 0.5, -27)
Bubble.Text = "R"
Bubble.TextColor3 = Color3.fromRGB(220, 190, 255)
Bubble.BackgroundColor3 = Color3.fromRGB(40, 28, 70)
Bubble.Font = Enum.Font.GothamBlack
Bubble.TextSize = 22
Bubble.Visible = false
Bubble.Parent = ScreenGui
Instance.new("UICorner", Bubble).CornerRadius = UDim.new(1, 0)
local bubbleStroke = Instance.new("UIStroke")
bubbleStroke.Color = Color3.fromRGB(140, 90, 240)
bubbleStroke.Parent = Bubble
 
-- Вкладки
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -16, 0, 34)
TabBar.Position = UDim2.new(0, 8, 0, 44)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Main
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = TabBar
 
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -16, 1, -96)
Content.Position = UDim2.new(0, 8, 0, 86)
Content.BackgroundTransparency = 1
Content.Parent = Main
 
local Tabs = {"Movement", "Visuals", "Trolling", "Settings"}
local TabNames = {
	Movement = "Движение",
	Visuals = "Визуалы",
	Trolling = "Троллинг",
	Settings = "Настройки",
}
local TabFrames = {}
local TabButtons = {}
 
local function ShowTab(name)
	CurrentTab = name
	for _, t in ipairs(Tabs) do
		TabFrames[t].Visible = (t == name)
		TabButtons[t].BackgroundColor3 = (t == name)
			and Color3.fromRGB(70, 45, 130) or Color3.fromRGB(34, 26, 56)
		TabButtons[t].TextColor3 = (t == name)
			and Color3.fromRGB(220, 190, 255) or Color3.fromRGB(150, 140, 170)
	end
end
 
for _, t in ipairs(Tabs) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.25, -5, 1, 0)
	btn.Text = TabNames[t]
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.BackgroundColor3 = Color3.fromRGB(34, 26, 56)
	btn.TextColor3 = Color3.fromRGB(150, 140, 170)
	btn.AutoButtonColor = true
	btn.Parent = TabBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	TabButtons[t] = btn
 
	local frame = Instance.new("ScrollingFrame")
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ScrollBarThickness = 3
	frame.CanvasSize = UDim2.new(0, 0, 0, 0)
	frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	frame.Visible = false
	frame.Parent = Content
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.Parent = frame
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.Parent = frame
	TabFrames[t] = frame
 
	-- ВАЖНО: Activated работает и на телефоне
	btn.Activated:Connect(function()
		ShowTab(t)
	end)
end
 
-- ============ ЭЛЕМЕНТЫ УПРАВЛЕНИЯ ============
local function addToggle(parent, text, get, set)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -6, 0, 34)
	btn.Text = ""
	btn.BackgroundColor3 = Color3.fromRGB(30, 24, 50)
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(220, 215, 235)
	label.Font = Enum.Font.Gotham
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = btn
	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 16, 0, 16)
	dot.Position = UDim2.new(1, -26, 0.5, -8)
	dot.BackgroundColor3 = Color3.fromRGB(70, 60, 100)
	dot.Parent = btn
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	local function refresh()
		dot.BackgroundColor3 = get()
			and Color3.fromRGB(150, 100, 255) or Color3.fromRGB(70, 60, 100)
	end
	btn.Activated:Connect(function()
		set(not get())
		refresh()
	end)
	refresh()
	return btn
end
 
local function addSlider(parent, text, min, max, get, set)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -6, 0, 44)
	holder.BackgroundColor3 = Color3.fromRGB(30, 24, 50)
	holder.Parent = parent
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 8)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -16, 0, 18)
	label.Position = UDim2.new(0, 8, 0, 2)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(220, 215, 235)
	label.Font = Enum.Font.Gotham
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = holder
	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.new(0, 50, 0, 18)
	valueLabel.Position = UDim2.new(1, -56, 0, 2)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Text = tostring(math.floor(get()))
	valueLabel.TextColor3 = Color3.fromRGB(180, 150, 255)
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.TextSize = 12
	valueLabel.Parent = holder
	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -20, 0, 5)
	track.Position = UDim2.new(0, 10, 0, 28)
	track.BackgroundColor3 = Color3.fromRGB(60, 50, 90)
	track.Parent = holder
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((get() - min) / (max - min), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(150, 100, 255)
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new((get() - min) / (max - min), 0, 0.5, 0)
	knob.BackgroundColor3 = Color3.fromRGB(220, 190, 255)
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	local dragging = false
	local function apply(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		local v = min + rel * (max - min)
		set(v)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knob.Position = UDim2.new(rel, 0, 0.5, 0)
		valueLabel.Text = tostring(math.floor(v))
	end
	knob.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			apply(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end
 
-- ============ ДВИЖЕНИЕ ============
local moveTab = TabFrames.Movement
 
addToggle(moveTab, "Fly (полёт)",
	function() return State.Fly end,
	function(v) State.Fly = v end)
addSlider(moveTab, "Скорость полёта", 20, 200,
	function() return State.FlySpeed end,
	function(v) State.FlySpeed = v end)
addToggle(moveTab, "Speed (скорость ходьбы)",
	function() return State.Speed end,
	function(v)
		State.Speed = v
		local h = humanoid()
		if h then h.WalkSpeed = v and State.WalkSpeed or 16 end
	end)
addSlider(moveTab, "Скорость ходьбы", 16, 200,
	function() return State.WalkSpeed end,
	function(v)
		State.WalkSpeed = v
		if State.Speed then
			local h = humanoid()
			if h then h.WalkSpeed = v end
		end
	end)
addToggle(moveTab, "Jump (супер-прыжок)",
	function() return State.Jump end,
	function(v)
		State.Jump = v
		local h = humanoid()
		if h then h.UseJumpPower = true; h.JumpPower = v and State.JumpPower or 50 end
	end)
addSlider(moveTab, "Сила прыжка", 50, 300,
	function() return State.JumpPower end,
	function(v)
		State.JumpPower = v
		if State.Jump then
			local h = humanoid()
			if h then h.JumpPower = v end
		end
	end)
addToggle(
