local _, A = ...
local indicators = {}
local colors = {
    [1126] = {0.8, 0.3, 1},       -- Mark of the Wild
    [467] = {1, 0.6, 0.12},       -- Thorns
    [1243] = {1, 0.85, 0.45},     -- Fortitude
    [14752] = {0.55, 0.75, 1},    -- Divine Spirit
    [976] = {0.6, 0.3, 0.95},     -- Shadow Protection
    [19740] = {1, 0.65, 0.2},     -- Might
    [19742] = {0.45, 0.7, 1},     -- Wisdom
    [20217] = {1, 0.85, 0.4},     -- Kings
}
local fallbackColor = {0.5, 1, 0.65}

local function publicNumber(value)
    if issecretvalue and issecretvalue(value) then return end
    if type(value) == "number" then return value end
end

-- A continuous alpha mask avoids the clipped dashes produced by rotating small
-- solid-color textures. All pieces share one pulse and one stroke profile.
local function CreatePlayerGlow(host, portrait, health, mana, mirrored)
    local glow = {}
    local overlay = CreateFrame("Frame", nil, host)
    overlay:SetFrameLevel(host:GetFrameLevel() + 10)
    overlay:SetAllPoints(host)
    overlay:EnableMouse(false)
    local media = "Interface\\AddOns\\AggeHealBot\\Media\\"
    local function piece(asset)
        local texture = overlay:CreateTexture(nil, "OVERLAY", nil, 7)
        texture:SetTexture(media .. asset, "CLAMP", "CLAMP")
        if mirrored then texture:SetTexCoord(1, 0, 0, 1) end
        glow[#glow + 1] = {texture = texture, alpha = 1, asset = true}
        return texture
    end

    -- Three horizontal slices preserve the portrait/level circles and panel
    -- corners while allowing the middle of the bar stack to stretch.
    local arc = piece(mirrored and "TargetGlowArc" or "PlayerGlowArc")
    local middle = piece("PlayerGlowHorizontal")
    local cap = piece("PlayerGlowVertical")
    -- Let the UI resolve the bar's right edge. Its screen coordinates can be
    -- secret even outside combat, so Lua must never read or subtract them.
    local rightGuide = overlay:CreateTexture(nil, "OVERLAY")
    local function layout()
        local width = publicNumber(portrait:GetWidth())
        local height = publicNumber(portrait:GetHeight())
        -- Retain the last valid anchors if dimensions temporarily become
        -- restricted; never calculate with a secret value.
        if not width or not height then return end
        local scale = (height + 16) / 112
        local capWidth = 32 * scale
        glow.badgeOffsetY = mirrored and 0 or -30 * scale
        -- Expanded transparent margins keep the blur intact on every side,
        -- without moving the established portrait, level or panel contours.
        local paddedTop = 8 + 8 * scale
        local extension = 8 + (width + 16) * 16 / 112
        arc:SetPoint(mirrored and "TOPRIGHT" or "TOPLEFT", portrait, mirrored and "TOPRIGHT" or "TOPLEFT", mirrored and extension or -extension, paddedTop)
        arc:SetSize((width + 16) * 128 / 112, (height + 16) * 144 / 112)
        rightGuide:SetPoint(mirrored and "TOPRIGHT" or "TOPLEFT", arc, mirrored and "TOPRIGHT" or "TOPLEFT")
        -- Opposite corners keep the guide's top on the portrait and its
        -- bottom on the health bar. Two TOP anchors conflict when those
        -- regions have different heights, displacing the mirrored panel.
        rightGuide:SetPoint(mirrored and "BOTTOMLEFT" or "BOTTOMRIGHT", health, mirrored and "TOPLEFT" or "TOPRIGHT", mirrored and -1 or 1, 0)
        cap:SetPoint("TOP", rightGuide, mirrored and "TOPLEFT" or "TOPRIGHT")
        cap:SetSize(capWidth, (height + 16) * 128 / 112)
        middle:SetPoint(mirrored and "TOPRIGHT" or "TOPLEFT", arc, mirrored and "TOPLEFT" or "TOPRIGHT")
        middle:SetPoint(mirrored and "BOTTOMLEFT" or "BOTTOMRIGHT", cap, mirrored and "BOTTOMRIGHT" or "BOTTOMLEFT")
    end
    glow.layout = layout
    glow.badgeAnchor = mirrored and portrait or cap
    glow.badgePoint = mirrored and "TOPRIGHT" or "TOP"
    layout()

    local pulse = overlay:CreateAnimationGroup()
    pulse:SetLooping("BOUNCE")
    local animation = pulse:CreateAnimation("Alpha")
    animation:SetFromAlpha(0.6)
    animation:SetToAlpha(1)
    animation:SetDuration(0.9)
    animation:SetSmoothing("IN_OUT")
    glow.pulse, glow.overlay = pulse, overlay
    return glow
end

local function CreateGlow(host, frame, compact)
    local glow = {}
    local padding = compact and 6 or 8
    local media = "Interface\\AddOns\\AggeHealBot\\Media\\"
    local function piece(asset)
        local texture = host:CreateTexture(nil, "OVERLAY", nil, 4)
        texture:SetTexture(media .. asset, "CLAMP", "CLAMP", "TRILINEAR")
        local pulse = texture:CreateAnimationGroup()
        pulse:SetLooping("BOUNCE")
        local alpha = pulse:CreateAnimation("Alpha")
        alpha:SetFromAlpha(0.4)
        alpha:SetToAlpha(1)
        alpha:SetDuration(0.9)
        alpha:SetSmoothing("IN_OUT")
        glow[#glow + 1] = {texture = texture, alpha = 1, asset = true, pulse = pulse}
        return texture
    end
    -- Eight matching slices form a single softly rounded outline. No solid
    -- strips overlap at the corners, and native anchors avoid secret geometry.
    for _, side in ipairs({"TOP", "BOTTOM", "LEFT", "RIGHT"}) do
        local edge = piece("FrameGlowEdge")
        if side == "TOP" or side == "BOTTOM" then
            local y = side == "TOP" and padding or -padding
            edge:SetPoint(side .. "LEFT", frame, side .. "LEFT", padding, y)
            edge:SetPoint(side .. "RIGHT", frame, side .. "RIGHT", -padding, y)
            edge:SetHeight(padding * 2)
        else
            local x = side == "LEFT" and -padding or padding
            edge:SetPoint("TOP" .. side, frame, "TOP" .. side, x, -padding)
            edge:SetPoint("BOTTOM" .. side, frame, "BOTTOM" .. side, x, padding)
            edge:SetWidth(padding * 2)
            edge:SetTexCoord(0, 0, 1, 0, 0, 1, 1, 1)
        end
    end
    for _, corner in ipairs({"TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT"}) do
        local edge = piece("FrameGlowCorner")
        edge:SetSize(padding * 2, padding * 2)
        edge:SetPoint("CENTER", frame, corner, 0, 0)
        local right = corner == "TOPRIGHT" or corner == "BOTTOMRIGHT"
        local bottom = corner == "BOTTOMLEFT" or corner == "BOTTOMRIGHT"
        edge:SetTexCoord(right and 1 or 0, right and 0 or 1, bottom and 1 or 0, bottom and 0 or 1)
    end
    return glow
end
local function CreateNativeFrameGlow(host, visual, native)
    native = native or (visual and visual.FrameTexture)
    if not native then return end
    local atlas = native.GetAtlas and native:GetAtlas()
    if (issecretvalue and issecretvalue(atlas)) or type(atlas) ~= "string" then return end
    -- Tint copies of the actual Blizzard border art. Its alpha already follows
    -- the portrait circle and bar corners, unlike the frame's padded rectangle.
    local overlay = CreateFrame("Frame", nil, host)
    overlay:SetAllPoints(host)
    overlay:EnableMouse(false)
    local glow = {}
    for _, layer in ipairs({{3, 0.12}, {1.5, 0.22}, {0, 0.65}}) do
        local texture = overlay:CreateTexture(nil, "OVERLAY", nil, 7)
        texture:SetAtlas(atlas)
        texture:SetDesaturated(true)
        texture:SetBlendMode("ADD")
        texture:SetPoint("TOPLEFT", native, "TOPLEFT", -layer[1], layer[1])
        texture:SetPoint("BOTTOMRIGHT", native, "BOTTOMRIGHT", layer[1], -layer[1])
        glow[#glow + 1] = {texture = texture, alpha = layer[2], asset = true}
    end
    local pulse = overlay:CreateAnimationGroup()
    pulse:SetLooping("BOUNCE")
    local alpha = pulse:CreateAnimation("Alpha")
    alpha:SetFromAlpha(0.6)
    alpha:SetToAlpha(1)
    alpha:SetDuration(0.9)
    alpha:SetSmoothing("IN_OUT")
    glow.pulse = pulse
    glow.badgeAnchor = visual.HealthBar or visual.healthbar or visual
    glow.badgePoint, glow.badgeOffsetY = "TOPRIGHT", 14
    return glow
end
A.CreateGlow = CreateGlow
A.SetGlow = function(glow, color, active)
    if active and glow.layout then glow.layout() end
    if glow.pulse then
        if active then
            if not glow.pulse:IsPlaying() then glow.pulse:Play() end
        else
            glow.pulse:Stop()
        end
    end
    for _, edge in ipairs(glow) do
        if active then
            if edge.asset then
                edge.texture:SetVertexColor(color[1], color[2], color[3], edge.alpha)
            else
                edge.texture:SetColorTexture(color[1], color[2], color[3], edge.alpha)
            end
            edge.texture:Show()
            if edge.pulse and not edge.pulse:IsPlaying() then edge.pulse:Play() end
        else
            if edge.pulse then edge.pulse:Stop() end
            edge.texture:Hide()
        end
    end
end

-- Regions on the existing stock frame: no extra clickable frame intercepts heals.
-- Texture visibility can change in combat without touching protected buttons.
function A.UpdateBuffIndicator(frame, spell, spellID, watchKind, problem)
    local view = indicators[frame]
    if not spell then
        if view then
            view.background:Hide()
            view.icon:Hide()
            A.SetGlow(view.glow, fallbackColor, false)
        end
        return
    end
    if not view then
        view = {}
        -- Keep the outline above the health bar, but anchor the next-buff badge
        -- outside the whole unit frame so it cannot cover Blizzard's aura row.
        -- PlayerFrame's health bar is a nested status bar; parent the outline
        -- to the whole portrait so the pulse frames its name and both bars.
        local isPlayerFrame = frame == PlayerFrame
        local isTargetFrame = frame == A.targetButton or frame == A.focusButton
        local isTargetOfTarget = frame == A.targetOfTargetButton
        local petVisual, petArtwork
        if A.PetFrameArtwork then petVisual, petArtwork = A.PetFrameArtwork(frame) end
        local external = A.externalFrames and A.externalFrames[frame]
        local custom = A.customUnits and A.customUnits[frame]
        local host = (petVisual or external or isPlayerFrame or isTargetFrame or isTargetOfTarget) and frame
            or frame.healthBar or frame.healthbar or frame.HealthBar or frame
        local badgeHost = custom and frame.indicatorLayer or frame
        view.background = badgeHost:CreateTexture(nil, "OVERLAY", nil, 5)
        view.background:SetColorTexture(0.04, 0.08, 0.04, 0.9)
        local badgeSize = 22
        if custom then
            -- Fit the badge within the name row on each custom frame size.
            badgeSize = frame.petArt and 8 or frame.secondaryArt and 9 or 11
        end
        view.background:SetSize(badgeSize, badgeSize)
        if custom then view.background:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -3, -2)
        else view.background:SetPoint("TOPLEFT", frame, "TOPRIGHT", 6, -2) end
        view.icon = badgeHost:CreateTexture(nil, "OVERLAY", nil, 6)
        view.icon:SetSize(badgeSize - 2, badgeSize - 2)
        view.icon:SetPoint("TOPLEFT", view.background, "TOPLEFT", 1, -1)
        view.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        local playerPortrait, playerHealth, playerMana
        if isPlayerFrame then
            playerPortrait = frame.portrait or _G.PlayerFramePortrait
            playerHealth = frame.healthbar or frame.healthBar or _G.PlayerFrameHealthBar
            playerMana = frame.manabar or frame.manaBar or _G.PlayerFrameManaBar
        elseif isTargetFrame then
            local visual = frame == A.focusButton and FocusFrame or TargetFrame
            local content = visual.TargetFrameContent and visual.TargetFrameContent.TargetFrameContentMain
            playerPortrait = visual.GetPortrait and visual:GetPortrait() or visual.portrait
                or (frame == A.focusButton and _G.FocusFramePortrait or _G.TargetFramePortrait)
            playerHealth = visual.healthbar or visual.healthBar
                or (content and content.HealthBarsContainer and content.HealthBarsContainer.HealthBar)
            playerMana = visual.manabar or visual.manaBar or (content and content.ManaBar)
        end
        view.glow = custom and CreateGlow(badgeHost, frame, true)
            or petArtwork and CreateNativeFrameGlow(frame, petVisual, petArtwork)
            or isTargetOfTarget and CreateNativeFrameGlow(frame, TargetFrameToT or (TargetFrame and TargetFrame.totFrame))
            or playerPortrait and playerHealth and playerMana
            and CreatePlayerGlow(host, playerPortrait, playerHealth, playerMana, isTargetFrame)
            or CreateGlow(host, frame)
        indicators[frame] = view
    end
    if watchKind == "food" or watchKind == "cables" then
        local _, icon = A.ConsumableInfo(spellID)
        view.icon:SetTexture(icon or (watchKind == "food" and 133906 or 134400))
    else
        local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(spellID or spell)
        view.icon:SetTexture(info and info.iconID or 134400)
    end
    view.icon:SetAlpha(problem and 0.4 or 1)
    local color = watchKind == "food" and fallbackColor or watchKind == "cure" and {1, 0.3, 0.25}
        or watchKind and {0.65, 0.95, 1} or colors[spellID] or fallbackColor
    view.background:SetColorTexture(color[1], color[2], color[3], 1)
    A.SetGlow(view.glow, color, not problem)
    if view.glow.badgeAnchor and view.glow.badgeOffsetY then
        -- Account for the cap's transparent blur padding, keeping a three-unit
        -- gap outside the visible panel corner rather than PlayerFrame bounds.
        view.background:ClearAllPoints()
        view.background:SetPoint("TOPLEFT", view.glow.badgeAnchor, view.glow.badgePoint, 3, view.glow.badgeOffsetY)
    end
    view.background:Show()
    view.icon:Show()
end

function A.HideBuffIndicators()
    for frame in pairs(indicators) do A.UpdateBuffIndicator(frame) end
end
