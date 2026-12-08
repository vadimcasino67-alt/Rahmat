RAHMAT Menu v3 — полная длинная версия
Код написан заново на основе v3: рабочие вкладки (Движение / Визуалы / Троллинг / Настройки), Fly через LinearVelocity + AlignOrientation, ESP (рамки, имена, хп-бар, выбор цвета), телепорт к игроку, Sit-All, Spin, слайдер размера меню, тач-драг для телефона. Вставь целиком в StarterPlayer → StarterPlayerScripts как LocalScript. Ничего не удаляй.
-- RAHMAT Universal Menu v3 (long build)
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
	Minimized = false,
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

-- ================== ЭКРАН И КОРЕНЬ МЕНЮ ==================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RAHMATMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local baseScale = math.clamp(Camera.ViewportSize.X / 1200, 0.7, 1.2)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 380 * baseScale * State.MenuScale, 0, 420 * baseScale * State.MenuScale)
MainFrame.Position = UDim2.new(0.5, -190 * baseScale * State.MenuScale, 0.5, -210 * baseScale * State.MenuScale)
MainFrame.BackgroundColor3 = Color3.fromRGB(24, 18, 38)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = false
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(120, 80, 220)
MainStroke.Thickness = 2
MainStroke.Parent = MainFrame

-- ================== ЗАГОЛОВОК ==================
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 44)
TitleBar.BackgroundColor3 = Color3.fromRGB(34, 24, 56)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 14)
TitleCorner.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(1, -100, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "RAHMAT"
TitleLabel.TextColor3 = Color3.fromRGB(190, 150, 255)
TitleLabel.TextSize = 22 * baseScale
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "Minimize"
MinimizeButton.Size = UDim2.new(0, 34, 0, 34)
MinimizeButton.Position = UDim2.new(1, -82, 0.5, -17)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(60, 40, 100)
MinimizeButton.Text = "—"
MinimizeButton.TextColor3 = Color3.fromRGB(230, 220, 255)
MinimizeButton.TextSize = 18
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.Parent = TitleBar

local MinimizeCorner = Instance.new("UICorner")
MinimizeCorner.CornerRadius = UDim.new(1, 0)
MinimizeCorner.Parent = MinimizeButton

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "Close"
CloseButton.Size = UDim2.new(0, 34, 0, 34)
CloseButton.Position = UDim2.new(1, -42, 0.5, -17)
CloseButton.BackgroundColor3 = Color3.fromRGB(120, 40, 60)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 220, 230)
CloseButton.TextSize = 16
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = TitleBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(1, 0)
CloseCorner.Parent = CloseButton

-- ================== ВКЛАДКИ ==================
local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(1, -20, 0, 40)
TabBar.Position = UDim2.new(0, 10, 0, 50)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)
TabLayout.Parent = TabBar

local ContentHolder = Instance.new("Frame")
ContentHolder.Name = "Content"
ContentHolder.Size = UDim2.new(1, -20, 1, -110)
ContentHolder.Position = UDim2.new(0, 10, 0, 98)
ContentHolder.BackgroundTransparency = 1
ContentHolder.Parent = MainFrame

local tabFrames = {}
local tabButtons = {}
local currentTab = nil

local function ShowTab(name)
	for tabName, frame in pairs(tabFrames) do
		frame.Visible = (tabName == name)
	end
	for tabName, button in pairs(tabButtons) do
		if tabName == name then
			button.BackgroundColor3 = Color3.fromRGB(110, 70, 220)
			button.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			button.BackgroundColor3 = Color3.fromRGB(44, 32, 72)
			button.TextColor3 = Color3.fromRGB(170, 150, 220)
		end
	end
	currentTab = name
end

