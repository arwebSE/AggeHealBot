local _, A = ...
local unpack = unpack or table.unpack
A.customUnits = {}
local units, panel, mover = {}, nil, nil
local footprintQueued, footprint
local lastDragPosition
local layoutScale = 1
local positionedForRaid
local showPets, showPortraits, showLastNames, healthFormat
local showSpecIcons, showHots
local pendingHots, hotRefreshQueued = {}, false
local layoutEditing, panelVisibility = false, nil
local ApplyPanelVisibility
local solid = "Interface\\Buttons\\WHITE8X8"
local shadow = {0.08, 0.06, 0.05, 0.98}
local bronze = {0.47, 0.34, 0.21, 1}
local bronzeLight = {0.77, 0.61, 0.38, 1}
local face = {0.13, 0.10, 0.08, 0.97}
local faceLight = {0.24, 0.19, 0.13, 0.97}
local track = {0.07, 0.07, 0.065, 0.98}
local blue = {0.23, 0.45, 0.61, 1}
local blueLight = {0.40, 0.68, 0.81, 1}
local blueFace = {0.075, 0.12, 0.17, 0.97}
local blueFaceLight = {0.13, 0.22, 0.30, 0.97}

local function secret(value) return issecretvalue and issecretvalue(value) end
local function Read(fn, ...)
    if not fn then return end
    local ok, value = pcall(fn, ...)
    if ok and not secret(value) then return value end
end
local function ScreenPosition(frame)
    local left, top = Read(frame.GetLeft, frame), Read(frame.GetTop, frame)
    local screenLeft, screenTop = Read(UIParent.GetLeft, UIParent), Read(UIParent.GetTop, UIParent)
    if left and top and screenLeft and screenTop then return left - screenLeft, top - screenTop end
end
local function ResizeToVisible(reanchor)
    if not mover or mover.dragging or layoutEditing then return end
    if not Read(panel.IsShown, panel) then mover:Hide(); return end
    mover:Show()
    local bounds
    local rightCaption
    for frame, entry in pairs(A.customUnits) do
        if Read(frame.IsShown, frame) == true then
            local right = (entry.x + entry.width) * layoutScale
            local top = entry.y - (not entry.group and entry.captionTop or 0)
            bounds = A.ExtendCustomBounds(bounds, entry.x * layoutScale, top * layoutScale,
                right, (entry.y + entry.height) * layoutScale)
            if entry.captionRight and not entry.group then
                rightCaption = math.max(rightCaption or right, right + entry.captionRight * layoutScale)
            end
        end
    end
    bounds = bounds or {left = 0, top = 0, right = 22, bottom = 0}
    -- Keep legacy CENTER/BOTTOM anchors using the same panel dimensions.
    -- Only the separate mover is resized in combat.
    if not InCombatLockdown() then
        local width, height = math.max(22, bounds.right), math.max(16, bounds.bottom)
        if Read(panel.GetWidth, panel) ~= width or Read(panel.GetHeight, panel) ~= height then
            panel:SetSize(width, height)
            reanchor = true
        end
    end
    local outlinePadding = A.customLayoutGroupGap * layoutScale
    bounds.left, bounds.top = bounds.left - outlinePadding, bounds.top - outlinePadding
    bounds.right = math.max(bounds.right, rightCaption or bounds.right) + outlinePadding
    bounds.bottom = bounds.bottom + outlinePadding
    if not reanchor and footprint and bounds.left == footprint.left and bounds.top == footprint.top
        and bounds.right == footprint.right and bounds.bottom == footprint.bottom then return end
    local x, y = ScreenPosition(panel)
    if not x then return end
    footprint = bounds
    mover:SetSize(bounds.right - bounds.left, bounds.bottom - bounds.top)
    mover:ClearAllPoints()
    mover:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x + bounds.left, y - bounds.top)
end
local function QueueFootprint()
    if footprintQueued then return end
    footprintQueued = true
    C_Timer.After(0, function() footprintQueued = false; ResizeToVisible() end)
end
local function DisplayValue(fn, fallback, unit)
    if not fn then return fallback end
    local ok, value = pcall(fn, unit)
    if ok and (secret(value) or value ~= nil) then return value end
    return fallback
end
local function Paint(parent, layer, depth, base, highlight)
    local texture = parent:CreateTexture(nil, layer, nil, depth)
    if highlight and texture.SetGradient and CreateColor then
        texture:SetTexture(solid)
        texture:SetGradient("VERTICAL", CreateColor(unpack(base)), CreateColor(unpack(highlight)))
    else texture:SetColorTexture(unpack(base)) end
    return texture
