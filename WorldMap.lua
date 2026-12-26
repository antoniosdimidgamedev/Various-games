--[[
	WorldMap: Multi-zone world builder with different sub-maps
	Features:
	- Arena Zone: Circular combat arena with ramps
	- Circuit Zone: Oval racing track with barriers
	- Desert Zone: Sandy terrain with rocks and cacti
	- SciFi Zone: Futuristic neon-lit track
	- Central Hub: Spawn point connecting all zones
	- Teleportation between zones
]]

local WorldMap = {}
WorldMap.__index = WorldMap

local ZoneTypes = {
	ARENA = "Arena",
	CIRCUIT = "Circuit",
	DESERT = "Desert",
	SCIFI = "SciFi",
	HUB = "Hub",
}

function WorldMap.new()
	local self = setmetatable({}, WorldMap)
	self.Zones = {}
	self.Teleporters = {}
	self.CurrentZone = ZoneTypes.HUB
	self.MapSize = 2000
	self.IsBuilt = false

	return self
end

function WorldMap:BuildWorld()
	if self.IsBuilt then return end

	self:CreateLighting()
	self:CreateSkybox()

	self:CreateHub()
	self:CreateArenaZone()
	self:CreateCircuitZone()
	self:CreateDesertZone()
	self:CreateSciFiZone()

	self:CreateBoundaryWalls()
	self:SetupTeleporters()

	self.IsBuilt = true
	print("[WorldMap] World built successfully!")
end

function WorldMap:CreateLighting()
	local lighting = game:GetService("Lighting")

	lighting.Ambient = Color3.fromRGB(80, 80, 80)
	lighting.Brightness = 1
	lighting.OutdoorAmbient = Color3.fromRGB(100, 100, 100)
	lighting.GlobalShadows = true
	lighting.Technology = Enum.Technology.Future

	if not lighting:FindFirstChild("Sunny") then
		local sun = Instance.new("ColorCorrectionEffect")
		sun.Name = "Sunny"
		sun.Saturation = 0.1
		sun.Contrast = 0.2
		sun.Brightness = 0
		sun.Color = Color3.fromRGB(255, 255, 240)
		sun.Parent = lighting
	end

	if not lighting:FindFirstChild("Blur") then
		local blur = Instance.new("BlurEffect")
		blur.Name = "Blur"
		blur.Size = 0
		blur.Parent = lighting
	end
end

function WorldMap:CreateSkybox()
	local sky = Instance.new("Sky")
	sky.Name = "CustomSky"
	sky.SkyboxBk = "rbxassetid://151澈000000"
	sky.SkyboxDn = "rbxassetid://1510000000"
	sky.SkyboxFt = "rbxassetid://15100"
	sky.SkyboxLf = "rbxassetid://151000"
	sky.SkyboxRt = "rbxassetid://1510000"
	sky.SkyboxUp = "rbxassetid://15100000"
	sky.CelestialBodiesVisible = true
	sky.Parent = game:GetService("Lighting")
end

function WorldMap:CreateHub()
	local hubModel = Instance.new("Model")
	hubModel.Name = "Hub_Zone"

	local ground = Instance.new("Part")
	ground.Name = "HubGround"
	ground.Size = Vector3.new(200, 10, 200)
	ground.Position = Vector3.new(0, 0, 0)
	ground.Anchored = true
	ground.CanCollide = true
	ground.Material = Enum.Material.SmoothPlastic
	ground.Color = Color3.fromRGB(100, 100, 120)
	ground.Parent = hubModel

	for x = -80, 80, 40 do
		for z = -80, 80, 40 do
			local tile = Instance.new("Part")
			tile.Name = "FloorTile"
			tile.Size = Vector3.new(38, 1, 38)
			tile.Position = Vector3.new(x, 5.5, z)
			tile.Anchored = true
			tile.CanCollide = false
			tile.Material = Enum.Material.Neon
			tile.Color = Color3.fromRGB(60, 60, 80)
			tile.Parent = hubModel

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 4)
			corner.Parent = tile
		end
	end

	local spawnPlatform = Instance.new("Part")
	spawnPlatform.Name = "SpawnPlatform"
	spawnPlatform.Size = Vector3.new(30, 2, 30)
	spawnPlatform.Position = Vector3.new(0, 12, 0)
	spawnPlatform.Anchored = true
	spawnPlatform.CanCollide = true
	spawnPlatform.Material = Enum.Material.Neon
	spawnPlatform.Color = Color3.fromRGB(50, 200, 100)
	spawnPlatform.Parent = hubModel

	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(100, 255, 150)
	glow.Brightness = 2
	glow.Range = 30
	glow.Parent = spawnPlatform

	local pillar1 = self:CreateHubPillar(Vector3.new(-20, 0, -20), Color3.fromRGB(255, 100, 100))
	local pillar2 = self:CreateHubPillar(Vector3.new(20, 0, -20), Color3.fromRGB(100, 255, 100))
	local pillar3 = self:CreateHubPillar(Vector3.new(-20, 0, 20), Color3.fromRGB(100, 100, 255))
	local pillar4 = self:CreateHubPillar(Vector3.new(20, 0, 20), Color3.fromRGB(255, 255, 100))

	pillar1.Parent = hubModel
	pillar2.Parent = hubModel
	pillar3.Parent = hubModel
	pillar4.Parent = hubModel

	local signModel = Instance.new("Model")
	signModel.Name = "ZoneSign"

	local signPole = Instance.new("Part")
	signPole.Name = "Pole"
	signPole.Size = Vector3.new(1, 30, 1)
	signPole.Position = Vector3.new(0, 20, -90)
	signPole.Anchored = true
	signPole.Material = Enum.Material.Metal
	signPole.Color = Color3.fromRGB(100, 100, 100)
	signPole.Parent = signModel

	local signBoard = Instance.new("Part")
	signBoard.Name = "Sign"
	signBoard.Size = Vector3.new(60, 20, 1)
	signBoard.Position = Vector3.new(0, 38, -90)
	signBoard.Anchored = true
	signBoard.Material = Enum.Material.Neon
	signBoard.Color = Color3.fromRGB(50, 200, 100)
	signBoard.Parent = signModel

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Size = UDim2.new(0, 80, 0, 30)
	billboardGui.StudsOffset = Vector3.new(0, 0, 0.5)
	billboardGui.Parent = signBoard

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, 0, 1, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = "TURBO WRECKAGE"
	titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLabel.TextScaled = true
	titleLabel.Font = Enum.Font.GothamBlack
	titleLabel.Parent = billboardGui

	signModel.Parent = hubModel

	hubModel.Parent = workspace

	table.insert(self.Zones, {
		Name = ZoneTypes.HUB,
		Model = hubModel,
		Position = Vector3.new(0, 0, 0),
		Bounds = { Min = Vector3.new(-100, 0, -100), Max = Vector3.new(100, 50, 100) }
	})
