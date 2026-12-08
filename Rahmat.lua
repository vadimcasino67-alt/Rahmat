-- RAHMAT Universal Menu v2 Fixed
-- StarterPlayer > StarterPlayerScripts > LocalScript
-- Копировать от первой до последней строки
 
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
 
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
 
-- ================== СОСТОЯНИЕ ==================
local State = {
	Fly = false,
	FlySpeed = 60,
	ESP = false,
	ESPBoxes = true,
	ESPNames = true,
	ESPHealth = true,
	ESPColor = Color3.fromRGB(170, 120, 255),
	Speed = false,
	WalkSpeed = 60,
	Jump = false,
	JumpPower = 120,
	Noclip = false,
	MenuScale = 1,
	MenuOpen = false,
	Spin = false,
}
 
local connections = {}
local flyObjects = nil
local espFolder = nil
 
-- ================== УТИЛИТЫ ==================
local function getCharacter()
	local char = LocalPlayer.Character
	if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChildOfClass("Humanoid") then
		return char, char.HumanoidRootPart, char:FindFirstChildOfClass("Humanoid")
	end
	return nil, nil, nil
end
 
local function cleanupConnection(name)
	if connections[name] then
		connections[name]:Disconnect()
		connections[name] = nil
	end
end
 
-- ================== ЭКРАН ==================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RAHMATMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
 
-- ================== КНОПКА ОТКРЫТИЯ (всегда видна) ==================
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "OpenButton"
ToggleButton.Size = UDim2.new(0, 56, 0, 56)
ToggleButton.Position = UDim2.new(0, 12, 0.5, -28)
ToggleButton.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
ToggleButton.Text = "R"
ToggleButton.TextColor3 = Color3.fromRGB(170, 120, 255)
ToggleButton.TextSize = 24
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.AutoButtonColor = true
ToggleButton.BorderSizePixel = 0
ToggleButton.Parent = ScreenGui
 
local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(1, 0)
ToggleCorner.Parent = ToggleButton
 
local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(170, 120, 255)
ToggleStroke.Thickness = 2
ToggleStroke.Parent = ToggleButton
 
-- ================== КОРЕНЬ МЕНЮ ==================
local baseScale = math.clamp(UserInputService.TouchEnabled and 0.85 or 1, 0.6, 1.4)
 
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 320 * baseScale, 0, 380 * baseScale)
MainFrame.Position = UDim2.new(0.5, -160 * baseScale, 0.5, -190 * baseScale)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Parent = ScreenGui
 
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame
 
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(170, 120, 255)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame
 
-- ================== ЗАГОЛОВОК ==================
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
TitleBar.BorderSizePixel = 0
TitleBar.Active = true
TitleBar.Parent = MainFrame
 
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = TitleBar
 
local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, -90, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "RAHMAT"
Title.TextColor3 = Color3.fromRGB(230, 230, 245)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar
 
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 28, 0, 28)
CloseButton.Position = UDim2.new(1, -34, 0, 6)
CloseButton.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 14
CloseButton.Font = Enum.Font.GothamBold
CloseButton.BorderSizePixel = 0
CloseButton.Parent = TitleBar
 
local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseButton
 
-- ================== ВКЛАДКИ ==================
local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(1, 0, 0, 36)
TabBar.Position = UDim2.new(0, 0, 0, 40)
TabBar.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
TabBar.BorderSizePixel = 0
TabBar.Parent = MainFrame
 
local TabList = Instance.new("UIListLayout")
TabList.FillDirection = Enum.FillDirection.Horizontal
TabList.Padding = UDim.new(0, 4)
TabList.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabList.VerticalAlignment = Enum.VerticalAlignment.Center
TabList.Parent = TabBar
 
local ContentHolder = Instance.new("Frame")
ContentHolder.Name = "ContentHolder"
ContentHolder.Size = UDim2.new(1, -16, 1, -96)
ContentHolder.Position = UDim2.new(0, 8, 0, 84)
ContentHolder.BackgroundTransparency = 1
ContentHolder.Parent = MainFrame
 
local tabFrames = {}
local tabButtons = {}
 