end
local function Inset(texture, parent, x, y)
    texture:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    texture:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -x, y)
end
local function Trim(frame, preview)
    local edge = Paint(frame, "BACKGROUND", 0, shadow)
    edge:SetPoint("TOPLEFT", -1, 1)
    edge:SetPoint("BOTTOMRIGHT", 1, -2)
    Paint(frame, "BACKGROUND", 1, preview and blue or bronze, preview and blueLight or bronzeLight):SetAllPoints(frame)
    Inset(Paint(frame, "BACKGROUND", 2, shadow), frame, 1, 1)
    Inset(Paint(frame, "BACKGROUND", 3, preview and blueFace or face,
        preview and blueFaceLight or faceLight), frame, 2, 2)
end
function A.CreateCustomLayoutGrip(parent, preview)
    local grip = CreateFrame("Button", nil, parent)
    local height, gap = 16, 2
    grip:SetPoint("BOTTOMLEFT", parent, "TOPLEFT", 0, gap)
    grip:SetSize(22, height)
    grip:EnableMouse(true)
    Trim(grip, preview)
    for column = 0, 2 do
        for row = 0, 1 do
            local dot = Paint(grip, "ARTWORK", 0, preview and blueLight or bronzeLight)
            dot:SetPoint("TOPLEFT", grip, "TOPLEFT", 5 + column * 5, -4 - row * 5)
            dot:SetSize(2, 2)
        end
    end
    Inset(Paint(grip, "HIGHLIGHT", 0, {1, 0.78, 0.43, 0.22}), grip, 2, 2)
    grip.label = grip:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    grip.label:SetPoint("LEFT", grip, "RIGHT", 6, 0)
    grip.label:SetText("AggeHealBot")
    if preview then grip.label:SetTextColor(0.73, 0.88, 0.96)
    else grip.label:SetTextColor(0.86, 0.76, 0.57) end
    return grip, height + gap
end
local function ClipCircle(parent, texture)
    local mask = parent:CreateMaskTexture()
    mask:SetAtlas("CircleMask")
    mask:SetAllPoints(texture)
    texture:AddMaskTexture(mask)
end
local function CreatePortrait(frame, preview, compact)
    local size = compact and 22 or 28
    local rim = Paint(frame, "ARTWORK", 0, preview and blue or bronze, preview and blueLight or bronzeLight)
    rim:SetPoint("LEFT", frame, "LEFT", 5, 0)
    rim:SetSize(size, size)
    ClipCircle(frame, rim)
    local inset = Paint(frame, "ARTWORK", 1, shadow)
    inset:SetPoint("CENTER", rim, "CENTER")
    inset:SetSize(size - 2, size - 2)
    ClipCircle(frame, inset)
    local portrait = frame:CreateTexture(nil, "OVERLAY", nil, 1)
    portrait:SetPoint("CENTER", rim, "CENTER")
    portrait:SetSize(size - 4, size - 4)
    if preview then ClipCircle(frame, portrait) end
    return portrait, rim, inset
end
local function CreateBar(frame, inset, bottom, height)
    local bar = CreateFrame("StatusBar", nil, frame)
    bar:SetPoint("BOTTOMLEFT", inset, "BOTTOMLEFT", 0, bottom)
    bar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, bottom)
    bar:SetHeight(height)
    bar:SetStatusBarTexture("Interface\\AddOns\\AggeHealBot\\Media\\CustomBar")
    bar:EnableMouse(false)
    Paint(bar, "BACKGROUND", 0, track):SetAllPoints(bar)
    return bar
end
function A.SetCustomHealthText(text, value, maximum, format, unit)
    if format == "none" then text:SetText(""); return end
    if format == "percent" then
        if secret(value) or secret(maximum) then
            if unit and UnitHealthPercent and CurveConstants and CurveConstants.ScaleTo100 then
                text:SetFormattedText("%.0f%%", UnitHealthPercent(unit, true, CurveConstants.ScaleTo100))
            else
                text:SetText("")
            end
        elseif maximum > 0 then
            text:SetFormattedText("%d%%", math.floor(value / maximum * 100 + 0.5))
        else
            text:SetText("")
        end
    elseif format == "both" then
        if BreakUpLargeNumbers then
            text:SetFormattedText("%s / %s", BreakUpLargeNumbers(value), BreakUpLargeNumbers(maximum))
        else
            text:SetFormattedText("%d / %d", value, maximum)
        end
    elseif BreakUpLargeNumbers then
        text:SetText(BreakUpLargeNumbers(value))
    else
        text:SetFormattedText("%d", value)
    end
