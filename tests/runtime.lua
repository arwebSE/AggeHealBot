-- Run from the repository root with Lua 5.1+ or Fengari.
local H = dofile("tests/support.lua")
local function has(text, part) return text and text:find(part, 1, true) end
local function spell(frame, name) assert(frame.attrs.spell1 == name, "unexpected left-click action") end

local s, a = H.start()
local function option(key, value) a.SetOption(key, value); s:Flush() end
local party, target = s.party, a.targetButton
assert(AggeHealBotDB.playerFrame and AggeHealBotDB.targetFrame and a.minimapButton:IsShown())
assert(not AggeHealBotDB.watchPets)
spell(party, "Mark of the Wild")
assert(has(target.attrs.macrotext1, "@target,help,nodead") and has(target.attrs.macrotext1, "/stopspelltarget"))
assert(party.attrs["shift-macrotext1"] == "/target [@party1,exists]")
s.range.party1 = false
s:Event("UNIT_AURA", "party1")
assert(party.attrs.type1 == "none" and party.attrs.type2 == "none" and a.CastProblem("Regrowth", "party1") == "Too far")
s:Combat(true)
spell(party, "Regrowth")
assert(party.attrs.type1 == "macro")
local previous = party.attrs.macrotext2
assert(a.SaveBinding("", 2, "spell", "Rejuvenation"))
assert(party.attrs.macrotext2 == previous, "secure binding edits wait until combat ends")
s.range.party1 = nil
s:Combat(false)
assert(has(party.attrs.macrotext2, "Rejuvenation") and party.clicks[1] == "AnyDown")
party.attrs["shift-clickbutton2"]:Fire("PreClick")
assert(party.attrs["shift-clickbutton2"].attrs["*type*"] == "togglemenu" and party.attrs["shift-clickbutton2"].attrs.unit == "party1")
option("targetOnCast", true)
assert(has(target.attrs.macrotext2, "/target [@target,help]"), tostring(target.attrs.macrotext2))
s.units.target.enemy = true
s:Sync()
s:Event("PLAYER_TARGET_CHANGED")
assert(not target:IsShown(), "stock hostile targets retain their own click surface")
option("playerFrame", false)
assert(PlayerFrame.attrs.type1 == nil and PlayerFrame.clicks[1] == "AnyUp")
option("playerFrame", true)
s.units.target.enemy = nil
s:Sync()
s:Event("PLAYER_TARGET_CHANGED")
print("PASS: stock click routing, range, combat and restored native bindings")

s:Learn(9885, "Mark of the Wild", "Rank 6")
s:Event("SPELLS_CHANGED")
s.buffs.party1 = {{name = "Mark of the Wild", spellId = 1126}}
s:Event("UNIT_AURA", "party1")
spell(party, "Mark of the Wild")
s.buffs.party1 = {{name = "Mark of the Wild", spellId = 9885}}
s:Event("UNIT_AURA", "party1")
spell(party, "Thorns")
assert(a.SetBuffTargetMode(467, "self"))
s:Flush()
spell(party, "Regrowth")
s.buffs.party1, s.units.party1.hp = {}, 80
s:Event("UNIT_HEALTH", "party1")
spell(party, "Regrowth")
s.debuffs.party1 = {{name = "Hex", dispelName = "Curse"}}
s:Event("UNIT_AURA", "party1")
spell(party, "Remove Curse")
s.units.party1.dead = true
s:Event("UNIT_FLAGS", "party1")
spell(party, "Revive")
assert(has(party.attrs.macrotext1, "@mouseover,help,dead"))
option("combatResurrection", true)
s:Combat(true)
assert(has(party.attrs.macrotext1, "[combat,@mouseover,help,dead,party] Rebirth"))
s.units.party1.dead = false
s:Sync()
local getCombatAura = C_UnitAuras.GetAuraDataByIndex
local partyScans, playerScans = 0, 0
C_UnitAuras.GetAuraDataByIndex = function(unit, index, filter)
    if index == 1 and filter:find("HARMFUL", 1, true) then
        if unit == "party1" then partyScans = partyScans + 1 end
        if unit == "player" then playerScans = playerScans + 1 end
    end
    return getCombatAura(unit, index, filter)
end
for _, frame in ipairs(s.frames) do
    if frame.events.UNIT_AURA then
        frame:Fire("OnEvent", "UNIT_AURA", "party1")
        frame:Fire("OnEvent", "UNIT_AURA", "party1")
    end
end
s:Flush()
C_UnitAuras.GetAuraDataByIndex = getCombatAura
assert(partyScans == 1 and playerScans == 0, "combat aura updates should batch and skip unaffected units")
party:Fire("OnEnter")
local cureLines = table.concat(AggeHealBotTooltip.lines)
assert(has(cureLines, "Cure alert: Remove Curse") and has(cureLines, "Cast with Ctrl + Left"))
s.denyAuras = true
s:Event("UNIT_AURA", "party1")
assert(not has(table.concat(AggeHealBotTooltip.lines), "Cure alert"), "secret auras clear the previous cure hint")
assert(party.attrs["ctrl-type1"] == "macro" and has(party.attrs["ctrl-macrotext1"], "Remove Curse"))
assert(party.attrs["ctrl-type2"] == "macro" and has(party.attrs["ctrl-macrotext2"], "Abolish Poison"))
party:Fire("OnLeave")
s:Combat(false)
s.denyAuras = false
s:Learn(8946, "Cure Poison", "Rank 1")
s:Event("SPELLS_CHANGED")
assert(a.SaveBinding("ctrl-", 2, "none"))
assert(a.SaveHoverBinding("MOUSEWHEELUP", "spell", "Cure Poison", 8946, "Rank 1"))
s:Flush()
s:Combat(true)
s.debuffs.party1 = {{name = "Venom", dispelName = "Poison"}}
s:Event("UNIT_AURA", "party1")
party:Fire("OnEnter")
cureLines = table.concat(AggeHealBotTooltip.lines)
assert(has(cureLines, "Cure alert: Cure Poison") and has(cureLines, "Cast with Wheel up"))
local cureOwner = party.wrappers.OnEnter.owner
assert(cureOwner.attrs.key1 == "MOUSEWHEELUP")
local cureButton = _G[cureOwner.attrs.button1]
assert(cureButton.attrs.type == "macro" and has(cureButton.attrs["*macrotext*"], "Cure Poison(Rank 1)"))
party:Fire("OnLeave")
s:Combat(false)
assert(a.SaveBinding("ctrl-", 2, "default"))
assert(a.SaveHoverBinding("MOUSEWHEELUP", "default"))
s.debuffs.party1, s.units.party1.hp = {}, 100
s:Event("UNIT_AURA", "party1")
spell(party, "Mark of the Wild")
option("buffPets", true)
spell(PetFrame, "Thorns")
s.units.pet.dead = true
s:Event("UNIT_FLAGS", "pet")
assert(not has(PetFrame.attrs.macrotext1, "help,dead]"))
print("PASS: watcher ranks, recipients, healing priority, cures, resurrection and protected aura data")