local function ShowTab(name)
	for tabName, frame in pairs(tabFrames) do
		frame.Visible = (tabName == name)
	end
	for tabName, button in pairs(tabButtons) do
		if tabName == name then
			button.BackgroundColor3 = Color3.fromRGB(170, 120, 255)
			button.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			button.BackgroundColor3 = Color3.fromRGB(34, 34, 48)
			button.TextColor3 = Color3.fromRGB(180, 180, 200)
		end
	end
end
 
local function createTabButton(name)
	local btn = Instance.new("TextButton")
	btn.Name = name .. "Tab"
	btn.Size = UDim2.new(0, 72, 0, 28)
	btn.BackgroundColor3 = Color3.fromRGB(34, 34, 48)
	btn.Text = name
	btn.TextColor3 = Color3.fromRGB(180, 180, 200)
	btn.TextSize = 12
	btn.Font = Enum.Font.Gotham
	btn.BorderSizePixel = 0
	btn.Parent = TabBar
 
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = btn
 
	tabButtons[name] = btn
	return btn
end
 
local function createTabFrame(name)
	local frame = Instance.new("ScrollingFrame")
	frame.Name = name .. "Content"
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ScrollBarThickness = 4
	frame.CanvasSize = UDim2.new(0, 0, 0, 0)
	frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	frame.Visible = false
	frame.Parent = ContentHolder
 
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
 
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.Parent = frame
 
	tabFrames[name] = frame
	return frame
end
 
local tabNames = {"Движение", "Визуалы", "Троллинг", "Настройки"}
for _, name in ipairs(tabNames) do
	createTabFrame(name)
end
for _, name in ipairs(tabNames) do
	local btn = createTabButton(name)
	btn.Activated:Connect(function()
		ShowTab(name)
	end)
end
 
-- ================== ЭЛЕМЕНТЫ UI ==================
local order = 0
local function nextOrder()
	order = order + 1
	return order
end
 
local function createToggle(parent, labelText, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(34, 34, 48)
	btn.Text = ""
	btn.BorderSizePixel = 0
	btn.LayoutOrder = nextOrder()
	btn.Parent = parent
 
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn
 
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = Color3.fromRGB(220, 220, 235)
	label.TextSize = 14
	label.Font = Enum.Font.Gotham
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = btn
 
	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(0, 44, 1, 0)
	status.Position = UDim2.new(1, -52, 0, 0)
	status.BackgroundTransparency = 1
	status.Text = "OFF"
	status.TextColor3 = Color3.fromRGB(200, 80, 80)
	status.TextSize = 13
	status.Font = Enum.Font.GothamBold
	status.Parent = btn
 
	local enabled = false
	btn.Activated:Connect(function()
		enabled = not enabled
		if enabled then
			status.Text = "ON"
			status.TextColor3 = Color3.fromRGB(120, 220, 120)
			btn.BackgroundColor3 = Color3.fromRGB(45, 40, 65)
		else
			status.Text = "OFF"
			status.TextColor3 = Color3.fromRGB(200, 80, 80)
			btn.BackgroundColor3 = Color3.fromRGB(34, 34, 48)
		end
		callback(enabled)
	end)
	return btn
end
 
local function createSlider(parent, labelText, minVal, maxVal, startVal, callback)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 52)
	holder.BackgroundColor3 = Color3.fromRGB(34, 34, 48)
	holder.BorderSizePixel = 0
	holder.LayoutOrder = nextOrder()
	holder.Parent = parent
 
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = holder
 
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -20, 0, 20)
	label.Position = UDim2.new(0, 10, 0, 4)
	label.BackgroundTransparency = 1
	label.Text = labelText .. ": " .. tostring(math.floor(startVal))
	label.TextColor3 = Color3.fromRGB(220, 220, 235)
	label.TextSize = 13
	label.Font = Enum.Font.Gotham
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = holder
 
	local sliderBack = Instance.new("Frame")
	sliderBack.Size = UDim2.new(1, -20, 0, 6)
	sliderBack.Position = UDim2.new(0, 10, 0, 32)
	sliderBack.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
	sliderBack.BorderSizePixel = 0
	sliderBack.Parent = holder
 
	local backCorner = Instance.new("UICorner")
	backCorner.CornerRadius = UDim.new(1, 0)
	backCorner.Parent = sliderBack
 
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((startVal - minVal) / (maxVal - minVal), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(170, 120, 255)
	fill.BorderSizePixel = 0
	fill.Parent = sliderBack
 
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill
 
	local dragging = false
	local function update(inputPos)
		local rel = math.clamp((inputPos - sliderBack.AbsolutePosition.X) / sliderBack.AbsoluteSize.X, 0, 1)
		local val = minVal + (maxVal - minVal) * rel
		fill.Size = UDim2.new(rel, 0, 1, 0)
		label.Text = labelText .. ": " .. tostring(math.floor(val))
		callback(val)
	end
 
	sliderBack.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			update(input.Position.X)
		end
	end)
 
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			update(input.Position.X)
		end
	end)
 
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	return holder
end
 