end
local function SetBar(bar, value, maximum)
    -- StatusBar accepts secret numbers for rendering. Lua comparisons require public values.
    if not secret(maximum) and maximum <= 0 then maximum = 1 end
    bar:SetMinMaxValues(0, maximum)
    bar:SetValue(value)
end
local function UpdateHealth(frame, unit)
    local value = DisplayValue(UnitHealth, 0, unit)
    local maximum = DisplayValue(UnitHealthMax, 1, unit)
    SetBar(frame.healthBar, value, maximum)
    if not frame.healthText then return end
    if Read(UnitIsConnected, unit) == false then frame.healthText:SetText(PLAYER_OFFLINE or "Offline")
    elseif Read(UnitIsDeadOrGhost, unit) == true then frame.healthText:SetText(DEAD or "Dead")
    else A.SetCustomHealthText(frame.healthText, value, maximum, frame.healthFormat, unit) end
end
local function UpdatePower(frame, unit)
    SetBar(frame.powerBar, DisplayValue(UnitPower, 0, unit), DisplayValue(UnitPowerMax, 1, unit))
    local powerType = Read(UnitPowerType, unit)
    local color = PowerBarColor and powerType and PowerBarColor[powerType]
    if color then frame.powerBar:SetStatusBarColor(color.r, color.g, color.b)
    else frame.powerBar:SetStatusBarColor(0, 0.32, 1) end
end
function A.SetCustomHealthColor(frame, hostile)
    if hostile then frame.healthBar:SetStatusBarColor(0.88, 0.12, 0.13)
    else frame.healthBar:SetStatusBarColor(0.29, 0.78, 0.12) end
end
local function UpdatePortrait(frame, unit)
    if frame.portraitEnabled and SetPortraitTexture then
        SetPortraitTexture(frame.portrait, unit)
        frame.portrait:Show()
    end
end
function A.SetCustomUnitName(frame, name, isPlayer, classToken)
    if isPlayer and not frame.showLastNames and not secret(name) and type(name) == "string" then
        name = name:match("^%S+") or name
    end
    frame.unitName:SetText(name)
    local color = classToken and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classToken]
    if color then
        local brightness = 0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b
        local lift = brightness < 0.56 and (0.56 - brightness) / (1 - brightness) or 0
        frame.unitName:SetTextColor(color.r * (1 - lift) + lift, color.g * (1 - lift) + lift, color.b * (1 - lift) + lift)
    else
        frame.unitName:SetTextColor(0.98, 0.92, 0.79)
    end
end
function A.CustomUnitName(unit, showLastNames)
    if not UnitName then return A.CustomLayoutLabel(unit) or "Unit" end
    local ok, name, surname = pcall(UnitName, unit)
    if not ok or (not secret(name) and type(name) ~= "string") then return A.CustomLayoutLabel(unit) or "Unit" end
    -- Forever provides surnames separately for player units.
    if showLastNames and not secret(name) and not secret(surname) and type(surname) == "string"
        and surname ~= "" and not name:find("%s") then
        return name .. " " .. surname
    end
    return name
end
local function UpdateName(frame, unit)
    local isPlayer = Read(UnitIsPlayer, unit) == true
    local name = A.CustomUnitName(unit, isPlayer and frame.showLastNames)
    local classToken
    if isPlayer and UnitClass then
        local ok, _, token = pcall(UnitClass, unit)
        if ok and not secret(token) then classToken = token end
    end
    A.SetCustomUnitName(frame, name, isPlayer, classToken)
