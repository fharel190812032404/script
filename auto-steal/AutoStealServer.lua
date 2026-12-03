--!strict
-- AutoStealServer  (Script, put in ServerScriptService)
-- Server-authoritative auto-steal: when a player turns Auto Steal on, the
-- server picks the nearest free egg in range and attaches it to that player.
-- The client can only ask "turn it on/off"; it never says which egg or where.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")

-- ===== CONFIG (change these to match your game) =====
local EGG_TAG = "StealableEgg"   -- GUESS: tag every egg (Part or Model) with this in the Tag editor
local STEAL_RANGE = 40           -- studs from the player's HumanoidRootPart
local SCAN_INTERVAL = 0.5        -- seconds between auto-steal checks
local MAX_CARRIED = 1            -- how many eggs one player can carry at once
local GAMEPASS_ID = 0            -- 0 = everyone can use it; otherwise only owners of this gamepass
local SAFE_ZONE_TAG = "SafeZone" -- parts tagged with this: no stealing while the player stands inside
-- =====================================================

local remote = Instance.new("RemoteEvent")
remote.Name = "AutoStealToggle"
remote.Parent = ReplicatedStorage

local enabled: { [Player]: boolean } = {}
local carried: { [Player]: { Instance } } = {}
local lastToggle: { [Player]: number } = {}
local passCache: { [Player]: boolean } = {}

local function ownsPass(player: Player): boolean
	if GAMEPASS_ID == 0 then
		return true
	end
	if passCache[player] ~= nil then
		return passCache[player]
	end
	local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, GAMEPASS_ID)
	passCache[player] = ok and owns == true
	return passCache[player]
end

local function eggRoot(egg: Instance): BasePart?
	if egg:IsA("BasePart") then
		return egg
	elseif egg:IsA("Model") then
		return egg.PrimaryPart or egg:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function inSafeZone(pos: Vector3): boolean
	for _, zone in CollectionService:GetTagged(SAFE_ZONE_TAG) do
		if zone:IsA("BasePart") then
			local p = zone.CFrame:PointToObjectSpace(pos)
			local h = zone.Size / 2
			if math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y + 10 and math.abs(p.Z) <= h.Z then
				return true
			end
		end
	end
	return false
end

-- Hook for your own game logic (score, creature chases thief, etc.)
local function onEggStolen(player: Player, egg: Instance)
	print(`{player.Name} auto-stole {egg:GetFullName()}`)
	-- TODO: call your existing "egg stolen" code here if you have one.
end

local function attachEgg(player: Player, egg: Instance, hrp: BasePart)
	local root = eggRoot(egg)
	if not root then
		return
	end
	egg:SetAttribute("CarriedBy", player.UserId)
	-- Unanchor the egg so it can follow the player
	local parts = if egg:IsA("BasePart") then { egg } else egg:GetDescendants()
	for _, d in parts do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.Massless = true
		end
	end
	local count = #(carried[player] or {})
	root.CFrame = hrp.CFrame * CFrame.new(0, 2 + count * 1.5, 2) -- on the player's back, stacked
	local weld = Instance.new("WeldConstraint")
	weld.Name = "AutoStealWeld"
	weld.Part0 = hrp
	weld.Part1 = root
	weld.Parent = root
	root:SetNetworkOwner(player)
	table.insert(carried[player], egg)
	onEggStolen(player, egg)
end

local function tryAutoSteal(player: Player)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end
	if #carried[player] >= MAX_CARRIED or inSafeZone(hrp.Position) then
		return
	end
	local best: Instance?, bestDist = nil, STEAL_RANGE
	for _, egg in CollectionService:GetTagged(EGG_TAG) do
		if egg:GetAttribute("CarriedBy") == nil and egg:IsDescendantOf(workspace) then
			local root = eggRoot(egg)
			if root then
				local d = (root.Position - hrp.Position).Magnitude
				if d < bestDist then
					best, bestDist = egg, d
				end
			end
		end
	end
	if best then
		attachEgg(player, best, hrp)
	end
end

-- Call this from your delivery/base code when the player drops eggs off,
-- or it is called automatically when they die/leave.
local function releaseEggs(player: Player)
	for _, egg in carried[player] or {} do
		if egg.Parent then
			egg:SetAttribute("CarriedBy", nil)
			local root = eggRoot(egg)
			local weld = root and root:FindFirstChild("AutoStealWeld")
			if weld then
				weld:Destroy()
			end
		end
	end
	carried[player] = {}
end

remote.OnServerEvent:Connect(function(player: Player, wantOn: unknown)
	if typeof(wantOn) ~= "boolean" then
		return
	end
	local now = os.clock()
	if now - (lastToggle[player] or 0) < 0.5 then
		return -- rate limit
	end
	lastToggle[player] = now
	if wantOn and not ownsPass(player) then
		MarketplaceService:PromptGamePassPurchase(player, GAMEPASS_ID)
		remote:FireClient(player, false)
		return
	end
	enabled[player] = wantOn
	remote:FireClient(player, wantOn) -- confirm the real state to the client
end)

Players.PlayerAdded:Connect(function(player)
	carried[player] = {}
	player.CharacterAdded:Connect(function(char)
		local hum = char:WaitForChild("Humanoid") :: Humanoid
		hum.Died:Connect(function()
			releaseEggs(player)
		end)
	end)
end)
for _, p in Players:GetPlayers() do
	carried[p] = carried[p] or {}
end

Players.PlayerRemoving:Connect(function(player)
	releaseEggs(player)
	enabled[player], carried[player], lastToggle[player], passCache[player] = nil, nil, nil, nil
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, bought)
	if id == GAMEPASS_ID and bought then
		passCache[player] = true
	end
end)

task.spawn(function()
	while true do
		task.wait(SCAN_INTERVAL)
		for player, on in enabled do
			if on and carried[player] then
				tryAutoSteal(player)
			end
		end
	end
end)
