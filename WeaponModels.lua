--[[
	WeaponModels: 3D models for all weapon types
	Features:
	- Projectile models
	- Mine models
	- Grenade models
	- Nuke models
	- Ram/boost effects
	- EMP effect models
]]

local WeaponModels = {}
WeaponModels.__index = WeaponModels

function WeaponModels.new()
	local self = setmetatable({}, WeaponModels)
	return self
end

function WeaponModels:CreateProjectile(position, direction, shooter)
	local model = Instance.new("Model")
	model.Name = "Projectile_Model"

	local core = Instance.new("Part")
	core.Name = "Core"
	core.Shape = Enum.PartType.Cylinder
	core.Size = Vector3.new(0.8, 2, 0.8)
	core.CFrame = CFrame.new(position) * CFrame.Angles(0, math.atan2(-direction.X, -direction.Z), 0)
	core.Anchored = false
	core.CanCollide = false
	core.Material = Enum.Material.Neon
	core.Color = Color3.fromRGB(255, 255, 100)
	core.Parent = model

	local glow1 = Instance.new("PointLight")
	glow1.Color = Color3.fromRGB(255, 200, 50)
	glow1.Brightness = 2
	glow1.Range = 8
	glow1.Parent = core

	local tip = Instance.new("Part")
	tip.Name = "Tip"
	tip.Shape = Enum.PartType.Cylinder
	tip.Size = Vector3.new(0.6, 1, 0.6)
	tip.CFrame = CFrame.new(position) * CFrame.Angles(0, math.atan2(-direction.X, -direction.Z), 0) * CFrame.new(0, 0, -1.5)
	tip.Anchored = false
	tip.CanCollide = false
	tip.Material = Enum.Material.Neon
	tip.Color = Color3.fromRGB(255, 100, 50)
	tip.Parent = model

	local trail = Instance.new("Trail")
	trail.Lifetime = 0.5
	trail.MinLength = 0.5
	trail.Transparency = NumberSequence.new(0.5, 1)
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 200, 50))
	trail.FaceCamera = true
	trail.Parent = core

	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Velocity = direction * 200
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Parent = core

	model.Parent = workspace

	task.delay(3, function()
		if model and model.Parent then
			model:Destroy()
		end
	end)

	return model
end

function WeaponModels:CreateMine(position, owner)
	local model = Instance.new("Model")
	model.Name = "Mine_Model"

	local base = Instance.new("Part")
	base.Name = "Base"
	base.Shape = Enum.PartType.Cylinder
	base.Size = Vector3.new(3, 0.8, 3)
	base.Position = position + Vector3.new(0, 0.5, 0)
	base.Anchored = true
	base.CanCollide = true
	base.Material = Enum.Material.CorrodedMetal
	base.Color = Color3.fromRGB(80, 30, 30)
	base.Parent = model

	local top = Instance.new("Part")
	top.Name = "Top"
	top.Shape = Enum.PartType.Cylinder
	top.Size = Vector3.new(2.5, 0.5, 2.5)
	top.Position = position + Vector3.new(0, 1, 0)
	top.Anchored = true
	top.Material = Enum.Material.Neon
	top.Color = Color3.fromRGB(255, 0, 0)
	top.Parent = model

	local indicator = Instance.new("Part")
	indicator.Name = "Indicator"
	indicator.Shape = Enum.PartType.Ball
	indicator.Size = Vector3.new(0.8, 0.8, 0.8)
	indicator.Position = position + Vector3.new(0, 1.5, 0)
	indicator.Anchored = true
	indicator.Material = Enum.Material.Neon
	indicator.Color = Color3.fromRGB(255, 0, 0)
	indicator.Parent = model

	local pulseLight = Instance.new("PointLight")
	pulseLight.Name = "PulseLight"
	pulseLight.Color = Color3.fromRGB(255, 0, 0)
	pulseLight.Brightness = 1
	pulseLight.Range = 5
	pulseLight.Parent = indicator

	local spikes = {}
	for i = 1, 8 do
		local angle = ((i - 1) / 8) * math.pi * 2
		local spike = Instance.new("Part")
		spike.Name = "Spike_" .. i
		spike.Size = Vector3.new(0.3, 1, 0.3)
		spike.CFrame = CFrame.new(position + Vector3.new(0, 1.2, 0)) * CFrame.Angles(math.rad(45), angle, 0) * CFrame.new(1.2, 0, 0)
		spike.Anchored = true
		spike.Material = Enum.Material.Metal
		spike.Color = Color3.fromRGB(100, 100, 100)
		spike.Parent = model
		table.insert(spikes, spike)
	end

	model.Parent = workspace

	return model
