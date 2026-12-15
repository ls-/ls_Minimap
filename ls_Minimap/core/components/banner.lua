local _, addon = ...
local C, D, L = addon.C, addon.D, addon.L
addon.Banner = {}

-- Lua
local _G = getfenv(0)

-- Mine
local GUILD_ACHIEVEMENTS_ELIGIBLE = _G.GUILD_ACHIEVEMENTS_ELIGIBLE:gsub("(%%.-[sd])", "|cffffffff%1|r")
local NEIGHBORHOOD = _G.HOUSEFINDER_NEIGHBORHOOD_LABEL:gsub("[:：]", "")

local EVENTS = {
	"GROUP_ROSTER_UPDATE",
	"GUILD_PARTY_STATE_UPDATED",
	"INSTANCE_GROUP_SIZE_CHANGED",
	"PARTY_MEMBER_DISABLE",
	"PARTY_MEMBER_ENABLE",
	"PLAYER_DIFFICULTY_CHANGED",
	"UPDATE_INSTANCE_INFO",
	"ZONE_CHANGED",
}

local function scenarioIsDelve()
	return C_DelvesUI.HasActiveDelve() and not C_DelvesUI.IsInLair()
end

local DIFFICULTY_NAMES = {
	[34] = _G.GDAPI_REALMTYPE_PVP,
	[208] = _G.DELVE_LABEL,
}

-- Blizz don't fully support delves atm
local function getDifficultyName(ID)
	return DifficultyUtil.GetDifficultyName(ID) or DIFFICULTY_NAMES[ID]
end

local WORLD_TIER_DIFFICULTY_NAMES = {
	[Enum.WorldTierDifficulty.Heroic] = _G.WORLD_TIER_HEROIC,
	[Enum.WorldTierDifficulty.Mythic] = _G.WORLD_TIER_MYTHIC,
}

local function getWorldTierDifficulty()
	local id = C_DelvesUI.GetWorldTierDifficultyForActivePlayer()

	return id, WORLD_TIER_DIFFICULTY_NAMES[id]
end

local banner_proto = {}

local deferredUpdate, timer

function banner_proto:OnEvent(event)
	if not deferredUpdate then
		-- it's static, so avoid creating it again and again
		deferredUpdate = function()
			self:Update()

			timer = nil
		end
	end

	if event ~= "GUILD_PARTY_STATE_UPDATED" then
		if IsInGuild() then
			RequestGuildPartyState()
		end
	end

	if not timer then
		-- depending on the kind of an instance you enter it can fire 5+ times
		timer = C_Timer.NewTimer(1, deferredUpdate)
	end
end

function banner_proto:OnEnter()
	if self.difficultyID and self.difficultyName then

		GameTooltip:SetOwner(self, "ANCHOR_NONE")
		GameTooltip:SetPoint("TOPRIGHT", self, "CENTER", -2, -2)
		GameTooltip:SetText(self.instanceName, 1, 1, 1)
		GameTooltip:AddLine(self.difficultyName)

		if self.isGuildGroup then
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine(GUILD_ACHIEVEMENTS_ELIGIBLE:format(self.numGuildRequired, self.curPlayerCap, GetGuildInfo("player")), nil, nil, nil, true)
		end

		GameTooltip:Show()
	end
end

function banner_proto:OnLeave()
	GameTooltip:Hide()
end

function banner_proto:UpdateTextures()
	local faction = UnitFactionGroup("player")
	if faction == "Neutral" then
		faction = "Alliance"
	end

	self.Flag:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\difficulty-banner-" .. faction .. ".png")
	self.Border:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\difficulty-banner-border-" .. faction .. ".png")

	if addon.HeaderUnderneath and addon.MinimapShape == "round" then
		self.Holder:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\difficulty-banner-pole.png")
	else
		self.Holder:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\difficulty-banner-header.png")
	end
end

