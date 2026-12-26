--[[
	RickrollRoom: Special room for Rickrolling players
	Features:
	- Hidden room creation
	- Video playback
	- Audio system
	- Teleportation system
	- Visual effects
]]

local RickrollRoom = {}
RickrollRoom.__index = RickrollRoom

local RICKROLL_VIDEO_ID = "https://www.youtube.com/watch?v=dQw4w9WgXcQ"

function RickrollRoom.new(gameManager)
	local self = setmetatable({}, RickrollRoom)
	self.GameManager = gameManager
	self.Room = nil
	self.IsActive = false
	self.RickrollMusicIds = {
		"rbxassetid://1823644735",
		"rbxassetid://1842861062",
		"rbxassetid://1892629891",
	}

	return self
end

function RickrollRoom:Initialize()
	self:CreateRickrollRoom()
end

function RickrollRoom:CreateRickrollRoom()
	local roomModel = Instance.new("Model")
	roomModel.Name = "RickrollRoom"

	local floor = Instance.new("Part")
	floor.Name = "Floor"
	floor.Size = Vector3.new(50, 2, 50)
	floor.Position = Vector3.new(1000, 100, 1000)
	floor.Anchored = true
	floor.Material = Enum.Material.Carpet
	floor.Color = Color3.fromRGB(100, 50, 50)
	floor.Parent = roomModel

	local ceiling = Instance.new("Part")
	ceiling.Name = "Ceiling"
	ceiling.Size = Vector3.new(50, 2, 50)
	ceiling.Position = Vector3.new(1000, 115, 1000)
	ceiling.Anchored = true
	ceiling.Material = Enum.Material.Carpet
	ceiling.Color = Color3.fromRGB(80, 40, 40)
	ceiling.Parent = roomModel

	local walls = {}
	local wallPositions = {
		{ Vector3.new(975, 107.5, 1000), CFrame.Angles(0, math.rad(90), 0) },
		{ Vector3.new(1025, 107.5, 1000), CFrame.Angles(0, math.rad(90), 0) },
		{ Vector3.new(1000, 107.5, 975), CFrame.Angles(0, 0, 0) },
		{ Vector3.new(1000, 107.5, 1025), CFrame.Angles(0, 0, 0) },
	}

	for i, wallData in ipairs(wallPositions) do
		local wall = Instance.new("Part")
		wall.Name = "Wall_" .. i
		wall.Size = Vector3.new(50, 15, 1)
		wall.Position = wallData[1]
		wall.CFrame = wallData[2]
		wall.Anchored = true
		wall.Material = Enum.Material.Concrete
		wall.Color = Color3.fromRGB(150, 75, 75)
		wall.Parent = roomModel
		table.insert(walls, wall)
	end

	local screen = Instance.new("Part")
	screen.Name = "Screen"
	screen.Size = Vector3.new(30, 20, 0.5)
	screen.Position = Vector3.new(1000, 107.5, 977)
	screen.Anchored = true
	screen.Material = Enum.Material.Glass
	screen.Color = Color3.fromRGB(20, 20, 20)
	screen.Parent = roomModel

	local screenGlow = Instance.new("SurfaceGui")
	screenGlow.Name = "ScreenGui"
	screenGlow.Face = Enum.NormalId.Front
	screenGlow.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	screenGlow.PixelsPerStud = 1
	screenGlow.Parent = screen

	local videoFrame = Instance.new("Frame")
	videoFrame.Name = "VideoFrame"
	videoFrame.Size = UDim2.new(1, 0, 1, 0)
	videoFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	videoFrame.Parent = screenGlow

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = videoFrame

	local videoLabel = Instance.new("TextLabel")
	videoLabel.Name = "VideoLabel"
	videoLabel.Size = UDim2.new(1, 0, 1, 0)
	videoLabel.BackgroundTransparency = 1
	videoLabel.Text = "🎵 NEVER GONNA GIVE YOU UP 🎵"
	videoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	videoLabel.TextScaled = true
	videoLabel.Font = Enum.Font.GothamBlack
	videoLabel.Parent = videoFrame

	local speaker1 = Instance.new("Part")
	speaker1.Name = "Speaker1"
	speaker1.Size = Vector3.new(5, 8, 5)
	speaker1.Position = Vector3.new(980, 102, 1020)
	speaker1.Anchored = true
	speaker1.Material = Enum.Material.CorrodedMetal
	speaker1.Color = Color3.fromRGB(80, 80, 80)
	speaker1.Parent = roomModel

	local speaker2 = Instance.new("Part")
	speaker2.Name = "Speaker2"
	speaker2.Size = Vector3.new(5, 8, 5)
	speaker2.Position = Vector3.new(1020, 102, 1020)
	speaker2.Anchored = true
	speaker2.Material = Enum.Material.CorrodedMetal
	speaker2.Color = Color3.fromRGB(80, 80, 80)
	speaker2.Parent = roomModel

	local discoBall = Instance.new("Part")
	discoBall.Name = "DiscoBall"
	discoBall.Shape = Enum.PartType.Ball
	discoBall.Size = Vector3.new(6, 6, 6)
	discoBall.Position = Vector3.new(1000, 112, 1000)
	discoBall.Anchored = true
	discoBall.Material = Enum.Material.Neon
	discoBall.Color = Color3.fromRGB(200, 200, 200)
	discoBall.Parent = roomModel

	local discoLight = Instance.new("PointLight")
	discoLight.Color = Color3.fromRGB(255, 255, 255)
	discoLight.Brightness = 5
	discoLight.Range = 30
	discoLight.Parent = discoBall

	local particles = Instance.new("ParticleEmitter")
	particles.Name = "Confetti"
	particles.Color = ColorSequence.new({
		Color3.fromRGB(255, 0, 0),
		Color3.fromRGB(255, 255, 0),
		Color3.fromRGB(0, 255, 0),
		Color3.fromRGB(0, 255, 255),
		Color3.fromRGB(255, 0, 255),
	})
	particles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 0.2),
	})
	particles.Transparency = NumberSequence.new(0.5, 1)
	particles.Lifetime = NumberRange.new(3, 5)
	particles.Rate = 50
	particles.Speed = NumberRange.new(5, 10)
	particles.SpreadAngle = Vector2.new(360, 360)
	particles.Acceleration = Vector3.new(0, -10, 0)
	particles.Parent = discoBall

	local exitZone = Instance.new("Part")
	exitZone.Name = "ExitZone"
	exitZone.Size = Vector3.new(10, 10, 10)
	exitZone.Position = Vector3.new(1000, 105, 1020)
	exitZone.Anchored = true
	exitZone.Material = Enum.Material.Neon
	exitZone.Color = Color3.fromRGB(100, 255, 100)
	exitZone.Transparency = 0.5
	exitZone.Parent = roomModel

	local exitGui = Instance.new("BillboardGui")
	exitGui.Size = UDim2.new(3, 0, 1, 0)
	exitGui.StudsOffset = Vector3.new(0, 5, 0)
	exitGui.Parent = exitZone

	local exitLabel = Instance.new("TextLabel")
	exitLabel.Size = UDim2.new(1, 0, 1, 0)
	exitLabel.BackgroundTransparency = 1
	exitLabel.Text = "EXIT"
	exitLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
	exitLabel.TextScaled = true
	exitLabel.Font = Enum.Font.GothamBold
	exitLabel.Parent = exitGui

	roomModel.PrimaryPart = floor
	roomModel.Parent = workspace

	self.Room = roomModel
	self.Screen = screen
	self.DiscoBall = discoBall
	self.ExitZone = exitZone

	return roomModel
