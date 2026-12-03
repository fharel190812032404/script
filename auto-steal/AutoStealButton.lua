--!strict
-- AutoStealButton  (LocalScript, put in StarterPlayer > StarterPlayerScripts)
-- Just a toggle button. It only asks the server to turn Auto Steal on/off.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:WaitForChild("AutoStealToggle") :: RemoteEvent
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "AutoStealGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.fromScale(0.16, 0.07)
button.Position = UDim2.fromScale(0.02, 0.45)
button.Font = Enum.Font.FredokaOne
button.TextScaled = true
button.TextColor3 = Color3.new(1, 1, 1)
button.Parent = gui
Instance.new("UICorner", button).CornerRadius = UDim.new(0.25, 0)

local isOn = false
local function render()
	button.Text = if isOn then "Auto Steal: ON" else "Auto Steal: OFF"
	button.BackgroundColor3 = if isOn then Color3.fromRGB(60, 190, 90) else Color3.fromRGB(200, 60, 60)
end
render()

button.Activated:Connect(function()
	remote:FireServer(not isOn)
end)

remote.OnClientEvent:Connect(function(serverState: boolean)
	isOn = serverState
	render()
end)