function banner_proto:Update()
	self.instanceName = nil
	self.difficultyID = nil
	self.difficultyName = nil
	self.isGuildGroup = nil
	self.curPlayerCap = nil
	self.maxPlayerCap = nil
	self:Hide()

	local instanceName, instanceType, difficultyID, _, maxPlayers, _, _, _, instanceGroupSize, _, hasWorldTier = GetInstanceInfo()
	if hasWorldTier then
		local id, difficultyName = getWorldTierDifficulty()
		if not difficultyName then return end

		self.instanceName = instanceName
		self.difficultyID = id
		self.difficultyName = difficultyName
		self.maxPlayerCap = maxPlayers
		self.curPlayerCap = instanceGroupSize

		if id == Enum.WorldTierDifficulty.Heroic then
			self.Icon:SetAtlas("ui-hud-minimap-guildbanner-heroic-large")
		elseif id == Enum.WorldTierDifficulty.Mythic then
			self.Icon:SetAtlas("ui-hud-minimap-guildbanner-mythic-large")
		end

		self:Show()
	elseif instanceType == "arena" or instanceType == "pvp" then
		self.instanceName = instanceName
		self.difficultyID = difficultyID
		self.difficultyName = getDifficultyName(difficultyID)
		self.maxPlayerCap = maxPlayers
		self.curPlayerCap = instanceGroupSize

		local faction = UnitFactionGroup("player")
		if faction == "Neutral" then
			faction = "Alliance"
		end

		self.Icon:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\icon-pvp-" .. faction .. ".png")
		self:Show()
	elseif instanceType == "raid" or instanceType == "party" then
		local _, _, isHeroic, isChallengeMode, displayHeroic, displayMythic, _, isLFR = GetDifficultyInfo(difficultyID)

		self.instanceName = instanceName
		self.difficultyID = difficultyID
		self.difficultyName = getDifficultyName(difficultyID)
		self.maxPlayerCap = maxPlayers
		self.curPlayerCap = instanceGroupSize

		if isChallengeMode then
			self.Icon:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\icon-challenge.png")
		elseif isLFR then
			self.Icon:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\icon-lfr.png")
		elseif displayMythic then
			self.Icon:SetAtlas("ui-hud-minimap-guildbanner-mythic-large")
		elseif isHeroic or displayHeroic then
			self.Icon:SetAtlas("ui-hud-minimap-guildbanner-heroic-large")
		else
			self.Icon:SetAtlas("ui-hud-minimap-guildbanner-normal-large")
		end

		self:Show()
	elseif instanceType == "scenario" then
		local _, _, isHeroic, _, displayHeroic, displayMythic = GetDifficultyInfo(difficultyID)
		local isDelve = scenarioIsDelve()
		if not (isHeroic or displayHeroic or displayMythic or isDelve) then return end

		self.instanceName = instanceName
		self.difficultyID = difficultyID
		self.difficultyName = getDifficultyName(difficultyID)
		self.maxPlayerCap = maxPlayers
		self.curPlayerCap = instanceGroupSize

		if displayMythic then
			self.Icon:SetAtlas("ui-hud-minimap-guildbanner-mythic-large")
		elseif isHeroic or displayHeroic then
			self.Icon:SetAtlas("ui-hud-minimap-guildbanner-heroic-large")
		elseif isDelve then
			self.Icon:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\icon-delve.png")
		end

		self:Show()
	elseif instanceType == "neighborhood" or instanceType == "interior" then
		self.instanceName = instanceName
		self.difficultyID = difficultyID
		self.difficultyName = NEIGHBORHOOD
		self.maxPlayerCap = maxPlayers
		self.curPlayerCap = instanceGroupSize

		self.Icon:SetTexture("Interface\\AddOns\\ls_Minimap\\assets\\icon-house.png")
		self:Show()
	end

	if self:IsShown() then
		if instanceGroupSize == 0 then
			self.Text:SetText("")
		else
			self.Text:SetText(instanceGroupSize)
		end

		local isGuildGroup, _, numGuildRequired = InGuildParty()
		if isGuildGroup then
			-- hacks from blizz code
			if instanceType == "arena" then
				self.maxPlayerCap = numGuildRequired
			elseif instanceType == "party" and maxPlayers == 5 then
				numGuildRequired = 4
			end

			self.isGuildGroup = isGuildGroup
			self.numGuildRequired = numGuildRequired

			local tabardInfo = C_GuildInfo.GetGuildTabardInfo("player")

			self.Flag:SetVertexColor(tabardInfo.backgroundColor:GetRGB())
			self.Border:SetVertexColor(tabardInfo.borderColor:GetRGB())
		else
			local faction = UnitFactionGroup("player")
			if faction == "Neutral" then
				faction = "Alliance"
			end

			if faction == "Alliance" then
				self.Flag:SetVertexColor(C.db.global.colors.alliance.flag:GetRGB())
				self.Border:SetVertexColor(C.db.global.colors.alliance.border:GetRGB())
			else
				self.Flag:SetVertexColor(C.db.global.colors.horde.flag:GetRGB())
				self.Border:SetVertexColor(C.db.global.colors.horde.border:GetRGB())
			end
		end
	end
end

function addon.Banner:Create()
	addon:ForceHide(MinimapCluster.InstanceDifficulty)

	local banner = Mixin(CreateFrame("Frame", nil, MinimapCluster), banner_proto)
	banner:SetFrameLevel(Minimap:GetFrameLevel() + 2)
	banner:SetScript("OnEvent", banner.OnEvent)
	banner:SetSize(53, 52)
	banner:Hide()

	local flag = banner:CreateTexture(nil, "BACKGROUND")
	flag:SetAllPoints()
	flag:SetSnapToPixelGrid(false)
	flag:SetTexelSnappingBias(0)
	banner.Flag = flag

	local border = banner:CreateTexture(nil, "OVERLAY", nil, 1)
	border:SetAllPoints()
	border:SetSnapToPixelGrid(false)
	border:SetTexelSnappingBias(0)
	banner.Border = border

	local holder = banner:CreateTexture(nil, "OVERLAY", nil, 2)
	holder:SetAllPoints()
	holder:SetSnapToPixelGrid(false)
	holder:SetTexelSnappingBias(0)
	banner.Holder = holder

	local icon = banner:CreateTexture(nil, "ARTWORK")
	icon:SetSize(16, 16)
	icon:SetPoint("TOP", -1, -13)
	banner.Icon = icon

	local text = banner:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	text:SetJustifyH("CENTER")
	text:SetPoint("TOP", -1, -29)
	banner.Text = text

	FrameUtil.RegisterFrameForEvents(banner, EVENTS)

	return banner
end

function addon.Banner:UpdateTooltip()
	local config = addon:GetConfig().banner

	if config.tooltip then
		MinimapCluster.DifficultyBanner:SetScript("OnEnter", MinimapCluster.DifficultyBanner.OnEnter)
		MinimapCluster.DifficultyBanner:SetScript("OnLeave", MinimapCluster.DifficultyBanner.OnLeave)
	else
		MinimapCluster.DifficultyBanner:SetScript("OnEnter", nil)
		MinimapCluster.DifficultyBanner:SetScript("OnLeave", nil)
	end
end

function addon.Banner:Update()
	self:UpdateTooltip()

	MinimapCluster.DifficultyBanner:Update()
end
