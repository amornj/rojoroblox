-- Sword Tool System (server)
-- Creates the sword, handles damage for swing and dash attacks

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local SwordConfig = require(ReplicatedStorage.SwordConfig)

-- ============ CREATE REMOTE EVENTS ============
local dashEvent = Instance.new("RemoteEvent")
dashEvent.Name = "SwordDashEvent"
dashEvent.Parent = ReplicatedStorage

-- ============ BUILD SWORD MODEL ============
local function buildSword()
	local tool = Instance.new("Tool")
	tool.Name = "DashSword"
	tool.Grip = CFrame.new(0, 0, 0.5) * CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(math.rad(-45), 0, 0)
	tool.CanBeDropped = false

	-- Handle (grip) - dark brown wood
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.3, 0.3, 1.6)
	handle.Color = Color3.fromRGB(80, 50, 30)
	handle.Material = Enum.Material.Wood
	handle.CanCollide = false
	handle.Parent = tool

	local function weld(part, offset)
		local w = Instance.new("Weld")
		w.Part0 = handle
		w.Part1 = part
		w.C0 = offset
		w.Parent = part
		part.CanCollide = false
		part.Massless = true
		part.Parent = tool
	end

	-- Pommel - small silver cube at bottom
	local pommel = Instance.new("Part")
	pommel.Name = "Pommel"
	pommel.Size = Vector3.new(0.45, 0.45, 0.3)
	pommel.Color = Color3.fromRGB(180, 180, 190)
	pommel.Material = Enum.Material.Metal
	weld(pommel, CFrame.new(0, 0, 0.9))

	-- Guard - silver crossguard
	local guard = Instance.new("Part")
	guard.Name = "Guard"
	guard.Size = Vector3.new(1.8, 0.35, 0.25)
	guard.Color = Color3.fromRGB(190, 190, 200)
	guard.Material = Enum.Material.Metal
	weld(guard, CFrame.new(0, 0, -0.7))

	-- Blade center - dark steel
	local blade = Instance.new("Part")
	blade.Name = "Blade"
	blade.Size = Vector3.new(0.25, 0.08, 4.5)
	blade.Color = Color3.fromRGB(30, 30, 35)
	blade.Material = Enum.Material.Metal
	blade.Reflectance = 0.15
	weld(blade, CFrame.new(0, 0, -3.15))

	-- Blade edge left
	local edgeL = Instance.new("WedgePart")
	edgeL.Name = "BladeEdgeL"
	edgeL.Size = Vector3.new(0.08, 0.12, 4.5)
	edgeL.Color = Color3.fromRGB(200, 200, 210)
	edgeL.Material = Enum.Material.Metal
	edgeL.Reflectance = 0.3
	weld(edgeL, CFrame.new(-0.16, 0, -3.15) * CFrame.Angles(0, math.rad(180), 0))

	-- Blade edge right
	local edgeR = Instance.new("WedgePart")
	edgeR.Name = "BladeEdgeR"
	edgeR.Size = Vector3.new(0.08, 0.12, 4.5)
	edgeR.Color = Color3.fromRGB(200, 200, 210)
	edgeR.Material = Enum.Material.Metal
	edgeR.Reflectance = 0.3
	weld(edgeR, CFrame.new(0.16, 0, -3.15))

	-- Blade tip
	local tip = Instance.new("WedgePart")
	tip.Name = "BladeTip"
	tip.Size = Vector3.new(0.25, 0.08, 0.8)
	tip.Color = Color3.fromRGB(180, 180, 190)
	tip.Material = Enum.Material.Metal
	tip.Reflectance = 0.3
	weld(tip, CFrame.new(0, 0, -5.8))

	return tool
end

-- ============ HIT DETECTION ============
local function getEnemiesInRange(player, range)
	local char = player.Character
	if not char then return {} end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return {} end

	local hits = {}
	for _, otherPlayer in Players:GetPlayers() do
		if otherPlayer ~= player then
			local otherChar = otherPlayer.Character
			if otherChar then
				local otherHRP = otherChar:FindFirstChild("HumanoidRootPart")
				local otherHum = otherChar:FindFirstChild("Humanoid")
				if otherHRP and otherHum and otherHum.Health > 0 then
					local dist = (hrp.Position - otherHRP.Position).Magnitude
					if dist <= range then
						table.insert(hits, otherHum)
					end
				end
			end
		end
	end
	return hits
end

-- ============ GIVE SWORD TO PLAYERS ============
local swordTemplate = buildSword()

local swingCooldowns = {}
local dashCooldowns = {}

local function onPlayerAdded(player)
	player.CharacterAdded:Connect(function(character)
		local sword = swordTemplate:Clone()

		-- Swing attack on activation
		sword.Activated:Connect(function()
			local now = tick()
			if swingCooldowns[player] and now - swingCooldowns[player] < SwordConfig.SwingCooldown then
				return
			end
			swingCooldowns[player] = now

			-- Swing animation
			local humanoid = character:FindFirstChild("Humanoid")
			if humanoid then
				local anim = Instance.new("Animation")
				anim.AnimationId = "rbxassetid://522635514" -- default slash
				local track = humanoid:LoadAnimation(anim)
				track:Play()
			end

			-- Hit enemies in range
			task.wait(0.15) -- slight delay for animation
			local hits = getEnemiesInRange(player, SwordConfig.HitRange)
			for _, hum in hits do
				hum:TakeDamage(SwordConfig.SwingDamage)
			end
		end)

		sword.Parent = player.Backpack
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end

-- ============ DASH ATTACK (from client RemoteEvent) ============
dashEvent.OnServerEvent:Connect(function(player)
	local now = tick()
	if dashCooldowns[player] and now - dashCooldowns[player] < SwordConfig.DashCooldown then
		return
	end
	dashCooldowns[player] = now

	local character = player.Character
	if not character then return end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChild("Humanoid")
	if not hrp or not humanoid then return end

	-- Check sword is equipped
	local tool = character:FindFirstChild("DashSword")
	if not tool then return end

	-- Dash animation
	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://522638767" -- default lunge
	local track = humanoid:LoadAnimation(anim)
	track:Play()

	-- Launch forward
	local direction = hrp.CFrame.LookVector
	local velocity = Instance.new("BodyVelocity")
	velocity.Velocity = direction * SwordConfig.DashForce
	velocity.MaxForce = Vector3.new(1e5, 0, 1e5)
	velocity.P = 1e5
	velocity.Parent = hrp

	-- Deal damage during dash
	task.wait(SwordConfig.DashDuration / 2)
	local hits = getEnemiesInRange(player, SwordConfig.DashHitRange)
	for _, hum in hits do
		hum:TakeDamage(SwordConfig.DashDamage)
	end

	task.wait(SwordConfig.DashDuration / 2)
	velocity:Destroy()
end)

-- Cleanup
Players.PlayerRemoving:Connect(function(player)
	swingCooldowns[player] = nil
	dashCooldowns[player] = nil
end)

print("Sword system loaded!")
