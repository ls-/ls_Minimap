local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L

-- Lua
local _G = getfenv(0)

-- Mine
L["ADDON_NAME"] = ("LS: |c%sMinimap|r"):format(D.global.colors.addon:GetHex())
L["CURSEFORGE"] = "CurseForge"
L["DISCORD"] = "Discord"
L["GITHUB"] = "GitHub"
L["WAGO"] = "Wago"
L["WOWINTERFACE"] = "WoWInterface"
L["INFO"] = D.global.colors.addon:WrapTextInColorCode(_G.INFO)

L["DEFAULT_VALUE"] = _G.DEFAULT .. _G. HEADER_COLON .. " |cffffffff%s|r"
L["IMPORT"] = _G.HUD_EDIT_MODE_IMPORT_LAYOUT

-- Require translation
L["AUTO_ZOOM_OUT"] = "Auto Zoom Out"
L["CHANGELOG"] = "Changelog"
L["CHANGELOG_FULL"] = "Full"
L["COLLAPSE_OPTIONS"] = "Collapse Options"
L["COLORED_BORDER"] = "Colored Border"
L["COORDS"] = "Coordinates"
L["COPY_LAYOUT_DESC"] = "Copy the settings from another layout into the current layout."
L["DELETE_LAYOUT_DESC"] = "Delete the settings of another layout."
L["DOWNLOADS"] = "Downloads"
L["EXPORT"] = "Export"
L["IMPORT_INSTRUCTIONS"] = "The imported layout data will be tied to the currently active Edit Mode layout."
L["LAYOUT"] = "Layout"
L["LAYOUTS"] = "Layouts"
L["LAYOUTS_DESC"] = [=[Here you can reset, copy, and delete the settings tied to your Edit Mode layouts.
Please note, all of this data is stored in your current profile.]=]
L["LINK_COPY_SUCCESS"] = "Link Copied to Clipboard"
L["MINIMAP_WIDGETS"] = "Minimap Widgets"
L["PROFILE_AND_LAYOUT"] = "Profile & Layout"
L["RESET_LAYOUT"] = "Reset |cffffffff\"%s\"|r"
L["RESET_LAYOUT_DESC"] = "Reset the settings of the current layout to their defaults."
L["ROUND"] = "Round"
L["SHAPE"] = "Shape"
L["SQUARE"] = "Square"
L["SUPPORT_FEEDBACK"] = "Support & Feedback"
L["TOOLTIP"] = "Tooltip"
L["X_OFFSET"] = "Horiz. Offset"
L["Y_OFFSET"] = "Vert. Offset"
