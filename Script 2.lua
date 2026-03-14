local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character
local humanoid
local rootPart

local function setupCharacter(char)
	character = char
	humanoid = char:WaitForChild("Humanoid")
	rootPart = char:WaitForChild("HumanoidRootPart")
end

setupCharacter(player.Character or player.CharacterAdded:Wait())
player.CharacterAdded:Connect(setupCharacter)

-- 비행 상태
local flying = false
local flySpeed = 80
local verticalSpeed = 60

local MIN_SPEED = 20
local MAX_SPEED = 250

local bodyGyro
local bodyVelocity

local moveUp = 0

local keys = {
	W=false,
	A=false,
	S=false,
	D=false
}

-- UI
local gui = Instance.new("ScreenGui")
gui.Name = "FlyUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0,320,0,90)
panel.Position = UDim2.new(0,10,0,10)
panel.BackgroundColor3 = Color3.fromRGB(25,30,45)
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0,10)
corner.Parent = panel

-- 프로필 이미지
local avatar = Instance.new("ImageLabel")
avatar.Size = UDim2.new(0,60,0,60)
avatar.Position = UDim2.new(0,10,0,15)
avatar.BackgroundTransparency = 1
avatar.Parent = panel

local thumb = Players:GetUserThumbnailAsync(
	player.UserId,
	Enum.ThumbnailType.HeadShot,
	Enum.ThumbnailSize.Size420x420
)

avatar.Image = thumb

local avatarCorner = Instance.new("UICorner")
avatarCorner.CornerRadius = UDim.new(1,0)
avatarCorner.Parent = avatar

-- 상태 라벨
local statusLabel = Instance.new("TextLabel")
statusLabel.Position = UDim2.new(0,80,0,15)
statusLabel.Size = UDim2.new(0,220,0,25)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.new(1,1,1)
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 18
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = panel

-- 도움말
local help = Instance.new("TextLabel")
help.Position = UDim2.new(0,80,0,40)
help.Size = UDim2.new(0,220,0,20)
help.BackgroundTransparency = 1
help.Text = "F: Fly  |  K: Exit"
help.TextColor3 = Color3.fromRGB(200,200,200)
help.Font = Enum.Font.Gotham
help.TextSize = 14
help.TextXAlignment = Enum.TextXAlignment.Left
help.Parent = panel

-- 속도 UI
local speedFrame = Instance.new("Frame")
speedFrame.Size = UDim2.new(0,320,0,60)
speedFrame.Position = UDim2.new(0,10,1,-70)
speedFrame.BackgroundColor3 = Color3.fromRGB(30,38,60)
speedFrame.Parent = gui

local speedCorner = Instance.new("UICorner")
speedCorner.CornerRadius = UDim.new(0,10)
speedCorner.Parent = speedFrame

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1,-40,0,8)
bar.Position = UDim2.new(0,10,0,30)
bar.BackgroundColor3 = Color3.fromRGB(70,80,120)
bar.Parent = speedFrame

local fill = Instance.new("Frame")
fill.Size = UDim2.new(0.5,0,1,0)
fill.BackgroundColor3 = Color3.fromRGB(100,150,255)
fill.Parent = bar

local handle = Instance.new("Frame")
handle.Size = UDim2.new(0,16,0,16)
handle.Position = UDim2.new(0.5,-8,0.5,-8)
handle.BackgroundColor3 = Color3.fromRGB(100,150,255)
handle.Parent = bar

local handleCorner = Instance.new("UICorner")
handleCorner.CornerRadius = UDim.new(1,0)
handleCorner.Parent = handle

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0,50,0,20)
speedLabel.Position = UDim2.new(1,-55,0,22)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.new(1,1,1)
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 16
speedLabel.Parent = speedFrame

local function updateUI()
	statusLabel.Text = "Fly: "..(flying and "ON" or "OFF")
	speedLabel.Text = math.floor(flySpeed)
end

updateUI()

-- 속도 슬라이더
local dragging = false

local function setSpeed(alpha)
	alpha = math.clamp(alpha,0,1)
	flySpeed = MIN_SPEED + (MAX_SPEED-MIN_SPEED)*alpha
	fill.Size = UDim2.new(alpha,0,1,0)
	handle.Position = UDim2.new(alpha,-8,0.5,-8)
	updateUI()
end

bar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging then
		local pos = bar.AbsolutePosition.X
		local size = bar.AbsoluteSize.X
		local alpha = (input.Position.X-pos)/size
		setSpeed(alpha)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging=false
	end
end)

setSpeed((flySpeed-MIN_SPEED)/(MAX_SPEED-MIN_SPEED))

-- 비행 시작
local function startFly()
	if flying then return end
	flying = true

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(9e4,9e4,9e4)
	bodyGyro.P = 9e4
	bodyGyro.Parent = rootPart

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(9e4,9e4,9e4)
	bodyVelocity.Parent = rootPart

	humanoid.PlatformStand = true
	updateUI()
end

-- 비행 종료
local function stopFly()
	flying=false

	if bodyGyro then bodyGyro:Destroy() end
	if bodyVelocity then bodyVelocity:Destroy() end

	if humanoid then
		humanoid.PlatformStand=false
	end

	updateUI()
end

-- 종료
local function shutdown()
	stopFly()
	gui:Destroy()
	script:Destroy()
end

-- 입력
UIS.InputBegan:Connect(function(input,gp)

	if gp then return end

	if input.KeyCode == Enum.KeyCode.F then
		if flying then stopFly() else startFly() end
	end

	if input.KeyCode == Enum.KeyCode.K then
		shutdown()
	end

	if keys[input.KeyCode.Name] ~= nil then
		keys[input.KeyCode.Name] = true
	end

	if input.KeyCode == Enum.KeyCode.Space then
		moveUp = 1
	end

	if input.KeyCode == Enum.KeyCode.LeftShift then
		moveUp = -1
	end

end)

UIS.InputEnded:Connect(function(input)

	if keys[input.KeyCode.Name] ~= nil then
		keys[input.KeyCode.Name] = false
	end

	if input.KeyCode == Enum.KeyCode.Space then
		moveUp = 0
	end

	if input.KeyCode == Enum.KeyCode.LeftShift then
		moveUp = 0
	end

end)

-- 비행 계산
RunService.RenderStepped:Connect(function()

	if not flying or not rootPart then return end

	local cam = workspace.CurrentCamera
	local forward = cam.CFrame.LookVector
	local right = cam.CFrame.RightVector

	local dir = Vector3.zero

	if keys.W then dir += forward end
	if keys.S then dir -= forward end
	if keys.A then dir -= right end
	if keys.D then dir += right end

	dir = Vector3.new(dir.X,0,dir.Z)

	if dir.Magnitude > 0 then
		dir = dir.Unit
	end

	local vel =
		dir*flySpeed +
		Vector3.new(0,moveUp*verticalSpeed,0)

	bodyVelocity.Velocity = vel
	bodyGyro.CFrame =
		CFrame.new(rootPart.Position,rootPart.Position+cam.CFrame.LookVector)

end)