local function createTabButton(name)
	local btn = Instance.new("TextButton")
	btn.Name = "Tab_" .. name
	btn.Size = UDim2.new(0.25, -6, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(44, 32, 72)
	btn.Text = name
	btn.TextColor3 = Color3.fromRGB(170, 150, 220)
	btn.TextSize = 14 * baseScale
	btn.Font = Enum.Font.GothamSemibold
	btn.Parent = TabBar

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = btn

	local frame = Instance.new("ScrollingFrame")
	frame.Name = "Content_" .. name
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ScrollBarThickness = 4
	frame.CanvasSize = UDim2.new(0, 0, 0, 0)
	frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	frame.Visible = false
	frame.Parent = ContentHolder

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingLeft = UDim.new(0, 2)
	pad.PaddingRight = UDim.new(0, 6)
	pad.Parent = frame

	tabFrames[name] = frame
	tabButtons[name] = btn

	-- Activated работает и на ПК, и на телефоне
	btn.Activated:Connect(function()
		ShowTab(name)
	end)

	return frame
end

-- ================== ЭЛЕМЕНТЫ УПРАВЛЕНИЯ ==================
local function createToggle(parent, order, label, callback)
	local btn = Instance.new("TextButton")
	btn.Name = "Toggle_" .. label
	btn.Size = UDim2.new(1, -8, 0, 42)
	btn.BackgroundColor3 = Color3.fromRGB(40, 30, 66)
	btn.Text = ""
	btn.AutoButtonColor = true
	btn.LayoutOrder = order
	btn.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = btn

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, -70, 1, 0)
	nameLabel.Position = UDim2.new(0, 12, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = label
	nameLabel.TextColor3 = Color3.fromRGB(230, 220, 255)
	nameLabel.TextSize = 15 * baseScale
	nameLabel.Font = Enum.Font.Gotham
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = btn

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 20, 0, 20)
	dot.Position = UDim2.new(1, -34, 0.5, -10)
	dot.BackgroundColor3 = Color3.fromRGB(70, 55, 110)
	dot.Parent = btn

	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = dot

	local on = false
	btn.Activated:Connect(function()
		on = not on
		if on then
			dot.BackgroundColor3 = Color3.fromRGB(140, 90, 255)
		else
			dot.BackgroundColor3 = Color3.fromRGB(70, 55, 110)
		end
		callback(on)
	end)
	return btn
end

local function createSlider(parent, order, label, minVal, maxVal, startVal, callback)
	local holder = Instance.new("Frame")
	holder.Name = "Slider_" .. label
	holder.Size = UDim2.new(1, -8, 0, 56)
	holder.BackgroundColor3 = Color3.fromRGB(40, 30, 66)
	holder.LayoutOrder = order
	holder.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = holder

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, -24, 0, 22)
	nameLabel.Position = UDim2.new(0, 12, 0, 4)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = label .. ": " .. tostring(math.floor(startVal))
	nameLabel.TextColor3 = Color3.fromRGB(230, 220, 255)
	nameLabel.TextSize = 14 * baseScale
	nameLabel.Font = Enum.Font.Gotham
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = holder

	local barBack = Instance.new("Frame")
	barBack.Size = UDim2.new(1, -24, 0, 8)
	barBack.Position = UDim2.new(0, 12, 0, 34)
	barBack.BackgroundColor3 = Color3.fromRGB(60, 45, 100)
	barBack.BorderSizePixel = 0
	barBack.Parent = holder

	local backCorner = Instance.new("UICorner")
	backCorner.CornerRadius = UDim.new(1, 0)
	backCorner.Parent = barBack

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new((startVal - minVal) / (maxVal - minVal), 0, 1, 0)
	barFill.BackgroundColor3 = Color3.fromRGB(140, 90, 255)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBack

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = barFill

	local dragging = false
	local function setValue(inputPos)
		local rel = math.clamp((inputPos - barBack.AbsolutePosition.X) / barBack.AbsoluteSize.X, 0, 1)
		local val = minVal + (maxVal - minVal) * rel
		barFill.Size = UDim2.new(rel, 0, 1, 0)
		nameLabel.Text = label .. ": " .. tostring(math.floor(val))
		callback(val)
	end

	barBack.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setValue(input.Position.X)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setValue(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	return holder
end

local function createButton(parent, order, label, callback)
	local btn = Instance.new("TextButton")
	btn.Name = "Action_" .. label
	btn.Size = UDim2.new(1, -8, 0, 40)
	btn.BackgroundColor3 = Color3.fromRGB(60, 40, 110)
	btn.Text = label
	btn.TextColor3 = Color3.fromRGB(235, 225, 255)
	btn.TextSize = 15 * baseScale
	btn.Font = Enum.Font.GothamSemibold
	btn.LayoutOrder = order
	btn.AutoButtonColor = true
	btn.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = btn

	btn.Activated:Connect(function()
		callback()
	end)
	return btn
end

local function createDropdown(parent, order, label, getPlayers, onPick)
	local holder = Instance.new("Frame")
	holder.Name = "Drop_" .. label
	holder.Size = UDim2.new(1, -8, 0, 44)
	holder.BackgroundColor3 = Color3.fromRGB(40, 30, 66)
	holder.LayoutOrder = order
	holder.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = holder

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -16, 1, -8)
	btn.Position = UDim2.new(0, 8, 0, 4)
	btn.BackgroundTransparency = 1
	btn.Text = label .. ": выбери игрока"
	btn.TextColor3 = Color3.fromRGB(230, 220, 255)
	btn.TextSize = 14 * baseScale
	btn.Font = Enum.Font.Gotham
	btn.Parent = btn and holder or holder

	local list = Instance.new("Frame")
	list.Size = UDim2.new(1, -8, 0, 0)
	list.Position = UDim2.new(0, 4, 1, 4)
	list.BackgroundColor3 = Color3.fromRGB(30, 22, 50)
	list.BorderSizePixel = 0
	list.Visible = false
	list.Parent = holder

	local listCorner = Instance.new("UICorner")
	listCorner.CornerRadius = UDim.new(0, 10)
	listCorner.Parent = list

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 2)
	listLayout.Parent = list

	local open = false
	btn.Activated:Connect(function()
		open = not open
		if open then
			for _, child in pairs(list:GetChildren()) do
				if child:IsA("TextButton") then child:Destroy() end
			end
			local count = 0
			for _, plr in pairs(getPlayers()) do
				if plr ~= LocalPlayer then
					count = count + 1
					local item = Instance.new("TextButton")
					item.Size = UDim2.new(1, -8, 0, 30)
					item.Position = UDim2.new(0, 4, 0, (count - 1) * 32 + 4)
					item.BackgroundColor3 = Color3.fromRGB(50, 38, 86)
					item.Text = plr.Name
					item.TextColor3 = Color3.fromRGB(220, 210, 250)
					item.TextSize = 13
					item.Font = Enum.Font.Gotham
					item.Parent = list

					local ic = Instance.new("UICorner")
					ic.CornerRadius = UDim.new(0, 8)
					ic.Parent = item

					item.Activated:Connect(function()
						btn.Text = label .. ": " .. plr.Name
						list.Visible = false
						open = false
						onPick(plr)
					end)
				end
			end
			list.Size = UDim2.new(1, -8, 0, count * 32 + 8)
			list.Visible = count > 0
		else
			list.Visible = false
		end
	end)
	return holder
