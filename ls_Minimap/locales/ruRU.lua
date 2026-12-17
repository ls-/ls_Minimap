-- Contributors:

local _, addon = ...
local L = addon.L

-- Lua
local _G = getfenv(0)

if GetLocale() ~= "ruRU" then return end

L["AUTO_ZOOM_OUT"] = "Авто-отдаление"
L["CHANGELOG"] = "Список изменений"
L["CHANGELOG_FULL"] = "Полный"
L["COLLAPSE_OPTIONS"] = "Свернуть настройки"
L["COLORED_BORDER"] = "Цветная граница"
L["COORDS"] = "Координаты"
L["COPY_LAYOUT_DESC"] = "Скопировать настройки из другого макета в активный макет."
L["DELETE_LAYOUT_DESC"] = "Удалить настройки другого макета."
L["DOWNLOADS"] = "Загрузки"
L["EXPORT"] = "Экспорт"
L["IMPORT_INSTRUCTIONS"] = "Импортируемая информация макета будет привязана к активному в настоящее время макету."
L["LAYOUT"] = "Макет"
L["LAYOUTS"] = "Макеты"
L["LAYOUTS_DESC"] = [=[Здесь вы можете сбросить, скопировать и удалить настройки, привязанные к вашим макетам.
Обратите внимание, что вся эта информация хранится в вашем активном профиле.]=]
L["LINK_COPY_SUCCESS"] = "Ссылка скопирована в буфер обмена."
L["MINIMAP_WIDGETS"] = "Виджеты миникарты"
L["PROFILE_AND_LAYOUT"] = "Профиль и макет"
L["RESET_LAYOUT"] = "Сбросить |cffffffff\"%s\"|r"
L["RESET_LAYOUT_DESC"] = "Сбросить настройки активного макета по умолчанию."
L["ROUND"] = "Круглая"
L["SHAPE"] = "Форма"
L["SQUARE"] = "Квадратная"
L["SUPPORT_FEEDBACK"] = "Поддержка и обратная связь"
L["TOOLTIP"] = "Подсказка"
L["X_OFFSET"] = "Гориз. смещение"
L["Y_OFFSET"] = "Верт. смещение"
