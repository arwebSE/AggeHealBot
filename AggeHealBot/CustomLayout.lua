local _, A = ...
local pieces = {"player", "pet", "target", "targettarget", "focus", "focustarget", "party", "raid"}
local groupByPiece = {player = "party", pet = "party", targettarget = "target", focustarget = "focus"}
function A.CustomLayoutGroup(piece) return groupByPiece[piece] or piece end
local labels = {
    player = "Player", pet = "Pet", target = "Target", targettarget = "ToT",
    focus = "Focus", focustarget = "ToF", party = "Party", raid = "Raid",
}
local specs = {
    {unit = "player", nativeMenu = true}, {unit = "pet", small = true},
    {unit = "target", nativeMenu = true}, {unit = "targettarget", secondary = true, nativeMenu = true},
    {unit = "focus", nativeMenu = true}, {unit = "focustarget", secondary = true, nativeMenu = true},
}
local frameWidth, frameHeight, secondaryHeight = 118, 34, 26
A.customLayoutGroupGap = 6
A.customLayoutHeadingHeight = 15
local pairGap = A.customLayoutHeadingHeight + 1
A.customHealthTextChoices = {{"current", "Current"}, {"both", "Current / Maximum"}, {"percent", "Percentage"}, {"none", "None"}}
local function PetHeight(raid) return raid and 21 or 24 end
local defaultPanel = {point = "TOPLEFT", relativePoint = "TOPLEFT", x = 30, y = -30}
local defaults = {
    player = {x = 0, y = 20}, pet = {x = 0, y = 58}, target = {x = 134, y = 20},
    targettarget = {x = 134, y = 58}, focus = {x = 268, y = 20}, focustarget = {x = 268, y = 58},
    party = {x = 0, y = 110, columns = 1, columnGap = 8, rowGap = 5, petGap = 3},
    raid = {x = 0, y = 110, columns = 5, columnGap = 5, rowGap = 2, petGap = 1},
}
local anchors = {TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true, RIGHT = true,
    BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true}
local function number(value)
    if issecretvalue and issecretvalue(value) then return end
    if type(value) == "number" and value == value and value > -math.huge and value < math.huge then return value end
end
function A.CustomLayoutScale(value, raid)
    return math.max(75, math.min(140, math.floor((number(value) or (raid and 85 or 110)) + 0.5)))
end
function A.CustomLayoutValue(piece, field, value)
    local fallback = defaults[piece] and defaults[piece][field]
    if fallback == nil then return end
    local minimum, maximum = 0, 60
    if field == "x" or field == "y" then minimum, maximum = -5000, 5000 end
    if field == "columns" then minimum, maximum = 1, piece == "party" and 4 or 10 end
    return math.max(minimum, math.min(maximum, math.floor((number(value) or fallback) + 0.5)))
end
local function Stack(frame, companion, gap)
    companion.x, companion.y = frame.x, frame.y + frameHeight + (gap or 4)
end
local function GridMetrics(layout, group)
    local entry = layout[group]
    local count = group == "raid" and 40 or 5
    local xStep = frameWidth + entry.columnGap
    local yStep = frameHeight + entry.rowGap
    if layout.showPets then yStep = yStep + PetHeight(group == "raid") + entry.petGap end
    return count, xStep, yStep
end
function A.CustomLayoutSidePositions(layout, group)
    if not group then return end
    local entry = layout[group]
    local _, xStep = GridMetrics(layout, group)
    local x, y = entry.x + (entry.columns - 1) * xStep + frameWidth + A.customLayoutGroupGap, entry.y
    local target, focus = layout.sideOffsets[group].target, layout.sideOffsets[group].focus
    local hidden = layout.hiddenGroups[group]
    if hidden[group] then x = entry.x end
    local focusGap = frameHeight + secondaryHeight + pairGap + A.customLayoutHeadingHeight + A.customLayoutGroupGap
    if hidden.target then focusGap = 0 end
    local positions = {target = {x = x + target.x, y = y + target.y}, targettarget = {},
        focus = {x = x + focus.x, y = y + focusGap + focus.y},
        focustarget = {}}
    Stack(positions.target, positions.targettarget, pairGap)
    Stack(positions.focus, positions.focustarget, pairGap)
    return positions
