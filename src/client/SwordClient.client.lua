-- Sword Client - handles dash input (right-click / Q key)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local dashEvent = ReplicatedStorage:WaitForChild("SwordDashEvent")

local dashReady = true
local DASH_COOLDOWN = 2.5

local function isSwordEquipped()
	local character = player.Character
	if not character then return false end
	return character:FindFirstChild("DashSword") ~= nil
end

local function doDash()
	if not dashReady then return end
	if not isSwordEquipped() then return end

	dashReady = false
	dashEvent:FireServer()

	-- Cooldown indicator
	task.wait(DASH_COOLDOWN)
	dashReady = true
end

-- Right-click (mouse button 2) for dash
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end

	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		doDash()
	end

	if input.KeyCode == Enum.KeyCode.Q then
		doDash()
	end
end)

print("Sword client loaded! Right-click or Q to dash attack.")
