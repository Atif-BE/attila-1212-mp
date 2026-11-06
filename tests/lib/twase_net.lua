-- A fake TWASE network for script-message tests (TWASE fork, notes/TWASE_PLAN.md).
-- Each machine attached gets an env.twase like TWASE's: twase.send(text) queues the text with the machine's local
-- faction as its sender (TWASE writes the sending PC's own key), and refuses what TWASE refuses. deliver() then runs
-- every queued message, in send order, on the handler of every attached machine, as the engine's command stream does.
-- Messages sent while delivering are queued behind and delivered too. A machine that isn't attached has no twase and
-- receives nothing, like a PC without TWASE.

local Net = {}

local MAX_TEXT = 255 -- the command's text: "twase1|" .. sender .. "|" .. message
local MARKER_SIZE = 8 -- "twase1|" and the separator

function Net.new()
	local net = { queue = {}, machines = {} }

	-- opts.version: twase.version (default "1.4.0")
	function net.attach(m, env, local_faction, opts)
		opts = opts or {}
		local entry = { m = m }
		table.insert(net.machines, entry)
		env.twase = {
			version = opts.version or "1.4.0",
			send = function(text)
				if type(text) ~= "string" then error("twase.send(text): expects a string", 2) end
				if text:find("%z") then error("twase.send: the message cannot contain a NUL byte", 2) end
				if #text > MAX_TEXT - MARKER_SIZE - #local_faction then error("twase.send: the message is too long", 2) end
				table.insert(net.queue, { sender = local_faction, text = text })
			end,
			set_message_handler = function(fn)
				if fn ~= nil and type(fn) ~= "function" then error("twase.set_message_handler(handler): expects a function or nil", 2) end
				entry.handler = fn
			end,
		}
		-- opts.capital: twase.set_faction_capital (TWASE src/core/FactionCapital.hpp), recorded in m.log
		if opts.capital then
			env.twase.set_faction_capital = function(faction, region)
				if not faction or faction:is_null_interface() then return false, "no faction" end
				if not region or region:is_null_interface() then return false, "no region" end
				if region:owning_faction():name() ~= faction:name() then return false, "the faction does not own the region" end
				if faction:has_home_region() and faction:home_region():name() == region:name() then return false, "the region is already the capital" end
				table.insert(m.log, { "set_faction_capital", faction:name(), region:name() })
				m.set_capital(faction:name(), region:name())
				return true
			end
		end
		return env.twase
	end

	-- The machine's script state is gone (a reload or rebuild on that PC only): it gets no more messages
	function net.detach(m)
		for i = #net.machines, 1, -1 do
			if net.machines[i].m == m then table.remove(net.machines, i) end
		end
	end

	-- A message as a modified client could send it: any sender
	function net.inject(sender, text)
		table.insert(net.queue, { sender = sender, text = text })
	end

	function net.deliver()
		while #net.queue > 0 do
			local message = table.remove(net.queue, 1)
			for _, entry in ipairs(net.machines) do
				if entry.handler then
					-- TWASE calls the handler under pcall and logs an error
					local ok, err = pcall(entry.handler, message.sender, message.text)
					if not ok then table.insert(entry.m.log, { "twase_handler_error", tostring(err) }) end
				end
			end
		end
	end

	return net
end

return Net
