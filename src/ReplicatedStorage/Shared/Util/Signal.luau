--[[
	Signal — Chess VS Checkers!
	მარტივი მოვლენების სისტემა (Connect / Fire / Wait / Once).
]]

local Signal = {}
Signal.__index = Signal

export type Connection = { Disconnect: (self: any) -> (), Connected: boolean }

function Signal.new()
	return setmetatable({ _handlers = {} }, Signal)
end

function Signal:Connect(fn)
	local handlers = self._handlers
	local connection = { Connected = true }
	function connection.Disconnect(c)
		if not c.Connected then
			return
		end
		c.Connected = false
		for i, h in handlers do
			if h == fn then
				table.remove(handlers, i)
				break
			end
		end
	end
	table.insert(handlers, fn)
	return connection
end

function Signal:Once(fn)
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		fn(...)
	end)
	return connection
end

function Signal:Fire(...)
	for _, h in table.clone(self._handlers) do
		task.spawn(h, ...)
	end
end

function Signal:Wait()
	local thread = coroutine.running()
	self:Once(function(...)
		task.spawn(thread, ...)
	end)
	return coroutine.yield()
end

function Signal:DisconnectAll()
	table.clear(self._handlers)
end

return Signal
