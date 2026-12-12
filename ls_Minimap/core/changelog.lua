local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L

-- Lua
local _G = getfenv(0)

-- Mine
addon.CHANGELOG = [[
- Added WoW Forever support.
- Added the layout data manager. Can be found in Options > AddOns > LS: Minimap > Layouts.
- Integrated the addon compartment button into the header, thus removed the addon compartment position overrides.
- Completely overhauled the difficulty flag. All new faction-based design. It now supports guild colours for guild groups, otherwise faction colours are used.
]]
