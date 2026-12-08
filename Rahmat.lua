-- Universal Menu v2 (вкладки + мобильный + слайдер размера)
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
	ESPColor = Color3.fromRGB(0, 255, 127),
	Speed = false, WalkSpeed = 60,
	Jump = false, JumpPower = 120,
	Noclip = false,
	MenuScale = 1, -- множитель размера меню
	Minimized = false,
}
 
-- ============ GUI ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UniversalMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
 
-- адаптация под телефон: базовый размер от высоты экрана
local function baseSize()
	local h = Camera.ViewportSize.Y
	local w = Camera.ViewportSize.X
	local isSmall = math.min(w, h) < 600
	local width = isSmall and math.min(w * 0.72, 280) or 280
	local height = isSmall and math.min(h * 0.55, 380) or 400
	return width * State.MenuScale, height * State.MenuScale
end
 
local Main = Instance.new("Frame")
Main.BackgroundColor3 = Color3.fromRGB(16, 16, 24)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = ScreenGui
 
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Main
 
local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(0, 170, 255)
Stroke.Thickness = 1.5
Stroke.Transparency = 0.4
Stroke.Parent = Main
 
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -70, 0, 34)
Title.BackgroundTransparency = 1
Title.Text = "⚡ MENU"
Title.TextColor3 = Color3.fromRGB(0, 200, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = Main
 
-- кнопка сворачивания
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -32, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
MinBtn.Text = "–"
MinBtn.TextColor3 = Color3.fromRGB(230, 230, 230)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = Main
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)
 
-- круглая кнопка для открытия после сворачивания
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 44, 0, 44)
OpenBtn.Position = UDim2.new(0, 12, 0.5, -22)
OpenBtn.BackgroundColor3 = Color3.fromRGB(16, 16, 24)
OpenBtn.Text = "⚡"
OpenBtn.TextColor3 = Color3.fromRGB(0, 200, 255)
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.TextSize = 20
OpenBtn.Visible = false
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(1, 0)
local OpenStroke = Instance.new("UIStroke")
OpenStroke.Color = Color3.fromRGB(0, 170, 255)
OpenStroke.Parent = OpenBtn
 
-- вкладки
local TabsFrame = Instance.new("Frame")
TabsFrame.BackgroundTransparency = 1
TabsFrame.Parent = Main
 
local tabNames = {"Движение", "Визуалы", "Настройки"}
local tabButtons = {}
local tabPages = {}
 
local function makePage(name)
	local page = Instance.new("ScrollingFrame")
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = Color3.fromRGB(0, 170, 255)
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = Main
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = page
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.PaddingTop = UDim.new(0, 6)
	pad.Parent = page
	tabPages[name] = page
	return page
end
 
for i, name in ipairs(tabNames) do
	local btn = Instance.new("TextButton")
	btn.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
	btn.Text = name
	btn.TextColor3 = Color3.fromRGB(160, 160, 175)
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 12
	btn.Parent = TabsFrame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	tabButtons[name] = btn
	makePage(name)
end
 
local function selectTab(name)
	for n, b in pairs(tabButtons) do
		local active = (n == name)
		b.BackgroundColor3 = active and Color3.fromRGB(0, 120, 200) or Color3.fromRGB(28, 28, 40)
		b.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 175)
		tabPages[n].Visible = active
	end
end
 
-- ============ ЭЛЕМЕНТЫ ============
local function makeToggle(page, order, text, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
	btn.Text = ""
	btn.Parent = page
	btn.LayoutOrder = order
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(220, 220, 230)
	label.Font = Enum.Font.Gotham
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = btn
	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(0, 44, 1, 0)
	status.Position = UDim2.new(1, -50, 0, 0)
	status.BackgroundTransparency = 1
	status.Text = "OFF"
	status.TextColor3 = Color3.fromRGB(255, 90, 90)
	status.Font = Enum.Font.GothamBold
	status.TextSize = 12
	status.Parent = btn
	local on = false
	btn.MouseButton1Click:Connect(function()
		on = not on
		status.Text = on and "ON" or "OFF"
		status.TextColor3 = on and Color3.fromRGB(90, 255, 130) or Color3.fromRGB(255, 90, 90)
		callback(on)
	end)
	return btn
end
 
local function makeSlider(page, order, text, minV, maxV, default, callback)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 44)
	holder.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
	holder.Parent = page
	holder.LayoutOrder = order
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -16, 0, 18)
	label.Position = UDim2.new(0, 8, 0, 2)
	label.BackgroundTransparency = 1
	label.Text = text .. ": " .. math.floor(default * 100) .. "%"
	label.TextColor3 = Color3.fromRGB(220, 220, 230)
	label.Font = Enum.Font.Gotham
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = holder
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -20, 0, 6)
	bar.Position = UDim2.new(0, 10, 0, 28)
	bar.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
	bar.Parent = holder
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((default - minV) / (maxV - minV), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	fill.Parent = bar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = UDim2.new((default - minV) / (maxV - minV), -7, 0.5, -7)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.Parent = bar
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	local dragging = false
	local function setFromX(x)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local v = minV + rel * (maxV - minV)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knob.Position = UDim2.new(rel, -7, 0.5, -7)
		label.Text = text .. ": " .. math.floor(v * 100) .. "%"
		callback(v)
	end
	knob.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
		end
	end)
	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromX(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			setFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end
 
local function makeLabel(page, order, text)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 20)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = Color3.fromRGB(140, 140, 155)
	l.Font = Enum.Font.Gotham
	l.TextSize = 11
	l.TextWrapped = true
	l.Parent = page
	l.LayoutOrder = order
	return l