end

function WorldMap:CreateHubPillar(position, color)
	local pillar = Instance.new("Model")

	local base = Instance.new("Part")
	base.Name = "Base"
	base.Size = Vector3.new(8, 2, 8)
	base.Position = position + Vector3.new(0, 1, 0)
	base.Anchored = true
	base.Material = Enum.Material.Metal
	base.Color = Color3.fromRGB(80, 80, 100)
	base.Parent = pillar

	local column = Instance.new("Part")
	column.Name = "Column"
	column.Size = Vector3.new(6, 40, 6)
	column.Position = position + Vector3.new(0, 22, 0)
	column.Anchored = true
	column.Material = Enum.Material.Metal
	column.Color = Color3.fromRGB(100, 100, 120)
	column.Parent = pillar

	local top = Instance.new("Part")
	top.Name = "Top"
	top.Size = Vector3.new(8, 2, 8)
	top.Position = position + Vector3.new(0, 44, 0)
	top.Anchored = true
	top.Material = Enum.Material.Neon
	top.Color = color
	top.Parent = pillar

	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = 3
	light.Range = 20
	light.Parent = top

	return pillar
end

function WorldMap:CreateArenaZone()
	local arenaModel = Instance.new("Model")
	arenaModel.Name = "Arena_Zone"

	local basePlate = Instance.new("Part")
	basePlate.Name = "ArenaFloor"
	basePlate.Size = Vector3.new(400, 5, 400)
	basePlate.Position = Vector3.new(400, 0, 0)
	basePlate.Anchored = true
	basePlate.CanCollide = true
	basePlate.Material = Enum.Material.Concrete
	basePlate.Color = Color3.fromRGB(80, 80, 90)
	basePlate.Parent = arenaModel

	for angle = 0, math.pi * 2, math.pi / 8 do
		local x = 400 + math.cos(angle) * 180
		local z = math.sin(angle) * 180

		local pillar = Instance.new("Part")
		pillar.Name = "ArenaPillar_" .. angle
		pillar.Size = Vector3.new(10, 30, 10)
		pillar.Position = Vector3.new(x, 17.5, z)
		pillar.Anchored = true
		pillar.Material = Enum.Material.Brick
		pillar.Color = Color3.fromRGB(120, 60, 60)
		pillar.Parent = arenaModel

		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 100, 100)
		light.Brightness = 2
		light.Range = 25
		light.Parent = pillar
	end

	for i = 1, 4 do
		local ramp = Instance.new("Part")
		ramp.Name = "Ramp_" .. i
		ramp.Size = Vector3.new(40, 2, 60)
		ramp.Anchored = true
		ramp.CanCollide = true
		ramp.Material = Enum.Material.Metal
		ramp.Color = Color3.fromRGB(100, 100, 120)
		ramp.Parent = arenaModel

		local angle = (i - 1) * math.pi / 2
		local distance = 100
		ramp.CFrame = CFrame.new(
			400 + math.cos(angle) * distance,
			5 + (i % 2 == 0 and 15 or 0),
			math.sin(angle) * distance
		) * CFrame.Angles(math.rad(i % 2 == 0 and 20 or -20), angle, 0)

		local rampSurface = Instance.new("SurfaceGui")
		rampSurface.Face = Enum.NormalId.Top
		rampSurface.Parent = ramp

		local warningLabel = Instance.new("TextLabel")
		warningLabel.Size = UDim2.new(0.8, 0, 0.8, 0)
		warningLabel.Position = UDim2.new(0.1, 0, 0.1, 0)
		warningLabel.BackgroundTransparency = 1
		warningLabel.Text = "DANGER"
		warningLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
		warningLabel.TextScaled = true
		warningLabel.Font = Enum.Font.GothamBlack
		warningLabel.Parent = rampSurface
	end

	local centerPlatform = Instance.new("Part")
	centerPlatform.Name = "CenterPlatform"
	centerPlatform.Size = Vector3.new(50, 10, 50)
	centerPlatform.Position = Vector3.new(400, 15, 0)
	centerPlatform.Anchored = true
	centerPlatform.Material = Enum.Material.Neon
	centerPlatform.Color = Color3.fromRGB(200, 50, 50)
	centerPlatform.Parent = arenaModel

	local glow1 = Instance.new("PointLight")
	glow1.Color = Color3.fromRGB(255, 100, 100)
	glow1.Brightness = 3
	glow1.Range = 50
	glow1.Parent = centerPlatform

	for i = 1, 8 do
		local debris = Instance.new("Part")
		debris.Name = "Debris_" .. i
		debris.Size = Vector3.new(math.random(5, 15), math.random(3, 8), math.random(5, 15))
		debris.Position = Vector3.new(
			400 + math.random(-150, 150),
			debris.Size.Y / 2,
			math.random(-150, 150)
		)
		debris.Anchored = true
		debris.Material = Enum.Material.Concrete
		debris.Color = Color3.fromRGB(60, 60, 70)
		debris.Parent = arenaModel
	end

	local obstacles = {}
	for i = 1, 12 do
		local obstacle = Instance.new("Part")
		obstacle.Name = "Obstacle_" .. i
		obstacle.Size = Vector3.new(8, 12, 8)
		obstacle.Position = Vector3.new(
			400 + math.random(-140, 140),
			11,
			math.random(-140, 140)
		)
		obstacle.Anchored = true
		obstacle.Material = Enum.Material.CorrodedMetal
		obstacle.Color = Color3.fromRGB(80, 40, 40)
		obstacle.Parent = arenaModel
		table.insert(obstacles, obstacle)
	end

	arenaModel.Parent = workspace

	table.insert(self.Zones, {
		Name = ZoneTypes.ARENA,
		Model = arenaModel,
		Position = Vector3.new(400, 0, 0),
		Bounds = { Min = Vector3.new(200, 0, -200), Max = Vector3.new(600, 50, 200) }
	})