end
local function Normalize(layout)
    local result = {}
    result.showPets = type(layout) == "table" and layout.showPets == true
    result.showLastNames = type(layout) == "table" and layout.showLastNames == true
    result.showHandleLabel = type(layout) ~= "table" or layout.showHandleLabel ~= false
    result.showHots = type(layout) ~= "table" or layout.showHots ~= false
    result.visibility = {}
    local visibility = type(layout) == "table" and layout.visibility
    for _, key in ipairs({"solo", "party", "raid", "instance", "combat"}) do
        result.visibility[key] = type(visibility) == "table" and visibility[key] == true
    end
    result.sampleData = type(layout) ~= "table" or layout.sampleData ~= false
    result.partyPortraits = type(layout) ~= "table" or layout.partyPortraits ~= false
    result.raidPortraits = type(layout) == "table" and layout.raidPortraits == true
    result.partySpecIcons = type(layout) ~= "table" or layout.partySpecIcons ~= false
    result.raidSpecIcons = type(layout) == "table" and layout.raidSpecIcons == true
    result.healthFormat = "current"
    if type(layout) == "table" then
        for _, choice in ipairs(A.customHealthTextChoices) do
            if layout.healthFormat == choice[1] then result.healthFormat = choice[1]; break end
        end
    end
    result.sideOffsets = {}
    result.hiddenGroups = {}
    for _, group in ipairs({"party", "raid"}) do
        local hidden = type(layout) == "table" and type(layout.hiddenGroups) == "table" and layout.hiddenGroups[group]
        result.hiddenGroups[group] = {}
        if type(hidden) == "table" then
            for _, key in ipairs({group, "target", "focus"}) do
                if hidden[key] == true then result.hiddenGroups[group][key] = true end
            end
        end
        local saved = type(layout) == "table" and type(layout.sideOffsets) == "table" and layout.sideOffsets[group]
        result.sideOffsets[group] = {}
        for _, piece in ipairs({"target", "focus"}) do
            local offset = type(saved) == "table" and type(saved[piece]) == "table" and saved[piece]
            local x, y = offset and offset.x or 0, offset and offset.y or 0
            result.sideOffsets[group][piece] = {x = A.CustomLayoutValue(piece, "x", number(x) or 0),
                y = A.CustomLayoutValue(piece, "y", number(y) or 0)}
        end
    end
    result.scale = A.CustomLayoutScale(type(layout) == "table" and layout.scale)
    result.raidScale = A.CustomLayoutScale(type(layout) == "table" and layout.raidScale, true)
    for _, piece in ipairs(pieces) do
        local saved = type(layout) == "table" and layout[piece]
        local entry = {}
        for field in pairs(defaults[piece]) do
            entry[field] = A.CustomLayoutValue(piece, field, type(saved) == "table" and saved[field] or nil)
        end
        result[piece] = entry
    end
    Stack(result.player, result.pet)
    Stack(result.focus, result.focustarget, pairGap)
    Stack(result.target, result.targettarget, pairGap)
    return result
end
function A.GetCustomLayout(defaultOnly)
    return Normalize(not defaultOnly and AggeHealBotDB.customLayout)
end
function A.GetCustomPanelPosition(defaultOnly)
    local saved = not defaultOnly and AggeHealBotDB.customFramePosition
    if type(saved) ~= "table" then return defaultPanel end
    local x, y = number(saved.x), number(saved.y)
    if x and y and anchors[saved.point] and anchors[saved.relativePoint] then return saved end
    return defaultPanel
end
function A.SaveCustomLayout(layout, position)
    if InCombatLockdown() then return false end
    AggeHealBotDB.customLayout = Normalize(layout)
    if position then AggeHealBotDB.customFramePosition = position end
    if A.RepositionCustomFrames then A.RepositionCustomFrames() end
    return true
end
function A.CustomLayoutLabel(key) return labels[key] end
local pairLabels = {target = "Target + " .. labels.targettarget, focus = "Focus + " .. labels.focustarget}
function A.CustomLayoutPairLabel(key) return pairLabels[key] end
function A.CustomLayoutCaption(unit)
    if unit == "targettarget" then return "Target of Target" end
    if unit == "focustarget" then return "Target of Focus" end
    return labels[unit]
end
function A.ExtendCustomBounds(bounds, left, top, right, bottom)
    if not bounds then return {left = left, top = top, right = right, bottom = bottom} end
    bounds.left, bounds.top = math.min(bounds.left, left), math.min(bounds.top, top)
    bounds.right, bounds.bottom = math.max(bounds.right, right), math.max(bounds.bottom, bottom)
    return bounds
end
function A.VisitCustomLayout(layout, view, visit, inRaid)
    local mode = (view == "raid" or inRaid) and "raid" or "party"
    local positions = A.CustomLayoutSidePositions(layout, mode)
    for _, spec in ipairs(specs) do
        local entry = positions and positions[spec.unit] or layout[spec.unit]
        local merged = spec.unit == "player" or spec.unit == "pet"
        if (not merged or view ~= "raid") and (not spec.small or not view or layout.showPets) then
            local x, y = entry.x, entry.y
            if merged then
                x, y = layout.party.x, layout.party.y
                if spec.small then y = y + frameHeight + layout.party.petGap end
            end
            local height = spec.small and PetHeight(view == "raid" or inRaid) or (spec.secondary and secondaryHeight or frameHeight)
            visit(spec.unit, spec.unit, x, y, frameWidth, height,
                spec.small, merged and "party" or nil, spec.nativeMenu, labels[spec.unit],
                layout.hiddenGroups[merged and "party" or mode][A.CustomLayoutGroup(spec.unit)] == true)
        end
    end
    for _, group in ipairs({"party", "raid"}) do
        if not view or view == group then
            local entry = layout[group]
            local count, xStep, yStep = GridMetrics(layout, group)
            local first = group == "party" and 1 or 0
            for slot = first, count - 1 do
                local index = slot - first + 1
                local x = entry.x + (slot % entry.columns) * xStep
                local y = entry.y + math.floor(slot / entry.columns) * yStep
                local hidden = layout.hiddenGroups[group][group] == true
                visit(group .. index, group, x, y, frameWidth, frameHeight, false, group, nil, labels[group] .. " " .. index, hidden)
                if not view or layout.showPets then
                    visit(group .. "pet" .. index, group, x, y + frameHeight + entry.petGap, frameWidth,
                        PetHeight(group == "raid"), true, group, nil, labels[group] .. " pet " .. index, hidden)
                end
            end
        end
    end
end
