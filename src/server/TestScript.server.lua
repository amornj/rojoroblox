-- Test script: creates colored floating cubes above the baseplate
local cubes = {
	{ name = "RedCube",    color = Color3.fromRGB(255, 0, 0),     pos = Vector3.new(0, 10, 0) },
	{ name = "GreenCube",  color = Color3.fromRGB(0, 200, 0),     pos = Vector3.new(8, 10, 0) },
	{ name = "YellowCube", color = Color3.fromRGB(255, 255, 0),   pos = Vector3.new(-8, 10, 0) },
	{ name = "GreyCube",   color = Color3.fromRGB(150, 150, 150), pos = Vector3.new(0, 10, 8) },
	{ name = "PurpleCube", color = Color3.fromRGB(160, 0, 255),   pos = Vector3.new(0, 10, -8) },
}

for _, cube in cubes do
	local part = Instance.new("Part")
	part.Name = cube.name
	part.Size = Vector3.new(4, 4, 4)
	part.Position = cube.pos
	part.Color = cube.color
	part.Anchored = true
	part.Parent = workspace
end

print("Rojo sync is working! 5 cubes spawned.")