end

function WorldMap:CreateCircuitZone()
	local circuitModel = Instance.new("Model")
	circuitModel.Name = "Circuit_Zone"

	local ground = Instance.new("Part")
	ground.Name = "CircuitGround"
	ground.Size = Vector3.new(600, 5, 400)
	ground.Position = Vector3.new(-400, 0, 0)
	ground.Anchored = true
	ground.Material = Enum.Material.Asphalt
	ground.Color = Color3.fromRGB(40, 40, 50)
	ground.Parent = circuitModel

	local trackWidth = 40
	local trackSegments = 32
	local trackRadiusX = 200
	local trackRadiusZ = 100

	for i = 1, trackSegments do
		local angle = (i / trackSegments) * math.pi * 2
		local x = -400 + math.cos(angle) * trackRadiusX
		local z = math.sin(angle) * trackRadiusZ

		local trackPart = Instance.new("Part")
		trackPart.Name = "Track_" .. i
		trackPart.Size = Vector3.new(trackWidth + 10, 2, trackWidth + 10)
		trackPart.Position = Vector3.new(x, 3, z)
		trackPart.Anchored = true
		trackPart.Material = Enum.Material.Concrete
		trackPart.Color = Color3.fromRGB(50, 50, 60)
		trackPart.Parent = circuitModel
	end

	for i = 1, trackSegments, 2 do
		local angle = (i / trackSegments) * math.pi * 2
		local x = -400 + math.cos(angle) * (trackRadiusX + trackWidth/2 + 5)
		local z = math.sin(angle) * (trackRadiusZ + trackWidth/2 + 5)

		local barrier = Instance.new("Part")
		barrier.Name = "Barrier_" .. i
		barrier.Size = Vector3.new(3, 8, 8)
		barrier.Position = Vector3.new(x, 7, z)
		barrier.Anchored = true
		barrier.Material = Enum.Material.Concrete
		barrier.Color = Color3.fromRGB(255, 255, 255)
		barrier.Parent = circuitModel
	end

	for i = 1, trackSegments, 2 do
		local angle = (i / trackSegments) * math.pi * 2
		local x = -400 + math.cos(angle) * (trackRadiusX - trackWidth/2 - 5)
		local z = math.sin(angle) * (trackRadiusZ - trackWidth/2 - 5)

		local barrier = Instance.new("Part")
		barrier.Name = "InnerBarrier_" .. i
		barrier.Size = Vector3.new(3, 8, 8)
		barrier.Position = Vector3.new(x, 7, z)
		barrier.Anchored = true
		barrier.Material = Enum.Material.Concrete
		barrier.Color = Color3.fromRGB(255, 255, 255)
		barrier.Parent = circuitModel
	end

	for i = 1, 4 do
		local grandstand = Instance.new("Part")
		grandstand.Name = "Grandstand_" .. i
		grandstand.Size = Vector3.new(100, 30, 20)
		grandstand.Anchored = true
		grandstand.Material = Enum.Material.Metal
		grandstand.Color = Color3.fromRGB(80, 80, 100)
		grandstand.Parent = circuitModel

		local seats = {}
		for row = 1, 10 do
			for col = 1, 20 do
				local seat = Instance.new("Part")
				seat.Name = "Seat_" .. row .. "_" .. col
				seat.Size = Vector3.new(4, 1, 4)
				seat.Anchored = true
				seat.Material = Enum.Material.SmoothPlastic
				seat.Color = row % 2 == 0 and Color3.fromRGB(200, 50, 50) or Color3.fromRGB(50, 50, 200)
				seat.Parent = grandstand

				seat.CFrame = CFrame.new(
					-400 + (i == 1 and -trackRadiusX - 60 or i == 2 and trackRadiusX + 60 or 0),
					3 + row * 2.5,
					(i == 3 and trackRadiusZ + 60 or i == 4 and -trackRadiusZ - 60 or 0) + (col - 10) * 5
				) * CFrame.Angles(0, i == 1 and math.rad(90) or i == 2 and -math.rad(90) or i == 3 and 0 or math.rad(180), 0)
			end
		end
	end

	local startLine = Instance.new("Part")
	startLine.Name = "StartLine"
	startLine.Size = Vector3.new(trackWidth, 1, 5)
	startLine.Position = Vector3.new(-400 + trackRadiusX, 3.5, 0)
	startLine.Anchored = true
	startLine.Material = Enum.Material.Neon
	startLine.Color = Color3.fromRGB(255, 215, 0)
	startLine.Parent = circuitModel

	local checkeredPattern = Instance.new("Decal")
	checkeredPattern.Face = Enum.NormalId.Top
	checkeredPattern.Texture = "rbxassetid://6023426925"
	checkeredPattern.Parent = startLine

	local finishArch = Instance.new("Part")
	finishArch.Name = "FinishArch"
	finishArch.Size = Vector3.new(trackWidth + 20, 40, 5)
	finishArch.Position = Vector3.new(-400 + trackRadiusX, 22, 0)
	finishArch.Anchored = true
	finishArch.Material = Enum.Material.Neon
	finishArch.Color = Color3.fromRGB(255, 215, 0)
	finishArch.Parent = circuitModel

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Size = UDim2.new(1, 0, 0.5, 0)
	billboardGui.StudsOffset = Vector3.new(0, 22, 0)
	billboardGui.Parent = finishArch

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "CIRCUIT"
	label.TextColor3 = Color3.fromRGB(0, 0, 0)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = billboardGui

	for i = 1, 6 do
		local flag = Instance.new("Part")
		flag.Name = "Flag_" .. i
		flag.Size = Vector3.new(0.5, 15, 10)
		flag.Position = Vector3.new(-400 + trackRadiusX + (i - 3.5) * 8, 15, 15)
		flag.Anchored = true
		flag.Material = Enum.Material.Neon
		flag.Color = i % 2 == 0 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 0, 0)
		flag.Parent = circuitModel
	end

	circuitModel.Parent = workspace

	table.insert(self.Zones, {
		Name = ZoneTypes.CIRCUIT,
		Model = circuitModel,
		Position = Vector3.new(-400, 0, 0),
		Bounds = { Min = Vector3.new(-600, 0, -200), Max = Vector3.new(-200, 50, 200) }
	})
