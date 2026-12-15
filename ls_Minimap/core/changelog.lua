local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L

-- Lua
local _G = getfenv(0)

-- Mine
addon.CHANGELOG = [[
- Added missing support for difficulty banners in PvP.
- Added an option to show a tooltip with detailed difficulty info. Disabled by default.
]]