party:Fire("OnEnter")
assert(AggeHealBotTooltip:IsShown() and AggeHealBotTooltip:IsOwned(party) and not GameTooltip:IsShown())
assert(has(table.concat(AggeHealBotTooltip.lines), "Tauren"))
GameTooltip:SetOwner(party, "ANCHOR_NONE")
GameTooltip:Show()
assert(not GameTooltip:IsShown(), "stock refresh must not restore a replaced tooltip")
option("showTooltip", false)
assert(GameTooltip:IsShown() and not AggeHealBotTooltip:IsShown())
option("showTooltip", true)
party:Fire("OnLeave")
s.units.focus.player = false
s:Event("PLAYER_FOCUS_CHANGED")
a.focusButton:Fire("OnEnter")
assert(GameTooltip:IsShown() and not AggeHealBotTooltip:IsShown())
a.focusButton:Fire("OnLeave")
s.units.focus.player = true
s.mounted = true
assert(a.CastProblem("Regrowth", "party1") == "Mounted")
s.mounted, s.lowPower = false, true
assert(a.CastProblem("Regrowth", "party1") == "Not enough mana")
s.lowPower = false
s.cooldowns.Regrowth = {startTime = s.time, duration = 6}
assert(a.CastProblem("Regrowth", "party1") == "On cooldown (6s)")
s.cooldowns[61304] = s.cooldowns.Regrowth
assert(a.CastProblem("Regrowth", "party1") == nil)
s.cooldowns = {}
print("PASS: tooltip replacement, NPC fallback and spell availability hints")

a.ShowOptions()
local settings, picker = AggeHealBotSettings, AggeHealBotSpellPicker
settings.rows[2].button:Fire("OnClick")
picker.search:SetText("regrowth")
assert(picker.rows[1].choice.spell == "Regrowth")
picker.rows[1]:Fire("OnClick")
s:Flush()
assert(party.attrs.spell2 == "Regrowth")
settings.identifier.identify:Fire("OnClick")
settings.identifier.capture:Fire("OnMouseDown", "Button8")
assert(a.GetMouseButtons()[6] == 8)
settings.identifier:Stop()
settings.nav.buffs:Fire("OnClick")
assert(AggeHealBotBuffSettings:IsShown())
local watcherRows = AggeHealBotBuffSettings.watcherRows
assert(watcherRows[1].label:GetText() == "1. Cures" and not watcherRows[3]:IsShown())
watcherRows[2].up:Fire("OnClick")
assert(watcherRows[1].label:GetText() == "1. Buffs" and watcherRows[2].label:GetText() == "2. Cures")
settings.nav.advanced:Fire("OnClick")
settings.stopWanding:SetChecked(true)
settings.stopWanding:Fire("OnClick")
s:Flush()
settings.copyWandMacro:Fire("OnClick")
assert(has(settings.copyWandMacro.popup.editBox:GetText(), "/click AggeHealBotWandStart"))
assert(a.SaveBinding("", 5, "wand"))
s:Flush()
assert(has(party.attrs.macrotext5, "Shoot") and party.wrappers.OnClick)
option("stopWanding", false)
assert(not party.attrs.macrotext5 and party.attrs.type5 == "none")
settings.nav.home:Fire("OnClick")
option("hovercast", true)
assert(a.SaveHoverBinding("F", "spell", "Healing Touch"))
s:Flush()
settings.bindingMode:Fire("OnClick")
assert(settings.hoverEditor and party.wrappers.OnEnter.owner.attrs.key1 == "F")
option("hovercast", false)
assert(not party.wrappers.OnEnter.owner.attrs.enabled)
settings.nav.home:Fire("OnClick")
assert(settings.frameMode:GetParent() == settings.home and settings.editCustomLayout:GetParent() == settings.advanced)
assert(settings.showTooltip:GetParent() == settings.advanced and settings.targetOnCast:GetParent() == settings.advanced)
option("showMinimap", false)
settings.resetHome:Fire("OnClick")
assert(AggeHealBotDB.showMinimap and not next(AggeHealBotDB.bindings) and not AggeHealBotDB.extraMouseButtons)
assert(a.GetWatcherOrder()[1] == "buffs" and AggeHealBotDB.targetOnCast and not picker.reset:IsShown())
assert(settings.frameMode.menu["Blizzard frames"].selected())
assert(settings.status.point[2] == settings.done and has(settings.status:GetText(), "Saved automatically"))
settings.frameMode.menu["Custom frames"].choose()
assert(not AggeHealBotDB.customFrames and settings.applyFrameMode.selected and settings.done.label:GetText() == "Cancel")
assert(has(settings.status:GetText(), "reloads the UI"))
settings.done:Fire("OnClick")
a.ShowOptions()
assert(settings.frameMode.menu["Blizzard frames"].selected() and not settings.applyFrameMode:IsShown())
settings.frameMode.menu["Custom frames"].choose()
settings.applyFrameMode:Fire("OnClick")
assert(s.reloaded and AggeHealBotDB.customFrames and not a.IsCustomFrameMode())
s:Combat(true)
a.CloseOptions()
assert(not settings:IsShown())
s:Combat(false)
option("showMinimap", false)
assert(not a.minimapButton:IsShown())
print("PASS: settings flow, spell picker, extra buttons, wand, hovercast and mode switch")

local xperl = s:Frame("MockXPerlParty", "party1")
xperl.frameKey = "party"
xperl.statsFrame = CreateFrame("Frame", nil, xperl)
function XPerl_ForEachUnitFrame(visit) visit(xperl) end
s:Event("GROUP_ROSTER_UPDATE")
local overlay = assert(a.xperlButtons[xperl])
assert(overlay.attrs["useparent-unit"] and overlay.attrs.macrotext1 and xperl.attrs.macrotext1 == nil)
XPerl_ForEachUnitFrame = nil

s, a = H.start({db = {customFrames = true, playerFrame = false, targetFrame = false,
    targetOfTargetFrame = false, focusFrame = false, customLayout = {showPets = true, scale = 100},
    specCache = {party1 = {name = "Feral Combat", icon = 132276, expires = 200},
        raid40 = {name = "Feral Combat", icon = 132276, expires = 200}}}})
local player, raid = a.CustomFrameForUnit("player"), a.CustomFrameForUnit("raid40")
assert(a.IsCustomFrameMode() and next(s.hooks) == nil and PlayerFrame.attrs.type1 == nil)
assert(a.GetCustomLayout(true).sampleData and not a.GetCustomLayout(true).showPets)
local knownParty = a.CustomFrameForUnit("party1").specIcon
assert(knownParty:IsShown() and knownParty.texture == 132276 and knownParty.point[1] == "TOPLEFT")
assert(not a.CustomFrameForUnit("target").specIcon:IsShown())
function GetSpecialization() return 2 end
function GetSpecializationInfo() return 103, "Feral Combat", "", 132276 end
s:Event("PLAYER_TALENT_UPDATE")
assert(player.specIcon:IsShown() and player.specIcon.texture == 132276)
GetSpecialization, GetSpecializationInfo = nil, nil
a.ShowOptions()
AggeHealBotSettings.nav.advanced:Fire("OnClick")
local help = AggeHealBotSettings.partyControls.disabledHelp
assert(help:IsVisible() and AggeHealBotSettings.partyControls.enabled == false)
help:Fire("OnEnter")
assert(has(table.concat(GameTooltip.lines), "On the Home tab, choose Blizzard frames under Mode"))
help:Fire("OnLeave")
for _, key in ipairs({"player", "target", "focus", "targetOfTarget"}) do
    local control = AggeHealBotSettings[key]
    assert(control.enabled == false and control.disabledHelp:IsVisible())