end

function WorldMap:CreateDesertZone()
	local desertModel = Instance.new("Model")
	desertModel.Name = "Desert_Zone"

	local ground = Instance.new("Part")
	ground.Name = "DesertGround"
	ground.Size = Vector3.new(500, 10, 500)
	ground.Position = Vector3.new(0, 0, -450)
	ground.Anchored = true
	ground.Material = Enum.Material.Slate
	ground.Color = Color3.fromRGB(180, 140, 80)
	ground.Parent = desertModel

	for i = 1, 50 do
		local dune = Instance.new("Part")
		dune.Name = "Dune_" .. i
		dune.Size = Vector3.new(math.random(30, 80), math.random(5, 20), math.random(30, 80))
		dune.Position = Vector3.new(
			math.random(-200, 200),
			dune.Size.Y / 2,
			-450 + math.random(-200, 200)
		)
		dune.Anchored = true
		dune.Material = Enum.Material.Sand
		dune.Color = Color3.fromRGB(180 + math.random(-20, 20), 140 + math.random(-20, 20), 80 + math.random(-20, 20))
		dune.Parent = desertModel
	end

	for i = 1, 40 do
		local rock = Instance.new("Part")
		rock.Name = "Rock_" .. i
		rock.Size = Vector3.new(math.random(3, 10), math.random(3, 15), math.random(3, 10))
		rock.Position = Vector3.new(
			math.random(-200, 200),
			rock.Size.Y / 2,
			-450 + math.random(-200, 200)
		)
		rock.Anchored = true
		rock.Material = Enum.Material.Cobblestone
		rock.Color = Color3.fromRGB(100, 80, 60)
		rock.Parent = desertModel
	end

	for i = 1, 30 do
		local cactus = self:CreateCactus()
		cactus.Name = "Cactus_" .. i
		cactus:SetPrimaryCFrame(CFrame.new(
			math.random(-200, 200),
			0,
			-450 + math.random(-200, 200)
		))
		cactus.Parent = desertModel
	end

	local rockFormation1 = Instance.new("Model")
	rockFormation1.Name = "RockFormation1"

	for i = 1, 5 do
		local rock = Instance.new("Part")
		rock.Name = "FormationRock_" .. i
		rock.Size = Vector3.new(math.random(10, 25), math.random(15, 40), math.random(10, 25))
		rock.Position = Vector3.new(-150 + i * 15, rock.Size.Y / 2, -550)
		rock.Anchored = true
		rock.Material = Enum.Material.Cobblestone
		rock.Color = Color3.fromRGB(120, 100, 80)
		rock.Parent = rockFormation1
	end
	rockFormation1.Parent = desertModel

	local ancientTemple = self:CreateAncientTemple()
	ancientTemple.Name = "AncientTemple"
	ancientTemple:SetPrimaryCFrame(CFrame.new(100, 0, -400))
	ancientTemple.Parent = desertModel

	local oasis = Instance.new("Model")
	oasis.Name = "Oasis"

	local pool = Instance.new("Part")
	pool.Name = "Pool"
	pool.Shape = Enum.PartType.Cylinder
	pool.Size = Vector3.new(30, 2, 30)
	pool.Position = Vector3.new(-50, 2, -300)
	pool.Anchored = true
	pool.Material = Enum.Material.Water
	pool.Color = Color3.fromRGB(50, 150, 200)
	pool.Transparency = 0.3
	pool.Parent = oasis

	local palm1 = self:CreatePalmTree()
	palm1.Name = "PalmTree1"
	palm1:SetPrimaryCFrame(CFrame.new(-30, 0, -280))
	palm1.Parent = oasis

	local palm2 = self:CreatePalmTree()
	palm2.Name = "PalmTree2"
	palm2:SetPrimaryCFrame(CFrame.new(-70, 0, -280))
	palm2.Parent = oasis

	local palm3 = self:CreatePalmTree()
	palm3.Name = "PalmTree3"
	palm3:SetPrimaryCFrame(CFrame.new(-50, 0, -320))
	palm3.Parent = oasis

	oasis.Parent = desertModel

	for i = 1, 20 do
		local tumbleweed = Instance.new("Part")
		tumbleweed.Name = "Tumbleweed_" .. i
		tumbleweed.Shape = Enum.PartType.Ball
		tumbleweed.Size = Vector3.new(3, 3, 3)
		tumbleweed.Position = Vector3.new(
			math.random(-200, 200),
			2,
			-450 + math.random(-200, 200)
		)
		tumbleweed.Anchored = true
		tumbleweed.Material = Enum.Material.Wood
		tumbleweed.Color = Color3.fromRGB(139, 90, 43)
		tumbleweed.Parent = desertModel
	end

	desertModel.Parent = workspace

	table.insert(self.Zones, {
		Name = ZoneTypes.DESERT,
		Model = desertModel,
		Position = Vector3.new(0, 0, -450),
		Bounds = { Min = Vector3.new(-250, 0, -650), Max = Vector3.new(250, 50, -250) }
	})
