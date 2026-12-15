-- ClientBus.lua
-- Módulo compartilhado entre cliente (UI e scripts locais).
-- Colocar em: ReplicatedStorage (ou em StarterPlayerScripts e requerir por caminho).

local ClientBus = {}
ClientBus.__index = ClientBus

local _listeners = {}

function ClientBus.On(eventName, callback)
	local listeners = _listeners[eventName]
	if not listeners then
		listeners = {}
		_listeners[eventName] = listeners
	end
	table.insert(listeners, callback)
	return function()
		for i = #listeners, 1, -1 do
			if listeners[i] == callback then
				table.remove(listeners, i)
				break
			end
		end
	end
end

function ClientBus.Emit(eventName, ...)
	if not _listeners[eventName] then
		return
	end
	local args = { ... }
	for _, cb in ipairs(_listeners[eventName]) do
		local ok, err = pcall(cb, table.unpack(args))
		if not ok then
			warn("[ClientBus] " .. tostring(err))
		end
	end
end

return ClientBus
