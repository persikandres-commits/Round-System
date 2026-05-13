local Players = game:GetService("Players")
local Teams = game:GetService("Teams")

local RoundService = {}

RoundService.RoundStatus = "Lobby"
RoundService.CurrentTime = 0
RoundService.InRoundPlayersTable = {}
RoundService.Connections = {}

 --- >> { CONFIG } << ---------------------------------------->

RoundService.RoundTime = 30
RoundService.IntermissionTime = 3
RoundService.MinPlayers = 2

 ----------------------------------------------------------------->

RoundService.IsStarting = false
RoundService.IsEnding = false

function RoundService.Start()
	if RoundService.IsStarting then return end
	if RoundService.RoundStatus ~= "Lobby" then return end

	RoundService.IsStarting = true

	RoundService.RoundStatus = "Round"
	RoundService.CurrentTime = RoundService.RoundTime
	RoundService.InRoundPlayersTable = Players:GetPlayers()
	
	if #RoundService.InRoundPlayersTable < 2 then
		RoundService.IsStarting = false
		return 
	end

	local Killer = RoundService.InRoundPlayersTable[math.random(1, #RoundService.InRoundPlayersTable)]

	for _, plr in pairs(RoundService.InRoundPlayersTable) do
		task.spawn(function()
			if plr then
				if plr == Killer then
					plr.Team = Teams.Killers
				else
					plr.Team = Teams.Survivors
				end

				plr:LoadCharacter()
			end
		end)
	end

	RoundService.IsStarting = false
end

function RoundService.End()
	if RoundService.IsEnding then return end
	if RoundService.RoundStatus ~= "Round" then return end

	RoundService.IsEnding = true

	for _, plr in pairs(RoundService.InRoundPlayersTable) do
		task.spawn(function()
			if plr then
				plr.Team = Teams.Lobby
				plr:LoadCharacter()
			end
		end)
	end

	table.clear(RoundService.InRoundPlayersTable)
	RoundService.CurrentTime = RoundService.IntermissionTime
	RoundService.RoundStatus = "Lobby"

	RoundService.IsEnding = false
end

function RoundService.Disconnect(ConnectionName : string)
	if ConnectionName ~= nil and ConnectionName ~= "" then
		local Connection =  RoundService.Connections[ConnectionName]

		if Connection then
			Connection:Disconnect()
		end
	end
end

function RoundService.DisconnectAll()
	if #RoundService.Connections > 1 then
		for _, connection in pairs(RoundService.Connections) do
			task.spawn(function()
				if connection then
					connection:Disconnect()
					table.remove(RoundService.Connections, table.find(RoundService.Connections, connection))
				end
			end)
		end
	else
		print("Use another method Disconnect() because in table is < 2 connections")
	end
end

return RoundService