end
function A.SetCustomSpecIcon(frame, icon)
    if frame.petArt then return end
    if frame.showSpecIcons and icon then
        if not frame.specIconMask then
            local mask = frame:CreateMaskTexture()
            mask:SetTexture("Interface\\AddOns\\AggeHealBot\\Media\\SpecIconFade", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetAllPoints(frame.specIconBacking)
            frame.specIcon:AddMaskTexture(mask)
            frame.specIconBacking:AddMaskTexture(mask)
            frame.specIconMask = mask
        end
        frame.specIcon:SetTexture(icon)
        frame.specIcon:Show()
        frame.specIconBacking:Show()
    else
        frame.specIcon:Hide()
        frame.specIconBacking:Hide()
    end
end
local function UpdateSpecIcon(frame, unit)
    local icon
    if frame.showSpecIcons and not frame.petArt then
        local _, knownIcon = A.GetUnitSpec(unit, true)
        icon = knownIcon
    end
    A.SetCustomSpecIcon(frame, icon)
end
function A.RefreshCustomSpecIcons(guid)
    if not showSpecIcons then return end
    for unit, frame in pairs(units) do
        if not frame.petArt and Read(frame.IsShown, frame) == true and Read(UnitGUID, unit) == guid then
            UpdateSpecIcon(frame, unit)
        end
    end
end
local function UpdateIdentity(frame, unit)
    UpdateName(frame, unit)
    UpdatePortrait(frame, unit)
    UpdateSpecIcon(frame, unit)
    local hostile = Read(UnitCanAssist, "player", unit) == false
    A.SetCustomHealthColor(frame, hostile)
end
local function UpdateHots(frame, unit)
    local icons = frame.showHots and unit and A.MyHotIcons(unit)
    local count = icons and #icons or 0
    if count == 0 and not frame.hotIcons then return end
    local size = (frame.petArt or frame.secondaryArt) and 8 or 10
    frame.hotIcons = frame.hotIcons or {}
    for i = 1, math.max(count, #frame.hotIcons) do
        local icon = frame.hotIcons[i]
        if not icon then
            icon = frame:CreateTexture(nil, "OVERLAY", nil, 6)
            icon:SetSize(size, size)
            icon:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -19 - (i - 1) * (size + 1), size == 8 and -2 or -3)
            icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            frame.hotIcons[i] = icon
        end
        local texture = i <= count and icons[i] or nil
        if icon.hotTexture ~= texture then
            icon.hotTexture = texture
            if texture then icon:SetTexture(texture) end
            icon:SetShown(texture ~= nil)
        end
    end
    if frame.hotCount ~= count then
        frame.unitName:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -20 - count * (size + 1), size == 8 and -2 or -4)
        frame.hotCount = count
    end
end
A.UpdateCustomHots = UpdateHots
function A.RefreshCustomHots()
    if not showHots then return end
    for token, frame in pairs(units) do
        if Read(frame.IsShown, frame) then UpdateHots(frame, token) end
    end
end
local function QueueHotUpdate(unit)
    local frame = units[unit]
    if not frame or not Read(frame.IsShown, frame) then return end
    pendingHots[unit] = frame
    if hotRefreshQueued then return end
    hotRefreshQueued = true
    C_Timer.After(0, function()
        hotRefreshQueued = false
        for token, queuedFrame in pairs(pendingHots) do
            pendingHots[token] = nil
            if Read(queuedFrame.IsShown, queuedFrame) then UpdateHots(queuedFrame, token) end
        end
    end)
end
function A.UpdateCustomUnitArt(frame, unit)
    UpdateHots(frame, unit)
    UpdateIdentity(frame, unit)
    UpdateHealth(frame, unit)
    UpdatePower(frame, unit)
end
local function UpdateUnit(frame)
    A.UpdateCustomUnitArt(frame, A.customUnits[frame].unit)
end

function A.SetCustomFramePortrait(frame, enabled)
    enabled = enabled and not frame.petArt
    if frame.portraitEnabled == enabled then return end
    frame.portraitEnabled = enabled
    if enabled and not frame.portrait then
        frame.portrait, frame.portraitRim, frame.portraitCenter = CreatePortrait(frame, frame.previewArt, frame.secondaryArt)
    end
    if frame.portrait then
        frame.portrait:SetShown(enabled)
        frame.portraitRim:SetShown(enabled)
        frame.portraitCenter:SetShown(enabled)
    end
    local left = frame.secondaryArt and 31 or (enabled and 37 or 5)
    frame.barInset:SetPoint("TOPLEFT", frame, "TOPLEFT", left, 0)
    frame.barInset:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", left, 0)
    if frame.specIcon then
        frame.specIcon:SetPoint("TOPLEFT", frame, "TOPLEFT", enabled and 3 or -4, -3)
    end