end

-- ================== FLY ==================
local function startFly()
	local char, root, hum = getCharacter()
	if not root then return end
	stopFlySafe()

	local att0 = Instance.new("Attachment")
	att0.Name = "FlyAtt0"
	att0.Parent = root

	local att1 = Instance.new("Attachment")
	att1.Name = "FlyAtt1"
	att1.Parent = root

	local lv = Instance.new("LinearVelocity")
	lv.Name = "FlyLV"
	lv.Attachment0 = att0
	lv.MaxForce = math.huge
	lv.VectorVelocity = Vector3.zero
	lv.Parent = root

	local ao = Instance.new("AlignOrientation")
	ao.Name = "FlyAO"
	ao.Attachment0 = att0
	ao.Attachment1 = att1
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.RigidityEnabled = false
	ao.ReactionTorqueEnabled = false
	ao.MaxTorque = math.huge
	ao.MaxAngularVelocity = math.huge
	ao.Parent = root

	flyObjects = { att0 = att0, att1 = att1, lv = lv, ao = ao }

	connections.FlyUpdate = RunService.RenderStepped:Connect(function(dt)
		local c, r = getCharacter()
		if not c or not flyObjects then return end
		local camCF = Camera.CFrame
		local moveDir = c.HumanoidRootPart.AssemblyLinearVelocity
		local inputMove = c:FindFirstChildOfClass("Humanoid").MoveDirection
		local velocity = Vector3.zero
		if inputMove.Magnitude > 0 then
			velocity = camCF.LookVector * inputMove.Z + camCF.RightVector * inputMove.X
			velocity = Vector3.new(velocity.X, 0, velocity.Z)
			if velocity.Magnitude > 0 then
				velocity = velocity.Unit * State.FlySpeed
			end
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			velocity = velocity + Vector3.new(0, State.FlySpeed, 0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			velocity = velocity - Vector3.new(0, State.FlySpeed, 0)
		end
		flyObjects.lv.VectorVelocity = velocity
		local look = camCF.LookVector
		flyObjects.ao.CFrame = CFrame.lookAt(Vector3.zero, Vector3.new(look.X, 0, look.Z))
	end)
end

function stopFlySafe()
	if connections.FlyUpdate then
		connections.FlyUpdate:Disconnect()
		connections.FlyUpdate = nil
	end
	if flyObjects then
		for _, obj in pairs(flyObjects) do
			if obj and obj.Parent then obj:Destroy() end
		end
		flyObjects = nil
	end
end

local function toggleFly(on)
	State.Fly = on
	if on then
		startFly()
	else
		stopFlySafe()
	end
end

-- ================== SPEED / JUMP / NOCLIP ==================
local function applySpeed(on)
	State.Speed = on
	local char, root, hum = getCharacter()
	if hum then
		if on then
			hum.WalkSpeed = State.WalkSpeed
		else
			hum.WalkSpeed = 16
		end
	end
end

local function applyJump(on)
	State.Jump = on
	local char, root, hum = getCharacter()
	if hum then
		if on then
			hum.UseJumpPower = true
			hum.JumpPower = State.JumpPower
		else
			hum.JumpPower = 50
		end
	end
end

local function toggleNoclip(on)
	State.Noclip = on
	if on then
		connections.Noclip = RunService.Stepped:Connect(function()
			local char = LocalPlayer.Character
			if char then
				for _, part in pairs(char:GetDescendants()) do
					if part:IsA("BasePart") and part.CanCollide then
						part.CanCollide = false
					end
				end
			end
		end)
	else
		cleanupConnection("Noclip")
	end
end

-- ================== ESP ==================
local function clearESP()
	if espFolder then
		espFolder:Destroy()
		espFolder = nil
	end
end

local function buildESP()
	clearESP()
	if not State.ESP then return end
	espFolder = Instance.new("Folder")
	espFolder.Name = "RAHMAT_ESP"
	espFolder.Parent = workspace.CurrentCamera

	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local char = plr.Character
			local head = char:FindFirstChild("Head")
			local root = char:FindFirstChild("HumanoidRootPart")
			local hum = char:FindFirstChildOfClass("Humanoid")
			if head and root then
				if State.ESPBoxes then
					local box = Instance.new("BoxHandleAdornment")
					box.Name = "ESPBox_" .. plr.Name
					box.Adornee = root
					box.Size = Vector3.new(4, 6, 2)
					box.Color3 = State.ESPColor
					box.Transparency = 0.4
					box.ZIndex = 5
					box.AlwaysOnTop = true
					box.Parent = espFolder
				end
				if State.ESPNames then
					local bb = Instance.new("BillboardGui")
					bb.Name = "ESPName_" .. plr.Name
					bb.Adornee = head
					bb.Size = UDim2.new(0, 120, 0, State.ESPHealth and 40 or 20)
					bb.StudsOffset = Vector3.new(0, 3, 0)
					bb.AlwaysOnTop = true
					bb.Parent = espFolder

					local nameLbl = Instance.new("TextLabel")
					nameLbl.Size = UDim2.new(1, 0, 0, 20)
					nameLbl.BackgroundTransparency = 1
					nameLbl.Text = plr.Name
					nameLbl.TextColor3 = State.ESPColor
					nameLbl.TextSize = 13
					nameLbl.Font = Enum.Font.GothamBold
					nameLbl.Parent = bb

					if State.ESPHealth and hum then
						local hpBack = Instance.new("Frame")
						hpBack.Size = UDim2.new(1, 0, 0, 8)
						hpBack.Position = UDim2.new(0, 0, 0, 22)
						hpBack.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
						hpBack.BorderSizePixel = 0
						hpBack.Parent = bb

						local hpFill = Instance.new("Frame")
						hpFill.Size = UDim2.new(math.clamp(hum.Health / hum.MaxHealth, 0, 1), 0, 1, 0)
						hpFill.BackgroundColor3 = Color3.fromRGB(80, 220, 120)
						hpFill.BorderSizePixel = 0
						hpFill.Parent = hpBack
					end
				end
			end
		end
	end
end

local function toggleESP(on)
	State.ESP = on
	if on then
		buildESP()
		connections.ESPRefresh = RunService.Heartbeat:Connect(function()
			buildESP()
		end)
	else
		clearESP()
		cleanupConnection("ESPRefresh")
	end
end

-- ================== ТРОЛЛИНГ ==================
local selectedPlayer = nil

local function teleportTo(plr)
	if not plr or not plr.Character then return end
	local target = plr.Character:FindFirstChild("HumanoidRootPart")
	local char, root = getCharacter()
	if target and root then
		root.CFrame = target.CFrame + target.CFrame.LookVector * 3
	end
end

local function sitAll()
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.Sit = true
			end
		end
	end
end

local fu
