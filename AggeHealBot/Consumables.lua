local _, A = ...
local families = {
    bandage = {1251, 2581, 3530, 3531, 6450, 6451, 8544, 8545, 14529, 14530},
    cables = {7148, 18587},
    spirit = {1181, 1712, 4424, 10306},
    stamina = {1180, 1711, 4422, 10307},
    intellect = {955, 2290, 4419, 10308},
    agility = {3012, 1477, 4425, 10309},
    strength = {954, 2289, 4426, 10310},
    protection = {3013, 1478, 4421, 10305},
    arcane = {9155, 13454},
}
local kindByID = {}
local scrollKind = {scroll = true, spirit = true, stamina = true, intellect = true, agility = true, strength = true, protection = true}
for kind, ids in pairs(families) do
    for _, id in ipairs(ids) do kindByID[id] = kind end
end
-- Numeric item class IDs are stable across client languages.
local consumableKinds = {[2] = "elixir", [3] = "elixir", [4] = "scroll", [5] = "food", [7] = "bandage"}
local bagItems, wellFedFoods, pendingItems = {}, {}, {}
local bagsDirty = true
local function Public(value, expected)
    return not (issecretvalue and issecretvalue(value)) and type(value) == expected
end
local function ItemKind(id)
    if kindByID[id] then return kindByID[id] end
    local getItemInfo = C_Item and C_Item.GetItemInfoInstant
    if not getItemInfo then return end
    local _, _, _, _, _, classID, subclassID = getItemInfo(id)
    if Public(classID, "number") and classID == 0 and Public(subclassID, "number") then
        return consumableKinds[subclassID], true
    end
    return nil, Public(classID, "number")