local function createButton(parent, labelText, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(50, 40, 75)
	btn.Text = labelText
	btn.TextColor3 = Color3.fromRGB(230, 220, 255)
	btn.TextSize = 14
	btn.Font = Enum.Font.Gotham
	btn.BorderSizePixel = 0
	btn.LayoutOrder = nextOrder()
	btn.Parent = parent
 
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn
 
	btn.Activated:Connect(function()
		callback()
	end)
	return btn
end
 
-- ================== FLY ==================
local function stopFly()
	cleanupConnection("Fly")
	if flyObjects then
		flyObjects.linear:Destroy()
		flyObjects.align:Destroy()
		flyObjects = nil
	end
end
 
local function startFly()
	local char, hrp, hum = getCharacter()
	if not char then return end
	stopFly()
 
	local linear = Instance.new("LinearVelocity")
	linear.Attachment0 = hrp:FindFirstChild("RootAttachment") or Instance.new("Attachment", hrp)
	linear.MaxForce = math.huge
	linear.VectorVelocity = Vector3.zero
	linear.Parent = hrp
 
	local align = Instance.new("AlignOrientation")
	align.Attachment0 = hrp:FindFirstChild("RootAttachment")
	align.Mode = Enum.OrientationAlignmentMode.OneAttachment
	align.Responsiveness = 30
	align.MaxTorque = math.huge
	align.Parent = hrp
 
	flyObjects = {linear = linear, align = align}
 
	connections["Fly"] = RunService.RenderStepped:Connect(function(dt)
		local c, root, humanoid = getCharacter()
		if not c or not flyObjects then return end
		local cam = workspace.CurrentCamera
		local moveDir = humanoid.MoveDirection
		local velocity = Vector3.zero
		if moveDir.Magnitude > 0 then
			velocity = cam.CFrame:VectorToWorldSpace(moveDir) * State.FlySpeed
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			velocity = velocity + Vector3.new(0, State.FlySpeed, 0)
		end
		flyObjects.linear.VectorVelocity = velocity
	end)
end
 
-- ================== ESP ==================
local function clearESP()
	if espFolder then
		espFolder:Destroy()
		espFolder = nil
	end
end
 
local function createESPFor(player)
	if player == LocalPlayer then return end
	local function build(char)
		if not State.ESP then return end
		if char:FindFirstChild("RAHMAT_ESP") then return end
		local hrp = char:WaitForChild("HumanoidRootPart", 5)
		local hum = char:WaitForChild("Humanoid", 5)
		if not hrp or not hum then return end
 
		local holder = Instance.new("BillboardGui")
		holder.Name = "RAHMAT_ESP"
		holder.Size = UDim2.new(4, 0, 5, 0)
		holder.AlwaysOnTop = true
		holder.Adornee = hrp
		holder.Parent = hrp
 
		if State.ESPBoxes then
			local box = Instance.new("Frame")
			box.Size = UDim2.new(1, 0, 1, 0)
			box.BackgroundTransparency = 1
			box.Parent = holder
			local stroke = Instance.new("UIStroke")
			stroke.Color = State.ESPColor
			stroke.Thickness = 2
			stroke.Parent = box
		end
 
		if State.ESPNames then
			local name = Instance.new("TextLabel")
			name.Size = UDim2.