end
local frameHelp = AggeHealBotSettings.player.disabledHelp
frameHelp:Fire("OnEnter")
assert(has(table.concat(GameTooltip.lines), "Use Edit custom layout"))
frameHelp:Fire("OnLeave")
a.CloseOptions()
assert(player.healthBar.value == 100 and player.portrait.portrait == "player")
assert(player.healthText:GetText() == "100" and player.powerBar:GetHeight() == 5)
for _, unit in ipairs({"target", "focus", "party1", "raid40"}) do
    local frame = a.CustomFrameForUnit(unit)
    assert(frame:GetWidth() == player:GetWidth() and frame:GetHeight() == player:GetHeight())
end
for _, unit in ipairs({"player", "target", "targettarget", "focus"}) do
    assert(a.CustomFrameForUnit(unit):IsShown())
end
assert(a.CustomFrameForUnit("targettarget"):GetHeight() < player:GetHeight())
assert(a.CustomFrameForUnit("focustarget"):GetHeight() == a.CustomFrameForUnit("targettarget"):GetHeight())
assert(a.CustomFrameForUnit("pet"):GetHeight() < player:GetHeight())
s.units.party1, s.units.target, s.units.targettarget, s.units.focus, s.units.pet = nil, nil, nil, nil, nil
s:Sync()
s:Event("GROUP_ROSTER_UPDATE")
assert(AggeHealBotCustomMover:GetHeight() < 60,
    "solo drag bounds exclude the hidden raid grid")
assert(has(raid.attrs.macrotext1, "@raid40"))
s:Combat(true)
s.raid, s.units.raid1, s.units.raid40, s.units.raidpet40 = true, {}, {hp = H.restricted}, {player = false}
s:Sync()
s:Flush()
assert(raid:IsShown() and raid.healthBar.value == H.restricted and a.CustomFrameForUnit("raidpet40"):IsShown())
assert(raid.healthText:GetText() == "100")
a.SetCustomHealthText(raid.healthText, H.restricted, 100, "both", "raid40")
assert(raid.healthText:GetText() == "100 / 100")
CurveConstants = {ScaleTo100 = {}}
function UnitHealthPercent(unit, _, curve)
    assert(unit == "raid40" and curve == CurveConstants.ScaleTo100)
    return H.restricted
end
a.SetCustomHealthText(raid.healthText, H.restricted, 100, "percent", "raid40")
assert(raid.healthText:GetText() == "100%")
CurveConstants, UnitHealthPercent = nil, nil
assert(AggeHealBotCustomMover:GetHeight() > 300)
assert(not a.OpenCustomLayoutEditor())
s:Combat(false)
assert(not raid.specIcon:IsShown())
assert(AggeHealBotCustomMover:GetHeight() > 300)
s.raid, s.units.raid1, s.units.raid40, s.units.raidpet40 = false, nil, nil, nil
s:Sync()
s:Event("GROUP_ROSTER_UPDATE")
local moveX = AggeHealBotCustomMover.point[4] - AggeHealBotCustomFrames.point[4]
local moveY = AggeHealBotCustomMover.point[5] - AggeHealBotCustomFrames.point[5]
local liveGrip = s:Button(AggeHealBotCustomMover, "")
assert(liveGrip.label:IsShown() and liveGrip.label:GetText() == "AggeHealBot" and liveGrip.label.point[3] == "RIGHT")
assert(liveGrip.point[1] == "BOTTOMLEFT" and liveGrip.point[3] == "TOPLEFT" and liveGrip.point[5] > 0)
assert(AggeHealBotCustomMover.clampInsets[3] == liveGrip:GetHeight() + liveGrip.point[5])
liveGrip:Fire("OnEnter")
assert(AggeHealBotTooltip:IsOwned(liveGrip) and AggeHealBotTooltip.point[1] == "BOTTOMRIGHT")
assert(has(table.concat(AggeHealBotTooltip.lines), "Shift + Ctrl + Left Click"))
liveGrip:Fire("OnLeave")
option("showTooltip", false)
liveGrip:Fire("OnEnter")
assert(GameTooltip:IsOwned(liveGrip) and GameTooltip.point[1] == "BOTTOMRIGHT" and not AggeHealBotTooltip:IsShown())
liveGrip:Fire("OnLeave")
liveGrip:Fire("OnDragStart")
AggeHealBotCustomMover:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 245 + moveX, -565 + moveY)
AggeHealBotCustomMover:Fire("OnUpdate")
assert(AggeHealBotCustomFrames.point[4] == 245 and AggeHealBotCustomFrames.point[5] == -565)
s.leftMouseDown = false
AggeHealBotCustomMover:Fire("OnUpdate")
assert(not AggeHealBotCustomMover:GetScript("OnUpdate"))
s.leftMouseDown = true
assert(AggeHealBotDB.customFramePosition.y == -565)
AggeHealBotDB.customLayout = {showPets = true, sampleData = false, scale = 100, party = {columns = 1}}
a.RepositionCustomFrames()

s.shift, s.ctrl = true, true
liveGrip:Fire("OnClick")
s.shift, s.ctrl = false, false
local editor = AggeHealBotLayoutEditor
assert(editor:IsShown())
assert(editor.showPortraits:GetChecked() and a.CustomFrameForUnit("party1").portraitEnabled)
assert(editor.showSpecIcons:GetChecked())
assert(not player:IsVisible() and not AggeHealBotCustomMover:IsShown())
assert(editor.outline:GetParent().mouseEnabled == false)
local function sample(unit)
    for _, frame in ipairs(s.frames) do
        if frame.unit == unit and frame.healthBar then return frame end
    end
end
assert(not editor.sampleData:GetChecked() and not sample("party4"))
assert(sample("player").healthBar.value == player.healthBar.value)
s:Button(editor, "Raid preview"):Fire("OnClick")
assert(not editor.outline:IsShown() and not sample("raid1"))
s:Button(editor, "Party preview"):Fire("OnClick")
assert(editor.outline:IsShown())
s.units.party4 = {hp = 72}
s:Event("GROUP_ROSTER_UPDATE")
local partyExample = assert(sample("party4"))
assert(partyExample:IsShown() and partyExample.healthBar.value == 72)
s.units.party4 = nil
s:Event("GROUP_ROSTER_UPDATE")
assert(not partyExample:IsShown())
editor.sampleData:SetChecked(true)
editor.sampleData:Fire("OnClick")
assert(partyExample:IsShown() and partyExample.mouseEnabled and partyExample.portrait)
assert(partyExample.specIcon:IsShown())
assert(partyExample.unitName:GetText() == "Rowan" and partyExample.healthBar.value < partyExample.healthBar.maximum)
assert(sample("player").unitName:GetText() == UnitName("player"))
assert(not sample("player").sampleTint:IsShown() and partyExample.sampleTint:IsShown())
local function screenTop(frame) return -(frame.point[2].point[5] + frame.point[5]) end
assert(screenTop(partyExample) + partyExample:GetHeight() <= UIParent:GetHeight(),
    "party samples are recovered onto the HUD from a low saved panel position")
