local _, A = ...
local visibilityOptions = {
    {"solo", "Hide solo"}, {"party", "Hide in party"}, {"raid", "Hide in raid"},
    {"instance", "Only in instances"}, {"combat", "Only in combat"},
}
local unpack = unpack or table.unpack
local window, canvas, origin, outline, draft, position, drag
local headingHeight, groupGap = A.customLayoutHeadingHeight, A.customLayoutGroupGap
local grip, gripSpace
local view, selected, rendering = "party", "player", false
local samples, groups, handles, fields, views = {}, {}, {}, {}, {}
local solid = "Interface\\Buttons\\WHITE8X8"
local titles = {player = "Player + Pet", target = A.CustomLayoutPairLabel("target"),
    focus = A.CustomLayoutPairLabel("focus"), party = "Party", raid = "Raid"}
local fieldNames = {{"x", "X"}, {"y", "Y"}, {"columns", "Columns"}, {"columnGap", "Column gap"},
    {"rowGap", "Row gap"}, {"petGap", "Pet gap"}}
local examples = {
    {"Arielle Dawn", "PRIEST", 82, 91}, {"Borin Stone", "WARRIOR", 58, 42}, {"Liora Vale", "MAGE", 93, 71},
    {"Rowan Ash", "DRUID", 74, 52}, {"Sable Cross", "ROGUE", 64, 87}, {"Torren Storm", "SHAMAN", 86, 66},
    {"Vela Reed", "HUNTER", 100, 91}, {"Darian Flint", "PALADIN", 49, 37},
}
local pets = {"Ash", "Bramble", "Ember", "Flint", "Moss", "Pip", "Thorn", "Wisp"}
local previewPower = {WARRIOR = 1, ROGUE = 3}
local previewSpecs = {
    PRIEST = "Spell_Holy_GuardianSpirit", WARRIOR = "Ability_Warrior_DefensiveStance",
    MAGE = "Spell_Fire_FireBolt02", DRUID = "Ability_Druid_CatForm", ROGUE = "Ability_BackStab",
    SHAMAN = "Spell_Nature_Lightning", HUNTER = "Ability_Hunter_BeastTaming", PALADIN = "Spell_Holy_HolyBolt",
}

local function Text(parent, label, font)
    local region = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
    region:SetText(label)
    return region
end
local function Divider(parent, y)
    local rule = parent:CreateTexture(nil, "BORDER")
    rule:SetPoint("TOPLEFT", parent, "TOPLEFT", 20, y)
    rule:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -20, y)
    rule:SetHeight(1)
    rule:SetColorTexture(0.65, 0.45, 0.2, 0.45)
end
local function Number(value)
    if issecretvalue and issecretvalue(value) then return end
    if type(value) == "number" then return value end
end
local function Cursor()
    local x, y = GetCursorPosition()
    local scale = Number(canvas:GetEffectiveScale())
    x, y = Number(x), Number(y)
    if x and y and scale and scale > 0 then return x / scale, y / scale end
end
local function PlaceOrigin()
    origin:ClearAllPoints()
    origin:SetPoint("TOPLEFT", UIParent, "TOPLEFT", position.x, position.y)
end
local function SetOrigin(anchor)
    local defaults = A.GetCustomPanelPosition(true)
    local left = anchor and Number(anchor:GetLeft())
    local top = anchor and Number(anchor:GetTop())
    local screenLeft, screenTop = Number(UIParent:GetLeft()), Number(UIParent:GetTop())
    position = {point = "TOPLEFT", relativePoint = "TOPLEFT",
        x = left and screenLeft and left - screenLeft or defaults.x,
        y = top and screenTop and top - screenTop or defaults.y}
    PlaceOrigin()
end
local function Group(piece)
    return A.CustomLayoutGroup(piece)
end
local function ScaleKey()
    return view == "raid" and "raidScale" or "scale"
end
local function PortraitKey()
    return view == "raid" and "raidPortraits" or "partyPortraits"
end
local function SpecIconKey()
    return view == "raid" and "raidSpecIcons" or "partySpecIcons"
end
local function SideGroup()
    return view