end
function A.CreateCustomFrameArt(frame, small, preview, unit)
    Trim(frame, preview)
    if preview then
        frame.sampleTint = Paint(frame, "BACKGROUND", 4, {0.26, 0.21, 0.37, 0.48})
        Inset(frame.sampleTint, frame, 2, 2)
        frame.sampleTint:Hide()
    end
    local secondary = unit == "targettarget" or unit == "focustarget"
    local compact = small or secondary
    frame.petArt, frame.previewArt, frame.secondaryArt = small, preview, secondary
    local inset = frame:CreateTexture(nil, "BACKGROUND")
    inset:SetWidth(1)
    frame.barInset = inset
    if not small then
        local icon = frame:CreateTexture(nil, "OVERLAY", nil, 7)
        icon:SetSize(8, 8)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        local backing = Paint(frame, "OVERLAY", 6, shadow)
        backing:SetPoint("TOPLEFT", icon, "TOPLEFT", -1, 1)
        backing:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 1, -1)
        frame.specIcon, frame.specIconBacking = icon, backing
        A.SetCustomSpecIcon(frame)
    end
    A.SetCustomFramePortrait(frame, false)
    local health = CreateBar(frame, inset, compact and 6 or 8, small and 4 or (secondary and 7 or 11))
    frame.healthBar = health
    frame.powerBar = CreateBar(frame, inset, 3, compact and 2 or 3)
    if secondary then
        local badge = Paint(frame, "OVERLAY", 2, {0.24, 0.13, 0.34, 0.96})
        badge:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 5, 3)
        badge:SetSize(23, 10)
        local text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        text:SetDrawLayer("OVERLAY", 3)
        text:SetPoint("CENTER", badge, "CENTER")
        text:SetText(A.CustomLayoutLabel(unit))
        text:SetTextColor(0.94, 0.77, 1)
        frame.totBadge = text
    end

    local nameTop = compact and -2 or -4
    local name = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    name:SetPoint("TOPLEFT", inset, "TOPLEFT", 1, nameTop)
    name:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -20, nameTop)
    name:SetJustifyH("LEFT")
    name:SetWordWrap(false)
    name:SetTextColor(0.98, 0.92, 0.79)
    frame.unitName = name
    if not small then
        local text = health:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        text:SetPoint("RIGHT", health, "RIGHT", -4, 0)
        text:SetTextColor(0.97, 0.95, 0.87)
        frame.healthText = text
    end
    local hover = Paint(frame, "HIGHLIGHT", 0, {1, 0.79, 0.48, 0.13})
    Inset(hover, frame, 2, 2)
end
function A.SetCustomBarSize(frame, raid)
    if frame.compactPower == raid then return end
    frame.compactPower = raid
    local compact = frame.petArt or frame.secondaryArt
    local powerHeight = compact and (raid and 2 or 3) or (raid and 3 or 5)
    local healthBottom = (compact and 6 or 8) + (raid and 0 or 1)
    frame.powerBar:SetHeight(powerHeight)
    frame.healthBar:SetPoint("BOTTOMLEFT", frame.barInset, "BOTTOMLEFT", 0, healthBottom)
    frame.healthBar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, healthBottom)
end

local function CreateUnit(unit, _, x, y, width, height, small, group, nativeMenu, _, hidden)
    local frame = CreateFrame("Button", nil, panel, "SecureActionButtonTemplate")
    frame:SetScale(layoutScale)
    frame:SetPoint("TOPLEFT", panel, "TOPLEFT", x, -y)
    frame:SetSize(width, height)
    frame:SetAttribute("unit", unit)
    frame:SetAttribute("useOnKeyDown", true)
    frame:EnableMouse(true)
    frame:Hide()
    A.customUnits[frame] = {unit = unit, group = group, nativeMenu = nativeMenu, x = x, y = y,
        width = width, height = height, pet = small, hidden = hidden}
    units[unit] = frame
    A.CreateCustomFrameArt(frame, small, false, unit)
    A.SetCustomBarSize(frame, positionedForRaid)
    frame.healthFormat = healthFormat
    frame.showLastNames = showLastNames
    frame.showHots = showHots
    frame.showSpecIcons = showSpecIcons
    A.SetCustomFramePortrait(frame, showPortraits)

    local indicators = CreateFrame("Frame", nil, frame)
    indicators:SetAllPoints(frame)
    indicators:SetFrameLevel(frame:GetFrameLevel() + 5)
    indicators:EnableMouse(false)
    frame.indicatorLayer = indicators

    local caption = A.CustomLayoutCaption(unit)
    if caption then
        local label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        local sideCaption = small
        if sideCaption then
            label:SetPoint("LEFT", frame, "RIGHT", 5, 0)
        else label:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", unit == "player" and 27 or 4, 3) end
        label:SetText(caption)
        label:SetTextColor(0.83, 0.74, 0.54)
        local entry = A.customUnits[frame]
        if sideCaption then entry.captionRight = (Read(label.GetStringWidth, label) or 20) + 5
        else entry.captionTop = (Read(label.GetStringHeight, label) or 10) + 3 end
        frame.layoutCaption = label
        label:SetShown(not group)
    end
    frame:HookScript("OnShow", function(self) UpdateUnit(self); QueueFootprint() end)
    frame:HookScript("OnHide", function(self)
        A.UpdateBuffIndicator(self)
        A.HideFrameHover(self)
        QueueFootprint()
    end)
