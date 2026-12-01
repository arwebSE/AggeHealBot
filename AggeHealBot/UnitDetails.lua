local _, A = ...
local cache, pending, lastRequest = {}, nil, -math.huge
local presencePrefix = "AggeHealBot"
local presenceReady, presenceChannel, announced
local lastPresenceSent, pendingReply
local peers = {}
local function public(value) return not (issecretvalue and issecretvalue(value)) end
local function call(fn, ...)
    if not fn then return end
    local ok, value = pcall(fn, ...)
    if ok and public(value) then return value end
end
local function nonempty(value)
    if public(value) and type(value) == "string" and value ~= "" then return value end
end
local function positive(value)
    return public(value) and type(value) == "number" and value > 0
end
function A.GetPlayerTooltipDetails(unit)
    local race = nonempty(call(UnitRace, unit))
    local guild = nonempty(call(GetGuildInfo, unit))
    local faction, factionTag
    if UnitFactionGroup then
        local ok, tag, localized = pcall(UnitFactionGroup, unit)
        if ok then
            factionTag = nonempty(tag)
            faction = nonempty(localized) or factionTag
        end
    end
    local pvp = call(UnitIsPVP, unit) == true or call(UnitIsPVPFreeForAll, unit) == true
    return race, guild, faction, pvp, factionTag
end
local function playerAddress(name, realm)
    name = nonempty(name)
    if not name or not public(realm) then return end
    realm = nonempty(realm) or nonempty(call(GetNormalizedRealmName))
    if realm then return (name .. "-" .. realm:gsub("%s+", "")):lower() end
end
local function unitAddress(unit)
    local getName = UnitFullName or UnitName
    if not getName then return end
    local ok, name, realm = pcall(getName, unit)
    if ok then return playerAddress(name, realm) end
end
local function sendPresence(message)
    local result = call(C_ChatInfo.SendAddonMessage, presencePrefix, message, presenceChannel)
    if result == 0 or result == true then
        lastPresenceSent = GetTime()
        return true
    end
end
local function replyToGroup()
    if pendingReply then return end
    local delay = lastPresenceSent and 5 - (GetTime() - lastPresenceSent) or 0
    if delay <= 0 then sendPresence("here"); return end
    -- One reply covers any number of new group members joining together.
    local reply = {}
    pendingReply = reply
    C_Timer.After(delay, function()
        if pendingReply ~= reply then return end
        pendingReply = nil
        sendPresence("here")
    end)
end
function A.UpdatePlayerPresence()
    if not C_ChatInfo or not C_ChatInfo.SendAddonMessage then return end
    if not presenceReady then
        local result = call(C_ChatInfo.RegisterAddonMessagePrefix, presencePrefix)
        presenceReady = result == 0 or result == 1 or result == true
        if not presenceReady then return end
    end
    local channel
    if LE_PARTY_CATEGORY_INSTANCE and call(IsInGroup, LE_PARTY_CATEGORY_INSTANCE) == true then channel = "INSTANCE_CHAT"
    elseif call(IsInRaid) == true then channel = "RAID"
    elseif call(IsInGroup) == true then channel = "PARTY" end
    if channel ~= presenceChannel then
        presenceChannel, announced, peers = channel, nil, {}
        lastPresenceSent, pendingReply = nil, nil
    end
    if channel and not announced then announced = sendPresence("hello") end
end
function A.ReceivePlayerPresence(prefix, message, channel, sender)
    if not presenceChannel or not public(prefix) or not public(message) or not public(channel)
        or prefix ~= presencePrefix or channel ~= presenceChannel or (message ~= "hello" and message ~= "here") then return end
    sender = nonempty(sender)
    if not sender then return end
    local name, realm = sender:match("^([^-]+)%-(.+)$")
    local address = playerAddress(name or sender, realm)
    if not address or address == unitAddress("player") then return end
    if message == "hello" then replyToGroup() end
    if peers[address] then return end
    peers[address] = true
    return address
end
function A.IsAggeHealBotUser(unit, senderAddress)
    if not unit then return false end
    if unit == "player" or call(UnitIsUnit, unit, "player") == true then return not senderAddress end
    if not presenceChannel or (call(UnitInParty, unit) ~= true and not positive(call(UnitInRaid, unit))) then return false end
    local address = unitAddress(unit)
    return address and peers[address] == true and (not senderAddress or address == senderAddress)
end
local function validName(name, unit)
    if not public(name) or type(name) ~= "string" or name == "" then return end
    local className = call(UnitClass, unit)
    -- Forever can return the generic class as its specialization name.
    if name ~= className then return name end
