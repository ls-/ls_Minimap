std = "none"
max_line_length = false
max_comment_line_length = 120
self = false

exclude_files = {
	".luacheckrc",
	"ls_Minimap/embeds/",
}

ignore = {
	"111/LS.*", -- Setting an undefined global variable starting with LS
	"112/LS.*", -- Mutating an undefined global variable starting with LS
	"113/LS.*", -- Accessing an undefined global variable starting with LS
	"211/_G", -- Unused local variable _G
	"211/C",  -- Unused local variable C
	"211/D",  -- Unused local variable D
	"211/L",  -- Unused local variable L
	"432", -- Shadowing an upvalue argument
}

globals = {
	-- Lua
	"getfenv",
	"print",

	-- SVars
	"LS_MINIMAP_GLOBAL_CONFIG",
}

read_globals = {
	"ActionStatus",
	"ActionStatus_DisplayMessage",
	"AddonCompartmentFrame",
	"C_AddOns",
	"C_DelvesUI",
	"C_EditMode",
	"C_EncodingUtil",
	"C_GuildInfo",
	"C_Map",
	"C_PvP",
	"C_Timer",
	"ColorMixin",
	"CopyTable",
	"CreateFrame",
	"CreateVector2D",
	"CVarCallbackRegistry",
	"DifficultyUtil",
	"EDIT_MODE_MODERN_SYSTEM_MAP",
	"Enum",
	"EventUtil",
	"ExpansionLandingPageMinimapButton",
	"FrameUtil",
	"GameTimeFrame",
	"GameTooltip",
	"GetBuildInfo",
	"GetCVarBool",
	"GetCVarDefault",
	"GetDifficultyInfo",
	"GetFrameMetatable",
	"GetGameTime",
	"GetGuildInfo",
	"GetInstanceInfo",
	"GetLocale",
	"HybridMinimap",
	"InGuildParty",
	"IsControlKeyDown",
	"IsInGuild",
	"LibStub",
	"Minimap",
	"MinimapBackdrop",
	"MinimapCluster",
	"MinimapCompassTexture",
	"MinimapCompassTextureUnderlay",
	"MinimapZoneText",
	"Mixin",
	"PanelTemplates_SetNumTabs",
	"PanelTemplates_SetTab",
	"RequestGuildPartyState",
	"RightManagedFrameContainer",
	"ScrollingFontMixin",
	"ScrollUtil",
	"SetCVar",
	"Settings",
	"SettingsPanel",
	"TimeManagerClockButton",
	"TimeManagerClockTicker",
	"UIParent",
	"UISpecialFrames",
	"UIWidgetBelowMinimapContainerFrame",
	"UIWidgetTemplateCaptureBarMixin",
	"UnitFactionGroup",
	"UnitPosition",
}