local own, pet = sample("player"), sample("pet")
assert(own.portrait and own.healthBar:GetHeight() == player.healthBar:GetHeight())
assert(pet.point[4] == own.point[4] and screenTop(pet) == screenTop(own) + own:GetHeight() + 3)
local oldX, oldY, petX, petY = own.point[4], own.point[5], pet.point[4], pet.point[5]
own:Fire("OnDragStart")
s.cursorX, s.cursorY = 124, 80
own:Fire("OnDragStop")
assert(own.point[4] == oldX + 24 and own.point[5] == oldY - 20)
assert(pet.point[4] == petX + 24 and pet.point[5] == petY - 20)
local first, targetSample, tot = sample("party1"), sample("target"), sample("targettarget")
assert(tot.totBadge:GetText() == "ToT" and not targetSample.totBadge)
assert(a.CustomFrameForUnit("targettarget").totBadge:GetText() == "ToT")
assert(not editor.dock and not editor.includePlayer and screenTop(partyExample) > screenTop(first))
assert(a.customLayoutGroupGap == 6)
assert(targetSample.point[4] == own.point[4] + own:GetWidth() + a.customLayoutGroupGap and screenTop(targetSample) == screenTop(own))
assert(tot.point[4] == targetSample.point[4] and screenTop(tot) > screenTop(targetSample))
oldX, petX = first.point[4], tot.point[4]
targetSample:Fire("OnDragStart")
s.cursorX = s.cursorX + 17
s.leftMouseDown = false
editor:Fire("OnUpdate")
assert(not editor:GetScript("OnUpdate") and first.point[4] == oldX and tot.point[4] > petX)
s.leftMouseDown = true
local focusToSnap = sample("focus")
local snapX = first.point[4] + first:GetWidth() + a.customLayoutGroupGap
local snapTop = screenTop(tot) + tot:GetHeight() + a.customLayoutHeadingHeight + a.customLayoutGroupGap
focusToSnap:Fire("OnDragStart")
s.cursorX = s.cursorX + snapX - focusToSnap.point[4] + 3
s.cursorY = s.cursorY - (snapTop - screenTop(focusToSnap) + 3)
focusToSnap:Fire("OnDragStop")
assert(focusToSnap.point[4] == snapX and screenTop(focusToSnap) == snapTop)
first:Fire("OnClick")
editor.fields.columnGap:SetText("16")
editor.fields.columnGap:Fire("OnEditFocusLost")
editor.fields.rowGap:SetText("13")
editor.fields.rowGap:Fire("OnEditFocusLost")
assert(tot.point[4] == targetSample.point[4])
s:Button(editor, "Raid preview"):Fire("OnClick")
assert(sample("raidpet40"):IsShown() and not partyExample:IsShown())
local raidHeight = editor.outline:GetHeight()
s:Button(editor, "Party preview"):Fire("OnClick")
assert(editor.outline:GetHeight() < raidHeight and editor.outline.point[4] < own.point[4])
local previewTop = math.min(screenTop(own), screenTop(first), screenTop(targetSample), screenTop(focusToSnap))
local previewLeft = math.min(own.point[4], first.point[4], targetSample.point[4], focusToSnap.point[4])
assert(previewLeft - editor.outline.point[4] == previewTop - screenTop(editor.outline) - 15)
local grip = s:Button(editor.outline, "")
assert(grip.label:IsShown() and editor.showHandleLabel:GetChecked())
editor.showHandleLabel:SetChecked(false)
editor.showHandleLabel:Fire("OnClick")
assert(not grip.label:IsShown())
local heading
for _, frame in ipairs(s.frames) do
    if frame.text and type(frame.text) == "table" and frame.text:GetText() == "Party" then heading = frame; break end
end
assert(heading and heading:GetHeight() - heading.hitInsets[4] == 15)
assert(grip.point[1] == liveGrip.point[1] and grip.point[3] == liveGrip.point[3] and grip.point[5] == liveGrip.point[5])
local origin = own.point[2]
local originX = origin.point[4]
oldX, petX = own.point[4], first.point[4]
grip:Fire("OnDragStart")
s.cursorX = s.cursorX + 13
grip:Fire("OnDragStop")
assert(origin.point[4] == originX + 13 and own.point[4] == oldX and first.point[4] == petX)
editor.apply:Fire("OnClick")
assert(AggeHealBotDB.customFramePosition.x == originX + 13)
assert(not editor:IsShown() and player.point[4] == own.point[4] and player.point[5] == own.point[5])
assert(player:IsVisible() and AggeHealBotCustomMover:IsShown())
assert(not liveGrip.label:IsShown() and not AggeHealBotDB.customLayout.showHandleLabel)
assert(a.CustomFrameForUnit("party2").point[4] == first.point[4])
assert(AggeHealBotDB.customLayout.party.columnGap == 16)
local savedX = player.point[4]
a.OpenCustomLayoutEditor()
assert(own.point[4] == savedX and first.point[4] - own.point[4] == petX - oldX)
editor.fields.x:SetText("20")
s:Combat(true)
assert(not editor:IsShown() and player:IsVisible() and player.point[4] == savedX)
s:Combat(false)
assert(s.drivers[AggeHealBotCustomFrames].visibility == "show" and player:IsVisible())
a.OpenCustomLayoutEditor()
assert(first.point[4] == own.point[4] and screenTop(first) > screenTop(own))
assert(math.abs(screenTop(targetSample) - screenTop(own)) < 15 and screenTop(sample("focus")) > screenTop(tot))
s:Button(editor, "Raid preview"):Fire("OnClick")
assert(not own:IsShown() and sample("raid1"):IsShown())
assert(sample("raid1").unitName:GetText() == UnitName("player"))
assert(not editor.showPortraits:GetChecked() and not sample("raid1").portraitEnabled)
assert(not editor.showSpecIcons:GetChecked() and not sample("raid40").specIcon:IsShown())
editor.showSpecIcons:SetChecked(true)
editor.showSpecIcons:Fire("OnClick")
assert(sample("raid40").specIcon:IsShown())
editor.showPortraits:SetChecked(true)
editor.showPortraits:Fire("OnClick")
assert(sample("raid1").portrait.portrait == "player" and sample("raid1").portrait:IsShown())
assert(editor.scaleLabel:GetText() == "Scale  85%")
assert(sample("raid1").powerBar:GetHeight() == 3)
local focusSample, focusTarget = sample("focus"), sample("focustarget")
assert(targetSample.point[4] > sample("raid5").point[4] and focusSample.point[4] == targetSample.point[4])
assert(focusSample.point[5] < tot.point[5] and focusTarget.totBadge:GetText() == "ToF")
for unit, title in pairs({target = "Target", focus = "Focus"}) do
    local heading
    for _, frame in ipairs(s.frames) do
        if type(frame.text) == "table" and frame.text:GetText() == title then heading = frame; break end
    end
    assert(heading and heading:IsShown() and heading.text:GetText() == title)
    assert(a.CustomFrameForUnit(unit).layoutCaption:GetText() == title)
