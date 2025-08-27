--[[ 
  Hacker-Style Speed & Infinite Jump LocalScript
  Место: StarterPlayer → StarterPlayerScripts
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")

local player       = Players.LocalPlayer
local currentSpeed = 16
local minSpeed     = 0
local maxSpeed     = 500
local infiniteJump = true

-- Применение скорости к персонажу
local function applySpeed(speed)
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChildWhichIsA("Humanoid")
	if hum and hum.Health > 0 then
		hum.WalkSpeed = speed
	end
end

-- Сбрасываем скорость при спауне
player.CharacterAdded:Connect(function(_char)
	currentSpeed = 16
	applySpeed(currentSpeed)
	if speedBox then
		speedBox.Text = tostring(currentSpeed)
	end
end)

-- Бесконечный прыжок
UserInputService.JumpRequest:Connect(function()
	if not infiniteJump then return end
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChildWhichIsA("Humanoid")
	if hum and hum:GetState() ~= Enum.HumanoidStateType.Dead then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

-- Создаём ScreenGui
local gui = Instance.new("ScreenGui")
gui.Name = "HackerSpeedGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Основной фрейм
local frame = Instance.new("Frame")
frame.Name = "MainFrame"
frame.Size = UDim2.new(0, 240, 0, 80)
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(0, 5, 0)
frame.BorderSizePixel = 0
frame.Parent = gui

-- Неоновая обводка
local outline = Instance.new("UIStroke")
outline.Thickness = 2
outline.Color = Color3.fromRGB(0, 255, 0)
outline.Transparency = 0.4
outline.Parent = frame

-- Заголовок и кнопка «X»
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 24)
header.BackgroundTransparency = 1
header.Parent = frame

local titleLabel = Instance.new("TextLabel")
titleLabel.Text = "▢ SPEED HACK"
titleLabel.Size = UDim2.new(1, -32, 1, 0)
titleLabel.Position = UDim2.new(0, 8, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
titleLabel.Font = Enum.Font.Code
titleLabel.TextSize = 18
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = header

local hideBtn = Instance.new("TextButton")
hideBtn.Text = "✕"
hideBtn.Size = UDim2.new(0, 24, 0, 24)
hideBtn.Position = UDim2.new(1, -28, 0, 0)
hideBtn.BackgroundTransparency = 1
hideBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
hideBtn.Font = Enum.Font.Code
hideBtn.TextSize = 18
hideBtn.Parent = header

-- Кнопка «Show Speed» (скрыто по умолчанию)
local showBtn = Instance.new("TextButton")
showBtn.Name = "ShowButton"
showBtn.Size = UDim2.new(0, 100, 0, 30)
showBtn.Position = UDim2.new(0, 20, 0, 20)
showBtn.Text = "▷ SHOW PANEL"
showBtn.Font = Enum.Font.Code
showBtn.TextSize = 18
showBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
showBtn.BackgroundColor3 = Color3.fromRGB(0, 5, 0)
showBtn.BorderSizePixel = 0
showBtn.Visible = false
showBtn.Parent = gui

-- Метка и поле ввода скорости
local speedLabel = Instance.new("TextLabel")
speedLabel.Text = "SPEED:"
speedLabel.Size = UDim2.new(0, 80, 0, 24)
speedLabel.Position = UDim2.new(0, 8, 0, 28)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
speedLabel.Font = Enum.Font.Code
speedLabel.TextSize = 18
speedLabel.Parent = frame

local speedBox = Instance.new("TextBox")
speedBox.Name = "SpeedBox"
speedBox.Size = UDim2.new(0, 120, 0, 24)
speedBox.Position = UDim2.new(0, 88, 0, 28)
speedBox.BackgroundColor3 = Color3.fromRGB(0, 15, 0)
speedBox.TextColor3 = Color3.fromRGB(0, 255, 0)
speedBox.ClearTextOnFocus = false
speedBox.Font = Enum.Font.Code
speedBox.TextSize = 18
speedBox.Text = tostring(currentSpeed)
speedBox.MultiLine = false
speedBox.BorderSizePixel = 0
speedBox.Parent = frame

-- Обработка ввода скорости
speedBox.FocusLost:Connect(function(enterPressed)
	if not enterPressed then return end
	local n = tonumber(speedBox.Text)
	if n then
		if n < minSpeed then n = minSpeed end
		if n > maxSpeed then n = maxSpeed end
		currentSpeed = n
		applySpeed(currentSpeed)
		speedBox.Text = tostring(currentSpeed)
	else
		speedBox.Text = tostring(currentSpeed)
	end
end)

-- Логика скрытия/показа
hideBtn.MouseButton1Click:Connect(function()
	frame.Visible   = false
	showBtn.Visible = true
end)
showBtn.MouseButton1Click:Connect(function()
	frame.Visible   = true
	showBtn.Visible = false
end)

-- Перетаскивание мышью и тачем
local dragging, dragInput, dragStart, startPos
local function updateDrag(input)
	local delta = input.Position - dragStart
	frame.Position = UDim2.new(
		startPos.X.Scale,
		startPos.X.Offset + delta.X,
		startPos.Y.Scale,
		startPos.Y.Offset + delta.Y
	)
end

frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos  = frame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

frame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement 
		or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		updateDrag(input)
	end
end)

-- «Фликер» обводки — имитация старого монитора
task.spawn(function()
	while RunService.Heartbeat:Wait() do
		outline.Transparency = 0.3 + math.noise(tick()*5)*0.2
	end
end)