end
local function Position(key)
    if key == "target" or key == "focus" then
        local side = A.CustomLayoutSidePositions(draft, SideGroup())
        if side then return side[key] end
    end
    return draft[key]
end
local function Move(key, dx, dy)
    local sideGroup = SideGroup()
    if sideGroup and (key == "target" or key == "focus") then
        local entry = draft.sideOffsets[sideGroup][key]
        entry.x, entry.y = entry.x + dx, entry.y + dy
        return
    end
    for piece, entry in pairs(draft) do
        if type(entry) == "table" and piece == key then
            entry.x, entry.y = entry.x + dx, entry.y + dy
        end
    end
end
local function Limits(bounds)
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    local scale = draft[ScaleKey()] / 100
    return 8 - position.x - bounds.left * scale, width - 8 - position.x - bounds.right * scale,
        (headingHeight + groupGap) * scale + gripSpace + 4 + position.y - bounds.top * scale,
        height - 8 + position.y - bounds.bottom * scale
end
local function Clamp(value, first, last)
    return math.max(math.min(first, last), math.min(math.max(first, last), value))
end
local function Offset(low, high, fallback)
    if low <= 0 and high >= 0 then return 0 end
    return Clamp(fallback or 0, low, high)
end
local function Place(frame, x, y)
    if frame.layoutX == x and frame.layoutY == y then return end
    frame.layoutX, frame.layoutY = x, y
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", origin, "TOPLEFT", x, -y)
end
local function ShiftedBounds(key)
    local group, entry = groups[key], Position(key)
    local dx, dy = entry.x - group.x, entry.y - group.y
    return {left = group.left + dx, top = group.top + dy, right = group.right + dx, bottom = group.bottom + dy}
end
local function GroupBounds(key)
    local bounds = ShiftedBounds(key)
    if key == SideGroup() then
        for _, pair in ipairs({"target", "focus"}) do
            if groups[pair] then
                local side = ShiftedBounds(pair)
                A.ExtendCustomBounds(bounds, side.left, side.top, side.right, side.bottom)
            end
        end
    end
    return bounds