end

function WorldMap:CreateCactus()
	local cactus = Instance.new("Model")

	local trunk = Instance.new("Part")
	trunk.Name = "Trunk"
	trunk.Size = Vector3.new(3, 15, 3)
	trunk.Position = Vector3.new(0, 7.5, 0)
	trunk.Anchored = true
	trunk.Material = Enum.Material.SmoothPlastic
	trunk.Color = Color3.fromRGB(50, 120, 50)
	trunk.Parent = cactus

	local arm1 = Instance.new("Part")
	arm1.Name = "Arm1"
	arm1.Size = Vector3.new(2.5, 8, 2.5)
	arm1.Position = Vector3.new(3, 8, 0)
	arm1.Anchored = true
	arm1.Material = Enum.Material.SmoothPlastic
	arm1.Color = Color3.fromRGB(50, 120, 50)
	arm1.Parent = cactus

	local arm2 = Instance.new("Part")
	arm2.Name = "Arm2"
	arm2.Size = Vector3.new(2.5, 8, 2.5)
	arm2.Position = Vector3.new(-3, 10, 0)
	arm2.Anchored = true
	arm2.Material = Enum.Material.SmoothPlastic
	arm2.Color = Color3.fromRGB(50, 120, 50)
	arm2.Parent = cactus

	return cactus
end

function WorldMap:CreatePalmTree()
	local palm = Instance.new("Model")

	local trunk = Instance.new("Part")
	trunk.Name = "Trunk"
	trunk.Size = Vector3.new(2, 20, 2)
	trunk.Anchored = true
	trunk.Material = Enum.Material.Wood
	trunk.Color = Color3.fromRGB(139, 90, 43)
	trunk.Parent = palm

	for i = 1, 8 do
		local frond = Instance.new("Part")
		frond.Name = "Frond_" .. i
		frond.Size = Vector3.new(15, 0.5, 3)
		frond.Anchored = true
		frond.Material = Enum.Material.Grass
		frond.Color = Color3.fromRGB(34, 139, 34)
		frond.Parent = palm

		local angle = (i - 1) * math.pi / 4
		frond.CFrame = CFrame.new(0, 18, 0) * CFrame.Angles(0, angle, math.rad(-60)) * CFrame.new(7, 0, 0)
	end

	return palm
end

