local _, addon = ...

-- Lua
local _G = getfenv(0)
local error = _G.error
local issecurevariable = _G.issecurevariable
local next= _G.next
local pairs = _G.pairs
local pcall = _G.pcall
local s_format = _G.string.format
local setmetatable = _G.setmetatable
local t_contains = _G.table.contains
local t_insert = _G.table.insert
local t_removevalue = _G.table.removevalue
local type = _G.type

-- Mine
local C, D, L = {}, {}, {}
addon.C, addon.D, addon.L = C, D, L

------------
-- CONSTS --
------------

do
	local _, _, _, toc = GetBuildInfo()
	addon.GAMEVERSION = {
		[         "Vanilla"] = toc < 16000,
		[         "Forever"] = toc >= 16000 and toc < 20000,
		[  "BurningCrusade"] = toc >= 20000 and toc < 30000,
		[           "Wrath"] = toc >= 30000 and toc < 40000,
		[   "TitanReforged"] = toc >= 38000 and toc < 40000,
		[       "Cataclysm"] = toc >= 40000 and toc < 50000,
		[           "Mists"] = toc >= 50000 and toc < 60000,
		[        "Warlords"] = toc >= 60000 and toc < 70000,
		[          "Legion"] = toc >= 70000 and toc < 80000,
		["BattleForAzeroth"] = toc >= 80000 and toc < 90000,
		[     "Shadowlands"] = toc >= 90000 and toc < 100000,
		[    "Dragonflight"] = toc >= 100000 and toc < 110000,
		[       "WarWithin"] = toc >= 110000 and toc < 120000,
		[        "Midnight"] = toc >= 120000 and toc < 130000,
		[       "LastTitan"] = toc >= 130000 and toc < 140000,
		-- keep retail as its own entry
		[        "Standard"] = toc >= 120000,
	}
end

------------
-- EVENTS --
------------

do
	local oneTimeEvents = {ADDON_LOADED = false, PLAYER_LOGIN = false}
	local registeredEvents = {}

	local dispatcher = CreateFrame("Frame", "LSMinimapEventFrame")
	dispatcher:SetScript("OnEvent", function(_, event, ...)
		for _, func in next, registeredEvents[event] do
			func(...)
		end

		if oneTimeEvents[event] == false then
			oneTimeEvents[event] = true
		end
	end)

	function addon:RegisterEvent(event, func)
		if oneTimeEvents[event] then
			error(s_format("Failed to register for '%s' event, already fired!", event), 3)
		end

		if not func or type(func) ~= "function" then
			error(s_format("Failed to register for '%s' event, no handler!", event), 3)
		end

		if not registeredEvents[event] then
			registeredEvents[event] = {}

			dispatcher:RegisterEvent(event)
		end

		if not t_contains(registeredEvents[event], func) then
			t_insert(registeredEvents[event], func)
		end
	end

	function addon:UnregisterEvent(event, func)
		local funcs = registeredEvents[event]
		if funcs then
			t_removevalue(funcs, func)

			if #funcs == 0 then
				dispatcher:UnregisterEvent(event)
			end
		end
	end
end

----------
-- MISC --
----------

do
	local hiddenFrame = CreateFrame("Frame", nil, UIParent)
	hiddenFrame:Hide()

	function addon:ForceHide(object)
		if not object then return end

		-- EditMode bs
		if object.HideBase then
			object:HideBase(true)
		else
			object:Hide(true)
		end

		if object.EnableMouse then
			object:EnableMouse(false)
		end

		if object.UnregisterAllEvents then
			object:UnregisterAllEvents()
			object:SetAttribute("statehidden", true)
		end

		if object.SetUserPlaced then
			pcall(object.SetUserPlaced, object, true)
			pcall(object.SetDontSavePosition, object, true)
		end

		object:SetParent(hiddenFrame)
	end
end

-------------
-- COLOURS --
-------------

do
	local color_proto = {}

	function color_proto:GetHex()
		return self.hex
	end

	-- override ColorMixin:GetRGBA
	function color_proto:GetRGBA(a)
		return self.r, self.g, self.b, a or self.a
	end

	function addon:CreateColor(r, g, b, a)
		if r > 1 or g > 1 or b > 1 then
			r, g, b = r / 255, g / 255, b / 255
		end

		local color = Mixin({}, ColorMixin, color_proto)
		color:SetRGBA(r, g, b, a)

		-- do not override SetRGBA, so calculate hex separately
		color.hex = color:GenerateHexColor()

		return color
	end
end

------------
-- TABLES --
------------

function addon:CopyTable(src, dest, ignore)
	if type(dest) ~= "table" then
		dest = {}
	end

	for k, v in next, src do
		if not ignore or not ignore[k] then
			if type(v) == "table" then
				dest[k] = self:CopyTable(v, dest[k])
			else
				dest[k] = v
			end
		end
	end

	return dest
end

-- a copy of removeDefaults from AceDB-3.0
function addon:DiffTable(dest, src, blocker)
	setmetatable(dest, nil)

	for k, v in pairs(src) do
		if k == "*" or k == "**" then
			if type(v) == "table" then
				for key, value in pairs(dest) do
					if type(value) == "table" then
						if src[key] == nil and (not blocker or blocker[key] == nil) then
							addon:DiffTable(value, v)

							if next(value) == nil then
								dest[key] = nil
							end
						elseif k == "**" then
							addon:DiffTable(value, v, src[key])
						end
					end
				end
			elseif k == "*" then
				for key, value in pairs(dest) do
					if src[key] == nil and v == value then
						dest[key] = nil
					end
				end
			end
		elseif type(v) == "table" and type(dest[k]) == "table" then
			addon:DiffTable(dest[k], v, blocker and blocker[k])

			if next(dest[k]) == nil then
				dest[k] = nil
			end
		else
			if dest[k] == src[k] and (not blocker or blocker[k] == nil) then
				dest[k] = nil
			end
		end
	end
end

function addon:PurgeKey(t, k)
	t[k] = nil

	local c = 42
	repeat
		if t[c] == nil then
			t[c] = nil
		end

		c = c + 1
		print(c)
	until issecurevariable(t, k)
end
