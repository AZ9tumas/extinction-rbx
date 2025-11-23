local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(Player : Player)
	if Player:GetRankInGroup(16744488) <= 249 then
		Player:Kick()
	end
end)