end

function WeaponModels:CreateGrenade(position, owner)
	local model = Instance.new("Model")
	model.Name = "Grenade_Model"

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Shape = Enum.PartType.Ball
	body.Size = Vector3.new(1.5, 1.5, 1.5)
	body.Position = position
	body.Anchored = false
	body.CanCollide = false
	body.Material = Enum.Material.Metal
	body.Color = Color3.fromRGB(50, 80, 50)
	body.Parent = model

	local lever = Instance.new("Part")
	lever.Name = "Lever"
	lever.Size = Vector3.new(0.2, 0.8, 0.3)
	lever.CFrame = CFrame.new(position) * CFrame.new(0, 1, 0.5)
	lever.Anchored = false
	lever.Material = Enum.Material.Metal
	lever.Color = Color3.fromRGB(100, 100, 100)
	lever.Parent = model

	local pin = Instance.new("Part")
	pin.Name = "Pin"
	pin.Size = Vector3.new(0.1, 0.5, 0.5)
	pin.CFrame = CFrame.new(position) * CFrame.new(0, 1.3, 0.8)
	pin.Anchored = false
	pin.Material = Enum.Material.Neon
	pin.Color = Color3.fromRGB(255, 200, 50)
	pin.Parent = model

	local indicator = Instance.new("PointLight")
	indicator.Color = Color3.fromRGB(255, 100, 50)
	indicator.Brightness = 0.5
	indicator.Range = 3
	indicator.Parent = body

	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Velocity = Vector3.new(math.random(-30, 30), 30, math.random(-30, 30))
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Parent = body

	local bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bodyGyro.D = 10
	bodyGyro.Parent = body

	model.Parent = workspace

	task.delay(3, function()
		if model and model.Parent then
			model:Destroy()
		end
	end)

	return model
end

function WeaponModels:CreateNuke(position, targetPosition, owner)
	local model = Instance.new("Model")
	model.Name = "Nuke_Model"

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(3, 3, 6)
	body.Position = position
	body.Anchored = false
	body.CanCollide = false
	body.Material = Enum.Material.CorrodedMetal
	body.Color = Color3.fromRGB(80, 80, 80)
	body.Parent = model

	local warhead = Instance.new("Part")
	warhead.Name = "Warhead"
	warhead.Shape = Enum.PartType.Cylinder
	warhead.Size = Vector3.new(3, 3, 3)
	warhead.CFrame = CFrame.new(position) * CFrame.new(0, 0, -3)
	warhead.Anchored = false
	warhead.Material = Enum.Material.Metal
	warhead.Color = Color3.fromRGB(100, 30, 30)
	warhead.Parent = model

	local tip = Instance.new("Part")
	tip.Name = "Tip"
	tip.Shape = Enum.PartType.Cylinder
	tip.Size = Vector3.new(2, 2, 1.5)
	tip.CFrame = CFrame.new(position) * CFrame.new(0, 0, -4.5)
	tip.Anchored = false
	tip.Material = Enum.Material.Neon
	tip.Color = Color3.fromRGB(255, 0, 0)
	tip.Parent = model

	local fins = {}
	for i = 1, 4 do
		local angle = ((i - 1) / 4) * math.pi * 2
		local fin = Instance.new("Part")
		fin.Name = "Fin_" .. i
		fin.Size = Vector3.new(0.2, 3, 2)
		fin.CFrame = CFrame.new(position + Vector3.new(0, 0, 2)) * CFrame.Angles(0, angle, 0) * CFrame.new(2, 0, 0)
		fin.Anchored = false
		fin.Material = Enum.Material.Metal
		fin.Color = Color3.fromRGB(60, 60, 60)
		fin.Parent = model
		table.insert(fins, fin)
	end

	local engine1 = Instance.new("Part")
	engine1.Name = "EngineLeft"
	engine1.Shape = Enum.PartType.Cylinder
	engine1.Size = Vector3.new(1, 2, 1)
	engine1.CFrame = CFrame.new(position) * CFrame.new(-1, 0, 3.5) * CFrame.Angles(math.rad(90), 0, 0)
	engine1.Anchored = false
	engine1.Material = Enum.Material.Neon
	engine1.Color = Color3.fromRGB(255, 150, 50)
	engine1.Parent = model

	local engine2 = Instance.new("Part")
	engine2.Name = "EngineRight"
	engine2.Shape = Enum.PartType.Cylinder
	engine2.Size = Vector3.new(1, 2, 1)
	engine2.CFrame = CFrame.new(position) * CFrame.new(1, 0, 3.5) * CFrame.Angles(math.rad(90), 0, 0)
	engine2.Anchored = false
	engine2.Material = Enum.Material.Neon
	engine2.Color = Color3.fromRGB(255, 150, 50)
	engine2.Parent = model

	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(255, 100, 50)
	glow.Brightness = 3
	glow.Range = 15
	glow.Parent = warhead

	local trail = Instance.new("Trails")
	trail.FaceCamera = true
	trail.Lifetime = 1
	trail.MinLength = 1
	trail.Transparency = NumberSequence.new(0.5, 1)
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 150, 50))
	trail.Parent = engine1
	trail.Parent = engine2

	local direction = (targetPosition - position).Unit

	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Velocity = direction * 100
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Parent = body

	local bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bodyGyro.D = 50
	bodyGyro.Parent = body

	model.Parent = workspace

	task.delay(5, function()
		if model and model.Parent then
			model:Destroy()
		end
	end)

	return model