function WorldMap:CreateAncientTemple()
	local temple = Instance.new("Model")

	local base = Instance.new("Part")
	base.Name = "Base"
	base.Size = Vector3.new(60, 5, 60)
	base.Anchored = true
	base.Material = Enum.Material.Sandstone
	base.Color = Color3.fromRGB(200, 180, 140)
	base.Parent = temple

	local pillarPositions = {
		Vector3.new(-25, 0, -25),
		Vector3.new(25, 0, -25),
		Vector3.new(-25, 0, 25),
		Vector3.new(25, 0, 25),
		Vector3.new(0, 0, -25),
		Vector3.new(0, 0, 25),
		Vector3.new(-25, 0, 0),
		Vector3.new(25, 0, 0),
	}

	for i, pos in ipairs(pillarPositions) do
		local pillar = Instance.new("Part")
		pillar.Name = "Pillar_" .. i
		pillar.Size = Vector3.new(5, 25, 5)
		pillar.Position = pos + Vector3.new(0, 15, 0)
		pillar.Anchored = true
		pillar.Material = Enum.Material.Sandstone
		pillar.Color = Color3.fromRGB(180, 160, 120)
		pillar.Parent = temple
	end

	local roof = Instance.new("Part")
	roof.Name = "Roof"
	roof.Size = Vector3.new(70, 5, 70)
	roof.Position = Vector3.new(0, 32.5, 0)
	roof.Anchored = true
	roof.Material = Enum.Material.Sandstone
	roof.Color = Color3.fromRGB(220, 200, 160)
	roof.Parent = temple

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 200, 100)
	light.Brightness = 3
	light.Range = 40
	light.Parent = roof

	return temple
end

function WorldMap:CreateSciFiZone()
	local scifiModel = Instance.new("Model")
	scifiModel.Name = "SciFi_Zone"

	local ground = Instance.new("Part")
	ground.Name = "SciFiGround"
	ground.Size = Vector3.new(400, 5, 400)
	ground.Position = Vector3.new(0, 0, 400)
	ground.Anchored = true
	ground.Material = Enum.Material.Glass
	ground.Color = Color3.fromRGB(20, 20, 40)
	ground.Transparency = 0.5
	ground.Parent = scifiModel

	for x = -180, 180, 20 do
		for z = -180, 180, 20 do
			local gridLine = Instance.new("Part")
			gridLine.Name = "GridLine"
			gridLine.Size = Vector3.new(2, 0.5, 380)
			gridLine.Position = Vector3.new(x, 3, 400)
			gridLine.Anchored = true
			gridLine.Material = Enum.Material.Neon
			gridLine.Color = Color3.fromRGB(0, 100, 255)
			gridLine.Transparency = 0.7
			gridLine.Parent = scifiModel
		end
	end

	for z = -180, 180, 20 do
		for x = -180, 180, 20 do
			local gridLine = Instance.new("Part")
			gridLine.Name = "GridLine"
			gridLine.Size = Vector3.new(380, 0.5, 2)
			gridLine.Position = Vector3.new(0, 3, 400 + z)
			gridLine.Anchored = true
			gridLine.Material = Enum.Material.Neon
			gridLine.Color = Color3.fromRGB(0, 100, 255)
			gridLine.Transparency = 0.7
			gridLine.Parent = scifiModel
		end
	end

	local trackPath = {
		Vector3.new(0, 5, 250),
		Vector3.new(-150, 5, 250),
		Vector3.new(-150, 5, 550),
		Vector3.new(150, 5, 550),
		Vector3.new(150, 5, 250),
		Vector3.new(0, 5, 250),
	}

	for i = 1, #trackPath do
		local pathPart = Instance.new("Part")
		pathPart.Name = "SciFiTrack_" .. i
		pathPart.Size = Vector3.new(30, 1, 30)
		pathPart.Position = trackPath[i]
		pathPart.Anchored = true
		pathPart.Material = Enum.Material.Neon
		pathPart.Color = Color3.fromRGB(0, 200, 255)
		pathPart.Transparency = 0.3
		pathPart.Parent = scifiModel
	end

	for i = 1, 20 do
		local tower = Instance.new("Part")
		tower.Name = "SciFiTower_" .. i
		tower.Size = Vector3.new(8, 60, 8)
		tower.Anchored = true
		tower.Material = Enum.Material.Metal
		tower.Color = Color3.fromRGB(30, 30, 60)
		tower.Parent = scifiModel

		local x = math.random(-170, 170)
		local z = 400 + math.random(-170, 170)
		tower.CFrame = CFrame.new(x, 32.5, z)

		local neonRing = Instance.new("Part")
		neonRing.Name = "NeonRing"
		neonRing.Shape = Enum.PartType.Cylinder
		neonRing.Size = Vector3.new(10, 1, 10)
		neonRing.CFrame = CFrame.new(x, 60, z) * CFrame.Angles(math.rad(90), 0, 0)
		neonRing.Anchored = true
		neonRing.Material = Enum.Material.Neon
		neonRing.Color = Color3.fromRGB(0, 255, 255)
		neonRing.Parent = scifiModel

		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(0, 255, 255)
		glow.Brightness = 2
		glow.Range = 30
		glow.Parent = neonRing
	end

	local hologram1 = self:CreateHologramDisplay()
	hologram1.Name = "HoloDisplay1"
	hologram1:SetPrimaryCFrame(CFrame.new(-160, 0, 400))
	hologram1.Parent = scifiModel

	local hologram2 = self:CreateHologramDisplay()
	hologram2.Name = "HoloDisplay2"
	hologram2:SetPrimaryCFrame(CFrame.new(160, 0, 400))
	hologram2.Parent = scifiModel

	local portal1 = Instance.new("Part")
	portal1.Name = "Portal"
	portal1.Shape = Enum.PartType.Cylinder
	portal1.Size = Vector3.new(40, 5, 40)
	portal1.Position = Vector3.new(0, 10, 400)
	portal1.Anchored = true
	portal1.Material = Enum.Material.Neon
	portal1.Color = Color3.fromRGB(255, 0, 255)
	portal1.Transparency = 0.3
	portal1.Parent = scifiModel

	local portalGlow = Instance.new("PointLight")
	portalGlow.Color = Color3.fromRGB(255, 0, 255)
	portalGlow.Brightness = 5
	portalGlow.Range = 60
	portalGlow.Parent = portal1

	local forceField = Instance.new("ForceField")
	forceField.Name = "ForceField"
	forceField.Visible = true
	forceField.Parent = portal1

	for i = 1, 8 do
		local floatingPlatform = Instance.new("Part")
		floatingPlatform.Name = "FloatingPlatform_" .. i
		floatingPlatform.Size = Vector3.new(15, 2, 15)
		floatingPlatform.Position = Vector3.new(
			math.cos((i - 1) * math.pi / 4) * 100,
			15 + math.sin((i - 1) * math.pi / 4) * 5,
			400 + math.sin((i - 1) * math.pi / 4) * 100
		)
		floatingPlatform.Anchored = true
		floatingPlatform.Material = Enum.Material.Neon
		floatingPlatform.Color = Color3.fromRGB(100, 0, 255)
		floatingPlatform.Parent = scifiModel
	end

	scifiModel.Parent = workspace

	table.insert(self.Zones, {
		Name = ZoneTypes.SCIFI,
		Model = scifiModel,
		Position = Vector3.new(0, 0, 400),
		Bounds = { Min = Vector3.new(-200, 0, 200), Max = Vector3.new(200, 100, 600) }
	})
