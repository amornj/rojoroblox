-- Eiffel Tower - real scale (330m = ~1100 studs)
-- Real proportions: 1 stud ≈ 0.3m, character ≈ 5 studs ≈ 1.5m

local ORIGIN = Vector3.new(0, 0, 0)
local COLOR = Color3.fromRGB(130, 110, 75) -- bronze
local MATERIAL = Enum.Material.Metal

local model = Instance.new("Model")
model.Name = "EiffelTower"

local function makePart(name, size, cframe)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Anchored = true
	p.Color = COLOR
	p.Material = MATERIAL
	p.Parent = model
	return p
end

local function beam(name, size, position)
	return makePart(name, size, CFrame.new(ORIGIN + position))
end

local function angledBeam(name, thickness, bottom, top)
	local mid = (bottom + top) / 2
	local length = (top - bottom).Magnitude
	local cf = CFrame.new(ORIGIN + mid, ORIGIN + top) * CFrame.Angles(math.rad(-90), 0, 0)
	return makePart(name, Vector3.new(thickness, length, thickness), cf)
end

-- =============================================
-- REAL EIFFEL TOWER PROPORTIONS (in studs)
-- Total height: 1100 (330m)
-- Base spread (center to leg): 208 (62.5m)
-- First floor: 190 studs (57m)
-- Second floor: 383 studs (115m)
-- Top section: 920 studs (276m)
-- =============================================

-- ============ BASE LEGS ============
local legHeight = 190
local legThick = 30
local baseSpread = 208
local legTopSpread = 100

for i = 0, 3 do
	local ang = math.rad(i * 90 + 45)
	local bx = math.cos(ang) * baseSpread
	local bz = math.sin(ang) * baseSpread
	local tx = math.cos(ang) * legTopSpread
	local tz = math.sin(ang) * legTopSpread

	angledBeam("Leg" .. i, legThick,
		Vector3.new(bx, 0, bz),
		Vector3.new(tx, legHeight, tz)
	)
end

-- ============ CROSS BEAMS ON LEGS ============
for level = 1, 3 do
	local t = level / 4
	local spread = baseSpread + (legTopSpread - baseSpread) * t
	local y = legHeight * t

	for i = 0, 3 do
		local ang1 = math.rad(i * 90 + 45)
		local ang2 = math.rad(((i + 1) % 4) * 90 + 45)

		local x1 = math.cos(ang1) * spread
		local z1 = math.sin(ang1) * spread
		local x2 = math.cos(ang2) * spread
		local z2 = math.sin(ang2) * spread

		local mid = Vector3.new((x1 + x2) / 2, y, (z1 + z2) / 2)
		local dist = (Vector3.new(x2 - x1, 0, z2 - z1)).Magnitude
		local cf = CFrame.new(ORIGIN + mid, ORIGIN + Vector3.new(x2, y, z2))
		makePart("Cross_" .. level .. "_" .. i, Vector3.new(8, 8, dist), cf)
	end
end

-- ============ FIRST PLATFORM (57m / 190 studs) ============
beam("Platform1", Vector3.new(230, 10, 230), Vector3.new(0, legHeight, 0))

-- railings
for i = 0, 3 do
	local ang = math.rad(i * 90)
	local offset = Vector3.new(math.cos(ang) * 115, legHeight + 12, math.sin(ang) * 115)
	local size
	if i % 2 == 0 then
		size = Vector3.new(6, 15, 230)
	else
		size = Vector3.new(230, 15, 6)
	end
	beam("Railing1_" .. i, size, offset)
end

-- ============ MIDDLE SECTION (floor 1 → floor 2) ============
local midBaseSpread = legTopSpread
local midTopSpread = 40
local midBaseY = legHeight + 10
local midTopY = 383

for i = 0, 3 do
	local ang = math.rad(i * 90 + 45)
	local bx = math.cos(ang) * midBaseSpread
	local bz = math.sin(ang) * midBaseSpread
	local tx = math.cos(ang) * midTopSpread
	local tz = math.sin(ang) * midTopSpread

	angledBeam("MidBeam" .. i, 18,
		Vector3.new(bx, midBaseY, bz),
		Vector3.new(tx, midTopY, tz)
	)
