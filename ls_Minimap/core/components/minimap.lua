local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L
addon.Minimap = {}

-- Lua
local _G = getfenv(0)
local hooksecurefunc = _G.hooksecurefunc
local next = _G.next
local unpack = _G.unpack

-- Mine
local LOCAL_FRAME = CopyTable(GetFrameMetatable().__index)

local T = {
	round = {
		[100] = {
			"Interface\\AddOns\\ls_Minimap\\assets\\border-round-100-outer.png",
			"Interface\\AddOns\\ls_Minimap\\assets\\border-round-100-inner" .. (addon.GAMEVERSION.Forever and "-forever.png" or ".png"),
			432 / 2,
		},
		[125] = {
			"Interface\\AddOns\\ls_Minimap\\assets\\border-round-125-outer.png",
			"Interface\\AddOns\\ls_Minimap\\assets\\border-round-125-inner" .. (addon.GAMEVERSION.Forever and "-forever.png" or ".png"),
			532 / 2,
		},
		[150] = {
			"Interface\\AddOns\\ls_Minimap\\assets\\border-round-150-outer.png",
			"Interface\\AddOns\\ls_Minimap\\assets\\border-round-150-inner" .. (addon.GAMEVERSION.Forever and "-forever.png" or ".png"),
			628 / 2,
		},
	},
	square = {
		[100] = {
			"Interface\\AddOns\\ls_Minimap\\assets\\border-square-100-outer.png",
			"Interface\\AddOns\\ls_Minimap\\assets\\border-square-100-inner" .. (addon.GAMEVERSION.Forever and "-forever.png" or ".png"),
			432 / 2,
		},
		[125] = {
			"Interface\\AddOns\\ls_Minimap\\assets\\border-square-125-outer.png",
			"Interface\\AddOns\\ls_Minimap\\assets\\border-square-125-inner" .. (addon.GAMEVERSION.Forever and "-forever.png" or ".png"),
			532 / 2,
		},
		[150] = {
			"Interface\\AddOns\\ls_Minimap\\assets\\border-square-150-outer.png",
			"Interface\\AddOns\\ls_Minimap\\assets\\border-square-150-inner" .. (addon.GAMEVERSION.Forever and "-forever.png" or ".png"),
			628 / 2,
		},
	},
}

local S = {
	[100] = {
		432 / 2 + 20,
		432 / 2 - 22,
	},
	[125] = {
		532 / 2 + 20,
		532 / 2 - 22,
	},
	[150] = {
		628 / 2 + 20,
		628 / 2 - 22,
	},
}

local LP = {
	[100] = {
		["square"] = {"BOTTOMLEFT", Minimap, "BOTTOMLEFT", -2, -2},
		["round"] = {"BOTTOMLEFT", Minimap, "BOTTOMLEFT", 2, 2},
	},
	[125] = {
		["square"] = {"BOTTOMLEFT", Minimap, "BOTTOMLEFT", -2, -2},
		["round"] = {"BOTTOMLEFT", Minimap, "BOTTOMLEFT", 9, 9},
	},
	[150] = {
		["square"] = {"BOTTOMLEFT", Minimap, "BOTTOMLEFT", -2, -2},
		["round"] = {"BOTTOMLEFT", Minimap, "BOTTOMLEFT", 16, 15},
	},
}

-- these are used a lot and annoying
addon.HeaderUnderneath = false
addon.MinimapSize = S[100][2]
addon.MinimapShape = "round"
addon.MinimapClusterSize = S[100][1]
addon.LandingPagePoint = LP[100]["round"]

local minimap_proto = {}