end
local specColors = {
    WARRIOR = {{71, "dfae87"}, {72, "f19991"}, {73, "9fbee3"}},
    PALADIN = {{65, "ffdc91"}, {66, "93c9f4"}, {70, "fbb184"}},
    HUNTER = {{253, "dcab8b"}, {254, "e7bf87"}, {255, "adcf8e"}},
    ROGUE = {{259, "adcc8e"}, {260, "ecb888"}, {261, "bea5e8"}},
    PRIEST = {{256, "bdb4ef"}, {257, "ffdb8f"}, {258, "b89ae7"}},
    SHAMAN = {{262, "99cbff"}, {263, "f5b191"}, {264, "99d9c9"}},
    MAGE = {{62, "c7a8f9"}, {63, "ffa38a"}, {64, "91d6ff"}},
    WARLOCK = {{265, "be9be9"}, {266, "c6a4e8"}, {267, "ffad83"}},
    DRUID = {{102, "c9a6ff"}, {103, "8abfff"}, {105, "96dca7"}},
}
local function specColor(unit, index, id)
    if UnitClass then
        local ok, _, class = pcall(UnitClass, unit)
        local colors = ok and public(class) and type(class) == "string" and specColors[class]
        if colors then
            for _, entry in ipairs(colors) do if entry[1] == id then return entry[2] end end
            if colors[index] then return colors[index][2] end
        end
    end
    return "c3c5dc"
end
local function specIcon(icon)
    if positive(icon) then return icon end
    return nonempty(icon)