end

-- mid cross beams
for level = 1, 2 do
	local t = level / 3
	local spread = midBaseSpread + (midTopSpread - midBaseSpread) * t
	local y = midBaseY + (midTopY - midBaseY) * t

	for i = 0, 3 do
		local ang1 = math.rad(i * 90 + 45)
		local ang2 = math.rad(((i + 1) % 4) * 90 + 45)
		local x1 = math.cos(ang1) * spread
		local z1 = math.sin(ang1) * spread
		local x2 = math.cos(ang2) * spread
		local z2 = math.sin(ang2) * spread

		local mid = Vector3.new((x1 + x2) / 2, y, (z1 + z2) / 2)
		local dist = (Vector3.new(x2 - x1, 0, z2 - z1)).Magnitude
		local cf = CFrame.new(ORIGIN + mid, ORIGIN + Vector3.new(x2, y, z2))
		makePart("MidCross_" .. level .. "_" .. i, Vector3.new(6, 6, dist), cf)
	end
end

-- ============ SECOND PLATFORM (115m / 383 studs) ============
beam("Platform2", Vector3.new(100, 8, 100), Vector3.new(0, midTopY, 0))

-- railings
for i = 0, 3 do
	local ang = math.rad(i * 90)
	local offset = Vector3.new(math.cos(ang) * 50, midTopY + 10, math.sin(ang) * 50)
	local size
	if i % 2 == 0 then
		size = Vector3.new(4, 12, 100)
	else
		size = Vector3.new(100, 12, 4)
	end
	beam("Railing2_" .. i, size, offset)
end

-- ============ UPPER SECTION (floor 2 → top) ============
local upperBaseSpread = midTopSpread
local upperTopSpread = 8
local upperTopY = 920

for i = 0, 3 do
	local ang = math.rad(i * 90 + 45)
	local bx = math.cos(ang) * upperBaseSpread
	local bz = math.sin(ang) * upperBaseSpread
	local tx = math.cos(ang) * upperTopSpread
	local tz = math.sin(ang) * upperTopSpread

	angledBeam("UpperBeam" .. i, 12,
		Vector3.new(bx, midTopY + 8, bz),
		Vector3.new(tx, upperTopY, tz)
	)
end

-- upper cross beams
for level = 1, 3 do
	local t = level / 4
	local spread = upperBaseSpread + (upperTopSpread - upperBaseSpread) * t
	local y = (midTopY + 8) + (upperTopY - midTopY - 8) * t

	for i = 0, 3 do
		local ang1 = math.rad(i * 90 + 45)
		local ang2 = math.rad(((i + 1) % 4) * 90 + 45)
		local x1 = math.cos(ang1) * spread
		local z1 = math.sin(ang1) * spread
		local x2 = math.cos(ang2) * spread
		local z2 = math.sin(ang2) * spread

		local mid = Vector3.new((x1 + x2) / 2, y, (z1 + z2) / 2)
		local dist = (Vector3.new(x2 - x1, 0, z2 - z1)).Magnitude
		local cf = CFrame.new(ORIGIN + mid, ORIGIN + Vector3.new(x2, y, z2))
		makePart("UpperCross_" .. level .. "_" .. i, Vector3.new(5, 5, dist), cf)
	end
end

-- ============ TOP PLATFORM ============
beam("TopPlatform", Vector3.new(30, 6, 30), Vector3.new(0, upperTopY, 0))

-- ============ UPPER SHAFT ============
beam("UpperShaft", Vector3.new(16, 100, 16), Vector3.new(0, upperTopY + 56, 0))

-- taper
beam("ShaftTaper", Vector3.new(10, 40, 10), Vector3.new(0, upperTopY + 126, 0))

-- ============ ANTENNA ============
beam("Antenna", Vector3.new(4, 120, 4), Vector3.new(0, upperTopY + 206, 0))
beam("AntennaTip", Vector3.new(8, 6, 8), Vector3.new(0, upperTopY + 269, 0))

-- ============ FINALIZE ============
model.PrimaryPart = model:FindFirstChild("Platform1")
model.Parent = workspace

print("Eiffel Tower spawned! Height: ~1100 studs (330m real scale)")