end

function RickrollRoom:TeleportPlayer(player)
	if not self.Room or not player.Character then return end

	local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end

	humanoidRootPart.CFrame = CFrame.new(1000, 102, 1000)

	self:StartRickroll(player)
end

function RickrollRoom:StartRickroll(player)
	if self.IsActive then return end
	self.IsActive = true

	self:ShowRickrollMessage(player)
	self:PlayMusic(player)
	self:StartDiscoLights()
	self:ShowVideoOnScreen()

	if player.Character then
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			self:CreateTeleportEffect(hrp.Position)
		end
	end

	task.delay(30, function()
		self:EndRickroll(player)
	end)

	print("[RickrollRoom] " .. player.Name .. " got Rickrolled!")
end

function RickrollRoom:ShowRickrollMessage(player)
	local playerGui = player:FindFirstChild("PlayerGui")
	if not playerGui then return end

	local gui = Instance.new("ScreenGui")
	gui.Name = "RickrollGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = playerGui

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Size = UDim2.new(1, 0, 1, 0)
	background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	background.BackgroundTransparency = 0.3
	background.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 0)
	corner.Parent = background

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, 0, 0.3, 0)
	title.Position = UDim2.new(0, 0, 0.15, 0)
	title.BackgroundTransparency = 1
	title.Text = "🎵 RICKROLL TIME! 🎵"
	title.TextColor3 = Color3.fromRGB(255, 0, 0)
	title.TextScaled = true
	title.Font = Enum.Font.GothamBlack
	title.Parent = background

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.Size = UDim2.new(0.8, 0, 0.2, 0)
	subtitle.Position = UDim2.new(0.1, 0, 0.45, 0)
	subtitle.BackgroundTransparency = 1
	subtitle.Text = "Never gonna give you up, never gonna let you down!"
	subtitle.TextColor3 = Color3.fromRGB(255, 255, 0)
	subtitle.TextScaled = true
	subtitle.Font = Enum.Font.GothamBold
	subtitle.Parent = background

	local instructions = Instance.new("TextLabel")
	instructions.Name = "Instructions"
	instructions.Size = UDim2.new(0.8, 0, 0.1, 0)
	instructions.Position = UDim2.new(0.1, 0, 0.75, 0)
	instructions.BackgroundTransparency = 1
	instructions.Text = "You're stuck here for 30 seconds! 🎶"
	instructions.TextColor3 = Color3.fromRGB(255, 255, 255)
	instructions.TextScaled = true
	instructions.Font = Enum.Font.Gotham
	instructions.Parent = background

	self.RickrollGui = gui
