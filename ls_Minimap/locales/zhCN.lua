-- Contributors:

local _, addon = ...
local L = addon.L

-- Lua
local _G = getfenv(0)

if GetLocale() ~= "zhCN" then return end

L["EXPORT"] = "输出"

L["LAYOUT"] = "布局"
L["LAYOUTS"] = "布局"
L["LAYOUTS_DESC"] = "在这里可以重置、复制或删除与编辑模式布局绑定的设置。请注意，这些数据都保存在当前配置中。"
L["IMPORT_INSTRUCTIONS"] = "导入的布局数据将绑定到当前启用的编辑模式布局。"
L["DELETE_LAYOUT_DESC"] = "删除其他布局的设置。"
L["COPY_LAYOUT_DESC"] = "将其他布局的设置复制到当前布局。"
L["PROFILE_AND_LAYOUT"] = "配置与布局"
L["RESET_LAYOUT"] = "重置 |cffffffff\"%s\"|r"
L["RESET_LAYOUT_DESC"] = "将当前布局的设置恢复为默认值。"