end
local function tableValue(value) return public(value) and type(value) == "table" end
local function traitSpec(unit, own)
    if not C_Traits then return end
    local configID
    if own then
        configID = call(C_ClassTalents and C_ClassTalents.GetActiveConfigID)
        if not configID and C_SpecializationInfo then
            local group = call(C_SpecializationInfo.GetActiveSpecGroup)
            if positive(group) then configID = call(C_SpecializationInfo.GetCombatConfigIDForSpecGroup, group) end
        end
    else
        configID = Constants and Constants.TraitConsts and Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID
    end
    if not public(configID) or type(configID) ~= "number" then return end
    local config = call(C_Traits.GetConfigInfo, configID)
    if not tableValue(config) or not tableValue(config.treeIDs) then return end
    local best, maximum, tied = nil, 0, false
    for _, treeID in ipairs(config.treeIDs) do
        local displays = positive(treeID) and call(C_Traits.GetGroupDisplayInfoByTreeID, treeID)
        if tableValue(displays) then
            local groupIDs, treeSpecs = {}, {}
            for index, display in ipairs(displays) do
                if tableValue(display) and positive(display.groupID) then
                    local name = validName(display.displayName, unit)
                    if name then
                        groupIDs[#groupIDs + 1] = display.groupID
                        treeSpecs[display.groupID] = {name = name, icon = display.icon, index = index}
                    end
                end
            end
            local groups = #groupIDs > 0 and call(C_Traits.GetGroupCurrencyInfo, configID, groupIDs)
            if tableValue(groups) then
                for _, group in ipairs(groups) do
                    if tableValue(group) and positive(group.traitNodeGroupID) then
                        local tree = treeSpecs[group.traitNodeGroupID]
                        local currency = tableValue(group.currencyInfos) and group.currencyInfos[1]
                        local spent = tableValue(currency) and currency.spent
                        if tree and positive(spent) then
                            if spent > maximum then best, maximum, tied = tree, spent, false
                            elseif spent == maximum then tied = true end
                        end
                    end
                end
            end
        end
    end
    if best and not tied then return best.name, specIcon(best.icon), specColor(unit, best.index) end
end
local function readSpec(unit, own, inspectReady)
    local api = C_SpecializationInfo
    local id, info
    if own then
        id = call((api and api.GetSpecialization) or GetSpecialization)
        info = (api and api.GetSpecializationInfo) or GetSpecializationInfo
    else
        id = call((api and api.GetInspectSpecialization) or GetInspectSpecialization, unit)
        info = GetSpecializationInfoForSpecID or GetSpecializationInfoByID
    end
    if positive(id) and info then
        local ok, returnedID, name, _, icon = pcall(info, id)
        if ok and positive(returnedID) then
            local result = validName(name, unit)
            if result then return result, specIcon(icon), specColor(unit, own and id or nil, returnedID) end
        end
    end
    -- Classic/Forever builds can expose talent trees instead of a selected
    -- specialization. Only use inspected trees after the matching response.
    if not own and not inspectReady then return end
    local traits, icon, color = traitSpec(unit, own)
    if traits then return traits, icon, color end
    local treeInfo = GetTalentTabInfo or (api and api.GetSpecializationInfo) or GetSpecializationInfo
    if not treeInfo then return end
    local count = call(GetNumTalentTabs, not own) or 3
    if not positive(count) or count > 8 then return end
    local best, maximum, tied = nil, 0, false
    for index = 1, count do
        local ok, first, second, third, fourth, fifth, sixth, seventh
        if GetTalentTabInfo then
            ok, first, second, third, fourth, fifth, sixth, seventh = pcall(treeInfo, index, not own, false)
        else
            ok, first, second, third, fourth, fifth, sixth, seventh = pcall(treeInfo, index, not own, false, unit)
        end
        if ok then
            local name, points, icon
            if GetTalentTabInfo then
                if public(first) and type(first) == "string" then name, points, icon = first, third, second
                else name, points, icon = second, fifth, fourth end
            else name, points, icon = second, seventh, fourth end
            name = validName(name, unit)
            if name and positive(points) then
                if points > maximum then
                    best, maximum, tied = {name = name, icon = icon, index = index}, points, false
                elseif points == maximum then tied = true end
            end
        end
    end
    if best and not tied then return best.name, specIcon(best.icon), specColor(unit, best.index) end
end
local function key(unit)
    local guid = call(UnitGUID, unit)
    if type(guid) == "string" then return guid end
end
local function specClock() return GetServerTime and GetServerTime() or GetTime() end
local function savedSpecs()
    if type(AggeHealBotDB.specCache) ~= "table" then AggeHealBotDB.specCache = {} end
    return AggeHealBotDB.specCache
end
local function cachedSpec(guid)
    local saved = cache[guid] or savedSpecs()[guid]
    if type(saved) ~= "table" or not public(saved.name) or type(saved.name) ~= "string" then return end
    if public(saved.expires) and type(saved.expires) == "number" and saved.expires > specClock() then
        cache[guid] = saved
        return saved.name, specIcon(saved.icon), nonempty(saved.color)
    end
    cache[guid], savedSpecs()[guid] = nil, nil
end
local function remember(guid, name, icon, color)
    if name then
        local saved = {name = name, icon = icon, color = color, expires = specClock() + 3600}
        cache[guid], savedSpecs()[guid] = saved, saved
    else
        cache[guid], savedSpecs()[guid] = {time = GetTime()}, nil
    end
end
function A.GetUnitSpec(unit, knownOnly)
    if not unit then return end
    local guid = key(unit)
    if not guid then return end
    -- Combat only reads a confirmed GUID-keyed cache. No talent/inspection API
    -- is needed, and a different unit reusing this frame cannot inherit a spec.
    if InCombatLockdown() then return cachedSpec(guid) end
    if call(UnitIsPlayer, unit) ~= true then return end
    local own = call(UnitIsUnit, unit, "player")
    if own == nil then return end
    if own then
        local name, icon, color = readSpec(unit, true)
        remember(guid, name, icon, color)
        return name, icon, color
    end
    local confirmed, cachedIcon, cachedColor = cachedSpec(guid)
    if knownOnly or cachedColor then return confirmed, cachedIcon, cachedColor end
    local now, saved = GetTime(), cache[guid]
    if saved and saved.time and now - saved.time < 10 then return confirmed end
    local name, icon, color = readSpec(unit, false)
    if name then
        remember(guid, name, icon, color)
        if A.RefreshCustomSpecIcons then A.RefreshCustomSpecIcons(guid) end
        return name, icon, color
    end
    -- Hover refreshes are frequent. Keep one request in flight and respect
    -- manual inspection; never request inspection from combat or aura scans.
    if not NotifyInspect or not CanInspect or now - lastRequest < 2
        or (pending and now - pending.time < 5)
        or (InspectFrame and call(InspectFrame.IsShown, InspectFrame))
        or call(CanInspect, unit, false) ~= true then return confirmed end
    pending = {unit = unit, guid = guid, time = now}
    lastRequest = now
    if not pcall(NotifyInspect, unit) then
        if confirmed then cache[guid].time = now else cache[guid] = {time = now} end
        pending = nil
    end
    return confirmed
end
function A.UnitSpecReady(guid)
    if not public(guid) or type(guid) ~= "string" or not pending or guid ~= pending.guid then return end
    local request = pending
    pending = nil
    if InCombatLockdown() or key(request.unit) ~= guid then return end
    remember(guid, readSpec(request.unit, false, true))
    if A.RefreshCustomSpecIcons then A.RefreshCustomSpecIcons(guid) end
end
