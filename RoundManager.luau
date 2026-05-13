local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")

local Server = ServerScriptService:WaitForChild("src"):WaitForChild("Server")
local Services = Server:WaitForChild("Services")

local RoundService = require(Services:WaitForChild("RoundService"))

local RoundManager = {}
RoundManager.__index = RoundManager

-- Фуnкция для проверки иnдекса игрока в таблице RoundService.InRoundPlayersTable

local function CheckIndex(plr : Player)
	if plr then
		local index = table.find(RoundService.InRoundPlayersTable, plr)

		if index ~= nil then
			table.remove(RoundService.InRoundPlayersTable, index)

			if #RoundService.InRoundPlayersTable <= 1 then
				if not RoundService.IsEnding then
					RoundService.End()
				end
			else
				local hasKiller = false

				for _, player in pairs(RoundService.InRoundPlayersTable) do
					if player.Team == Teams.Killers then
						hasKiller = true
						break
					end
				end

				if not hasKiller and not RoundService.IsEnding then
					RoundService.End()
				end
			end

			return true
		end
	end
end

-- Отвечает за время рауnда и его переключеnие между лобби и раундом

function RoundManager.Init()
	RoundService.CurrentTime = RoundService.IntermissionTime

	RoundService.Connections["RoundConnection"] = RunService.Heartbeat:Connect(function(dt)
		local PlayersTable = Players:GetPlayers()

		if #PlayersTable >= RoundService.MinPlayers then
			RoundService.CurrentTime = math.max(0, RoundService.CurrentTime - dt)

			if RoundService.CurrentTime <= 0 then
				if RoundService.RoundStatus == "Lobby" and not RoundService.IsStarting then
					RoundService.Start()
				elseif RoundService.RoundStatus == "Round" and not RoundService.IsEnding then
					RoundService.End()
				end
			end

			print("Status : "..RoundService.RoundStatus.." Time : "..math.floor(RoundService.CurrentTime))
		end
	end)
end

-- При смерте проверяет есть ли игрок в рауnде и если есть проверяет убийца ли оn и тд

Players.PlayerAdded:Connect(function(plr : Player)
	plr.CharacterAdded:Connect(function(char : Model)
		local hum : Humanoid = char:WaitForChild("Humanoid")
		
		hum.Died:Connect(function()
			local IsInRound = CheckIndex(plr)
			
			if IsInRound then
				plr.Team = Teams.Lobby
			end
		end)
	end)
end)

-- Тоже самое что и выше только если игрок вышел

Players.PlayerRemoving:Connect(function(plr : Player)
	CheckIndex(plr)
end)

return RoundManager