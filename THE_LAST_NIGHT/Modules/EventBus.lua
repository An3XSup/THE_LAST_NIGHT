-- EventBus.lua
-- Pequeno sistema de eventos pub/sub reutilizável.

local EventBus = {}
EventBus.__index = EventBus

local _handlers = {}

function EventBus:On(eventName, callback)
	local handlers = _handlers[eventName]
	if not handlers then
		handlers = {}
		_handlers[eventName] = handlers
	end
	table.insert(handlers, callback)
	return function()
		for i = #handlers, 1, -1 do
			if handlers[i] == callback then
				table.remove(handlers, i)
				break
			end
		end
	end
end

function EventBus:Emit(eventName, ...)
	if not _handlers[eventName] then return end
	local args = { ... }
	for _, cb in ipairs(_handlers[eventName]) do
		local ok, err = pcall(cb, table.unpack(args))
		if not ok then
			warn("[EventBus] " .. tostring(err))
		end
	end
end

return EventBus