end
local function FoodGrantsWellFed(bag, slot, wellFedName)
    local tooltip = C_TooltipInfo.GetBagItem(bag, slot)
    if not Public(tooltip, "table") or not Public(tooltip.lines, "table") or #tooltip.lines < 2 then return end
    local lines = {}
    for index = 2, #tooltip.lines do
        local line = tooltip.lines[index]
        if not Public(line, "table") then return end
        if Public(line.leftText, "string") then lines[#lines + 1] = line.leftText end
    end
    if #lines == 0 then return end
    local text = table.concat(lines, " "):gsub("|cn.-:", ""):gsub("|c%x%x%x%x%x%x%x%x", "")
        :gsub("|r", ""):gsub("|n", " "):gsub("%s+", " "):lower()
    return (wellFedName and text:find(wellFedName, 1, true) or text:find("well fed", 1, true)) ~= nil
        or text:match("if you spend at least .- eating .- gain ") ~= nil
end
local function WaitForItem(id)
    if pendingItems[id] then return end
    pendingItems[id] = true
    if C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
end
local function ScanBags()
    if not bagsDirty or InCombatLockdown() or not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemID) then return end
    bagsDirty = false
    local seen = {}
    bagItems, wellFedFoods = {}, {}
    local wellFedName = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(19705)
    wellFedName = Public(wellFedName, "string") and wellFedName:lower() or nil
    for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4 do
        local size = C_Container.GetContainerNumSlots(bag)
        for slot = 1, Public(size, "number") and size or 0 do
            local id = C_Container.GetContainerItemID(bag, slot)
            if Public(id, "number") and not seen[id] then
                seen[id] = true
                local kind, identified = ItemKind(id)
                bagItems[id] = kind
                if kind == "food" and C_TooltipInfo and C_TooltipInfo.GetBagItem then
                    local wellFed = FoodGrantsWellFed(bag, slot, wellFedName)
                    if wellFed then
                        wellFedFoods[#wellFedFoods + 1] = id
                    elseif wellFed == nil then
                        local cached = C_Item and C_Item.IsItemDataCachedByID and C_Item.IsItemDataCachedByID(id)
                        if Public(cached, "boolean") and not cached then WaitForItem(id) end
                    end
                elseif not kind and not identified then
                    WaitForItem(id)
                end
            end
        end
    end
end
local bagEvents = CreateFrame("Frame")
for _, event in ipairs({"BAG_UPDATE_DELAYED", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT"}) do
    bagEvents:RegisterEvent(event)
end
bagEvents:SetScript("OnEvent", function(_, event, id, success)
    if event == "BAG_UPDATE_DELAYED" then
        bagsDirty = true
        return
    end
    if not Public(id, "number") or not pendingItems[id] then return end
    pendingItems[id] = nil
    if not Public(success, "boolean") or not success then return end
    bagsDirty = true
    if A.RefreshHoverBindings then A.RefreshHoverBindings() end
end)
local function ItemCount(id)
    local count = C_Item and C_Item.GetItemCount and C_Item.GetItemCount(id, false, false) or 0
    return Public(count, "number") and count or 0
end
local function Equipped(id)
    local equipped = C_Item and C_Item.IsEquippedItem or IsEquippedItem
    local value = equipped and equipped(id)
    return Public(value, "boolean") and value
end
function A.ReadyJumperCables(unit)
    if not C_Item or not C_Item.GetItemCooldown or not C_Item.IsUsableItem then return end
    for index = #families.cables, 1, -1 do
        local id = families.cables[index]
        if Equipped(id) then
            local usable = C_Item.IsUsableItem(id)
            local start, duration = C_Item.GetItemCooldown(id)
            local inRange = C_Item.IsItemInRange and C_Item.IsItemInRange(id, unit)
            if Public(usable, "boolean") and usable
                and Public(start, "number") and Public(duration, "number") and start + duration <= GetTime()
                and not (Public(inRange, "boolean") and not inRange) then
                return id
            end
        end
    end
end
function A.ConsumableInfo(id)
    if not Public(id, "number") or not C_Item then return end
    local kind = ItemKind(id)
    if not kind then return end
    local name = C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
    if not name and C_Item.GetItemInfo then name = C_Item.GetItemInfo(id) end
    local icon = C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)
    return Public(name, "string") and name or ("Item #" .. id), icon, kind
end
function A.GetConsumableChoices(foodOnly)
    ScanBags()
    local choices = {}
    local function Add(id)
        local label, icon = A.ConsumableInfo(id)
        choices[#choices + 1] = {label = label, icon = icon, action = "item", category = "items", itemID = id}
    end
    if foodOnly then
        for _, id in ipairs(wellFedFoods) do if ItemCount(id) > 0 then Add(id) end end
    else
        for id, kind in pairs(kindByID) do
            if ItemCount(id) > 0 or kind == "cables" and Equipped(id) then Add(id) end
        end
        for id in pairs(bagItems) do if not kindByID[id] and ItemCount(id) > 0 then Add(id) end end
    end
    table.sort(choices, function(a, b) return a.label < b.label end)
    return choices
end
local foodAuras = {19705, 19706, 19708, 19709, 19710, 19711, 18191, 18192, 18193, 18194, 18222, 22730, 24799, 25661}
local function HasAura(auras, names, ids)
    for _, id in ipairs(ids) do
        local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
        if Public(name, "string") and names[name] then return true end
        for _, aura in ipairs(auras) do
            if aura.spellId == id then return true end
        end
    end
    return false
end
function A.GetWatchedFood()
    if not AggeHealBotDB.watchWellFed then return end
    ScanBags()
    local preferred = AggeHealBotDB.watchedFood
    local fallback
    for _, id in ipairs(wellFedFoods) do
        if ItemCount(id) > 0 then
            if id == preferred then return id end
            fallback = fallback or id
        end
    end
    return fallback
end
function A.SetPreferredFood(id)
    if id and (not Public(id, "number") or ItemKind(id) ~= "food") then return end
    AggeHealBotDB.watchedFood = id or nil
    A.RefreshHoverBindings()
end
function A.MissingWatchedFood(names, auras)
    if not AggeHealBotDB.watchWellFed then return end
    if HasAura(auras, names, foodAuras) or HasAura(auras, names, {433}) then return end
    local id = A.GetWatchedFood()
    if not id then return end
    -- Some foods expose a named eating aura with the item's own use spell.
    local _, spellID
    if C_Item and C_Item.GetItemSpell then _, spellID = C_Item.GetItemSpell(id) end
    if Public(spellID, "number") and HasAura(auras, names, {spellID}) then return end
    return id
end
local suggestionFamilies = {
    {items = families.spirit, auras = {8112, 8113, 8114, 12177, 14752, 14818, 14819, 27841, 27681}},
    {items = families.arcane, auras = {11390, 17539}},
    {items = families.stamina, auras = {1243, 1244, 1245, 2791, 10937, 10938, 21562, 21564}},
    {items = families.intellect, auras = {1459, 1460, 1461, 10156, 10157, 23028}},
    {items = families.agility}, {items = families.strength}, {items = families.protection},
}
local function HasItemBuff(family, names, auras)
    if family.auras and HasAura(auras, names, family.auras) then return true end
    local getItemSpell = C_Item and C_Item.GetItemSpell
    if not getItemSpell then return false end
    for _, id in ipairs(family.items) do
        local name, spellID = getItemSpell(id)
        if (Public(name, "string") and names[name])
            or (Public(spellID, "number") and HasAura(auras, names, {spellID})) then return true end
    end
    return false
end
function A.SuggestConsumables(names, auras)
    local list = {}
    for _, family in ipairs(suggestionFamilies) do
        for index = #family.items, 1, -1 do
            local id = family.items[index]
            if ItemCount(id) > 0 then
                local usable = C_Item and C_Item.IsUsableItem
                local canUse = not usable or usable(id)
                if Public(canUse, "boolean") and canUse then
                    if not HasItemBuff(family, names, auras) then list[#list + 1] = id end
                    break
                end
            end
        end
    end
    return list
end
function A.ConsumableMacro(id, target)
    if not Public(id, "number") then return end
    local kind = ItemKind(id)
    if not kind then return end
    if kind == "bandage" or scrollKind[kind] then
        return ("/use [@%s,help,nodead] item:%d\n/stopspelltarget"):format(target, id)
    end
    if kind == "cables" then
        if not Equipped(id) then return end
        return ("/use [nocombat,@%s,help,dead] item:%d\n/stopspelltarget"):format(target, id)
    end
    return ("/use [nocombat,@player,nodead] item:%d"):format(id)
end
