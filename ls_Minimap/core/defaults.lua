local _, addon = ...
local C, D, L, LEM = addon.C, addon.D, addon.L, addon.LibEditMode

-- Lua
local _G = getfenv(0)
local next = _G.next

-- Mine
do
	local DEFAULT_PRESET
	local defaultIndex = 0

	if C_EditMode.GetEditModeDefaultLayout then
		defaultIndex = C_EditMode.GetEditModeDefaultLayout()
	elseif Constants.EditModeLayoutConsts then
		defaultIndex = Constants.EditModeLayoutConsts.EditModeDefaultLayout
	end

	for k, v in next, Enum.EditModePresetLayouts do
		if v == defaultIndex then
			DEFAULT_PRESET = k
		end
	end

	function addon:GetActiveLayoutName()
		return LEM:GetActiveLayoutName() or DEFAULT_PRESET
	end
end

LEM:RegisterCallback("create", function(newLayoutName, _, sourceLayoutName)
	if sourceLayoutName then
		addon:CopyTable(C.db.profile.layouts[sourceLayoutName], C.db.profile.layouts[newLayoutName])
	end
end)

LEM:RegisterCallback("delete", function(oldLayoutName)
	C.db.profile.layouts[oldLayoutName] = nil
end)

LEM:RegisterCallback("rename", function(oldLayoutName, newLayoutName)
	addon:CopyTable(C.db.profile.layouts[oldLayoutName], C.db.profile.layouts[newLayoutName])

	C.db.profile.layouts[oldLayoutName] = nil
end)

function addon:GetLayout()
	return C.db.profile.layouts[addon:GetActiveLayoutName()]
end

function addon:GetDefaultLayout()
	return D.profile.layouts["*"]
end

local function rgb(...)
	return addon:CreateColor(...)
end

D.global = {
	colors = {
		addon = rgb(255, 130, 67), -- #FF8243 (Crayola Mango Tango)
		none = rgb(202, 202, 202), -- #CACACA
		zone = {
			contested = rgb(250, 179, 0), -- #FAB300 (Blizzard Colour)
			friendly = rgb(26, 255, 26), -- #1AFF1A (Blizzard Colour)
			hostile = rgb(255, 26, 26), -- #FF1A1A (Blizzard Colour)
			sanctuary = rgb(105, 204, 240), -- #68CCEF (Blizzard Colour)
		},
		alliance = {
			flag = rgb(49, 57, 162), -- #3139A2 (7.5PB 3/14)
			border = rgb(255, 180, 2), -- #FFB402 (10YR 8/14)
		},
		horde = {
			flag = rgb(220, 54, 47), -- #DC362F (7.5R 5/16)
			border = rgb(45, 22, 19), -- #28120d (2.5YR 1/2)
		},
	},
	settings = { -- used by expanders
		coords = false,
		mail = false,
		addons = false,
	},
}

D.profile = {
	layouts = {
		["*"] = {
			size = 100, -- 100, 125, 150
			shape = "square", -- "round", "square"
			border_color = false,
			auto_zoom = 5,
			coords = {
				enabled = false,
				background = true,
				point = {0, -150},
			},
			mail = {
				override_point = false,
				point = {-106, 94},
			},
			addons = {
				override_point = false,
				point = {108, 94},
			},
		},
	},
}
