local _, A = ...
local projectURL = "https://www.curseforge.com/wow/addons/aggehealbot"
local highlights = {
    ["2.2.2"] = {
        "Less aura refresh work in parties and raids",
        "Visibility rules for custom frames in Edit Layout",
    },
    ["2.2.1"] = {
        "Reduced HoT refresh work on custom frames",
        "Reduced macro binding refresh work",
    },
    ["2.2.0"] = {
        "See your HoTs on custom frames",
        "Bind saved macros under Home > Actions",
        "Fixed combat cure alerts and item bindings",
    },
    ["2.1.0"] = {
        "Scroll wheel bindings for unit frames",
        "Bag items, food, and Jumper Cables",
        "Warlock buffs and watcher priorities",
    },
    ["2.0.0"] = {
        "Custom party and raid frames",
        "Drag, scale, and hide groups in Edit Layout",
        "Player tooltips with spec, guild, faction, and PvP",
    },
}
local version = A.version
local release = highlights[version] or {"See the project page for release notes."}
local TryShow

local function AddProjectButton(parent, x, y, edge)
    local button = A.CreateSettingsButton(parent, "Project page", 112, x, y)
    A.AddCopyPopup(parent, button, 368, 70, function() return projectURL end, edge or "LEFT")
    local edit = button.popup.editBox
    edit:SetMultiLine(false)
    edit:SetFontObject(GameFontHighlightSmall)
    edit:SetJustifyH("LEFT")
    edit:SetJustifyV("MIDDLE")
    edit:SetTextInsets(9, 9, 0, 0)
    button:HookScript("OnClick", function()
        edit:SetCursorPosition(0)
        edit:HighlightText()
    end)
    return button
end

local function AddReleaseDetails(parent, x, y, width, font, gap)
    for _, line in ipairs(release) do
        local detail = parent:CreateFontString(nil, "OVERLAY", font)
        detail:SetPoint("TOPLEFT", x + 15, y)
        detail:SetWidth(width - 15)
        detail:SetJustifyH("LEFT")
        detail:SetText(line)
        local bullet = parent:CreateTexture(nil, "ARTWORK")
        bullet:SetSize(4, 4)
        bullet:SetPoint("TOPLEFT", x + 3, y - 5)
        bullet:SetColorTexture(0.85, 0.65, 0.33, 1)
        y = y - detail:GetStringHeight() - gap
    end
    return y
end

function A.CreateWhatsNewPage(parent)
    local page = CreateFrame("Frame", "AggeHealBotWhatsNewPage", parent)
    page:SetPoint("TOPLEFT", 24, -78)
    page:SetPoint("BOTTOMRIGHT", -24, 58)
    local title = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 0, 0)
    title:SetText("AggeHealBot " .. version)

    local y = AddReleaseDetails(page, 0, -38, 545, "GameFontHighlight", 12)
    local divider = page:CreateTexture(nil, "ARTWORK")
    divider:SetPoint("TOPLEFT", 0, y - 6)
    divider:SetPoint("TOPRIGHT", 0, y - 6)
    divider:SetHeight(1)
    divider:SetColorTexture(0.65, 0.45, 0.2, 0.45)
    local heading = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    heading:SetPoint("TOPLEFT", 0, y - 26)
    heading:SetText("Support AggeHealBot")
    local message = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    message:SetPoint("TOPLEFT", 0, y - 49)
    message:SetWidth(545)
    message:SetJustifyH("LEFT")
    message:SetText("Enjoying AggeHealBot? Visit the project page to see how you can support development.")
    AddProjectButton(page, 0, y - 80)
    local replay = A.CreateSettingsButton(page, "Replay notification", 146, 0, 0, function() TryShow(true) end)
    replay:ClearAllPoints()
    replay:SetPoint("TOPRIGHT", 0, 0)
    return page
end

local duration, fade = 12, 1.25
local panel, remaining, pendingReplay
local events = CreateFrame("Frame")

local function CreateNotice()
    local width = 344
    panel = CreateFrame("Frame", "AggeHealBotWhatsNew", UIParent, "BackdropTemplate")
    panel:SetWidth(width)
    panel:SetPoint("TOP", UIParent, "TOP", 0, -54)
    panel:SetFrameStrata("FULLSCREEN_DIALOG")
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    panel:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
    })
    panel:SetBackdropColor(0.075, 0.065, 0.05, 0.96)
    panel:SetBackdropBorderColor(0.65, 0.48, 0.26, 1)

    local icon = panel:CreateTexture(nil, "ARTWORK")
    icon:SetSize(24, 24)
    icon:SetPoint("TOPLEFT", 12, -11)
    icon:SetTexture("Interface\\AddOns\\AggeHealBot\\Media\\Icon")
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    title:SetText("What's New")
    local versionLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    versionLabel:SetPoint("LEFT", title, "RIGHT", 8, 0)
    versionLabel:SetText("AggeHealBot v" .. version)
    versionLabel:SetTextColor(0.8, 0.73, 0.6)
    local y = AddReleaseDetails(panel, 13, -43, width - 26, "GameFontHighlightSmall", 5)
    panel:SetHeight(-y + 38)

    local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
    close:SetSize(24, 24)
    close:SetPoint("TOPRIGHT", -5, -5)
    close:SetScript("OnClick", function() panel:Hide() end)
    local project = AddProjectButton(panel, width - 123, y - 5, "RIGHT")
    local hint = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("RIGHT", project, "LEFT", -7, 0)
    hint:SetWidth(width - 143)
    hint:SetWordWrap(false)
    hint:SetJustifyH("LEFT")
    hint:SetText("Consider supporting development")
    hint:SetTextColor(0.8, 0.73, 0.6)

    panel:SetScript("OnUpdate", function(self, elapsed)
        if not remaining then return end
        if self:IsMouseOver() or (project.popup:IsShown() and project.popup:IsMouseOver()) then
            remaining = math.max(remaining, fade + 2)
        else
            remaining = remaining - elapsed
        end
        if remaining <= 0 then self:Hide() end
        self:SetAlpha(math.min(1, math.max(0, remaining / fade)))
    end)
    panel:HookScript("OnHide", function()
        events:UnregisterEvent("PLAYER_REGEN_DISABLED")
    end)
end

local function SeenVersions()
    AggeHealBotAccountDB = AggeHealBotAccountDB or {}
    AggeHealBotAccountDB.whatsNewSeen = AggeHealBotAccountDB.whatsNewSeen or {}
    return AggeHealBotAccountDB.whatsNewSeen
end

TryShow = function(replay)
    pendingReplay = pendingReplay or replay
    if InCombatLockdown() then
        events:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    events:UnregisterEvent("PLAYER_REGEN_ENABLED")
    remaining = not pendingReplay and duration + fade or nil
    pendingReplay = nil
    if not panel then CreateNotice() end
    panel:SetAlpha(1)
    panel:Show()
    events:RegisterEvent("PLAYER_REGEN_DISABLED")
    SeenVersions()[version] = true
end

if version:match("^%d+%.%d+%.%d+") then events:RegisterEvent("PLAYER_ENTERING_WORLD") end
events:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_REGEN_DISABLED" then
        panel:Hide()
    elseif event == "PLAYER_REGEN_ENABLED" then
        TryShow()
    else
        self:UnregisterEvent(event)
        if not SeenVersions()[version] then
            C_Timer.After(2, function()
                if not SeenVersions()[version] then TryShow() end
            end)
        end
    end
end)