end
assert(tot.secondaryHeading:GetText() == "Target of Target")
assert(a.CustomFrameForUnit("targettarget").layoutCaption:GetText() == "Target of Target")
assert(focusTarget.secondaryHeading:GetText() == "Target of Focus")
assert(a.CustomFrameForUnit("focustarget").layoutCaption:GetText() == "Target of Focus")
assert(screenTop(focusTarget) - screenTop(focusSample) - focusSample:GetHeight() == a.customLayoutHeadingHeight + 1)
local staleHealthChoice = editor.healthTextMode.menu["Current"]
local staleGroupChoice = editor.pieces.menu["Focus + ToF"]
editor.apply:Fire("OnClick")
assert(not staleHealthChoice.selected())
staleHealthChoice.choose()
staleGroupChoice.choose()
editor.healthTextMode:GenerateMenu()
editor.pieces:GenerateMenu()
assert(a.customUnits[player].group == "party" and player:IsVisible())
s.raid = true
s:Sync()
assert(not player:IsShown() and not a.CustomFrameForUnit("pet"):IsShown())
assert(a.GetCustomLayout(true).scale == 110)
assert(a.GetCustomLayout(true).party.columns == 1)
a.OpenCustomLayoutEditor()
editor.scaleSlider:Fire("OnValueChanged", 120)
assert(sample("party1").scale == 1.2 and editor.scaleLabel:GetText() == "Scale  120%")
editor.apply:Fire("OnClick")
assert(raid.scale == 0.85 and AggeHealBotDB.customLayout.scale == 120)
assert(raid.portraitEnabled and AggeHealBotDB.customLayout.raidPortraits)
s.units.focustarget = {hp = 72}
s:Sync()
s:Event("UNIT_TARGET", "focus")
local liveFocusTarget = a.CustomFrameForUnit("focustarget")
assert(liveFocusTarget:IsShown() and liveFocusTarget.healthBar.value == 72)
assert(liveFocusTarget.point[4] == a.CustomFrameForUnit("target").point[4])
s.raid = false
s.units.target, s.units.targettarget, s.units.focus, s.units.focustarget, s.units.pet = nil, nil, nil, nil, nil
s:Sync()
s:Event("GROUP_ROSTER_UPDATE")
assert(player.scale == 1.2)
local expectedMoverY = AggeHealBotCustomFrames.point[5] + (player.point[5] + a.customLayoutGroupGap) * player.scale
assert(math.abs(AggeHealBotCustomMover.point[5] - expectedMoverY) < 0.01,
    ("mover Y %s expected %s"):format(AggeHealBotCustomMover.point[5], expectedMoverY))
a.OpenCustomLayoutEditor()
assert(sample("partypet1"):GetHeight() > sample("raidpet1"):GetHeight())
assert(sample("partypet1").healthBar:GetHeight() > sample("partypet1").powerBar:GetHeight())
editor.showPets:SetChecked(false)
editor.showPets:Fire("OnClick")
assert(not sample("partypet1"):IsShown())
editor.apply:Fire("OnClick")
s.units.pet = {player = false}
s:Sync()
assert(not a.CustomFrameForUnit("pet"):IsShown() and not AggeHealBotDB.customLayout.showPets)
RAID_CLASS_COLORS = {DRUID = {r = 1, g = 0.49, b = 0.04}}
s.units.player.surname = "Grove"
s.units.target, s.units.targettarget = {name = "Real", surname = "Target", hp = 72}, {name = "Portal Maid", player = false}
s:Sync()
a.OpenCustomLayoutEditor()
assert(not editor.showLastNames:GetChecked() and targetSample.unitName:GetText() == "Real" and not targetSample.sampleTint:IsShown())
assert(targetSample.unitName.textColor[1] == 1 and targetSample.unitName.textColor[2] == 0.49)
assert(tot.unitName:GetText() == "Portal Maid")
editor.showLastNames:SetChecked(true)
editor.showLastNames:Fire("OnClick")
assert(targetSample.unitName:GetText() == "Real Target")
assert(sample("player").unitName:GetText() == "player Grove" and partyExample.unitName:GetText() == "Rowan Ash")
assert(targetSample.healthText:GetText() == "72")
editor.healthTextMode.menu["Current / Maximum"].choose()
assert(targetSample.healthText:GetText() == "72 / 100")
editor.healthTextMode.menu["None"].choose()
assert(targetSample.healthText:GetText() == "")
editor.healthTextMode.menu["Percentage"].choose()
s.units.target.hp = 63
s:Event("UNIT_HEALTH", "target")
assert(targetSample.healthText:GetText() == "63%")
local focusY = screenTop(focusSample)
editor.pieces.menu["Target + ToT"].choose()
editor.hideGroup:SetChecked(true)
editor.hideGroup:Fire("OnClick")
assert(not sample("target"):IsShown() and not sample("targettarget"):IsShown())
assert(screenTop(focusSample) < focusY)
assert(editor.pieces.menu["Target + ToT (hidden)"].selected())
editor.apply:Fire("OnClick")
assert(not a.CustomFrameForUnit("target"):IsShown() and AggeHealBotDB.customLayout.hiddenGroups.party.target)
assert(a.CustomFrameForUnit("focus").point[5] == focusSample.point[5])
a.OpenCustomLayoutEditor()
s:Button(editor, "Raid preview"):Fire("OnClick")
assert(editor.pieces.menu["Target + ToT"] and sample("target"):IsShown())
s:Button(editor, "Party preview"):Fire("OnClick")
editor.pieces.menu["Target + ToT (hidden)"].choose()
editor.hideGroup:SetChecked(false)
editor.hideGroup:Fire("OnClick")
assert(screenTop(focusSample) == focusY)
editor.apply:Fire("OnClick")
assert(a.CustomFrameForUnit("target"):IsShown() and a.CustomFrameForUnit("targettarget"):IsShown())
assert(a.CustomFrameForUnit("target").healthText:GetText() == "63%")
assert(a.CustomFrameForUnit("target").unitName:GetText() == "Real Target")
a.OpenCustomLayoutEditor()
assert(editor.showLastNames:GetChecked())
editor.showLastNames:SetChecked(false)
editor.showLastNames:Fire("OnClick")
editor.apply:Fire("OnClick")
assert(a.CustomFrameForUnit("target").unitName:GetText() == "Real")
print("PASS: custom isolation, late raid slots, visible drag bounds, direct HUD editing and saved layout")

s, a = H.start({db = {watchPets = true}})
assert(AggeHealBotDB.watchPets)
a.ResetWatchers()
assert(not AggeHealBotDB.watchPets)
a.ShowOptions()
local debugSettings = AggeHealBotSettings
assert(not debugSettings.nav.paladin:IsShown() and not a.SetPaladinRule("DRUID", "kings"))
debugSettings.nav.advanced:Fire("OnClick")
debugSettings.paladinDebug:SetChecked(true)
debugSettings.paladinDebug:Fire("OnClick")
assert(debugSettings.nav.paladin:IsShown())
debugSettings.nav.advanced:Fire("OnClick")
debugSettings.advancedReset:Fire("OnClick")
assert(not debugSettings.nav.paladin:IsShown())
s, a = H.start({class = "PALADIN", className = "Paladin", db = {paladinBlessings = {DRUID = "kings"}}})
a.ShowOptions()
local tabs = AggeHealBotSettings.nav
tabs.buffs:Fire("OnClick")
assert(not s:Button(AggeHealBotBuffSettings, "Paladin blessings"))
tabs.paladin:Fire("OnClick")
assert(tabs.paladin.selected and not tabs.buffs.selected and AggeHealBotTools:IsShown())
assert(a.GetPaladinRule("DRUID") == "kings")
tabs.advanced:Fire("OnClick")
assert(not AggeHealBotTools:IsShown())
print("PASS: class-specific Paladin tab and saved blessings")