end

function RickrollRoom:PlayMusic(player)
	if not player.Character then return end

	local sound = Instance.new("Sound")
	sound.Name = "RickrollMusic"
	sound.SoundId = self.RickrollMusicIds[math.random(1, #self.RickrollMusicIds)]
	sound.Volume = 1
	sound.Looped = true
	sound.Parent = player.Character:FindFirstChild("HumanoidRootPart") or player.Character.PrimaryPart

	sound:Play()

	self.CurrentSound = sound
end

function RickrollRoom:StartDiscoLights()
	if not self.DiscoBall then return end

	local colors = {
		Color3.fromRGB(255, 0, 0),
		Color3.fromRGB(255, 255, 0),
		Color3.fromRGB(0, 255, 0),
		Color3.fromRGB(0, 255, 255),
		Color3.fromRGB(255, 0, 255),
		Color3.fromRGB(255, 128, 0),
	}

	task.spawn(function()
		local colorIndex = 1
		while self.IsActive do
			local discoLight = self.DiscoBall:FindFirstChild("PointLight")
			if discoLight then
				discoLight.Color = colors[colorIndex]
				colorIndex = (colorIndex % #colors) + 1
			end

			local particles = self.DiscoBall:FindFirstChild("ParticleEmitter")
			if particles then
				particles.Color = ColorSequence.new(colors[colorIndex])
			end

			task.wait(0.2)
		end
	end)
end

function RickrollRoom:ShowVideoOnScreen()
	if not self.Screen then return end

	local screenGui = self.Screen:FindFirstChild("ScreenGui")
	if screenGui then
		local videoFrame = screenGui:FindFirstChild("VideoFrame")
		if videoFrame then
			local videoLabel = videoFrame:FindFirstChild("VideoLabel")
			if videoLabel then
				local tweenService = game:GetService("TweenService")

				task.spawn(function()
					local textOptions = {
						"🎵 NEVER GONNA GIVE YOU UP 🎵",
						"🎵 NEVER GONNA LET YOU DOWN 🎵",
						"🎵 NEVER GONNA RUN AROUND 🎵",
						"🎵 NEVER GONNA DESERT YOU 🎵",
						"🎵 RICK ASTLEY 🎵",
						"🎵 1987 HIT SONG 🎵",
						"🎵 INTERNET MEME 🎵",
						"🎵 CLASSIC MEME 🎵",
						"🎵 YOU GOT RICKROLLED 🎵",
						"🎵 HAHA GET PRANKED 🎵",
					}

					local index = 1
					while self.IsActive do
						videoLabel.Text = textOptions[index]
						index = (index % #textOptions) + 1
						task.wait(2)
					end
				end)
			end
		end
	end
end

function RickrollRoom:CreateTeleportEffect(position)
	local effect = Instance.new("Part")
	effect.Name = "TeleportEffect"
	effect.Shape = Enum.PartType.Ball
	effect.Size = Vector3.new(5, 5, 5)
	effect.Position = position
	effect.Anchored = true
	effect.Material = Enum.Material.Neon
	effect.Color = Color3.fromRGB(0, 255, 255)
	effect.Parent = workspace

	local tweenService = game:GetService("TweenService")
	local tween = tweenService:Create(effect, TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
		Size = Vector3.new(20, 20, 20),
		Transparency = 1,
	})
	tween:Play()

	tween.Completed:Connect(function()
		effect:Destroy()
	end)
end

function RickrollRoom:EndRickroll(player)
	self.IsActive = false

	if self.CurrentSound then
		self.CurrentSound:Stop()
		self.CurrentSound:Destroy()
		self.CurrentSound = nil
	end

	if player.Character then
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.CFrame = CFrame.new(0, 15, 0)
			self:CreateTeleportEffect(hrp.Position)
		end
	end

	if self.RickrollGui and self.RickrollGui.Parent then
		local tweenService = game:GetService("TweenService")
		local background = self.RickrollGui:FindFirstChild("Background")
		if background then
			local fade = tweenService:Create(background, TweenInfo.new(0.5), {
				BackgroundTransparency = 1,
			})
			fade:Play()

			fade.Completed:Connect(function()
				if self.RickrollGui and self.RickrollGui.Parent then
					self.RickrollGui:Destroy()
				end
			end)
		end
	end

	local Players = game:GetService("Players")
	for _, p in ipairs(Players:GetPlayers()) do
		local playerGui = p:FindFirstChild("PlayerGui")
		if playerGui then
			local notification = Instance.new("ScreenGui")
			notification.Name = "RickrollEscapeNotification"
			notification.ResetOnSpawn = false
			notification.Parent = playerGui

			local label = Instance.new("TextLabel")
			label.Size = UDim2.new(0, 300, 0, 40)
			label.Position = UDim2.new(0.5, -150, 0.5, 0)
			label.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
			label.BackgroundTransparency = 0.3
			label.Text = "🎵 " .. player.Name .. " escaped the Rickroll room! 🎵"
			label.TextColor3 = Color3.fromRGB(255, 255, 0)
			label.TextScaled = true
			label.Font = Enum.Font.GothamBold
			label.Parent = notification

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 8)
			corner.Parent = label

			task.delay(3, function()
				if notification and notification.Parent then
					notification:Destroy()
				end
			end)
		end
	end

	print("[RickrollRoom] " .. player.Name .. " escaped the Rickroll!")
end

function RickrollRoom:CheckChatMessage(player, message)
	local lowerMessage = string.lower(message)

	if string.find(lowerMessage, "rickroll") then
		self:TeleportPlayer(player)
		return true
	end

	return false
end

return RickrollRoom