end
 
-- ============ ВКЛАДКА: ДВИЖЕНИЕ ============
local movePage = tabPages["Движение"]
makeToggle(movePage, 1, "🚀 Fly", function(on) State.Fly = on end)
makeSlider(movePage, 2, "Скорость полёта", 20, 200, 60, function(v) State.FlySpeed = v end)
makeToggle(movePage, 3, "🏃 Speed", function(on)
	State.Speed = on
	local char = LocalPlayer.Character
	if char and char:FindFirstChildOfClass("Humanoid") then
		char.Humanoid.WalkSpeed = on and State.WalkSpeed or 16
	end
end)
makeSlider(movePage, 4, "Скорость ходьбы", 16, 150, 60, function(v) State.WalkSpeed = v end)
makeToggle(movePage, 5, "🦘 Jump", function(on)
	State.Jump = on
	local char = LocalPlayer.Character
	if char and char:FindFirstChildOfClass("Humanoid") then
		char.Humanoid.UseJumpPower = true
		char.Humanoid.JumpPower = on and State.JumpPower or 50
	end
end)
makeSlider(movePage, 6, "Сила прыжка", 50, 250, 120, function(v) State.JumpPower = v end)
makeToggle(movePage, 7, "👻 Noclip", function(on) State.Noclip = on end)
 
-- ============ ВКЛАДКА: ВИЗУАЛЫ ============
local visPage = tabPages["Визуалы"]
makeToggle(visPage, 1, "👁 ESP", function(on) State.ESP = on end)
makeToggle(visPage, 2, "▢ Рамки", function(on) State.ESPBoxes = on end)
makeToggle(visPage, 3, "🏷 Имена", function(on) State.ESPNames = on end)
makeToggle(visPage, 4, "❤️ Полоска HP", function(on) State.ESPHealth = on end)
makeSlider(visPage, 5, "Яркость цвета", 0, 1, 0.5, function(v)
	State.ESPColor = Color3.fromHSV(v, 1, 1)
end)
 
-- ============ ВКЛАДКА: НАСТРОЙКИ ============
local setPage = tabPages["Настройки"]
makeSlider(setPage, 1, "Размер меню", 0.7, 1.3, 1, function(v)
	State.MenuScale = v
	applyLayout()
end)
makeToggle(setPage, 2, "🙈 Скрыть меню", function(on)
	if on then
		Main.Visible = false
		OpenBtn.Visible = true
	end
end)
makeLabel(setPage, 3, "Кнопка ⚡ слева возвращает меню.")
makeLabel(setPage, 4, "Меню можно перетаскивать за заголовок (палец или мышь).")
makeLabel(setPage, 5, "Совет: на телефоне увеличьте размер меню, если кнопки мелкие.")
 
-- ============ РАСКЛАДКА / МАСШТАБ ============
local function applyLayout()
	local w, h = baseSize()
	Main.Size = UDim2.new(0, w, 0, h)
	TabsFrame.Size = UDim2.new(1, -20, 0, 30)
	TabsFrame.Position = UDim2.new(0, 10, 0, 36)
	local n = #tabNames
	for i, name in ipairs(tabNames) do
		local b = tabButtons[name]
		b.Size = UDim2.new(1 / n - 0.02, 0, 1, 0)
		b.Position = UDim2.new((i - 1) / n, 0, 0, 0)
	end
	for _, page in pairs(tabPages) do
		page.Position = UDim2.new(0, 0, 0, 70)
		page.Size = UDim2.new(1, 0, 1, -76)
	end
	if not State.Dragged then
		Main.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
	end
end
applyLayout()
 
Camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayout)
 
-- сворачивание / открытие
MinBtn.MouseButton1Click:Connect(function()
	State.Minimized = true
	Main.Visible = false
	OpenBtn.Visible = true
end)
OpenBtn.MouseButton1Click:Connect(function()
	State.Minimized = false
	Main.Visible = true
	OpenBtn.Visible = false
end)
 