end
local function SnapNeighbors(key, bounds)
    local sideGroup, neighbors = SideGroup(), {}
    for _, neighbor in ipairs({"party", "raid", "target", "focus"}) do
        local movesTogether = key == sideGroup and (neighbor == "target" or neighbor == "focus")
        if groups[neighbor] and neighbor ~= key and not movesTogether then
            local edge = ShiftedBounds(neighbor)
            edge.top = edge.top - headingHeight
            local top = bounds.top - headingHeight
            edge.x = {edge.left - bounds.left, edge.right - bounds.right,
                edge.right + groupGap - bounds.left, edge.left - groupGap - bounds.right}
            edge.y = {edge.top - top, edge.bottom - bounds.bottom,
                edge.bottom + groupGap - top, edge.top - groupGap - bounds.bottom}
            neighbors[#neighbors + 1] = edge
        end
    end
    return neighbors
end
local function SnapDrag(dx, dy, scale)
    local bounds = drag.bounds
    local reach = 7 / scale
    local snapX, snapY, distanceX, distanceY = dx, dy, reach, reach
    for _, edge in ipairs(drag.neighbors) do
        if bounds.top - headingHeight + dy <= edge.bottom + reach and bounds.bottom + dy >= edge.top - reach then
            for _, candidate in ipairs(edge.x) do
                local distance = math.abs(candidate - dx)
                if distance < distanceX then snapX, distanceX = candidate, distance end
            end
        end
        if bounds.left + dx <= edge.right + reach and bounds.right + dx >= edge.left - reach then
            for _, candidate in ipairs(edge.y) do
                local distance = math.abs(candidate - dy)
                if distance < distanceY then snapY, distanceY = candidate, distance end
            end
        end
    end
    return Clamp(snapX, drag.left / scale, drag.right / scale), Clamp(snapY, drag.top / scale, drag.bottom / scale)
end
local function PlaceGroups()
    local bounds
    for key, group in pairs(groups) do
        local entry = Position(key)
        local dx, dy = entry.x - group.x, entry.y - group.y
        if group.placedX ~= dx or group.placedY ~= dy then
            group.placedX, group.placedY = dx, dy
            Place(handles[key], group.left + dx, group.top + dy - headingHeight)
            for _, card in ipairs(group.cards) do Place(card, card.x + dx, card.y + dy) end
        end
        bounds = A.ExtendCustomBounds(bounds, group.left + dx, group.top + dy, group.right + dx, group.bottom + dy)
    end
    outline:SetShown(bounds ~= nil)
    if not bounds then return end
    local scale = draft[ScaleKey()] / 100
    local outlinePadding = groupGap * scale
    Place(outline, bounds.left * scale - outlinePadding, (bounds.top - headingHeight) * scale - outlinePadding)
    local width = (bounds.right - bounds.left) * scale + outlinePadding * 2
    local height = (bounds.bottom - bounds.top + headingHeight) * scale + outlinePadding * 2
    if outline.layoutWidth ~= width or outline.layoutHeight ~= height then
        outline.layoutWidth, outline.layoutHeight = width, height
        outline:SetSize(width, height)
    end
    return bounds
end
local function UpdateFields()
    local entry = Position(selected)
    for _, field in ipairs(fieldNames) do
        local key = field[1]
        local box = fields[key]
        local visible = entry[key] ~= nil
        box.piece = selected
        if visible then box:SetText(tostring(entry[key])) end
        box:SetShown(visible)
        box.label:SetShown(visible)
    end
end
local Render
local function DragUpdate()
    local x, y = Cursor()
    if not x then return end
    if drag.cursorX == x and drag.cursorY == y then return end
    drag.cursorX, drag.cursorY = x, y
    local scale = drag.key and draft[ScaleKey()] / 100 or 1
    local nextX = Clamp(x - drag.x, drag.left, drag.right) / scale
    local nextY = Clamp(drag.y - y, drag.top, drag.bottom) / scale
    if drag.key then nextX, nextY = SnapDrag(nextX, nextY, scale) end
    nextX, nextY = math.floor(nextX + 0.5), math.floor(nextY + 0.5)
    local dx, dy = nextX - drag.dx, nextY - drag.dy
    if dx == 0 and dy == 0 then return end
    drag.dx, drag.dy = nextX, nextY
    if drag.key then
        Move(drag.key, dx, dy)
        PlaceGroups()
        local entry = Position(drag.key)
        if dx ~= 0 then fields.x:SetText(tostring(entry.x)) end
        if dy ~= 0 then fields.y:SetText(tostring(entry.y)) end
    else
        position.x, position.y = position.x + dx, position.y - dy
        PlaceOrigin()
    end
end
local function StopDrag()
    drag = nil
    window:SetScript("OnUpdate", nil)
end
local function Drop()
    if not drag then return end
    DragUpdate()
    StopDrag()
    Render()
end
local function StartDrag(key)
    local x, y = Cursor()
    if not x then return end
    if key then selected = key end
    local bounds = Render()
    if not bounds or (key and not groups[key]) then return end
    if key then bounds = GroupBounds(key) end
    local left, right, top, bottom = Limits(bounds)
    drag = {key = key, x = x, y = y, dx = 0, dy = 0, left = left, right = right, top = top, bottom = bottom}
    if key then drag.bounds, drag.neighbors = bounds, SnapNeighbors(key, bounds) end
    window:SetScript("OnUpdate", function()
        if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then Drop()
        else DragUpdate() end
    end)
end
local function MakeDraggable(button, group)
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnDragStart", function() StartDrag(group and group()) end)
    button:SetScript("OnDragStop", Drop)
    button:SetScript("OnMouseUp", function(_, mouseButton) if mouseButton == "LeftButton" then Drop() end end)
end
local function PaintSample(card)
    local unit, piece, small = card.unit, card.previewPiece, card.previewSmall
    local showPlayer = unit == "player" or unit == "raid1"
    local index = tonumber(unit:match("%d+$")) or (piece == "target" and 3 or piece == "focus" and 1 or 4)
    local slot = (index - 1) % #examples + 1
    local example = examples[slot]
    local name = unit:find("pet", 1, true) and pets[slot] or example[1]
    local rank = math.floor((index - 1) / #examples)
    if showPlayer then name = A.CustomUnitName("player", card.showLastNames)
    elseif rank > 0 and not small then name = name:match("^%S+") .. ({" Oak", " Brook", " Moss", " Sky"})[rank] end
    A.SetCustomUnitName(card, name, not small, not small and example[2])
    A.SetCustomSpecIcon(card, not small and "Interface\\Icons\\" .. previewSpecs[example[2]])
    if card.portraitEnabled then
        card.portrait:Show()
        card.portrait:SetTexCoord(0, 1, 0, 1)
        local coords = not showPlayer and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[example[2]]
        if coords then
            card.portrait:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
            card.portrait:SetTexCoord(unpack(coords))
        elseif SetPortraitTexture then
            SetPortraitTexture(card.portrait, "player")
        end
    end
    local maximum = (small and 440 or 1120) + slot * 90
    local health = math.floor(maximum * example[3] / 100)
    card.healthBar:SetMinMaxValues(0, maximum)
    card.healthBar:SetValue(health)
    A.SetCustomHealthColor(card, false)
    card.powerBar:SetMinMaxValues(0, 100)
    card.powerBar:SetValue(example[4])
    local powerColor = PowerBarColor and PowerBarColor[previewPower[example[2]] or 0]
    if powerColor then card.powerBar:SetStatusBarColor(powerColor.r, powerColor.g, powerColor.b)
    else card.powerBar:SetStatusBarColor(0, 0.32, 1) end
    if card.healthText then A.SetCustomHealthText(card.healthText, health, maximum, draft.healthFormat) end
end
local function UnitPresent(unit)
    local exists = UnitExists(unit)
    return (not issecretvalue or not issecretvalue(exists)) and exists == true
end
local function PaintPreview(card)
    if not card.liveUnit then A.UpdateCustomHots(card); PaintSample(card); return end
    if card.portrait then card.portrait:SetTexCoord(0, 1, 0, 1) end
    A.UpdateCustomUnitArt(card, card.liveUnit)
end
local function RaidPreviewUnit(unit, playerSlot, inRaid)
    local pet, slot = unit:match("^raid(%a*)(%d+)$")
    if not slot then return unit end
    slot = tonumber(slot)
    if slot == 1 and (playerSlot or not inRaid) then return pet == "pet" and "pet" or "player" end
    if not inRaid and slot <= 5 then return "party" .. pet .. (slot - 1) end
    if slot == playerSlot then return "raid" .. pet .. "1" end
    return unit
end
local function CreateSample(unit, piece, small)
    local card = CreateFrame("Button", nil, canvas)
    card.unit, card.previewPiece, card.previewSmall = unit, piece, small
    card:SetFrameLevel(canvas:GetFrameLevel() + 2)
    card:EnableMouse(true)
    A.CreateCustomFrameArt(card, small, true, unit)
    if unit == "targettarget" or unit == "focustarget" then
        local heading = CreateFrame("Frame", nil, card, "BackdropTemplate")
        heading:SetPoint("BOTTOMLEFT", card, "TOPLEFT")
        heading:SetPoint("BOTTOMRIGHT", card, "TOPRIGHT")
        heading:SetHeight(headingHeight)
        heading:SetBackdrop({bgFile = solid, edgeFile = solid, edgeSize = 1})
        heading:SetBackdropColor(0.11, 0.33, 0.48, 0.35)
        heading:SetBackdropBorderColor(0.32, 0.70, 0.91, 0.65)
        heading:EnableMouse(false)
        card.secondaryHeading = Text(heading, A.CustomLayoutCaption(unit))
        card.secondaryHeading:SetPoint("TOPLEFT", heading, "TOPLEFT", 5, -2)
    end
    card:RegisterForClicks("LeftButtonUp")
    card:SetScript("OnClick", function() selected = Group(piece); Render() end)
    MakeDraggable(card, function() return Group(piece) end)
    return card
end
local function GroupHandle(key)
    local handle = CreateFrame("Button", nil, canvas, "BackdropTemplate")
    handle:SetFrameLevel(canvas:GetFrameLevel() + 1)
    handle:EnableMouse(true)
    handle:SetBackdrop({bgFile = solid, edgeFile = solid, edgeSize = 1})
    handle:SetBackdropColor(0.11, 0.33, 0.48, 0.35)
    handle.text = Text(handle, "")
    handle.text:SetPoint("TOPLEFT", handle, "TOPLEFT", 5, -2)
    handle:SetScript("OnClick", function() selected = Group(key); Render() end)
    MakeDraggable(handle, function() return Group(key) end)
    handles[key] = handle
    return handle
end
Render = function(recover)
    rendering = true
    local scale = draft[ScaleKey()] / 100
    wipe(groups)
    for _, card in pairs(samples) do card.inView = false end
    local raidPreview = view == "raid"
    local inRaid, playerSlot = IsInRaid(), nil
    if raidPreview and inRaid then
        for index = 1, 40 do
            local isPlayer = UnitIsUnit("raid" .. index, "player")
            if (not issecretvalue or not issecretvalue(isPlayer)) and isPlayer == true then
                playerSlot = index
                break
            end
        end
    end
    A.VisitCustomLayout(draft, view, function(unit, piece, x, y, width, height, small, _, _, _, hidden)
        if hidden then return end
        local token = raidPreview and (draft.sampleData or inRaid) and RaidPreviewUnit(unit, playerSlot, inRaid) or unit
        local live = UnitPresent(token)
        if not live and not draft.sampleData then return end
        local key = Group(piece)
        local group = A.ExtendCustomBounds(groups[key], x, y, x + width, y + height)
        if not groups[key] then
            local entry = Position(key)
            group.x, group.y, group.cards = entry.x, entry.y, {}
            groups[key] = group
        end
        local card = samples[unit]
        if not card then card = CreateSample(unit, piece, small); samples[unit] = card end
        card.liveUnit = live and token or nil
        card.healthFormat = draft.healthFormat
        card.showLastNames = draft.showLastNames
        card.showSpecIcons = draft[SpecIconKey()]
        card.showHots = draft.showHots
        card.sampleTint:SetShown(not live)
        A.SetCustomBarSize(card, raidPreview)
        A.SetCustomFramePortrait(card, draft[PortraitKey()])
        PaintPreview(card)
        card.x, card.y, card.inView = x, y, true
        group.cards[#group.cards + 1] = card
        card:SetScale(scale)
        card:SetSize(width, height)
    end)
    local defaults, base = A.GetCustomLayout(true), A.GetCustomPanelPosition(true)
    local defaultSide = A.CustomLayoutSidePositions(defaults, SideGroup())
    for _, key in ipairs({view, "target", "focus"}) do
        local group = groups[key]
        if group then
            local handle = handles[key] or GroupHandle(key)
            handle.text:SetText(A.CustomLayoutCaption(key))
            handle:SetScale(scale)
            local grid = key == "party" or key == "raid"
            handle:SetSize(group.right - group.left, grid and (group.bottom - group.top + headingHeight) or headingHeight)
            handle:SetHitRectInsets(0, 0, 0, handle:GetHeight() - headingHeight)
            handle:SetBackdropBorderColor(0.32, 0.70, 0.91, key == selected and 1 or 0.65)
            local entry = Position(key)
            local left, right, top, bottom = Limits(GroupBounds(key))
            local fallback = defaultSide[key] or defaults[key]
            local defaultX = recover and base.x - position.x + (fallback.x - entry.x) * scale
            local defaultY = recover and position.y - base.y + (fallback.y - entry.y) * scale
            Move(key, math.floor(Offset(left, right, defaultX) / scale + 0.5),
                math.floor(Offset(top, bottom, defaultY) / scale + 0.5))
        end
    end
    local bounds = PlaceGroups()
    for key, handle in pairs(handles) do handle:SetShown(groups[key] ~= nil) end
    for _, card in pairs(samples) do card:SetShown(card.inView) end
    UpdateFields()
    window.pieces:GenerateMenu()
    window.healthTextMode:GenerateMenu()
    window.hideGroup:SetChecked(draft.hiddenGroups[view][selected] == true)
    window.showPets:SetChecked(draft.showPets)
    window.showPortraits:SetChecked(draft[PortraitKey()])
    window.showLastNames:SetChecked(draft.showLastNames)
    window.showSpecIcons:SetChecked(draft[SpecIconKey()])
    window.showHots:SetChecked(draft.showHots)
    for key, check in pairs(window.visibility) do check:SetChecked(draft.visibility[key]) end
    window.showHandleLabel:SetChecked(draft.showHandleLabel)
    grip.label:SetShown(draft.showHandleLabel)
    window.sampleData:SetChecked(draft.sampleData)
    window.scaleSlider:SetValue(draft[ScaleKey()])
    window.scaleLabel:SetText(("Scale  %d%%"):format(draft[ScaleKey()]))
    for key, button in pairs(views) do button:Select(view == key) end
    rendering = false
    return bounds
end
local function ReadField(box)
    if not box.piece or not box:IsShown() then return end
    local piece, key = box.piece, box.field
    local entry = Position(piece)
    local value = tonumber(box:GetText())
    if not value then return end
    value = A.CustomLayoutValue(piece, key, value)
    if key == "x" then Move(piece, value - entry.x, 0)
    elseif key == "y" then Move(piece, 0, value - entry.y)
    elseif entry[key] ~= value then
        entry[key] = value
    end
end
local function AddField(key, label, x, y)
    local box = CreateFrame("EditBox", nil, window, "InputBoxTemplate")
    box:SetSize(121, 24)
    box:SetPoint("TOPLEFT", window, "TOPLEFT", x, y)
    box:SetAutoFocus(false)
    box:SetMaxLetters(5)
    box.label = Text(window, label)
    box.label:SetTextColor(0.8, 0.73, 0.6)
    box.label:SetPoint("BOTTOMLEFT", box, "TOPLEFT", -2, 4)
    box.field = key
    box:SetScript("OnEditFocusLost", function(self)
        if rendering or not draft or not window:IsShown() then return end
        ReadField(self)
        Render()
    end)
    box:SetScript("OnEnterPressed", box.ClearFocus)
    box:SetScript("OnEscapePressed", function(self)
        self:SetText(tostring(Position(self.piece)[self.field]))
        self:ClearFocus()
    end)
    fields[key] = box
end
local function CreateEditor()
    local Button = A.CreateSettingsButton
    window = CreateFrame("Frame", "AggeHealBotLayoutEditor", UIParent, "PortraitFrameTemplate")
    window:SetSize(306, 645)
    window:SetPoint("RIGHT", UIParent, "RIGHT", -30, 95)
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    A.StyleSettingsWindow(window, "AggeHealBot Layout")
    if window.CloseButton then window.CloseButton:SetScript("OnClick", function() window:Hide() end) end
    tinsert(UISpecialFrames, window:GetName())
    window:SetScript("OnHide", function(self)
        draft = nil
        self.pieces:CloseMenu()
        self.healthTextMode:CloseMenu()
        StopDrag()
        canvas:Hide()
        A.SetCustomLayoutEditing(false)
    end)
    window:RegisterEvent("PLAYER_REGEN_DISABLED")
    for _, event in ipairs({"UNIT_HEALTH", "UNIT_POWER_UPDATE", "UNIT_NAME_UPDATE", "UNIT_PORTRAIT_UPDATE",
        "UNIT_MAXHEALTH", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER", "UNIT_FLAGS", "UNIT_CONNECTION"}) do
        window:RegisterEvent(event)
    end
    for _, event in ipairs({"GROUP_ROSTER_UPDATE", "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED", "UNIT_TARGET", "UNIT_PET",
        "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED"}) do
        window:RegisterEvent(event)
    end
    window:SetScript("OnEvent", function(self, event, unit)
        if not self:IsShown() or not draft then return end
        if event == "PLAYER_REGEN_DISABLED" then self:Hide(); return end
        if event:sub(1, 5) == "UNIT_" and event ~= "UNIT_TARGET" and event ~= "UNIT_PET" then
            if issecretvalue and issecretvalue(unit) then return end
            for _, card in pairs(samples) do
                if card.inView and card.liveUnit == unit then PaintPreview(card) end
            end
        elseif not drag then
            Render()
        end
    end)

    Text(window, "Preview", "GameFontNormal"):SetPoint("TOPLEFT", window, "TOPLEFT", 20, -40)
    for index, key in ipairs({"party", "raid"}) do
        views[key] = Button(window, A.CustomLayoutLabel(key) .. " preview", 128, 20 + (index - 1) * 138, -59, function()
            if view == key then return end
            if selected == view then selected = key end
            view = key
            selected = Group(selected)
            Render(true)
        end)
    end
    Divider(window, -178)
    Text(window, "Layout", "GameFontNormal"):SetPoint("TOPLEFT", window, "TOPLEFT", 20, -192)
    canvas = CreateFrame("Frame", nil, UIParent)
    canvas:SetAllPoints(UIParent)
    canvas:SetFrameStrata("HIGH")
    canvas:EnableMouse(false)
    origin = CreateFrame("Frame", nil, canvas)
    origin:SetSize(1, 1)
    outline = CreateFrame("Frame", nil, canvas, "BackdropTemplate")
    outline:SetFrameLevel(canvas:GetFrameLevel())
    outline:SetBackdrop({edgeFile = solid, edgeSize = 1})
    outline:SetBackdropBorderColor(0.39, 0.73, 0.9, 0.8)
    outline:EnableMouse(false)
    window.outline = outline
    grip, gripSpace = A.CreateCustomLayoutGrip(outline, true)
    MakeDraggable(grip)
    local function PreviewCheck(label, x, y, change)
        local check = CreateFrame("CheckButton", nil, window, "UICheckButtonTemplate")
        check:SetSize(26, 26)
        check:SetPoint("TOPLEFT", window, "TOPLEFT", x, y)
        check:SetHitRectInsets(0, -100, 0, 0)
        Text(check, label):SetPoint("LEFT", check, "RIGHT", 3, 0)
        check:SetScript("OnClick", function(self) change(self:GetChecked() == true) end)
        return check
    end
    window.sampleData = PreviewCheck("Sample data", 20, -91, function(enabled)
        draft.sampleData = enabled
        Render(enabled)
    end)
    window.showPets = PreviewCheck("Show pets", 158, -91, function(enabled)
        draft.showPets = enabled
        Render()
    end)
    window.showPortraits = PreviewCheck("Show portraits", 20, -119, function(enabled)
        draft[PortraitKey()] = enabled
        Render()
    end)
    window.showLastNames = PreviewCheck("Show last names", 158, -119, function(enabled)
        draft.showLastNames = enabled
        Render()
    end)
    window.showSpecIcons = PreviewCheck("Show spec icons", 20, -147, function(enabled)
        draft[SpecIconKey()] = enabled
        Render()
    end)
    window.showHandleLabel = PreviewCheck("Show handle label", 158, -147, function(enabled)
        draft.showHandleLabel = enabled
        Render()
    end)
    window.pieces = CreateFrame("DropdownButton", nil, window, "WowStyle1DropdownTemplate")
    window.pieces:SetPoint("TOPRIGHT", window, "TOPRIGHT", -20, -213)
    window.pieces:SetSize(166, 24)
    local groupLabel = Text(window, "Edit group")
    groupLabel:SetPoint("LEFT", window, "TOPLEFT", 20, -225)
    groupLabel:SetTextColor(0.8, 0.73, 0.6)
    window.pieces:SetupMenu(function(_, root)
        -- Blizzard builds menus at setup, before the first edit session.
        if not draft then return end
        for _, key in ipairs({view, "target", "focus"}) do
            local label = titles[key] .. (draft.hiddenGroups[view][key] and " (hidden)" or "")
            root:CreateRadio(label, function(value) return draft ~= nil and selected == value end, function(value)
                if not draft then return end
                selected = value
                Render()
            end, key)
        end
    end)
    window.showHots = PreviewCheck("Show my HoTs", 158, -240, function(enabled)
        draft.showHots = enabled
        Render()
    end)
    window.hideGroup = PreviewCheck("Hide group", 20, -240, function(enabled)
        draft.hiddenGroups[view][selected] = enabled or nil
        Render()
    end)
    window.healthTextMode = CreateFrame("DropdownButton", nil, window, "WowStyle1DropdownTemplate")
    window.healthTextMode:SetPoint("TOPRIGHT", window, "TOPRIGHT", -20, -268)
    window.healthTextMode:SetSize(166, 24)
    local healthLabel = Text(window, "Health text")
    healthLabel:SetPoint("LEFT", window, "TOPLEFT", 20, -280)
    healthLabel:SetTextColor(0.8, 0.73, 0.6)
    window.healthTextMode:SetupMenu(function(_, root)
        if not draft then return end
        for _, choice in ipairs(A.customHealthTextChoices) do
            root:CreateRadio(choice[2], function(mode) return draft ~= nil and draft.healthFormat == mode end, function(mode)
                if not draft then return end
                draft.healthFormat = mode
                Render()
            end, choice[1])
        end
    end)
    local slider = CreateFrame("Slider", nil, window, "BackdropTemplate")
    slider:SetSize(266, 10)
    slider:SetPoint("TOPLEFT", window, "TOPLEFT", 20, -321)
    slider:SetOrientation("HORIZONTAL")
    slider:EnableMouse(true)
    slider:SetMinMaxValues(75, 140)
    slider:SetValueStep(5)
    slider:SetObeyStepOnDrag(true)
    slider:SetBackdrop({bgFile = solid, edgeFile = solid, edgeSize = 1})
    slider:SetBackdropColor(0.08, 0.065, 0.045, 1)
    slider:SetBackdropBorderColor(0.49, 0.37, 0.20, 0.92)
    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(9, 14)
    thumb:SetColorTexture(0.82, 0.63, 0.31, 1)
    slider:SetThumbTexture(thumb)
    window.scaleSlider = slider
    window.scaleLabel = Text(window, "")
    window.scaleLabel:SetTextColor(0.8, 0.73, 0.6)
    window.scaleLabel:SetPoint("BOTTOMLEFT", slider, "TOPLEFT", 0, 3)
    slider:SetScript("OnValueChanged", function(_, value)
        if rendering or not draft then return end
        local key = ScaleKey()
        local scale = A.CustomLayoutScale(value, view == "raid")
        if scale ~= draft[key] then draft[key] = scale; Render() end
    end)
    window.fields = fields
    for index, field in ipairs(fieldNames) do AddField(field[1], field[2], 24 + ((index - 1) % 2) * 139, -351 - math.floor((index - 1) / 2) * 38) end
    Divider(window, -466)
    local visibilityTitle = Text(window, "Live frame visibility")
    visibilityTitle:SetPoint("TOPLEFT", window, "TOPLEFT", 20, -476)
    visibilityTitle:SetTextColor(1, 0.82, 0)
    window.visibility = {}
    for index, option in ipairs(visibilityOptions) do
        local key, label = option[1], option[2]
        window.visibility[key] = PreviewCheck(label, 20 + ((index - 1) % 2) * 138,
            -498 - math.floor((index - 1) / 2) * 26, function(enabled)
                draft.visibility[key] = enabled
            end)
    end
    Divider(window, -584)
    window.apply = Button(window, "Save", 100, 20, -599, function()
        for _, box in pairs(fields) do ReadField(box) end
        Render()
        if A.SaveCustomLayout(draft, position) then window:Hide() end
    end)
    A.StyleSettingsAction(window.apply, "save")
    Button(window, "Cancel", 75, 128, -599, function() window:Hide() end)
    local reset = Button(window, "Reset", 75, 211, -599, function()
        draft = A.GetCustomLayout(true)
        selected = view
        SetOrigin()
        Render(true)
    end)
    A.StyleSettingsAction(reset, "reset")
    window:Hide()
end
function A.OpenCustomLayoutEditor()
    local anchor = A.CustomLayoutAnchor()
    if InCombatLockdown() or not A.IsCustomFrameMode() or not anchor then return false end
    if not window then CreateEditor() end
    draft = A.GetCustomLayout()
    view, selected = "party", "party"
    SetOrigin(anchor)
    Render(true)
    A.SetCustomLayoutEditing(true)
    canvas:Show()
    window:Show()
    return true
end