end

function WeaponModels:CreateEMP(position, owner)
	local model = Instance.new("Model")
	model.Name = "EMP_Model"

	local core = Instance.new("Part")
	core.Name = "Core"
	core.Shape = Enum.PartType.Ball
	core.Size = Vector3.new(3, 3, 3)
	core.Position = position
	core.Anchored = true
	core.CanCollide = false
	core.Material = Enum.Material.Neon
	core.Color = Color3.fromRGB(0, 255, 255)
	core.Transparency = 0.5
	core.Parent = model

	local ring1 = Instance.new("Part")
	ring1.Name = "Ring1"
	ring1.Shape = Enum.PartType.Cylinder
	ring1.Size = Vector3.new(1, 10, 10)
	ring1.Position = position
	ring1.Anchored = true
	ring1.Material = Enum.Material.Neon
	ring1.Color = Color3.fromRGB(0, 200, 255)
	ring1.Transparency = 0.7
	ring1.Parent = model

	local ring2 = Instance.new("Part")
	ring2.Name = "Ring2"
	ring2.Shape = Enum.PartType.Cylinder
	ring2.Size = Vector3.new(1, 15, 15)
	ring2.Position = position
	ring2.Anchored = true
	ring2.Material = Enum.Material.Neon
	ring2.Color = Color3.fromRGB(0, 150, 200)
	ring2.Transparency = 0.8
	ring2.Parent = model

	local ring3 = Instance.new("Part")
	ring3.Name = "Ring3"
	ring3.Shape = Enum.PartType.Cylinder
	ring3.Size = Vector3.new(1, 20, 20)
	ring3.Position = position
	ring3.Anchored = true
	ring3.Material = Enum.Material.Neon
	ring3.Color = Color3.fromRGB(0, 100, 150)
	ring3.Transparency = 0.9
	ring3.Parent = model

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(0, 255, 255)
	light.Brightness = 5
	light.Range = 50
	light.Parent = core

	model.Parent = workspace

	local tweenService = game:GetService("TweenService")
	local startTime = tick()

	task.spawn(function()
		while model and model.Parent do
			local elapsed = tick() - startTime

			ring1.Size = Vector3.new(1, 10 + elapsed * 20, 10 + elapsed * 20)
			ring1.Transparency = math.min(1, 0.7 + elapsed * 0.3)

			ring2.Size = Vector3.new(1, 15 + elapsed * 30, 15 + elapsed * 30)
			ring2.Transparency = math.min(1, 0.8 + elapsed * 0.2)

			ring3.Size = Vector3.new(1, 20 + elapsed * 40, 20 + elapsed * 40)
			ring3.Transparency = math.min(1, 0.9 + elapsed * 0.1)

			core.Size = Vector3.new(3 + elapsed * 5, 3 + elapsed * 5, 3 + elapsed * 5)
			core.Transparency = math.min(1, 0.5 + elapsed * 0.5)

			task.wait(0.1)

			if elapsed > 3 then
				break
			end
		end

		if model and model.Parent then
			model:Destroy()
		end
	end)

	return model
