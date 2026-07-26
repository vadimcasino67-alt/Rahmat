local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")

local gui = Instance.new("ScreenGui")
gui.Parent = player.PlayerGui
gui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,250,0,280)
frame.Position = UDim2.new(0,20,0.2,0)
frame.BackgroundColor3 = Color3.fromRGB(35,35,35)
frame.Parent = gui

local layout = Instance.new("UIListLayout")
layout.Parent = frame

local function Button(text)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1,0,0,35)
	b.Text = text
	b.BackgroundColor3 = Color3.fromRGB(60,60,60)
	b.TextColor3 = Color3.new(1,1,1)
	b.Parent = frame
	return b
end

local fly = false
local bv

local flyBtn = Button("Fly: OFF")
flyBtn.MouseButton1Click:Connect(function()
	fly = not fly

	if fly then
		flyBtn.Text = "Fly: ON"

		bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(1e9,1e9,1e9)
		bv.Parent = root

		game:GetService("RunService").RenderStepped:Connect(function()
			if fly and bv then
				bv.Velocity = workspace.CurrentCamera.CFrame.LookVector * 60
			end
		end)
	else
		flyBtn.Text = "Fly: OFF"
		if bv then
			bv:Destroy()
		end
	end
end)

local wallHop = false
local wallBtn = Button("Wall Hop: OFF")

wallBtn.MouseButton1Click:Connect(function()
	wallHop = not wallHop
	wallBtn.Text = wallHop and "Wall Hop: ON" or "Wall Hop: OFF"
end)

humanoid.StateChanged:Connect(function(_,new)
	if wallHop and new == Enum.HumanoidStateType.Freefall then
		local ray = Ray.new(root.Position, root.CFrame.LookVector*3)
		local hit = workspace:FindPartOnRay(ray, character)

		if hit then
			root.Velocity = Vector3.new(root.Velocity.X,70,root.Velocity.Z)
		end
	end
end)

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(1,0,0,35)
speedBox.PlaceholderText = "Скорость (16)"
speedBox.Parent = frame

speedBox.FocusLost:Connect(function()
	local n = tonumber(speedBox.Text)
	if n then
		humanoid.WalkSpeed = n
	end
end)

local jumpBox = Instance.new("TextBox")
jumpBox.Size = UDim2.new(1,0,0,35)
jumpBox.PlaceholderText = "Прыжок (50)"
jumpBox.Parent = frame

jumpBox.FocusLost:Connect(function()
	local n = tonumber(jumpBox.Text)
	if n then
		humanoid.JumpPower = n
	end
end)

local night = false
local nightBtn = Button("Night Mode")

nightBtn.MouseButton1Click:Connect(function()
	night = not night

	if night then
		game.Lighting.ClockTime = 0
	else
		game.Lighting.ClockTime = 14
	end
end)
