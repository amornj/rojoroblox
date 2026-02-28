-- Training Dummy - respawns after being killed

local function createDummy(position)
	local model = Instance.new("Model")
	model.Name = "TrainingDummy"

	-- Torso (main body)
	local torso = Instance.new("Part")
	torso.Name = "HumanoidRootPart"
	torso.Size = Vector3.new(2, 2, 1)
	torso.Color = Color3.fromRGB(180, 160, 140)
	torso.Material = Enum.Material.Wood
	torso.CFrame = CFrame.new(position)
	torso.Anchored = true
	torso.Parent = model

	-- Head
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(1.6, 1.6, 1.6)
	head.Color = Color3.fromRGB(200, 180, 160)
	head.Material = Enum.Material.Wood
	head.CFrame = CFrame.new(position + Vector3.new(0, 1.8, 0))
	head.Anchored = true
	head.Parent = model

	-- Left arm
	local lArm = Instance.new("Part")
	lArm.Name = "LeftArm"
	lArm.Size = Vector3.new(0.6, 2.5, 0.6)
	lArm.Color = Color3.fromRGB(180, 160, 140)
	lArm.Material = Enum.Material.Wood
	lArm.CFrame = CFrame.new(position + Vector3.new(-1.8, 0.5, 0)) * CFrame.Angles(0, 0, math.rad(30))
	lArm.Anchored = true
	lArm.Parent = model

	-- Right arm
	local rArm = Instance.new("Part")
	rArm.Name = "RightArm"
	rArm.Size = Vector3.new(0.6, 2.5, 0.6)
	rArm.Color = Color3.fromRGB(180, 160, 140)
	rArm.Material = Enum.Material.Wood
	rArm.CFrame = CFrame.new(position + Vector3.new(1.8, 0.5, 0)) * CFrame.Angles(0, 0, math.rad(-30))
	rArm.Anchored = true
	rArm.Parent = model

	-- Post/stake
	local post = Instance.new("Part")
	post.Name = "Post"
	post.Size = Vector3.new(0.5, 4, 0.5)
	post.Color = Color3.fromRGB(120, 90, 60)
	post.Material = Enum.Material.Wood
	post.CFrame = CFrame.new(position + Vector3.new(0, -2, 0))
	post.Anchored = true
	post.Parent = model

	-- Humanoid for damage
	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = 100
	humanoid.Health = 100
	humanoid.Parent = model

	-- Health bar above head
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HealthDisplay"
	billboard.Size = UDim2.new(4, 0, 0.5, 0)
	billboard.StudsOffset = Vector3.new(0, 3.2, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = head

	local bg = Instance.new("Frame")
	bg.Name = "Background"
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	bg.BorderSizePixel = 0
	bg.Parent = billboard

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.Size = UDim2.new(1, 0, 1, 0)
	bar.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
	bar.BorderSizePixel = 0
	bar.Parent = bg

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "100 / 100"
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = bg

	-- Update health bar
	humanoid.HealthChanged:Connect(function(newHealth)
		local pct = math.clamp(newHealth / humanoid.MaxHealth, 0, 1)
		bar.Size = UDim2.new(pct, 0, 1, 0)
		bar.BackgroundColor3 = Color3.fromRGB(
			math.floor((1 - pct) * 255),
			math.floor(pct * 200),
			0
		)
		label.Text = math.floor(newHealth) .. " / " .. humanoid.MaxHealth
	end)

	-- Respawn on death
	humanoid.Died:Connect(function()
		label.Text = "DEAD"
		bar.Size = UDim2.new(0, 0, 1, 0)
		task.wait(3)
		model:Destroy()
		createDummy(position) -- respawn
	end)

	model.PrimaryPart = torso
	model.Parent = workspace
end

-- Spawn 3 dummies near the baseplate
createDummy(Vector3.new(10, 3, 0))
createDummy(Vector3.new(10, 3, 8))
createDummy(Vector3.new(10, 3, -8))

print("Training dummies spawned! They respawn 3s after death.")
