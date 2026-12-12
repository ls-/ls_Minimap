-- Contributors:

local _, addon = ...
local L = addon.L

-- Lua
local _G = getfenv(0)

if GetLocale() ~= "zhTW" then return end

L["EXPORT"] = "輸出"

L["LAYOUT"] = "佈局"
L["LAYOUTS"] = "佈局"
L["LAYOUTS_DESC"] = "您可以在這裡重置、複製和刪除與編輯模式佈局相關的設定。請注意，所有這些資料都儲存在您目前的設定檔中。"
L["IMPORT_INSTRUCTIONS"] = "匯入的佈局資料將與目前活動的編輯模式佈局關聯。"
L["DELETE_LAYOUT_DESC"] = "刪除其他佈局的設定。"
L["COPY_LAYOUT_DESC"] = "將其他佈局中的設定複製到目前佈局中。"
L["PROFILE_AND_LAYOUT"] = "設定檔與佈局"
L["RESET_LAYOUT"] = "重置 |cffffffff\"%s\"|r"
L["RESET_LAYOUT_DESC"] = "將目前佈局的設定重設為預設值。"
