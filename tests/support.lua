-- Only model the WoW boundary our scenarios drive. Macro and texture output
-- are checked at the boundary, without simulating the game engine.
local M, state = {}, nil
local unpack = table.unpack or unpack
local Widget = {}
Widget.__index = Widget
local function noop() end
for method in ([=[
SetAllPoints SetAtlas SetBackdrop SetBackdropBorderColor SetBackdropColor SetBlendMode
SetClampedToScreen SetClipsChildren SetColorTexture SetDesaturated SetDrawLayer SetFontObject
SetFrameStrata SetGradient SetJustifyH SetJustifyV SetMaxLetters SetMultiLine
SetMovable SetNormalFontObject SetHighlightFontObject SetDisabledFontObject SetNormalTexture
SetNumeric SetSelectionText SetDefaultText SetTexCoord SetTextInsets SetToplevel
SetVertexColor SetWordWrap SetAutoFocus SetPropagateKeyboardInput SetPropagateMouseClicks
SetStartPoint SetEndPoint SetThickness AddMaskTexture EnableKeyboard EnableMouseWheel
SetOrientation SetValueStep SetObeyStepOnDrag SetThumbTexture
RegisterForDrag StartMoving StopMovingOrSizing Raise HandleRotation SetTabHeight CloseMenu
HighlightText SetFocus SetLooping SetFromAlpha SetToAlpha SetDuration SetSmoothing
SetHighlightTexture SetFixedFrameStrata SetFixedFrameLevel LockHighlight UnlockHighlight SetOrder SetStartDelay SetToFinalAlpha
]=]):gmatch("%S+") do Widget[method] = noop end
local function object(parent)
    return setmetatable({parent = parent, shown = true, scripts = {}, attrs = {}, events = {}, regions = {}}, Widget)
end
function Widget:Fire(script, ...) if self.scripts[script] then return self.scripts[script](self, ...) end end
function Widget:SetScript(script, action) self.scripts[script] = action end
function Widget:GetScript(script) return self.scripts[script] end
function Widget:HookScript(script, action)
    local old = self.scripts[script]
    self.scripts[script] = function(self, ...) if old then old(self, ...) end; action(self, ...) end
end
function Widget:RegisterEvent(event) self.events[event] = true end
Widget.RegisterUnitEvent = Widget.RegisterEvent
function Widget:UnregisterEvent(event) self.events[event] = nil end
function Widget:IsShown() return self.shown end
function Widget:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function Widget:SetShown(value)
    value = not not value
    if self.shown == value then return end
    self.shown = value
    self:Fire(value and "OnShow" or "OnHide")
end
function Widget:Show() self:SetShown(true) end
function Widget:Hide() self:SetShown(false) end
function Widget:GetName() return self.name end
function Widget:GetParent() return self.parent end
function Widget:SetParent(parent) self.parent = parent end
function Widget:GetFrameLevel() return self.level or 1 end
function Widget:SetFrameLevel(level) self.level = level end
function Widget:SetSize(w, h) self.width, self.height = w, h end
function Widget:SetWidth(w) self.width = w end
function Widget:SetAlpha(alpha) self.alpha = alpha end
function Widget:SetHeight(h) self.height = h end
function Widget:GetWidth() return self.width or 800 end
function Widget:GetHeight() return self.height or 600 end
function Widget:GetLeft() return self.point and self.point[4] or 0 end
function Widget:GetTop() return UIParent:GetHeight() + (self.point and self.point[5] or 0) end
function Widget:SetClampRectInsets(...) self.clampInsets = {...} end
function Widget:SetHitRectInsets(...) self.hitInsets = {...} end
function Widget:EnableMouse(value) self.mouseEnabled = value end
function Widget:SetScale(scale) self.scale = scale end
function Widget:GetEffectiveScale() return self.scale or 1 end
function Widget:GetCenter() return 100, 100 end
function Widget:GetVertexColor() return 1, 1, 1 end
function Widget:SetPoint(...) self.point = {...} end
function Widget:GetPoint() return unpack(self.point or {}) end
function Widget:ClearAllPoints() self.point = nil end
function Widget:SetChecked(value) self.checked = value end
function Widget:SetCursorPosition(value) self.cursorPosition = value end
function Widget:GetChecked() return self.checked end
function Widget:SetEnabled(value) self.enabled = value end
function Widget:IsMouseOver() return self.mouseOver == true end
function Widget:SetText(value) self.text = value; self:Fire("OnTextChanged") end
function Widget:SetFormattedText(format, ...)
    local values = {...}
    for index, value in ipairs(values) do
        if issecretvalue(value) then values[index] = 100 end
    end
    self:SetText(format:format(unpack(values)))