end

function WeaponModels:CreateRamEffect(position, owner)
	local model = Instance.new("Model")
	model.Name = "RamEffect_Model"

	local front = Instance.new("Part")
	front.Name = "Front"
	front.Shape = Enum.PartType.Ball
	front.Size = Vector3.new(2, 2, 2)
	front.Position = position
	front.Anchored = true
	front.CanCollide = false
	front.Material = Enum.Material.Neon
	front.Color = Color3.fromRGB(255, 100, 50)
	front.Transparency = 0.3
	front.Parent = model

	local aura = Instance.new("Part")
	aura.Name = "Aura"
	aura.Shape = Enum.PartType.Ball
	aura.Size = Vector3.new(4, 4, 4)
	aura.Position = position
	aura.Anchored = true
	aura.CanCollide = false
	aura.Material = Enum.Material.Neon
	aura.Color = Color3.fromRGB(255, 200, 100)
	aura.Transparency = 0.7
	aura.Parent = model

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 100, 50)
	light.Brightness = 3
	light.Range = 15
	light.Parent = front

	local particles = Instance.new("ParticleEmitter")
	particles.Color = ColorSequence.new(Color3.fromRGB(255, 100, 50))
	particles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 2),
		NumberSequenceKeypoint.new(1, 0),
	})
	particles.Transparency = NumberSequence.new(0.5, 1)
	particles.Lifetime = NumberRange.new(0.5, 1)
	particles.Rate = 100
	particles.Speed = NumberRange.new(10, 20)
	particles.SpreadAngle = Vector2.new(360, 360)
	particles.Parent = front

	model.Parent = workspace

	return model
end

function WeaponModels:CreateShieldEffect(position, player)
	local model = Instance.new("Model")
	model.Name = "ShieldEffect_Model"

	local shield = Instance.new("Part")
	shield.Name = "Shield"
	shield.Shape = Enum.PartType.Ball
	shield.Size = Vector3.new(8, 8, 8)
	shield.Position = position
	shield.Anchored = true
	shield.CanCollide = false
	shield.Material = Enum.Material.ForceField
	shield.Color = Color3.fromRGB(100, 150, 255)
	shield.Transparency = 0.5
	shield.Parent = model

	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(100, 150, 255)
	glow.Brightness = 2
	glow.Range = 15
	glow.Parent = shield

	model.Parent = workspace

	return model
end

function WeaponModels:CreateExplosion(position)
	local model = Instance.new("Model")
	model.Name = "Explosion_Model"

	local flash = Instance.new("Part")
	flash.Name = "Flash"
	flash.Shape = Enum.PartType.Ball
	flash.Size = Vector3.new(5, 5, 5)
	flash.Position = position
	flash.Anchored = true
	flash.CanCollide = false
	flash.Material = Enum.Material.Neon
	flash.Color = Color3.fromRGB(255, 255, 200)
	flash.Transparency = 0.3
	flash.Parent = model

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 200, 100)
	light.Brightness = 10
	light.Range = 100
	light.Parent = flash

	local debris = {}
	for i = 1, 12 do
		local piece = Instance.new("Part")
		piece.Name = "Debris_" .. i
		piece.Size = Vector3.new(math.random(1, 3), math.random(1, 3), math.random(1, 3))
		piece.Position = position + Vector3.new(math.random(-5, 5), math.random(-5, 5), math.random(-5, 5))
		piece.Anchored = false
		piece.Material = Enum.Material.CorrodedMetal
		piece.Color = Color3.fromRGB(80, 60, 40)
		piece.Parent = model

		local bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Velocity = Vector3.new(math.random(-50, 50), math.random(30, 80), math.random(-50, 50))
		bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bodyVelocity.Parent = piece

		table.insert(debris, piece)
	end

	model.Parent = workspace

	task.delay(0.3, function()
		flash:Destroy()
	end)

	task.delay(3, function()
		if model and model.Parent then
			model:Destroy()
		end
	end)

	return model
end

return WeaponModels
