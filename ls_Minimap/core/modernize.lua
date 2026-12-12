local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L

-- Lua
local _G = getfenv(0)
local next = _G.next

-- Mine
function addon:Modernize(data, name, key)
	if not data.version then return end

	if key == "profile" then
		--> 120007.01
		if data.version < 12000701 then
			if data.layouts then
				data.layouts["*"] = nil
			end

			data.version = 12000701
		end

		--> 120107.02
		if data.version < 12010702 then
			if data.layouts then
				for _, layout in next, data.layouts do
					layout.addons = nil
				end
			end

			data.version = 12010702
		end
	elseif key == "global" then
		--> 120107.03
		if data.version < 12010703 then
			if data.settings then
				data.settings.addons = nil
			end

			data.version = 12010703
		end
	end
end