do
	local ZONE_TYPE_TO_COLOR = {
		["arena"] = "hostile",
		["combat"] = "hostile",
		["contested"] = "contested",
		["friendly"] = "friendly",
		["hostile"] = "hostile",
		["sanctuary"] = "sanctuary",
	}

	function minimap_proto:SetSmoothVertexColor(r, g, b, a)
		local color = self.ColorAnim.color
		a = a or 1

		if color.r == r and color.g == g and color.b == b and color.a == a then return end

		color.r, color.g, color.b, color.a = self.Border:GetVertexColor()
		self.ColorAnim.Anim:SetStartColor(color)

		color.r, color.g, color.b, color.a = r, g, b, a
		self.ColorAnim.Anim:SetEndColor(color)

		self.ColorAnim:Play()
	end

	function minimap_proto:UpdateBorderColor()
		if addon:GetConfig().border_color then
			self:SetSmoothVertexColor((C.db.global.colors.zone[ZONE_TYPE_TO_COLOR[C_PvP.GetZonePVPInfo() or "contested"]]):GetRGB())
		else
			self:SetSmoothVertexColor(C.db.global.colors.none:GetRGB())
		end
	end

	function minimap_proto:OnEventHook(event)
		if event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" or event == "ZONE_CHANGED_NEW_AREA" then
			self:UpdateBorderColor()
		end
	end

	function addon.Minimap:UpdateHybridMinimap()
		if addon.MinimapShape == "square" then
			HybridMinimap.CircleMask:SetTexture("Interface\\BUTTONS\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		else
			HybridMinimap.CircleMask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		end

		HybridMinimap.MapCanvas:SetMaskTexture(HybridMinimap.CircleMask)
	end
end

function addon.Minimap:Create()
	hooksecurefunc(MinimapCluster, "SetSize", function()
		LOCAL_FRAME.SetSize(MinimapCluster, addon.MinimapClusterSize, addon.MinimapClusterSize)
	end)

	Mixin(Minimap, minimap_proto)

	Minimap:RegisterEvent("ZONE_CHANGED")
	Minimap:RegisterEvent("ZONE_CHANGED_INDOORS")
	Minimap:RegisterEvent("ZONE_CHANGED_NEW_AREA")
	Minimap:HookScript("OnEvent", Minimap.OnEventHook)

	local textureParent = CreateFrame("Frame", nil, Minimap)
	textureParent:SetFrameLevel(Minimap:GetFrameLevel() + 1)
	textureParent:SetPoint("BOTTOMRIGHT", 0, 0)
	textureParent:SetPoint("TOPLEFT", 0, 0)
	Minimap.TextureParent = textureParent

	local border = textureParent:CreateTexture(nil, "BORDER", nil, 1)
	border:SetPoint("CENTER", 0, 0)
	border:SetVertexColor(C.db.global.colors.none:GetRGB())
	border:SetSnapToPixelGrid(false)
	border:SetTexelSnappingBias(0)
	Minimap.Border = border

	local ag = border:CreateAnimationGroup()
	ag.color = {a = 1}
	Minimap.ColorAnim = ag

	local anim = ag:CreateAnimation("VertexColor")
	anim:SetDuration(0.125)
	ag.Anim = anim

	local foreground = textureParent:CreateTexture(nil, "BORDER", nil, 3)
	foreground:SetPoint("CENTER", 0, 0)
	foreground:SetSnapToPixelGrid(false)
	foreground:SetTexelSnappingBias(0)
	Minimap.Foreground = foreground

	local backgroundParent = CreateFrame("Frame", nil, Minimap)
	backgroundParent:SetFrameStrata("BACKGROUND")
	backgroundParent:SetFrameLevel(1)
	backgroundParent:SetPoint("BOTTOMRIGHT", 0, 0)
	backgroundParent:SetPoint("TOPLEFT", 0, 0)
	Minimap.BackgroundParent = backgroundParent

	local background = backgroundParent:CreateTexture(nil, "BACKGROUND", nil, -7)
	background:SetAllPoints(Minimap)
	background:SetTexture("Interface\\HELPFRAME\\DarkSandstone-Tile", "REPEAT", "REPEAT")
	background:SetHorizTile(true)
	background:SetVertTile(true)
	background:Hide()
	Minimap.Background = background

	local headerParent = CreateFrame("Frame", nil, MinimapCluster)
	headerParent:SetFrameStrata(MinimapCluster:GetFrameStrata())
	headerParent:SetFrameLevel(MinimapCluster:GetFrameLevel() + 1)
	headerParent:SetPoint("LEFT", 14, 0)
	headerParent:SetPoint("RIGHT", -14, 0)
	MinimapCluster.HeaderParent = headerParent

	if addon.GAMEVERSION.Forever then
		headerParent:SetHeight(23)
	else
		headerParent:SetHeight(17)
	end

	if addon.GAMEVERSION.Forever then
		MinimapCluster.DaytimeIndicator = addon.Daytime:Create(MinimapCluster.ZoneTextButton)
	else
		MinimapCluster.DaytimeIndicator = addon.Daytime:Create(MinimapCluster.ZoneTextButton.BorderTop)
	end

	MinimapCluster.DifficultyBanner = addon.Banner:Create()
	MinimapCluster.Coords = addon.Coords:Create()
	MinimapCluster.WidgetContainer = addon.WidgetContainer:Create()

	local zoomer
	local function resetZoom()
		Minimap:SetZoom(0)
	end

	hooksecurefunc(Minimap, "SetZoom", function(_, level)
		if zoomer then
			zoomer:Cancel()
		end

		local auto_zoom = addon:GetConfig().auto_zoom
		if level ~= 0 and auto_zoom ~= 0 then
			zoomer = C_Timer.NewTimer(auto_zoom, resetZoom)
		end
	end)

	hooksecurefunc(MinimapCluster, "SetHeaderUnderneath", function(_, isUnderneath)
		addon.HeaderUnderneath = isUnderneath

		local config = addon:GetConfig()
		addon.Minimap:UpdateLayout(config.size, config.shape)
	end)

	MinimapCompassTexture:SetTexture(0)

	hooksecurefunc(MinimapCluster, "UpdateMinimapConfig", function()
		MinimapCompassTexture:SetTexture(0)
		MinimapCompassTextureUnderlay:SetTexture(0)

		local config = addon:GetConfig()
		addon.Minimap:UpdateLayout(config.size, config.shape)
	end)

	hooksecurefunc(ExpansionLandingPageMinimapButton, "RefreshButton", addon.Minimap.UpdateLandingPagebutton)
	hooksecurefunc(ExpansionLandingPageMinimapButton, "UpdateIconForGarrison", addon.Minimap.UpdateLandingPagebutton)

	if addon.GAMEVERSION.Forever then
		AddonCompartmentFrame:SetSize(23, 23)
		AddonCompartmentFrame.AddTexture:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\button-square.png")
		AddonCompartmentFrame.StateTexture:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\button-square.png")

		hooksecurefunc(AddonCompartmentFrame, "OnButtonStateChanged", function(self)
			self.StateTexture:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\button-square.png")
		end)
	else
		AddonCompartmentFrame:SetSize(17, 17)
	end

	hooksecurefunc(AddonCompartmentFrame, "SetShown", function()
		local config = addon:GetConfig()
		addon.Minimap:UpdateLayout(config.size, config.shape)
	end)

	if addon.GAMEVERSION.Standard then
		MinimapCluster.ZoneTextButton.BorderTop:SetSize(0, 0)
		MinimapCluster.ZoneTextButton.BorderTop:SetAllPoints()
	end

	if MinimapCluster.DielFrame then
		addon:ForceHide(MinimapCluster.DielFrame)
	end

	if addon.GAMEVERSION.Forever then
		MinimapCluster.Tracking:SetSize(23, 23)
	else
		MinimapCluster.Tracking:SetSize(17, 17)
	end

	MinimapCluster.Tracking:ClearAllPoints()
	MinimapCluster.Tracking:SetPoint("TOPLEFT", headerParent, "TOPLEFT", 0, 0)

	if addon.GAMEVERSION.Forever then
		MinimapCluster.ZoneTextButton:SetSize(0, 23)
	else
		MinimapCluster.ZoneTextButton:SetSize(0, 17)
	end

	MinimapCluster.ZoneTextButton:ClearAllPoints()

	MinimapZoneText:SetSize(0, 0)
	MinimapZoneText:ClearAllPoints()
	MinimapZoneText:SetPoint("TOPLEFT", 6, 0)
	MinimapZoneText:SetPoint("BOTTOMRIGHT", -42, 0) -- TimeManagerClockButton is 40px wide
	MinimapZoneText:SetFontObject("GameFontHighlight")
	MinimapZoneText:SetJustifyH("LEFT")
	MinimapZoneText:SetJustifyV("MIDDLE")

	if addon.GAMEVERSION.Standard then
		GameTimeFrame:SetSize(17, 17)

		GameTimeFrame.StateTexture:ClearAllPoints()
		GameTimeFrame.StateTexture:SetPoint("TOPLEFT", 1, -1)
		GameTimeFrame.StateTexture:SetPoint("BOTTOMRIGHT", 3, -1)
	end

	EventUtil.ContinueOnAddOnLoaded("Blizzard_TimeManager", function()
		TimeManagerClockButton:SetSize(0, 0)
		TimeManagerClockButton:ClearAllPoints()
		TimeManagerClockButton:SetHitRectInsets(0, 0, 0, 0)
		TimeManagerClockButton:SetPoint("TOPRIGHT", MinimapCluster.ZoneTextButton, "TOPRIGHT", 0, 0)
		TimeManagerClockButton:SetPoint("BOTTOMLEFT", MinimapCluster.ZoneTextButton, "BOTTOMRIGHT", -40, 0)

		TimeManagerClockTicker:SetFontObject("GameFontHighlight")
		TimeManagerClockTicker:SetSize(0, 0)
		TimeManagerClockTicker:ClearAllPoints()
		TimeManagerClockTicker:SetJustifyH("RIGHT")
		TimeManagerClockTicker:SetJustifyV("MIDDLE")

		if addon.GAMEVERSION.Forever then
			TimeManagerClockTicker:SetPoint("RIGHT", -6, 0)
		else
			TimeManagerClockTicker:SetPoint("RIGHT", -4, 0)
		end
	end)

	for _, obj in next, {
			Minimap.ZoomIn,
			Minimap.ZoomOut,
			Minimap.ZoomHitArea,
			MinimapBackdrop.StaticOverlayTexture,
			MinimapCluster.MinimapContainer.PlayerCoords,
	} do
		addon:ForceHide(obj)
	end

	if not HybridMinimap then
		EventUtil.ContinueOnAddOnLoaded("Blizzard_HybridMinimap", addon.Minimap.UpdateHybridMinimap)
	end
end

-- At odds with the fierce looking face...
local function theBodyIsRound()
	return "ROUND"
end

local function theBodyIsSquare()
	return "SQUARE"
end

function addon.Minimap:UpdateLayout(size, shape)
	Minimap.Border:SetTexture(T[shape][size][1])
	Minimap.Border:SetSize(T[shape][size][3], T[shape][size][3])

	Minimap.Foreground:SetTexture(T[shape][size][2])
	Minimap.Foreground:SetSize(T[shape][size][3], T[shape][size][3])

	if shape == "round" then
		Minimap:SetArchBlobRingScalar(1)
		Minimap:SetQuestBlobRingScalar(1)
		Minimap:SetTaskBlobRingScalar(1)
		Minimap:SetMaskTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")

		Minimap.Background:Hide()

		-- for LDBIcon-1.0
		GetMinimapShape = theBodyIsRound
	else
		Minimap:SetArchBlobRingScalar(0)
		Minimap:SetQuestBlobRingScalar(0)
		Minimap:SetTaskBlobRingScalar(0)
		Minimap:SetMaskTexture("Interface\\BUTTONS\\WHITE8X8")

		Minimap.Background:Show()

		-- for LDBIcon-1.0
		GetMinimapShape = theBodyIsSquare
	end

	addon.MinimapShape = shape
	addon.MinimapClusterSize = S[size][1]
	addon.MinimapSize = S[size][2]
	addon.LandingPagePoint = LP[size][shape]

	LOCAL_FRAME.SetSize(MinimapCluster, addon.MinimapClusterSize, addon.MinimapClusterSize)

	Minimap:SetSize(addon.MinimapSize, addon.MinimapSize)
	Minimap:ClearAllPoints()

	local LDBIcon = LibStub("LibDBIcon-1.0", true)
	if LDBIcon then
		LDBIcon:SetButtonRadius(LDBIcon.radius)
	end

	MinimapCluster.DifficultyBanner:UpdateTextures()
	MinimapCluster.DifficultyBanner:Update()

	AddonCompartmentFrame:ClearAllPoints()
	AddonCompartmentFrame:SetPoint("TOPRIGHT", MinimapCluster.HeaderParent, "TOPRIGHT", 0, 0)

	GameTimeFrame:ClearAllPoints()
	MinimapCluster.ZoneTextButton:ClearAllPoints()
	MinimapCluster.DifficultyBanner:ClearAllPoints()

	if addon.GAMEVERSION.Forever then
		-- ! don't attach it to AddonCompartmentFrame
		local offsetX = AddonCompartmentFrame:IsShown() and -22 or 0
		GameTimeFrame:SetPoint("TOPRIGHT", MinimapCluster.HeaderParent, "TOPRIGHT", offsetX, 0)

		MinimapCluster.ZoneTextButton:SetPoint("TOPLEFT", MinimapCluster.Tracking, "TOPRIGHT", -2, 0)
		MinimapCluster.ZoneTextButton:SetPoint("TOPRIGHT", GameTimeFrame, "TOPLEFT", 2, 0)

		if addon.HeaderUnderneath then
			MinimapCluster.HeaderParent:ClearPoint("TOP")
			MinimapCluster.HeaderParent:SetPoint("BOTTOM", MinimapCluster, "BOTTOM", 0, 0)
		else
			MinimapCluster.HeaderParent:ClearPoint("BOTTOM")
			MinimapCluster.HeaderParent:SetPoint("TOP", MinimapCluster, "TOP", 0, 0)
		end
	else
		-- ! don't attach it to AddonCompartmentFrame
		local offsetX = AddonCompartmentFrame:IsShown() and -18 or 0
		GameTimeFrame:SetPoint("TOPRIGHT", MinimapCluster.HeaderParent, "TOPRIGHT", offsetX, 0)

		MinimapCluster.ZoneTextButton:SetPoint("TOPLEFT", MinimapCluster.Tracking, "TOPRIGHT", 1, 0)
		MinimapCluster.ZoneTextButton:SetPoint("TOPRIGHT", GameTimeFrame, "TOPLEFT", -1, 0)

		if addon.HeaderUnderneath then
			MinimapCluster.HeaderParent:ClearPoint("TOP")
			MinimapCluster.HeaderParent:SetPoint("BOTTOM", MinimapCluster, "BOTTOM", 0, 3)
		else
			MinimapCluster.HeaderParent:ClearPoint("BOTTOM")
			MinimapCluster.HeaderParent:SetPoint("TOP", MinimapCluster, "TOP", 0, -3)
		end
	end

	if addon.HeaderUnderneath then
		Minimap:SetPoint("CENTER", MinimapCluster, "CENTER", 0, 10)

		if shape == "square" then
			MinimapCluster.DifficultyBanner:SetPoint("TOPRIGHT", Minimap, "TOPRIGHT", 6, 8)
		else
			MinimapCluster.DifficultyBanner:SetPoint("BOTTOMRIGHT", MinimapCluster.HeaderParent, "TOPRIGHT", 4, -3)
		end
	else
		Minimap:SetPoint("CENTER", MinimapCluster, "CENTER", 0, -10)

		if shape == "square" then
			MinimapCluster.DifficultyBanner:SetPoint("TOPRIGHT", Minimap, "TOPRIGHT", 6, 8)
		else
			MinimapCluster.DifficultyBanner:SetPoint("TOPRIGHT", MinimapCluster.HeaderParent, "BOTTOMRIGHT", 4, 4)
		end
	end

	if HybridMinimap then
		self:UpdateHybridMinimap()
	end

	self:UpdateLandingPagebutton()
	self:UpdateMail()
end

function addon.Minimap:UpdateLandingPagebutton()
	ExpansionLandingPageMinimapButton:ClearAllPoints()
	ExpansionLandingPageMinimapButton:SetPoint(unpack(addon.LandingPagePoint))
end

function addon.Minimap:UpdateMail()
	local mail = addon:GetConfig().mail

	MinimapCluster.IndicatorFrame:SetFrameLevel(Minimap:GetFrameLevel() + 1)
	MinimapCluster.IndicatorFrame:ClearAllPoints()

	if mail.override_point then
		MinimapCluster.IndicatorFrame:SetPoint("CENTER", mail.point[1], mail.point[2])
	else
		if addon.GAMEVERSION.Forever then
			if addon.MinimapShape == "square" then
				MinimapCluster.IndicatorFrame:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 0, 0)
			elseif addon.HeaderUnderneath then
				MinimapCluster.IndicatorFrame:SetPoint("BOTTOMLEFT", MinimapCluster.HeaderParent, "TOPLEFT", 0, 0)
			else
				MinimapCluster.IndicatorFrame:SetPoint("TOPLEFT", MinimapCluster.HeaderParent, "BOTTOMLEFT", 0, 0)
			end
		else
			if addon.MinimapShape == "square" then
				MinimapCluster.IndicatorFrame:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 2, -2)
			elseif addon.HeaderUnderneath then
				MinimapCluster.IndicatorFrame:SetPoint("BOTTOMLEFT", MinimapCluster.HeaderParent, "TOPLEFT", -1, 0)
			else
				MinimapCluster.IndicatorFrame:SetPoint("TOPLEFT", MinimapCluster.HeaderParent, "BOTTOMLEFT", -1, 0)
			end
		end
	end
end