end

function WorldMap:CreateHologramDisplay()
	local display = Instance.new("Model")

	local base = Instance.new("Part")
	base.Name = "Base"
	base.Size = Vector3.new(20, 2, 20)
	base.Position = Vector3.new(0, 1, 0)
	base.Anchored = true
	base.Material = Enum.Material.Metal
	base.Color = Color3.fromRGB(40, 40, 60)
	base.Parent = display

	local column = Instance.new("Part")
	column.Name = "Column"
	column.Size = Vector3.new(5, 20, 5)
	column.Position = Vector3.new(0, 12, 0)
	column.Anchored = true
	column.Material = Enum.Material.Metal
	column.Color = Color3.fromRGB(30, 30, 50)
	column.Parent = display

	local hologram = Instance.new("Part")
	hologram.Name = "Hologram"
	hologram.Shape = Enum.PartType.Ball
	hologram.Size = Vector3.new(15, 15, 15)
	hologram.Position = Vector3.new(0, 30, 0)
	hologram.Anchored = true
	hologram.Material = Enum.Material.Neon
	hologram.Color = Color3.fromRGB(0, 255, 255)
	hologram.Transparency = 0.5
	hologram.Parent = display

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(0, 255, 255))
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Lifetime = NumberRange.new(1, 2)
	particleEmitter.Rate = 50
	particleEmitter.Speed = NumberRange.new(2, 5)
	particleEmitter.SpreadAngle = Vector2.new(360, 360)
	particleEmitter.Parent = hologram

	return display
end

function WorldMap:CreateBoundaryWalls()
	local wallHeight = 100
	local mapRadius = self.MapSize / 2

	local wallMaterial = Enum.Material.Concrete
	local wallColor = Color3.fromRGB(60, 60, 80)

	local northWall = Instance.new("Part")
	northWall.Name = "BoundaryWall_North"
	northWall.Size = Vector3.new(self.MapSize * 1.5, wallHeight, 10)
	northWall.Position = Vector3.new(0, wallHeight / 2, mapRadius)
	northWall.Anchored = true
	northWall.Material = wallMaterial
	northWall.Color = wallColor
	northWall.Parent = workspace

	local southWall = Instance.new("Part")
	southWall.Name = "BoundaryWall_South"
	southWall.Size = Vector3.new(self.MapSize * 1.5, wallHeight, 10)
	southWall.Position = Vector3.new(0, wallHeight / 2, -mapRadius)
	southWall.Anchored = true
	southWall.Material = wallMaterial
	southWall.Color = wallColor
	southWall.Parent = workspace

	local eastWall = Instance.new("Part")
	eastWall.Name = "BoundaryWall_East"
	eastWall.Size = Vector3.new(10, wallHeight, self.MapSize * 1.5)
	eastWall.Position = Vector3.new(mapRadius, wallHeight / 2, 0)
	eastWall.Anchored = true
	eastWall.Material = wallMaterial
	eastWall.Color = wallColor
	eastWall.Parent = workspace

	local westWall = Instance.new("Part")
	westWall.Name = "BoundaryWall_West"
	westWall.Size = Vector3.new(10, wallHeight, self.MapSize * 1.5)
	westWall.Position = Vector3.new(-mapRadius, wallHeight / 2, 0)
	westWall.Anchored = true
	westWall.Material = wallMaterial
	westWall.Color = wallColor
	westWall.Parent = workspace
end