s = H.start({version = "2.0.0"})
s:Event("PLAYER_ENTERING_WORLD", true, false)
s.time = s.time + 2
s:Flush()
local notice = AggeHealBotWhatsNew
assert(notice:IsShown() and AggeHealBotAccountDB.whatsNewSeen["2.0.0"])
local projectPage = s:Button(notice, "Project page")
projectPage:Fire("OnClick")
assert(projectPage.popup.editBox:GetText() == "https://www.curseforge.com/wow/addons/aggehealbot")
assert(projectPage.popup.editBox.cursorPosition == 0)
notice:Fire("OnUpdate", 12.5)
assert(notice:IsShown() and notice.alpha < 1)
notice:Fire("OnUpdate", 1)
assert(not notice:IsShown() and not projectPage.popup:IsShown())
local account = AggeHealBotAccountDB
s = H.start({version = "2.0.0", account = account})
s:Event("PLAYER_ENTERING_WORLD", true, false)
s.time = s.time + 3
s:Flush()
assert(not AggeHealBotWhatsNew)
a = s.addon
a.ShowOptions()
local settings = AggeHealBotSettings
settings.nav.whatsNew:Fire("OnClick")
assert(settings.nav.whatsNew.selected and AggeHealBotWhatsNewPage:IsShown())
local savedProjectLink = s:Button(AggeHealBotWhatsNewPage, "Project page")
savedProjectLink:Fire("OnClick")
assert(savedProjectLink.popup:IsShown() and savedProjectLink.popup.editBox:GetText() == projectPage.popup.editBox:GetText())
settings.nav.home:Fire("OnClick")
assert(not AggeHealBotWhatsNewPage:IsShown() and not savedProjectLink.popup:IsShown())
settings.nav.whatsNew:Fire("OnClick")
local replay = s:Button(AggeHealBotWhatsNewPage, "Replay notification")
replay:Fire("OnClick")
local replayed = AggeHealBotWhatsNew
assert(replayed:IsShown() and replayed.alpha == 1 and account.whatsNewSeen["2.0.0"])
local pageText = {}
for _, region in ipairs(AggeHealBotWhatsNewPage.regions) do pageText[region:GetText()] = true end
local sharedNotes = 0
for _, region in ipairs(replayed.regions) do
    if region:GetText() ~= "" and pageText[region:GetText()] then sharedNotes = sharedNotes + 1 end
end
assert(sharedNotes == 3)
replayed:Fire("OnUpdate", 14)
assert(replayed:IsShown() and replayed.alpha == 1)
s:Button(replayed, ""):Fire("OnClick")
assert(not replayed:IsShown())
s:Combat(true)
replay:Fire("OnClick")
assert(not replayed:IsShown())
s:Combat(false)
replayed:Fire("OnUpdate", 14)
assert(AggeHealBotWhatsNew == replayed and replayed:IsShown() and replayed.alpha == 1)
s = H.start({version = "2.1.0", account = account})
s:Combat(true)
s:Event("PLAYER_ENTERING_WORLD", true, false)
s.time = s.time + 3
s:Flush()
assert(not AggeHealBotWhatsNew and not account.whatsNewSeen["2.1.0"])
s:Combat(false)
assert(AggeHealBotWhatsNew:IsShown() and account.whatsNewSeen["2.1.0"])
print("PASS: once-per-version notice, copyable project link, fade and combat deferral")

local items = {[14530] = "Heavy Runecloth Bandage", [7148] = "Goblin Jumper Cables", [13928] = "Grilled Squid",
    [1181] = "Scroll of Spirit", [9155] = "Arcane Elixir"}
local bag, equipped = {[14530] = 2, [7148] = 1, [13928] = 3, [1181] = 1, [9155] = 1}, false
local slots = {13928, 13931, 500001, 500002, 500003, 500004, 500005}
local subtypes = {[13928] = 5, [13931] = 5, [500001] = 5, [500002] = 5, [500003] = 4, [500004] = 7, [500005] = 2}
local delayedFood, requestedFood, cableCooldown = false, false, 0
C_Container = {
    GetContainerNumSlots = function(bagID) return bagID == 0 and #slots or 0 end,
    GetContainerItemID = function(_, slot) local id = slots[slot]; return (bag[id] or 0) > 0 and id or nil end,
}
C_TooltipInfo = {
    GetBagItem = function(_, slot)
        local id = slots[slot]
        if id == 500001 and delayedFood then return end
        local text = id == 500002 and "Use: Restores health while seated."
            or id == 13931 and "Use: If you spend at least 10 seconds eating you will gain 8 Mana every 5 seconds."
            or "Use: You become well fed."
        return {lines = {{leftText = items[id]}, {leftText = text}}}
    end,
}
C_Item = {
    GetItemCount = function(id) return bag[id] or 0 end,
    GetItemNameByID = function(id) return items[id] end,
    IsEquippedItem = function(id) return id == 7148 and equipped end,
    IsUsableItem = function() return true end,
    GetItemCooldown = function() return GetTime(), cableCooldown, true end,
    GetItemInfoInstant = function(id) if subtypes[id] then return id, nil, nil, nil, nil, 0, subtypes[id] end end,
    IsItemDataCachedByID = function(id) return id ~= 500001 or not delayedFood end,
    RequestLoadItemDataByID = function(id) if id == 500001 then requestedFood = true end end,
}
s, a = H.start({class = "WARLOCK", className = "Warlock",
    spells = {{706, "Demon Armor"}, {687, "Demon Skin"}, {6229, "Shadow Ward"}, {5697, "Unending Breath"}}})
spell(PlayerFrame, "Demon Armor")
assert(s.party.attrs.type1 == "target" and not s.party.attrs.macrotext1)
s.buffs.player = {{name = "Demon Armor", spellId = 706}}
s:Event("UNIT_AURA", "player")
spell(PlayerFrame, "Shadow Ward")
assert(s.party.attrs.type1 == "target" and not s.party.attrs.macrotext1)
assert(not a.SetBuffWatchEnabled(5697, true))
s:Combat(true)
assert(PlayerFrame.attrs.type1 == "target")
s:Combat(false)