end
function Widget:SetTextColor(...) self.textColor = {...} end
function Widget:GetText() return self.text or "" end
function Widget:GetStringWidth() return #self:GetText() * 5 end
function Widget:GetStringHeight() return 10 end
function Widget:ClearFocus() self:Fire("OnEditFocusLost") end
function Widget:SetTexture(texture) self.texture = texture end
function Widget:GetAtlas() return self.atlas end
function Widget:SetAtlas(atlas) self.atlas = atlas end
Widget.SetStatusBarTexture = Widget.SetTexture
function Widget:SetStatusBarColor(...) self.barColor = {...} end
function Widget:SetMinMaxValues(min, max) self.minimum, self.maximum = min, max end
function Widget:SetValue(value) self.value = value end
function Widget:CreateTexture()
    local region = object(self)
    self.regions[#self.regions + 1] = region
    return region
end
Widget.CreateLine, Widget.CreateFontString, Widget.CreateMaskTexture = Widget.CreateTexture, Widget.CreateTexture, Widget.CreateTexture
function Widget:CreateAnimationGroup()
    local animation = object(self)
    self.animation = animation
    function animation:CreateAnimation() return object(self) end
    function animation:IsPlaying() return self.playing end
    function animation:Play() self.playing = true end
    function animation:Stop() self.playing = false end
    return animation
end
function Widget:GetAttribute(key) return self.attrs[key] end
function Widget:SetAttribute(key, value)
    assert(not state.combat, "insecure attribute write in combat")
    self.attrs[key] = value
    self:Fire("OnAttributeChanged", key, value)
end
function Widget:RegisterForClicks(...) assert(not state.combat); self.clicks = {...} end
function Widget:SetBindingClick(_, key, button) self.keys = self.keys or {}; self.keys[key] = button end
function Widget:ClearBindings() self.keys = {} end

local function CreateMenu(entries)
    local menu = {}
    function menu:CreateRadio(label, selected, choose, data)
        local item = {label = label, selected = function() return selected(data) end, choose = function() choose(data) end, SetTooltip = noop}
        entries[label] = item
        return item
    end
    function menu:CreateButton(label, choose)
        local children = {choose = choose}
        entries[label] = children
        return CreateMenu(children)
    end
    menu.CreateCheckbox = menu.CreateRadio
    menu.CreateTitle, menu.CreateDivider, menu.SetScrollMode, menu.SetTooltip = noop, noop, noop, noop
    return menu
end
function Widget:SetupMenu(generator)
    self.generator = generator
    if self.parent and self.parent.name == "AggeHealBotLayoutEditor" then
        self:GenerateMenu()
        for _, item in pairs(self.menu) do if item.selected then item.selected() end end
    end
end
function Widget:GenerateMenu() self.menu = {}; self.generator(self, CreateMenu(self.menu)) end
function Widget:SetOwner(owner) self.owner, self.lines = owner, {} end
function Widget:IsOwned(owner) return self.owner == owner end
function Widget:ClearLines() self.lines = {} end
function Widget:SetUnit(unit) self.unit = unit; self.lines = {unit} end
function Widget:AddLine(line) self.lines[#self.lines + 1] = line end
function Widget:AddDoubleLine(left, right) self:AddLine(left .. " " .. right) end
function CreateFrame(kind, name, parent, template)
    local f = object(parent)
    f.name, f.template, f.kind = name, template, kind
    state.frames[#state.frames + 1] = f
    if name then _G[name] = f; state.names[name] = true end
    if kind == "GameTooltip" then
        f.lines = {}
        for _, suffix in ipairs({"TextLeft1", "TextRight1", "TextLeft2", "TextRight2"}) do
            if name then _G[name .. suffix] = object(f); state.names[name .. suffix] = true end
        end
    elseif template == "PortraitFrameTemplate" then
        f.TitleText, f.CloseButton, f.Bg, f.PortraitContainer = object(f), object(f), object(f), object(f)
    elseif template == "TabSystemButtonArtTemplate" then
        f.Text = object(f)
        for _, side in ipairs({"Left", "Middle", "Right"}) do
            f[side], f[side .. "Active"], f[side .. "Highlight"] = object(f), object(f), object(f)
        end
    elseif kind == "DropdownButton" then f.Text = object(f) end
    return f
end

function UnitExists(unit) return state.units[unit] ~= nil end
function UnitName(unit)
    if UnitExists(unit) then return state.units[unit].name or unit, state.units[unit].surname end
end
function UnitGUID(unit) return UnitExists(unit) and (state.units[unit].guid or unit) or nil end
function UnitFullName(unit) return UnitName(unit), "TestRealm" end
function GetNormalizedRealmName() return "TestRealm" end
function UnitIsUnit(a, b) return UnitGUID(a) ~= nil and UnitGUID(a) == UnitGUID(b) end
function UnitIsPlayer(unit) return UnitExists(unit) and state.units[unit].player ~= false end
function UnitCanAssist(_, unit) return UnitExists(unit) and not state.units[unit].enemy end
function UnitIsConnected(unit) return UnitExists(unit) and not state.units[unit].offline end
function UnitIsDeadOrGhost(unit) return UnitExists(unit) and state.units[unit].dead == true end
function UnitHealth(unit) return UnitExists(unit) and (state.units[unit].hp or 100) or 0 end
function UnitHealthMax() return 100 end
function UnitPower() return 50 end
function UnitPowerMax() return 100 end
function UnitClass(unit) if UnitExists(unit) then return state.className, state.class end end
function UnitLevel() return 60 end
function UnitRace() return "Tauren" end
function UnitFactionGroup() return "Horde", "Horde" end
function GetGuildInfo() return "Test Guild" end
function IsInRaid() return state.raid == true end
function IsInInstance() return state.instance == true end
function IsInGroup(category) return not category and (state.units.party1 ~= nil or state.raid) end
function UnitInParty(unit) return unit == "party1" end
function UnitGroupRolesAssigned(unit) return UnitExists(unit) and state.units[unit].role or "NONE" end
function IsMounted() return state.mounted == true end
function IsShiftKeyDown() return state.shift == true end
function IsModifierKeyDown() return IsShiftKeyDown() end
function IsAltKeyDown() return false end
function IsControlKeyDown() return state.ctrl == true end
function IsMouseButtonDown() return state.leftMouseDown ~= false end
function InCombatLockdown() return state.combat end
function GetTime() return state.time end
local restricted = setmetatable({}, {__add = function() error("arithmetic on a restricted value") end})
M.restricted = restricted
function issecretvalue(value) return value == restricted end
function wipe(t) for key in pairs(t) do t[key] = nil end end
tinsert = table.insert
strmatch = string.match
securecallfunction = function(fn, ...) return fn(...) end
math.atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
function IsPlayerSpell(id) return state.learned[id] == true end
function GetCursorPosition() return state.cursorX, state.cursorY end
function ReloadUI() state.reloaded = true end
function GetCVar() return "1" end
function SetPortraitTexture(region, unit) region.portrait = unit end

C_Spell = {
    GetSpellInfo = function(id) local name = state.spells[id]; if name then return {name = name, iconID = id + 100000} end end,
    GetSpellSubtext = function(id) return state.ranks[id] end,
    IsSpellInRange = function(_, unit) return state.range[unit] ~= false end,
    IsSpellUsable = function() return not state.mounted and not state.lowPower, state.lowPower end,
    GetSpellCooldown = function(spell) return state.cooldowns[spell] end,
    IsAutoRepeatSpell = function() return state.wanding == true end,
}
Enum = {SpellBookSpellBank = {Player = 0}, SpellBookItemType = {FutureSpell = 1}}
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function() return {itemIndexOffset = 0, numSpellBookItems = #state.book} end,
    GetSpellBookItemInfo = function(slot) return {spellID = state.book[slot], itemType = state.future[state.book[slot]] and 1 or 0} end,
    IsSpellKnown = IsPlayerSpell,
}
C_UnitAuras = {GetAuraDataByIndex = function(unit, index, filter)
    assert(not state.denyAuras, "restricted aura API should not be called")
    local source = filter and filter:find("HARMFUL", 1, true) and state.debuffs or state.buffs
    return (source[unit] or {})[index]
end}
C_Secrets = {ShouldAurasBeSecret = function() return state.denyAuras == true end}
C_Timer = {
    After = function(delay, callback) state.timers[#state.timers + 1] = {state.time + delay, callback} end,
    NewTicker = function(_, callback) state.ticker = callback end,
}
C_Texture = {GetAtlasInfo = function() return {width = 96, height = 144, leftTexCoord = 0, rightTexCoord = 1, topTexCoord = 0, bottomTexCoord = 1} end}
C_ChatInfo = {RegisterAddonMessagePrefix = function() return 0 end, SendAddonMessage = function(_, message)
    state.messages[#state.messages + 1] = message; return 0
end}
function hooksecurefunc(name, callback) state.hooks[name] = callback end
function CompactUnitFrame_SetUnit() end
function CompactUnitFrame_SetUpFrame() end
function SecureUnitButton_OnLoad() end
function StaticPopup_Show(name) state.popup = name end
function ClearOverrideBindings(owner) owner:ClearBindings() end
function SetOverrideBindingClick(owner, ...) owner:SetBindingClick(...) end
function SecureHandlerWrapScript(frame, script, owner, before, after)
    frame.wrappers = frame.wrappers or {}
    frame.wrappers[script] = {owner = owner, before = before, after = after}
end
function SecureHandlerExecute() end

local function ApplyDriver(frame, key, expression)
    local first, second = expression:match("^%[combat%] (.-); (.*)$")
    local token = expression:match("@(%w+)")
    local value = expression
    if key == "visibility" then
        if frame:GetName() == "AggeHealBotCustomFrames" then
            for clause in expression:gmatch("[^;]+") do
                clause = clause:match("^%s*(.-)%s*$")
                local condition, action = clause:match("^%[(.-)%] (.+)$")
                if not condition or (condition == "combat" and state.combat)
                    or (condition == "nocombat" and not state.combat)
                    or (condition == "nogroup" and not IsInGroup())
                    or (condition == "group:party" and IsInGroup() and not IsInRaid())
                    or (condition == "group:raid" and IsInRaid()) then
                    frame:SetShown((action or clause) == "show")
                    return
                end
            end
        end
        if first then expression = state.combat and first or second end
        value = expression == "show" or (token and UnitExists(token) and (not expression:find(",help", 1, true) or UnitCanAssist("player", token))
            and (not state.raid or not expression:find("[group:raid] hide", 1, true)))
        frame:SetShown(value)
        return
    end
    if first then value = state.combat and first or second
    elseif token then value = state.combat and UnitIsDeadOrGhost(token) and "combat" or "none" end
    frame.attrs[key] = value ~= "nil" and value or nil
    frame:Fire("OnAttributeChanged", key, frame.attrs[key])
end
function RegisterAttributeDriver(frame, key, expression)
    assert(not state.combat and not expression:find("\n", 1, true), "insecure or malformed driver")
    state.drivers[frame] = state.drivers[frame] or {}
    state.drivers[frame][key] = expression
    ApplyDriver(frame, key, expression)
end
RegisterStateDriver = RegisterAttributeDriver
function UnregisterAttributeDriver(frame, key)
    assert(not state.combat)
    if state.drivers[frame] then state.drivers[frame][key] = nil end
end
UnregisterStateDriver = UnregisterAttributeDriver
local State = {}
function State:Flush()
    local index = 1
    while index <= #self.timers do
        local item = self.timers[index]
        if item[1] <= self.time then table.remove(self.timers, index); item[2]() else index = index + 1 end
    end
end
function State:Event(event, ...)
    for _, frame in ipairs(self.frames) do if frame.events[event] then frame:Fire("OnEvent", event, ...) end end
    self:Flush()
end
function State:Sync()
    for frame, drivers in pairs(self.drivers) do
        for key, expression in pairs(drivers) do ApplyDriver(frame, key, expression) end
    end
end
function State:Combat(enabled)
    self.combat = enabled
    self:Sync()
    self:Event(enabled and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED")
end
function State:Button(parent, text)
    for _, frame in ipairs(self.frames) do
        if frame.parent == parent and (frame:GetText() == text or (frame.label and frame.label:GetText() == text)) then return frame end
    end
end
function State:Frame(name, unit)
    local frame = CreateFrame("Button", name, UIParent)
    frame:SetAttribute("unit", unit)
    return frame
end
function State:Learn(id, name, rank, future)
    self.book[#self.book + 1] = id
    self.spells[id], self.ranks[id], self.future[id], self.learned[id] = name, rank, future, not future
end

function M.start(options)
    options = options or {}
    if state then for name in pairs(state.names) do _G[name] = nil end end
    state = setmetatable({frames = {}, names = {}, timers = {}, hooks = {}, drivers = {}, spells = {}, book = {},
        learned = {}, ranks = {}, future = {}, range = {}, buffs = {}, debuffs = {}, messages = {}, cooldowns = {},
        time = 10, cursorX = 100, cursorY = 100, combat = false, class = options.class or "DRUID", className = options.className or "Druid",
        units = {player = {}, target = {}, targettarget = {}, focus = {}, party1 = {}, pet = {player = false}}}, {__index = State})
    AggeHealBotDB, SlashCmdList, UISpecialFrames, StaticPopupDialogs = options.db or {}, {}, {}, {}
    AggeHealBotAccountDB = options.account
    GetAddOnMetadata = options.version and function() return options.version end or nil
    GameTooltipText, GameTooltipHeaderText, GameFontHighlightSmall, GameFontHighlight = {}, {}, {}, {}
    UIParent = CreateFrame("Frame", "UIParent")
    GameTooltip = CreateFrame("GameTooltip", "GameTooltip", UIParent, "GameTooltipTemplate")
    GameTooltip:Hide()
    Minimap = CreateFrame("Frame", "Minimap", UIParent)
    CompactRaidFrameManager = CreateFrame("Frame", "CompactRaidFrameManager", UIParent)
    PlayerFrame = state:Frame("PlayerFrame", "player")
    TargetFrame = state:Frame("TargetFrame", "target")
    TargetFrameToT = state:Frame("TargetFrameToT", "targettarget")
    FocusFrame = state:Frame("FocusFrame", "focus")
    PetFrame = state:Frame("PetFrame", "pet")
    state.party = state:Frame("PartyMemberFrame1", "party1")
    TargetFrame.healthbar, TargetFrame.manabar = object(TargetFrame), object(TargetFrame)
    TargetFrame.portrait = object(TargetFrame); TargetFrame.portrait:SetSize(58, 58)
    PlayerFrame.healthbar, PlayerFrame.manabar = object(PlayerFrame), object(PlayerFrame)
    PlayerFrame.portrait = object(PlayerFrame); PlayerFrame.portrait:SetSize(60, 60)
    state.manager = {GetOpenMenu = function(self) return self.open end, CloseMenus = function(self) self.open = nil end}
    Menu = {GetManager = function() return state.manager end}
    LibStub = nil
    for _, spell in ipairs(options.spells or {{8936, "Regrowth"}, {5185, "Healing Touch", "Rank 1"},
        {774, "Rejuvenation"}, {1126, "Mark of the Wild", "Rank 1"}, {467, "Thorns"},
        {2782, "Remove Curse"}, {2893, "Abolish Poison"}, {437138, "Revive"}, {20484, "Rebirth"}, {5019, "Shoot"}}) do
        state:Learn(unpack(spell))
    end
    local addon = {}
    for _, path in ipairs({"Libs/LibStub/LibStub", "Libs/CallbackHandler-1.0/CallbackHandler-1.0", "Libs/LibDataBroker-1.1/LibDataBroker-1.1",
        "Libs/LibDBIcon-1.0/LibDBIcon-1.0", "Defaults", "Consumables", "CastHints", "UnitDetails", "PetFrames", "Indicators", "XPerl",
        "CustomLayout", "CustomFrames", "Core", "HoverCast", "Minimap", "MouseBindings", "ButtonIdentify", "HoverOptions", "CustomLayoutEditor", "Options", "WhatsNew"}) do
        assert(loadfile("AggeHealBot/" .. path .. ".lua"))("AggeHealBot", addon)
    end
    state.addon = addon
    state:Event("ADDON_LOADED", "AggeHealBot")
    state:Event("PLAYER_LOGIN")
    return state, addon
end
return M