function WorldMap:SetupTeleporters()
	local teleporterData = {
		{ From = ZoneTypes.HUB, To = ZoneTypes.ARENA, Position = Vector3.new(80, 10, 0), Target = Vector3.new(250, 5, 0) },
		{ From = ZoneTypes.HUB, To = ZoneTypes.CIRCUIT, Position = Vector3.new(0, 10, -80), Target = Vector3.new(-250, 5, 0) },
		{ From = ZoneTypes.HUB, To = ZoneTypes.DESERT, Position = Vector3.new(-80, 10, 0), Target = Vector3.new(0, 5, -400) },
		{ From = ZoneTypes.HUB, To = ZoneTypes.SCIFI, Position = Vector3.new(0, 10, 80), Target = Vector3.new(0, 5, 250) },
		{ From = ZoneTypes.ARENA, To = ZoneTypes.HUB, Position = Vector3.new(250, 5, 0), Target = Vector3.new(80, 10, 0) },
		{ From = ZoneTypes.CIRCUIT, To = ZoneTypes.HUB, Position = Vector3.new(-250, 5, 0), Target = Vector3.new(0, 10, -80) },
		{ From = ZoneTypes.DESERT, To = ZoneTypes.HUB, Position = Vector3.new(0, 5, -400), Target = Vector3.new(-80, 10, 0) },
		{ From = ZoneTypes.SCIFI, To = ZoneTypes.HUB, Position = Vector3.new(0, 5, 250), Target = Vector3.new(0, 10, 80) },
	}

	for i, data in ipairs(teleporterData) do
		local teleporter = Instance.new("Part")
		teleporter.Name = "Teleporter_" .. data.From .. "_to_" .. data.To
		teleporter.Size = Vector3.new(15, 1, 15)
		teleporter.Position = data.Position
		teleporter.Anchored = true
		teleporter.Material = Enum.Material.Neon
		teleporter.Color = self:GetZoneColor(data.To)
		teleporter.Transparency = 0.5
		teleporter.CanCollide = false
		teleporter.Parent = workspace

		local zoneLabel = Instance.new("BillboardGui")
		zoneLabel.Size = UDim2.new(2, 0, 1, 0)
		zoneLabel.StudsOffset = Vector3.new(0, 10, 0)
		zoneLabel.Parent = teleporter

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.Text = "TO: " .. data.To
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.TextScaled = true
		label.Font = Enum.Font.GothamBold
		label.Parent = zoneLabel

		local trigger = Instance.new("ClickDetector")
		trigger.MaxActivationDistance = 20
		trigger.Parent = teleporter

		trigger.MouseClick:Connect(function(player)
			self:TeleportPlayer(player, data.Target)
		end)

		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://5360251720"
		sound.Volume = 0.3
		sound.Parent = teleporter

		table.insert(self.Teleporters, {
			Teleporter = teleporter,
			From = data.From,
			To = data.To,
			Target = data.Target,
		})
	end
end

function WorldMap:GetZoneColor(zoneName)
	local colors = {
		[ZoneTypes.ARENA] = Color3.fromRGB(255, 100, 100),
		[ZoneTypes.CIRCUIT] = Color3.fromRGB(255, 255, 100),
		[ZoneTypes.DESERT] = Color3.fromRGB(255, 200, 100),
		[ZoneTypes.SCIFI] = Color3.fromRGB(100, 100, 255),
		[ZoneTypes.HUB] = Color3.fromRGB(100, 255, 100),
	}
	return colors[zoneName] or Color3.fromRGB(255, 255, 255)
end

function WorldMap:TeleportPlayer(player, targetPosition)
	local character = player.Character
	if character then
		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then
			humanoidRootPart.CFrame = CFrame.new(targetPosition + Vector3.new(0, 5, 0))

			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://5360251720"
			sound.Volume = 0.5
			sound.Parent = humanoidRootPart
			sound:Play()

			print("[WorldMap] Teleported " .. player.Name .. " to " .. tostring(targetPosition))
		end
	end
end

function WorldMap:GetZoneAtPosition(position)
	for _, zone in ipairs(self.Zones) do
		if position.X >= zone.Bounds.Min.X and position.X <= zone.Bounds.Max.X and
		   position.Z >= zone.Bounds.Min.Z and position.Z <= zone.Bounds.Max.Z then
			return zone
		end
	end
	return self.Zones[1]
end

function WorldMap:GetSpawnPosition(zoneName)
	local spawnPositions = {
		[ZoneTypes.HUB] = Vector3.new(0, 15, 0),
		[ZoneTypes.ARENA] = Vector3.new(400, 10, 0),
		[ZoneTypes.CIRCUIT] = Vector3.new(-400 + 200, 10, 0),
		[ZoneTypes.DESERT] = Vector3.new(0, 10, -450),
		[ZoneTypes.SCIFI] = Vector3.new(0, 10, 400),
	}
	return spawnPositions[zoneName] or Vector3.new(0, 15, 0)
end

function WorldMap:GetAllZones()
	return self.Zones
end

function WorldMap:Destroy()
	for _, zone in ipairs(self.Zones) do
		if zone.Model and zone.Model.Parent then
			zone.Model:Destroy()
		end
	end

	for _, teleporter in ipairs(self.Teleporters) do
		if teleporter.Teleporter and teleporter.Teleporter.Parent then
			teleporter.Teleporter:Destroy()
		end
	end

	self.Zones = {}
	self.Teleporters = {}
	self.IsBuilt = false
end

return WorldMap