a.ShowOptions()
local ui = AggeHealBotSettings
assert(not AggeHealBotDB.hovercast and ui.bindingMode:IsShown() and ui.bindingMode.label:GetText() == "Scroll wheel")
ui.bindingMode:Fire("OnClick")
local capture = ui.hoverKeys.input
capture.HasFocus = function() return true end
capture:Fire("OnKeyDown", "F")
assert(#a.GetHoverKeys() == 0)
capture:Fire("OnMouseWheel", 1)
assert(ui.hoverKeys.selected == "MOUSEWHEELUP")
assert(AggeHealBotSpellPicker:IsShown())
assert(a.SaveHoverBinding("MOUSEWHEELUP", "spell", "Unending Breath"))
assert(a.SaveHoverBinding("SHIFT-MOUSEWHEELDOWN", "item", nil, 14530))
s.party.mouseOver = true
s:Flush()
local owner = s.party.wrappers.OnEnter.owner
assert(owner.attrs.enabled and owner.attrs.key1 == "MOUSEWHEELUP" and owner.attrs.key2 == "SHIFT-MOUSEWHEELDOWN")
assert(has(_G[owner.attrs.button2].attrs["*macrotext*"], "/use [@party1,help,nodead] item:14530")
    or has(_G[owner.attrs.button2].attrs["*macrotext*"], "/use [@mouseover,help,nodead] item:14530"))
option("hovercast", true)
assert(a.SaveHoverBinding("F", "spell", "Unending Breath"))
s:Flush()
assert(owner.attrs.count == 3 and owner.keys.F)
option("hovercast", false)
assert(owner.attrs.count == 2 and not owner.keys.F and owner.keys.MOUSEWHEELUP)
assert(a.SaveBinding("", 4, "item", nil, 7148))
s:Flush()
assert(not s.party.attrs.macrotext4)
equipped = true
s:Event("PLAYER_EQUIPMENT_CHANGED")
assert(has(s.party.attrs.macrotext4, ",help,dead] item:7148"))

ui.nav.buffs:Fire("OnClick")
local cables = AggeHealBotBuffSettings.jumperCables
s.units.party1.dead = true
s:Event("UNIT_FLAGS", "party1")
assert(not cables:GetChecked() and s.party.attrs.type1 == "target")
cables:SetChecked(true)
cables:Fire("OnClick")
s:Flush()
assert(s.party.attrs.type1 == "macro" and has(s.party.attrs.macrotext1, "/use [nocombat,@mouseover,help,dead] item:7148"))
s:Combat(true)
assert(s.party.attrs.type1 == "target")
s:Combat(false)
cableCooldown = 60
s:Event("BAG_UPDATE_COOLDOWN")
assert(s.party.attrs.type1 == "target" and not has(s.party.attrs.macrotext1, "item:7148"))
cableCooldown = 0
assert(a.SaveBinding("", 1, "target"))
s:Flush()
assert(has(s.party.attrs.macrotext1, "item:7148") and has(s.party.attrs.macrotext1, "/target [combat,@party1,exists]"))
assert(a.SaveBinding("", 1, "default"))
s.units.party1.dead = false
s:Event("UNIT_FLAGS", "party1")
assert(not has(s.party.attrs.macrotext1, "item:7148"))
local wellFed = AggeHealBotBuffSettings.wellFed
bag[13928] = 0
s:Event("BAG_UPDATE_DELAYED")
assert(wellFed:IsShown() and not wellFed:GetChecked())
assert(AggeHealBotBuffSettings.foodEmpty:IsShown() and not AggeHealBotBuffSettings.food:IsShown())
wellFed:SetChecked(true)
wellFed:Fire("OnClick")
assert(AggeHealBotDB.watchWellFed)
ui.nav.home:Fire("OnClick")
local itemPicker = AggeHealBotSpellPicker
s:Button(itemPicker, "Items"):Fire("OnClick")
ui.rows[5].button:Fire("OnClick")
assert(itemPicker.filter == "items")
local function ItemRow(label)
    for _, row in ipairs(itemPicker.rows) do
        if row.choice and row.choice.label == label then return row end
    end
end
assert(ItemRow("Scroll of Spirit").category:GetText() == "Suggested")
assert(ItemRow("Arcane Elixir").category:GetText() == "Suggested")
assert(not ItemRow("Eat watched food"))
s.buffs.player = {{name = "Well Fed", spellId = 19705}, {name = "Spirit", spellId = 8112}}
s:Event("UNIT_AURA", "player")
assert(ItemRow("Scroll of Spirit").category:GetText() == "Item")
a.SetOption("suggestConsumables", false)
itemPicker:Render()
assert(ItemRow("Arcane Elixir").category:GetText() == "Item")
print("PASS: hover wheel bindings, Warlock watches, item actions, and bag suggestions")

bag[13928] = 3
s, a = H.start({db = {watchWellFed = true, buffsBeforeCures = true,
    bindings = {["1"] = {action = "food"}}, hoverBindings = {MOUSEWHEELUP = {action = "food"}}}})
assert(not AggeHealBotDB.bindings["1"] and not AggeHealBotDB.hoverBindings.MOUSEWHEELUP)
option("jumperCableWatch", true)
s.units.party1.dead = true
s:Event("UNIT_FLAGS", "party1")
spell(s.party, "Revive")
assert(not has(s.party.attrs.macrotext1, "item:7148"))
s.units.party1.dead = false
s:Event("UNIT_FLAGS", "party1")
s.debuffs.player = {{name = "Hex", dispelName = "Curse"}}
s:Event("UNIT_AURA", "player")
spell(PlayerFrame, "Mark of the Wild")
a.ShowOptions()
AggeHealBotSettings.nav.buffs:Fire("OnClick")
watcherRows = AggeHealBotBuffSettings.watcherRows
assert(watcherRows[3]:IsShown() and watcherRows[3].label:GetText() == "3. Well Fed")
watcherRows[3].up:Fire("OnClick")
watcherRows[2].up:Fire("OnClick")
s:Flush()
assert(watcherRows[1].label:GetText() == "1. Well Fed")
assert(has(PlayerFrame.attrs.macrotext1, "/use [nocombat,@player,nodead] item:13928"))
assert(has(PlayerFrame.attrs.macrotext1, "[combat,@mouseover,help,nodead] Regrowth"), PlayerFrame.attrs.macrotext1)
spell(s.party, "Mark of the Wild")
local foodMenu = AggeHealBotBuffSettings.food
items[500001], items[500002] = "Forever test feast", "Plain test bread"
items[500003], items[500004], items[500005] = "Forever test scroll", "Forever test bandage", "Forever test elixir"
bag[500001], bag[500002], bag[500003], bag[500004], bag[500005] = 1, 1, 1, 1, 1
delayedFood = true
s:Event("BAG_UPDATE_DELAYED")
assert(requestedFood and not foodMenu.menu["Forever test feast"] and not foodMenu.menu["Plain test bread"])
delayedFood = false
s:Event("ITEM_DATA_LOAD_RESULT", 500001, true)
assert(foodMenu.menu["Forever test feast"] and not foodMenu.menu["Plain test bread"])
foodMenu.menu["Forever test feast"].choose()
s:Flush()
assert(has(PlayerFrame.attrs.macrotext1, "item:500001"))
assert(a.SaveBinding("", 4, "item", nil, 500004) and a.SaveBinding("", 5, "item", nil, 500003))
s:Flush()
assert(has(s.party.attrs.macrotext4, "item:500004") and has(s.party.attrs.macrotext5, "item:500003"))
assert(s.party.attrs.type4 == "macro" and s.party.attrs.type5 == "macro")
assert(a.ConsumableInfo(500005) == "Forever test elixir")
items[13931], bag[13931] = "Nightfin Soup", 1
s:Event("BAG_UPDATE_DELAYED")
foodMenu.menu["Nightfin Soup"].choose()
s:Flush()
assert(has(PlayerFrame.attrs.macrotext1, "item:13931"))
bag[13931] = 0
s:Event("BAG_UPDATE_DELAYED")
assert(foodMenu.menu["Nightfin Soup (not in bags)"].selected() and has(PlayerFrame.attrs.macrotext1, "item:13928"))
bag[13931] = 1
s:Event("BAG_UPDATE_DELAYED")
assert(has(PlayerFrame.attrs.macrotext1, "item:13931"))
foodMenu.menu["Auto"].choose()
s:Flush()
assert(has(PlayerFrame.attrs.macrotext1, "item:13928"))
s.buffs.player = {{name = "Well Fed", spellId = 19705}}
s:Event("UNIT_AURA", "player")
assert(not has(PlayerFrame.attrs.macrotext1, "/use"))
s.buffs.player = {}
s:Event("UNIT_AURA", "player")
s.units.player.hp = 80
s:Event("UNIT_HEALTH", "player")
spell(PlayerFrame, "Remove Curse")
assert(not has(PlayerFrame.attrs.macrotext1, "/use"))
s.units.player.hp = 100
s:Event("UNIT_HEALTH", "player")
option("watchWellFed", false)
assert(not has(PlayerFrame.attrs.macrotext1, "/use"))
AggeHealBotBuffSettings:Render()
assert(watcherRows[1].label:GetText() == "1. Buffs" and not watcherRows[3]:IsShown())
wellFed = AggeHealBotBuffSettings.wellFed
wellFed:SetChecked(true)
wellFed:Fire("OnClick")
assert(watcherRows[1].kind == "buffs" and watcherRows[2].kind == "cures" and watcherRows[3].kind == "food")
print("PASS: watcher arrows, saved priority, and self-only Well Fed left-click routing")

s, a = H.start()
party = s.party
s.buffs.party1 = {{name = "Mark of the Wild", spellId = 1126}}
s.units.party1.role = "TANK"
s:Event("PLAYER_ROLES_ASSIGNED")
spell(party, "Thorns")
a.ShowOptions()
AggeHealBotSettings.nav.buffs:Fire("OnClick")
local scope = AggeHealBotBuffSettings.rows[2].scope
assert(scope.menu["By power type"]["Mana users"] and scope.menu["By play style"]["Casters + Druids"])
scope.menu["Tanks"].choose()
s:Flush()
assert(scope.menu["Tanks"].selected())
spell(party, "Regrowth")
s.buffs.party1 = {}
s:Event("UNIT_AURA", "party1")
spell(party, "Mark of the Wild")
s.buffs.party1 = {{name = "Mark of the Wild", spellId = 1126}}
assert(a.SetBuffTargetMode(467, "tanks") and a.IsBuffRoleExcluded(467, "tanks"))
s:Flush()
spell(party, "Regrowth")
assert(a.SetBuffTargetMode(467, "everyone"))
s.units.party1.role = "HEALER"
s:Event("PLAYER_ROLES_ASSIGNED")
spell(party, "Thorns")
s.units.party1.role = nil
s:Event("PLAYER_ROLES_ASSIGNED")
spell(party, "Thorns")
s, a = H.start({db = {customFrames = true, buffWatch = AggeHealBotDB.buffWatch}})
s.raid = true
s.units.raid1, s.units.raid2 = {role = "TANK"}, {role = "DAMAGER"}
s.buffs.raid2 = {{name = "Mark of the Wild", spellId = 1126}}
s.buffs.raid1 = s.buffs.raid2
s:Sync()
s:Event("GROUP_ROSTER_UPDATE")
spell(a.CustomFrameForUnit("raid1"), "Regrowth")
spell(a.CustomFrameForUnit("raid2"), "Thorns")
print("PASS: per-buff role exclusions preserve other watches and follow role changes")

local raid = a.CustomFrameForUnit("raid1")
s:Combat(true)
s.buffs.raid1 = {{name = "Regrowth", sourceUnit = "party2", icon = 1}, {name = "Regrowth", sourceUnit = "player", icon = 2}}
local getAura = C_UnitAuras.GetAuraDataByIndex
local scans = 0
C_UnitAuras.GetAuraDataByIndex = function(unit, index, filter)
    if unit == "raid1" and index == 1 and filter == "HELPFUL|PLAYER" then scans = scans + 1 end
    return getAura(unit, index, filter)
end
for _ = 1, 10 do
    for _, frame in ipairs(s.frames) do
        if frame.events.UNIT_AURA then frame:Fire("OnEvent", "UNIT_AURA", "raid1") end
    end
end
s:Flush()
C_UnitAuras.GetAuraDataByIndex = getAura
assert(scans == 1, "a burst of aura events should scan HoTs once per visible unit")
assert(raid.hotIcons[1].texture == 2 and raid.hotCount == 1)
s.denyAuras = true
s:Event("UNIT_AURA", "raid1")
assert(not raid.hotIcons[1]:IsShown())
s.denyAuras = false
s:Combat(false)
assert(raid.hotIcons[1]:IsShown())
assert(a.SaveCustomLayout({showHots = false}) and not raid.hotIcons[1]:IsShown())
print("PASS: custom frames show only personal HoTs and clear restricted or disabled icons")

local names = {[1] = "Trinket", [121] = "Big Heal"}
GetNumMacros = function() return 1, 1 end
GetMacroInfo = function(index) return names[index], 123 end
s, a = H.start()
a.ShowOptions()
local browser = AggeHealBotSpellPicker
s:Button(browser, "Actions"):Fire("OnClick")
browser.search:SetText("big heal")
browser.rows[1]:Fire("OnClick")
assert(a.SaveHoverBinding("MOUSEWHEELUP", "macro", "Trinket"))
s:Flush()
assert(s.party.attrs.macro1 == "Big Heal" and s.party.attrs.type1 == "macro" and not s.party.attrs.macrotext1)
local control = s.party.wrappers.OnEnter.owner
assert(_G[control.attrs.button1].attrs["*macro*"] == "Trinket")
names[121] = "Trinket"
s:Event("UPDATE_MACROS")
assert(not s.party.attrs.macro1 and s.party.attrs.type1 == "none" and not a.SaveBinding("", 4, "macro", "Trinket"))
print("PASS: saved macro picker, wheel, rename and duplicate handling")

s, a = H.start({db = {customFrames = true}})
local panel = AggeHealBotCustomFrames
local mover = AggeHealBotCustomMover
a.OpenCustomLayoutEditor()
local visibilityEditor = AggeHealBotLayoutEditor
visibilityEditor.visibility.solo:SetChecked(true)
visibilityEditor.visibility.solo:Fire("OnClick")
visibilityEditor.apply:Fire("OnClick")
assert(panel:IsShown())
s.units.party1 = nil
s:Sync()
s:Event("GROUP_ROSTER_UPDATE")
assert(not panel:IsShown() and not mover:IsShown())
assert(a.OpenCustomLayoutEditor())
visibilityEditor.visibility.combat:SetChecked(true)
visibilityEditor.visibility.combat:Fire("OnClick")
visibilityEditor.apply:Fire("OnClick")
s.units.party1 = {}
s:Sync()
s:Event("GROUP_ROSTER_UPDATE")
assert(not panel:IsShown())
s:Combat(true)
assert(panel:IsShown() and mover:IsShown())
s:Combat(false)
assert(not panel:IsShown() and not mover:IsShown())
assert(a.SaveCustomLayout({visibility = {instance = true, raid = true}}))
assert(not panel:IsShown())
s.instance = true
s:Event("ZONE_CHANGED_NEW_AREA")
assert(panel:IsShown())
s.raid = true
s:Sync()
s:Event("GROUP_ROSTER_UPDATE")
assert(not panel:IsShown())
print("PASS: custom visibility follows group, instance, and combat changes")
