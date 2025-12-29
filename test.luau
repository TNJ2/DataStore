local datamanager = require(game.ServerScriptService.data.datamanager)
task.wait(5)
while true do
	for _, plr in game.Players:GetPlayers() do
		datamanager.addgold(plr, 5)
	end
	task.wait(3)
end