-- ============ ПЕРЕТАСКИВАНИЕ (мышь + тач) ============
local dragInput, dragStart, startPos, dragging = nil, nil, nil, false
local function canDrag(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end
Title.InputBegan:Connect(function(input)
	if canDrag(input) then
		dragging = true
		State.Dragged = true
		dragStart = input.Position
		startPos = Main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)
Title.InputChanged:Connect(function(input)
	if canDrag(input) then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)
 
-- ============ ФУНКЦИИ: FLY / NOCLIP ============
local flyVel, flyGyro
local function getChar()
	return LocalPlayer.Character, LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
end
 
RunService.RenderStepped:Connect(function(dt)
	local char, hum = getChar()
	if not char or not hum then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
 
	-- Noclip
	if State.Noclip then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end
 
	-- Fly
	if State.Fly then
		if not flyVel then
			flyVel = Instance.new("BodyVelocity")
			flyVel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
			flyVel.Velocity = Vector3.zero
			flyVel.Parent = root
			flyGyro = Instance.new("BodyGyro")
			flyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
			flyGyro.P = 9e4
			flyGyro.Parent = root
			hum.PlatformStand = false
		end
		local cam = workspace.CurrentCamera
		local move = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
		-- мобильное управление: используем стандартный джойстик
		local ctrl = LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
		if ctrl then
			local jp = ctrl:FindFirstChild("TouchControlFrame") and ctrl.TouchControlFrame:FindFirstChild("DynamicThumbstickFrame")
			if jp and hum.MoveDirection.Magnitude > 0 then
				move = hum.MoveDirection
			end
		end
		flyVel.Velocity = move.Magnitude > 0 and move.Unit * State.FlySpeed or Vector3.zero
		flyGyro.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector)
	else
		if flyVel then flyVel:Destroy() flyVel = nil end
		if flyGyro then flyGyro:Destroy() flyGyro = nil end
	end
end)
 
-- ============ ESP ============
local espFolder = Instance.new("Folder")
espFolder.Name = "ESP_Highlights"
espFolder.Parent = ScreenGui
 
local function clearESP()
	for _, v in ipairs(espFolder:GetChildren()) do v:Destroy() end
end
 
local function drawESP()
	clearESP()
	if not State.ESP then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local root = plr.Character:FindFirstChild("HumanoidRootPart")
			local head = plr.Character:FindFirstChild("Head")
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if root and head then
				local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
				if onScreen then
					local scale = 1 / (pos.Z * math.tan(math.rad(Camera.FieldOfView * 0.5)) * 2) * 100
					local w, h = math.clamp(scale * 60, 14, 400), math.clamp(scale * 120, 28, 800)
					local x, y = pos.X, pos.Y
					if State.ESPBoxes then
						local box = Instance.new("Frame")
						box.AnchorPoint = Vector2.new(0.5, 0.5)
						box.Position = UDim2.new(0, x, 0, y)
						box.Size = UDim2.new(0, w, 0, h)
						box.BackgroundTransparency = 1
						box.Parent = espFolder
						local s = Instance.new("UIStroke")
						s.Color = State.ESPColor
						s.Thickness = 1.5
						s.Parent = box
					end
					if State.ESPNames then
						local name = Instance.new("TextLabel")
						name.AnchorPoint = Vector2.new(0.5, 1)
						name.Position = UDim2.new(0, x, 0, y - h / 2 - 4)
						name.Size = UDim2.new(0, 120, 0, 14)
						name.BackgroundTransparency = 1
						name.Text = plr.Name
						name.TextColor3 = State.ESPColor
						name.Font = Enum.Font.GothamBold
						name.TextSize = 11
						name.Parent = espFolder
					end
					if State.ESPHealth and hum then
						local hpBg = Instance.new("Frame")
						hpBg.AnchorPoint = Vector2.new(0.5, 0)
						hpBg.Position = UDim2.new(0, x, 0, y + h / 2 + 4)
						hpBg.Size = UDim2.new(0, math.max(w, 30), 0, 4)
						hpBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
						hpBg.BorderSizePixel = 0
						hpBg.Parent = espFolder
						local hp = Instance.new("Frame")
						hp.Size = UDim2.new(math.clamp(hum.Health / hum.MaxHealth, 0, 1), 0, 1, 0)
						hp.BackgroundColor3 = Color3.fromRGB(90, 255, 130)
						hp.BorderSizePixel = 0
						hp.Parent = hpBg
					end
				end
			end
		end
	end
end
 
RunService.RenderStepped:Connect(drawESP)
 
selectTab("Движение")
