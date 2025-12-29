local datamanager = {}

local rs = game:GetService("ReplicatedStorage")

--store profiles from profile store
datamanager.profiles = {}
function datamanager.addgold(player: Player, amount: number)
	local profile = datamanager.profiles[player]
	if not profile then
		return
	end
	profile.Data.gold += amount
	player.leaderstats.gold.Value = profile.Data.gold
	rs.updategold:FireClient(player, profile.Data.gold)
end
function datamanager.addgem(player: Player, amount: number)
	local profile = datamanager.profiles[player]
	if not profile then
		return
	end
	profile.Data.gem += amount
	player.leaderstats.gem.Value = profile.Data.gold
	rs.updategem:FireClient(player, profile.Data.gem)
end
return datamanager