end

local function RefreshVisible()
    for frame in pairs(A.customUnits) do
        if Read(frame.IsShown, frame) == true then UpdateUnit(frame) end
    end
end
local function WatchUnitEvents()
    local events = CreateFrame("Frame")
    for _, event in ipairs({"PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED",
        "UNIT_TARGET", "UNIT_PET", "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER",
        "UNIT_FLAGS", "UNIT_CONNECTION", "UNIT_NAME_UPDATE", "UNIT_FACTION", "UNIT_PORTRAIT_UPDATE", "PORTRAITS_UPDATED",
        "UNIT_AURA", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED"}) do
        events:RegisterEvent(event)
    end
    events:SetScript("OnEvent", function(_, event, unit)
        if event == "UNIT_AURA" or event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_REGEN_DISABLED" then
            if not showHots then return end
            if event == "UNIT_AURA" then
                if not secret(unit) and type(unit) == "string" then QueueHotUpdate(unit) end
            else
                A.RefreshCustomHots()
            end
            return
        end
        if event == "PLAYER_TALENT_UPDATE" or event == "ACTIVE_TALENT_GROUP_CHANGED" then
            local guid = Read(UnitGUID, "player")
            if guid then A.RefreshCustomSpecIcons(guid) end
            return
        end
        if event == "UNIT_PORTRAIT_UPDATE" or event == "PORTRAITS_UPDATED" then
            for token, frame in pairs(units) do
                if frame.portraitEnabled and Read(frame.IsShown, frame) == true and (event == "PORTRAITS_UPDATED" or secret(unit)
                    or unit == token or Read(UnitIsUnit, unit, token) == true) then UpdatePortrait(frame, token) end
            end
            return
        end
        if event == "PLAYER_ENTERING_WORLD" or event == "GROUP_ROSTER_UPDATE" or event == "UNIT_PET" then
            RefreshVisible()
            return
        end
        local function UpdateToken(token)
            local frame = units[token]
            if frame and Read(frame.IsShown, frame) == true then UpdateUnit(frame) end
        end
        if event == "PLAYER_TARGET_CHANGED" then UpdateToken("target"); UpdateToken("targettarget"); return end
        if event == "PLAYER_FOCUS_CHANGED" then UpdateToken("focus"); UpdateToken("focustarget"); return end
        if secret(unit) or type(unit) ~= "string" then return end
        if event == "UNIT_TARGET" then
            if unit == "target" then UpdateToken("targettarget")
            elseif unit == "focus" then UpdateToken("focustarget") end
            return
        end
        local frame = units[unit]
        if not frame or Read(frame.IsShown, frame) ~= true then return end
        if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" or event == "UNIT_FLAGS" then UpdateHealth(frame, unit)
        elseif event == "UNIT_POWER_UPDATE" or event == "UNIT_MAXPOWER" or event == "UNIT_DISPLAYPOWER" then UpdatePower(frame, unit)
        else UpdateUnit(frame) end
    end)
end

local function SetPanelPosition(position)
    position = position or A.GetCustomPanelPosition()
    panel:ClearAllPoints()
    panel:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
end
local function FollowMover()
    if InCombatLockdown() then return end
    local x, y = ScreenPosition(mover)
    if not x then return end
    x, y = x - footprint.left, y + footprint.top
    if lastDragPosition and lastDragPosition.x == x and lastDragPosition.y == y then return end
    lastDragPosition = {point = "TOPLEFT", relativePoint = "TOPLEFT", x = x, y = y}
    SetPanelPosition(lastDragPosition)
end
local function StopMovingPanel()
    if not mover or not mover.dragging then return end
    mover:StopMovingOrSizing()
    FollowMover()
    mover:SetScript("OnUpdate", nil)
    mover.dragging = false
    if lastDragPosition then AggeHealBotDB.customFramePosition = lastDragPosition end
    lastDragPosition = nil
    mover:SetClampedToScreen(false)
    ResizeToVisible(true)
end
local function EditShortcut()
    return IsShiftKeyDown() and IsControlKeyDown()
end
local function CreateMover(showHandleLabel)
    -- Keep native dragging on the unprotected mover and let the secure
    -- panel follow while the player is out of combat.
    mover = CreateFrame("Frame", "AggeHealBotCustomMover", UIParent, "BackdropTemplate")
    mover:SetSize(22, 16)
    mover:SetBackdrop({edgeFile = solid, edgeSize = 1})
    mover:SetBackdropBorderColor(0.64, 0.47, 0.26, 0.66)
    mover:SetMovable(true)
    mover:SetFrameStrata("LOW")
    mover:EnableMouse(false)

    local grip, gripSpace = A.CreateCustomLayoutGrip(mover)
    mover.gripLabel = grip.label
    mover.gripLabel:SetShown(showHandleLabel)
    mover:SetClampRectInsets(0, 0, gripSpace, 0)
    grip:SetFrameStrata("MEDIUM")
    grip:RegisterForClicks("LeftButtonUp")
    grip:SetScript("OnEnter", A.ShowLayoutGripTooltip)
    grip:SetScript("OnLeave", A.HideLayoutGripTooltip)
    grip:SetScript("OnHide", A.HideLayoutGripTooltip)
    grip:SetScript("OnClick", function()
        if EditShortcut() and A.OpenCustomLayoutEditor() then
            A.HideLayoutGripTooltip(grip)
            A.CloseOptions()
        end
    end)
    grip:RegisterForDrag("LeftButton")
    grip:SetScript("OnDragStart", function()
        if InCombatLockdown() or not footprint or EditShortcut() then return end
        A.HideLayoutGripTooltip(grip)
        mover.dragging = true
        mover:SetClampedToScreen(true)
        mover:StartMoving()
        mover:SetScript("OnUpdate", function()
            if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then StopMovingPanel()
            else FollowMover() end
        end)
    end)
    grip:SetScript("OnDragStop", StopMovingPanel)
    grip:SetScript("OnMouseUp", function(_, mouseButton) if mouseButton == "LeftButton" then StopMovingPanel() end end)
    ResizeToVisible(true)
    mover:Show()
end
local function CreatePanel()
    local layout = A.GetCustomLayout()
    showHots = layout.showHots
    showPets = layout.showPets
    showLastNames = layout.showLastNames
    healthFormat = layout.healthFormat
    positionedForRaid = Read(IsInRaid) == true
    showPortraits = positionedForRaid and layout.raidPortraits or (not positionedForRaid and layout.partyPortraits)
    showSpecIcons = positionedForRaid and layout.raidSpecIcons or (not positionedForRaid and layout.partySpecIcons)
    layoutScale = (positionedForRaid and layout.raidScale or layout.scale) / 100
    panel = CreateFrame("Frame", "AggeHealBotCustomFrames", UIParent)
    panel:SetSize(22, 16)
    SetPanelPosition()
    A.VisitCustomLayout(layout, nil, CreateUnit, positionedForRaid)
    CreateMover(layout.showHandleLabel)
    panel:HookScript("OnHide", function() mover:Hide() end)
    panel:HookScript("OnShow", function()
        if not layoutEditing then mover:Show(); QueueFootprint() end
    end)
    WatchUnitEvents()
end
local function SetUnitVisibility(frame, entry)
    local visibility = "hide"
    if not entry.hidden and (showPets or not entry.pet) then
        local prefix = entry.group == "party" and "[group:raid] hide; " or ""
        visibility = prefix .. "[@" .. entry.unit .. ",exists] show; hide"
    end
    RegisterStateDriver(frame, "visibility", visibility)
end
function A.RepositionCustomFrames()
    if not panel or InCombatLockdown() then return end
    A.LockCustomFrames()
    SetPanelPosition()
    local layout = A.GetCustomLayout()
    mover.gripLabel:SetShown(layout.showHandleLabel)
    showHots = layout.showHots
    local petsChanged = showPets ~= layout.showPets
    showPets = layout.showPets
    local healthChanged = healthFormat ~= layout.healthFormat
    healthFormat = layout.healthFormat
    local namesChanged = showLastNames ~= layout.showLastNames
    showLastNames = layout.showLastNames
    positionedForRaid = Read(IsInRaid) == true
    local portraits = positionedForRaid and layout.raidPortraits or (not positionedForRaid and layout.partyPortraits)
    local portraitsChanged = showPortraits ~= portraits
    showPortraits = portraits
    local specIcons = positionedForRaid and layout.raidSpecIcons or (not positionedForRaid and layout.partySpecIcons)
    local specIconsChanged = showSpecIcons ~= specIcons
    showSpecIcons = specIcons
    layoutScale = (positionedForRaid and layout.raidScale or layout.scale) / 100
    A.VisitCustomLayout(layout, nil, function(unit, _, x, y, width, height, _, group, _, _, hidden)
        local frame = units[unit]
        local entry = A.customUnits[frame]
        entry.x, entry.y = x, y
        entry.width, entry.height = width, height
        A.SetCustomBarSize(frame, positionedForRaid)
        if frame.showHots ~= showHots then
            frame.showHots = showHots
            if Read(frame.IsShown, frame) then UpdateHots(frame, unit) end
        end
        if healthChanged then
            frame.healthFormat = healthFormat
            if Read(frame.IsShown, frame) == true then UpdateHealth(frame, unit) end
        end
        if namesChanged then
            frame.showLastNames = showLastNames
            if Read(frame.IsShown, frame) == true then UpdateName(frame, unit) end
        end
        if specIconsChanged then
            frame.showSpecIcons = showSpecIcons
            if Read(frame.IsShown, frame) == true then UpdateSpecIcon(frame, unit) end
        end
        if portraitsChanged then
            A.SetCustomFramePortrait(frame, showPortraits)
            if frame.portraitEnabled and Read(frame.IsShown, frame) == true then UpdatePortrait(frame, unit) end
        end
        frame:SetSize(width, height)
        frame:SetScale(layoutScale)
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", panel, "TOPLEFT", x, -y)
        if entry.group ~= group or entry.hidden ~= hidden or (entry.pet and petsChanged) then
            entry.group = group
            entry.hidden = hidden
            if frame.layoutCaption then frame.layoutCaption:SetShown(not group) end
            SetUnitVisibility(frame, entry)
        end
    end, positionedForRaid)
    ApplyPanelVisibility()
    ResizeToVisible(true)
end
function A.CustomFrameForUnit(unit) return units[unit] end
function A.CustomLayoutAnchor() return panel end
ApplyPanelVisibility = function()
    if InCombatLockdown() then return end
    local rules = A.GetCustomLayout().visibility
    local conditions = {}
    if rules.instance and Read(IsInInstance) ~= true then
        conditions[1] = "hide"
    else
        if rules.solo then conditions[#conditions + 1] = "[nogroup] hide" end
        if rules.party then conditions[#conditions + 1] = "[group:party] hide" end
        if rules.raid then conditions[#conditions + 1] = "[group:raid] hide" end
        if rules.combat then conditions[#conditions + 1] = "[nocombat] hide" end
        conditions[#conditions + 1] = "show"
    end
    local expression = table.concat(conditions, "; ")
    if layoutEditing then expression = "[nocombat] hide; " .. expression end
    if expression == panelVisibility then return end
    panelVisibility = expression
    RegisterStateDriver(panel, "visibility", expression)
end
function A.SetCustomLayoutEditing(editing)
    if not panel or layoutEditing == editing then return end
    layoutEditing = editing
    if editing then
        A.LockCustomFrames()
        -- Hide the real buttons so they cannot take clicks through the editor.
        -- Let the secure driver restore them if combat closes the editor.
        ApplyPanelVisibility()
        mover:Hide()
    else
        ApplyPanelVisibility()
        ResizeToVisible(true)
    end
end
function A.RefreshCustomFrames(register)
    if not panel then
        CreatePanel()
        for frame, entry in pairs(A.customUnits) do
            register(frame)
            SetUnitVisibility(frame, entry)
        end
    end
    if positionedForRaid ~= (Read(IsInRaid) == true) then A.RepositionCustomFrames() end
    if not layoutEditing then ApplyPanelVisibility() end
    ResizeToVisible()
end
function A.LockCustomFrames()
    StopMovingPanel()
end
