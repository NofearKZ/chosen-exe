--!strict
--[[
	Signal
	Typed in-process event for module-to-module communication. Unlike BindableEvent,
	payloads are passed by reference (tables are not copied). Each handler runs in its
	own thread, so a yielding or erroring handler does not affect the others.

		local changed: Signal.Signal<Player?, string> = Signal.new()
		local connection = changed:Connect(function(player, reason) end)
		changed:Fire(player, "Initial")
		connection:Disconnect()
]]

export type Connection = {
	Connected: boolean,
	Disconnect: (self: Connection) -> (),
}

export type Signal<T...> = {
	Connect: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Once: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Wait: (self: Signal<T...>) -> T...,
	Fire: (self: Signal<T...>, T...) -> (),
	DisconnectAll: (self: Signal<T...>) -> (),
}

type Listener<T...> = {
	Callback: (T...) -> (),
	Connection: Connection,
}

local Signal = {}

function Signal.new<T...>(): Signal<T...>
	local listeners: { Listener<T...> } = {}

	local function connect(callback: (T...) -> ()): Connection
		local connection: Connection = {
			Connected = true,
			Disconnect = function(self: Connection)
				if not self.Connected then
					return
				end
				self.Connected = false
				for index, listener in listeners do
					if listener.Connection == self then
						table.remove(listeners, index)
						break
					end
				end
			end,
		}
		table.insert(listeners, { Callback = callback, Connection = connection })
		return connection
	end

	local signal: Signal<T...> = {
		Connect = function(_self: Signal<T...>, callback: (T...) -> ()): Connection
			return connect(callback)
		end,

		Once = function(_self: Signal<T...>, callback: (T...) -> ()): Connection
			local connection: Connection
			connection = connect(function(...: T...)
				connection:Disconnect()
				callback(...)
			end)
			return connection
		end,

		Wait = function(_self: Signal<T...>): T...
			local thread = coroutine.running()
			local connection: Connection
			connection = connect(function(...: T...)
				connection:Disconnect()
				task.spawn(thread, ...)
			end)
			return coroutine.yield()
		end,

		Fire = function(_self: Signal<T...>, ...: T...)
			for _, listener in table.clone(listeners) do
				if listener.Connection.Connected then
					task.spawn(listener.Callback, ...)
				end
			end
		end,

		DisconnectAll = function(_self: Signal<T...>)
			for _, listener in listeners do
				listener.Connection.Connected = false
			end
			table.clear(listeners)
		end,
	}

	return signal
end

return Signal
