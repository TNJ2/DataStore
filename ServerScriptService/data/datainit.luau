local players = game:GetService("Players")
local runservice = game:GetService("RunService")
local sss = game:GetService("ServerScriptService")

local profilestore = require(sss.libs.ProfileStore)

local function getstorename()
	return runservice:IsStudio() and "test" or "live"
end

local template = require(sss.data.template)

local plrstore = profilestore.New(getstorename(), template)
local datamanager = require(sss.data.datamanager)
local rs = game:GetService("ReplicatedStorage")

--Add leaderstats and sync data
local function initialize(plr: Player, profile: typeof(plrstore:StartSessionAsync()))
	local leaderstats = Instance.new("Folder", plr)
	leaderstats.Name = "leaderstats"
	local gold = Instance.new("NumberValue", leaderstats)
	gold.Name = "gold"
	gold.Value = profile.Data.gold
	local gem = Instance.new("NumberValue", leaderstats)
	gem.Name = "gem"
	gem.Value = profile.Data.gem
	--sync plr data
	rs.updategold:FireClient(plr, profile.Data.gold)
	rs.updategem:FireClient(plr, profile.Data.gem)
end

local function PlayerAdded(player: Player)
	local profile = plrstore:StartSessionAsync("player_" .. player.UserId, {
		cancel = function()
			return player.Parent ~= players
		end,
	})

	if profile ~= nil then
		profile:AddUserId(player.UserId)
		profile:Reconcile()
		profile.OnSessionEnd:Connect(function()
			profile:EndSession()
		end)

		profile:AddUserId(player.UserId) --gdpr compilance

		profile:Reconcile() -- fill in missing fata variables from template

		profile.OnSessionEnd:Connect(function() -- handle session locking
			datamanager.profiles[player] = nil
			player:Kick("Data error occured. please rejoin.")
		end)
	else
		player:Kick("data error occured, pls rejoin")
	end

	if player.Parent == players then
		datamanager.profiles[player] = profile
		initialize(player, profile)
		print("loaded data for " .. player.Name)
	else
		profile:EndSession()
	end
end
-- early joins
for _, plr in players:GetPlayers() do
	task.spawn(PlayerAdded, plr)
end

players.PlayerAdded:Connect(PlayerAdded)
players.PlayerRemoving:Connect(function(plr)
	local profile = datamanager.profiles[plr]
	if not profile then
		return
	end
	profile:EndSession()
	datamanager.profiles[plr] = nil
end)
