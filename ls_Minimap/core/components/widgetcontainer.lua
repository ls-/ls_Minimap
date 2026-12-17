local _, addon = ...
local C, D, L, LEM = addon.C, addon.D, addon.L, addon.LibEditMode
addon.WidgetContainer = {}

-- Lua
local _G = getfenv(0)

-- Mine
local DUMMY_INFO = {
	barMaxValue = 100,
	barMinValue = 0,
	barValue = 50,
	fillDirectionType = 0,
	glowAnimType = 0,
	hasTimer = false,
	inAnimType = 0,
	layoutDirection = 0,
	modelSceneLayer = 0,
	neutralZoneCenter = 50,
	neutralZoneSize = 0,
	orderIndex = 0,
	outAnimType = 0,
	scriptedAnimationEffectID = 0,
	shownState = 1,
	textureKit = "factions",
	tooltip = "",
	tooltipLoc = 0,
	widgetScale = 0,
	widgetSizeSetting = 0,
	widgetTag = "",
}

function addon.WidgetContainer:Create()
	local container = CreateFrame("Frame", nil, UIParent)
	container:SetFrameStrata(MinimapCluster:GetFrameStrata())
	container:SetFrameLevel(MinimapCluster:GetFrameLevel() + 3)
	container:SetSize(200, 26)
	container:Hide()

	local dummyBar = CreateFrame("Frame", nil, container, "UIWidgetTemplateCaptureBar")
	dummyBar:SetPoint("TOP", 0, 0)
	container.DummyBar = dummyBar

	UIWidgetTemplateCaptureBarMixin.Setup(dummyBar, DUMMY_INFO, dummyBar)

	-- gets shown by the function above
	dummyBar:Hide()

	local function onPositionChanged(_, layoutName, point, x, y)
		C.db.profile.layouts[layoutName].widget_container.point.point = point
		C.db.profile.layouts[layoutName].widget_container.point.x = x
		C.db.profile.layouts[layoutName].widget_container.point.y = y
	end

	LEM:AddFrame(container, onPositionChanged, D.profile.layouts["*"].widget_container.point, L["MINIMAP_WIDGETS"])

	local function layoutCallback(layoutName)
		local config = C.db.profile.layouts[layoutName].widget_container

		container:ClearAllPoints()
		container:SetPoint(config.point.point, config.point.x, config.point.y)
	end

	LEM:RegisterCallback("layout", layoutCallback)

	LEM:RegisterCallback("enter", function()
		local config = addon:GetConfig().widget_container
		if config.enabled then
			container.DummyBar:Show()

			UIWidgetBelowMinimapContainerFrame:ClearAllPoints()
		end
	end)

	LEM:RegisterCallback("exit", function()
		local config = addon:GetConfig().widget_container
		if config.enabled then
			container.DummyBar:Hide()

			UIWidgetBelowMinimapContainerFrame:SetPoint("TOP", container, "TOP", 0, 0)
		end
	end)

	function self:SetEnabled(isEnabled)
		if isEnabled then
			container:Show()

			UIWidgetBelowMinimapContainerFrame:SetParent(container)
			UIWidgetBelowMinimapContainerFrame:ClearAllPoints()

			if LEM.isEditing then
				container.DummyBar:Show()
			else
				container.DummyBar:Hide()

				UIWidgetBelowMinimapContainerFrame:SetPoint("TOP", container, "TOP", 0, 0)
			end
		else
			container:Hide()
			container.DummyBar:Hide()

			UIWidgetBelowMinimapContainerFrame:SetParent(RightManagedFrameContainer)
			UIWidgetBelowMinimapContainerFrame:ClearAllPoints()
		end
	end

	return container
end
