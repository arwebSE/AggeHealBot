local _, A = ...
local panel, picker, selected, selectedButton = nil, nil, 1, 1
local optionsCanvas, optionsCategory
local toolsPane
local whatsNewPane
local buffPane
local recipientsPane
local selectedHoverKey
local OpenPicker
local OpenBuffs
local function BuffClassLabel(token)
    return (LOCALIZED_CLASS_NAMES_MALE or {})[token] or (token:sub(1, 1) .. token:sub(2):lower())
end
local FitEditor
local categoryLabels = {heals = "Heal", buffs = "Buff", utility = "Utility", other = "Other", actions = "Action", items = "Item"}
local categoryColors = {heals = {0.5, 1, 0.7}, buffs = {0.5, 0.75, 1}, utility = {0.8, 0.6, 1}, other = {0.6, 0.62, 0.66}, actions = {0.85, 0.75, 0.5},
    items = {0.9, 0.72, 0.47}}
local selectionGold = {1, 0.76, 0.2}
local classIcons = {
    WARRIOR = {0, 0.25, 0, 0.25}, MAGE = {0.25, 0.5, 0, 0.25},
    ROGUE = {0.5, 0.75, 0, 0.25}, DRUID = {0.75, 1, 0, 0.25},
    HUNTER = {0, 0.25, 0.25, 0.5}, SHAMAN = {0.25, 0.5, 0.25, 0.5},
    PRIEST = {0.5, 0.75, 0.25, 0.5}, WARLOCK = {0.75, 1, 0.25, 0.5},
    PALADIN = {0, 0.25, 0.5, 0.75},
}
local function Text(parent, value, x, y, font)
    local text = parent:CreateFontString(nil, "OVERLAY", font or "GameFontNormal")
    text:SetPoint("TOPLEFT", x, y)
    text:SetText(value)
    text:SetJustifyH("LEFT")
    if font == "GameFontHighlightSmall" then text:SetTextColor(0.8, 0.73, 0.6) end
    return text
end
local function Button(parent, value, width, x, y, fn)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, 27)
    b:SetPoint("TOPLEFT", x, y)
    b.fill = b:CreateTexture(nil, "BACKGROUND")
    b.fill:SetAllPoints()
    b.fill:SetAtlas("UI-Character-Info-Title")
    b.fill:SetVertexColor(0.65, 0.65, 0.68)
    b.highlight = b:CreateTexture(nil, "ARTWORK")
    b.highlight:SetAllPoints()
    b.highlight:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
    b.highlight:SetVertexColor(0.78, 0.81, 0.86)
    b.label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.label:SetPoint("LEFT", 9, 0)
    b.label:SetPoint("RIGHT", -9, 0)
    b.label:SetJustifyH("CENTER")
    function b:SetText(s) self.label:SetText(s) end
    function b:Select(v)
        self.selected = v
        self.highlight:SetAlpha(v and 0.45 or 0)
        if self.pulseSelection then self.label:SetTextColor(1, v and 0.82 or 0.95, v and 0.2 or 0.85)
        else self.label:SetTextColor(1, 0.95, 0.85) end
        if self.pulseSelection then
            if v and not self.glow then self.glow = A.CreateGlow(self, self, true) end
            if self.glow then A.SetGlow(self.glow, self.selectionColor or selectionGold, v) end
        end
    end
    function b:EnableSelectionGlow()
        self.pulseSelection = true
        self:HookScript("OnHide", function(self)
            if self.glow then A.SetGlow(self.glow, selectionGold, false) end
        end)
        self:HookScript("OnShow", function(self) self:Select(self.selected) end)
    end
    b:SetText(value)
    b:Select(false)
    b:SetScript("OnEnter", function(self) self.highlight:SetAlpha(self.selected and 0.55 or 0.25) end)
    b:SetScript("OnLeave", function(self) self:Select(self.selected) end)
    b:SetScript("OnClick", fn)
    return b
end
A.CreateSettingsButton = Button
function A.StyleSettingsAction(button, tone)
    if tone == "save" then
        button.fill:SetVertexColor(0.43, 0.75, 0.61)
        button.selectionColor = {0.52, 1, 0.70}
    elseif tone == "reset" then button.fill:SetVertexColor(0.76, 0.43, 0.41)
    else button.fill:SetVertexColor(0.65, 0.65, 0.68) end
end
local function SectionRule(parent, width, x, y)
    local rule = parent:CreateTexture(nil, "BORDER")
    rule:SetPoint("TOPLEFT", x, y)
    rule:SetSize(width, 1)
    rule:SetColorTexture(0.65, 0.45, 0.2, 0.45)
    return rule
end
local function AddDisabledHelp(control, parent, title, reason, extraWidth)
    local hint = CreateFrame("Frame", nil, parent)
    hint:SetPoint("TOPLEFT", control, "TOPLEFT")
    hint:SetPoint("BOTTOMRIGHT", control, "BOTTOMRIGHT", extraWidth or 0, 0)
    hint:SetFrameLevel(control:GetFrameLevel() + 1)
    hint:EnableMouse(true)
    hint:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 0.82, 0)
        GameTooltip:AddLine(reason, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    local function Hide(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
    hint:SetScript("OnLeave", Hide)
    hint:SetScript("OnHide", Hide)
    hint:Hide()
    control.disabledHelp = hint
end
function A.StyleSettingsWindow(frame, heading)
    if frame.PortraitContainer then frame.PortraitContainer:Hide() end
    if frame.NineSlice and NineSliceUtil then
        NineSliceUtil.ApplyLayoutByName(frame.NineSlice, "ButtonFrameTemplateNoPortrait")
    end
    if frame.TitleContainer then
        frame.TitleContainer:ClearAllPoints()
        frame.TitleContainer:SetPoint("TOPLEFT", 18, -1)
        frame.TitleContainer:SetPoint("TOPRIGHT", -24, -1)
    end
    local title = frame.TitleContainer and frame.TitleContainer.TitleText or frame.TitleText
    title:SetText(heading)
    if frame.Bg then
        frame.Bg:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock")
        frame.Bg:SetVertexColor(0.65, 0.65, 0.65)
    end
end
local function AddCopyPopup(parent, button, width, height, getText, edge)
    local popup = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    popup:SetSize(width, height)
    popup:SetFrameLevel(parent:GetFrameLevel() + 8)
    popup:EnableMouse(true)
    popup:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12})
    popup:SetBackdropColor(0.075, 0.065, 0.05, 1)
    Text(popup, "Press Ctrl+C to copy", 14, -14, "GameFontHighlightSmall")

    local field = CreateFrame("Frame", nil, popup, "BackdropTemplate")
    field:SetPoint("TOPLEFT", 14, -34)
    field:SetPoint("BOTTOMRIGHT", -14, 14)
    field:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 8})
    field:SetBackdropColor(0.025, 0.022, 0.018, 1)
    field:SetBackdropBorderColor(0.52, 0.44, 0.31, 1)

    local edit = CreateFrame("EditBox", nil, field)
    edit:SetAllPoints(field)
    edit:SetTextInsets(9, 9, 7, 7)
    edit:SetFontObject(GameFontHighlight)
    edit:SetJustifyV("TOP")
    edit:EnableMouse(true)
    edit:SetAutoFocus(false)
    edit:SetMultiLine(true)
    edit:SetScript("OnEscapePressed", function() popup:Hide() end)
    popup:SetScript("OnHide", function() edit:ClearFocus() end)
    parent:HookScript("OnHide", function() popup:Hide() end)

    local close = CreateFrame("Button", nil, popup, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -5, -5)
    close:SetScript("OnClick", function() popup:Hide() end)

    button:SetScript("OnClick", function()
        -- WoW protects direct clipboard writes. Focus and select for Ctrl+C.
        popup:Show()
        edit:SetText(getText())
        edit:SetFocus()
        edit:HighlightText()
    end)
    popup:SetPoint("TOP" .. edge, button, "BOTTOM" .. edge, 0, -5)
    popup:Hide()
    button.popup, popup.editBox = popup, edit
    return button
end
A.AddCopyPopup = AddCopyPopup
local function PriorityArrow(parent, direction, x, y, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(28, 28)
    button:SetPoint("TOPLEFT", x, y)
    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0.07, 0.065, 0.055, 0.85)
    for _, edge in ipairs({"TOP", "BOTTOM", "LEFT", "RIGHT"}) do
        local border = button:CreateTexture(nil, "BORDER")
        border:SetColorTexture(0.45, 0.37, 0.23, 0.65)
        if edge == "TOP" or edge == "BOTTOM" then
            border:SetPoint(edge .. "LEFT", 0, 0)
            border:SetPoint(edge .. "RIGHT", 0, 0)
            border:SetHeight(1)
        else
            border:SetPoint("TOP" .. edge, 0, 0)
            border:SetPoint("BOTTOM" .. edge, 0, 0)
            border:SetWidth(1)
        end
    end
    button.strokes = {}
    for _, side in ipairs({-1, 1}) do
        local line = button:CreateLine(nil, "ARTWORK")
        line:SetThickness(2)
        line:SetStartPoint("CENTER", button, side * 5, -direction * 2)
        line:SetEndPoint("CENTER", button, 0, direction * 3)
        button.strokes[#button.strokes + 1] = line
    end
    function button:SetAvailable(value)
        self.available = value
        self:SetEnabled(value)
        for _, line in ipairs(self.strokes) do
            if value then line:SetColorTexture(1, 0.82, 0.35, 1)
            else line:SetColorTexture(0.35, 0.35, 0.35, 0.65) end
        end
    end
    button:SetScript("OnEnter", function(self)
        if self.available then background:SetColorTexture(0.25, 0.2, 0.1, 0.95) end
    end)
    button:SetScript("OnLeave", function() background:SetColorTexture(0.07, 0.065, 0.055, 0.85) end)
    button:SetScript("OnClick", onClick)
    return button
end
local tabStart, tabStep = 24, 148
local function PlacePageTab(tab, slot)
    tab:SetPoint("TOPLEFT", tabStart + (slot - 1) * tabStep, -32)
end
local function PageTab(parent, label, slot, onClick)
    -- The talent window uses this shared tab art, rotated for a top edge.
    local tab = CreateFrame("Button", nil, parent, "TabSystemButtonArtTemplate")
    tab:SetSize(140, 26)
    PlacePageTab(tab, slot)
    tab.isTabOnTop = true
    tab:SetTabHeight(26)
    tab:HandleRotation()
    -- The inherited Button changes font objects on hover/disable. Pin every
    -- button state as well as the text region so that size never flips.
    function tab:Select(value)
        self.selected = value
        self:SetNormalFontObject(GameFontHighlight)
        self:SetHighlightFontObject(GameFontHighlight)
        self:SetDisabledFontObject(GameFontHighlight)
        for _, side in ipairs({"Left", "Middle", "Right"}) do
            self[side]:SetShown(not value)
            self[side .. "Active"]:SetShown(value)
            self[side .. "Highlight"]:Hide()
        end
        local suffix = value and " |A:Talents-Checkmark-c60:15:20|a" or ""
        self.Text:SetText(label .. suffix)
        self.Text:SetFontObject(GameFontHighlight)
        if value then self.Text:SetTextColor(1, 1, 1)
        else self.Text:SetTextColor(0.9, 0.8, 0.6) end
        self.Text:ClearAllPoints()
        self.Text:SetPoint("CENTER", self, "CENTER", 0, -4)
    end
    local function Highlight(self, visible)
        for _, side in ipairs({"Left", "Middle", "Right"}) do
            self[side .. "Highlight"]:SetShown(visible and not self.selected)
        end
    end
    tab:SetScript("OnEnter", function(self) Highlight(self, true) end)
    tab:SetScript("OnLeave", function(self) Highlight(self, false) end)
    tab:SetScript("OnClick", onClick)
    Highlight(tab, false)
    tab:Select(false)
    return tab
end
local function Value(binding)
    if not binding then return "Disabled" end
    if binding.action == "spell" then
        local name = binding.spell or binding.expected
        if not name or name == "" then return A.actionLabels.none end
        local learned = binding.spell and A.IsSpellLearned(binding.spell, binding.spellID, binding.rank ~= nil)
        if binding.rank then name = name:gsub("%(", " (", 1) end
        return name .. (not learned and " |cff888888(unlearned)|r" or "")
    end
    if binding.macroName then return binding.macroName .. (A.SavedMacroIcon(binding.macroName) and "" or " (unavailable)") end
    return (binding.action == "item" and A.ConsumableInfo(binding.itemID)) or A.actionLabels[binding.action] or binding.action
end
local function CanShowPaladin()
    return A.GetPlayerClass() == "PALADIN" or AggeHealBotDB.showPaladinDebug == true
end
local function SelectPage(page)
    if page == "paladin" and not CanShowPaladin() then page = "advanced" end
    panel.activePage = page
    if page ~= "home" and panel.identifier then panel.identifier:Stop() end
    if panel.status then panel.status:SetShown(page ~= "buffs") end
    if panel.home then panel.home:SetShown(page == "home") end
    if panel.advanced then panel.advanced:SetShown(page == "advanced") end
    if picker then picker:SetShown(page == "home") end
    if buffPane then buffPane:SetShown(page == "buffs") end
    if toolsPane then toolsPane:SetShown(page == "paladin") end
    if whatsNewPane then whatsNewPane:SetShown(page == "whatsNew") end
    if recipientsPane then recipientsPane:SetShown(page == "recipients") end
    local activeTab = page == "recipients" and "buffs" or page
    for key, tab in pairs(panel.nav or {}) do tab:Select(key == activeTab) end
end
local function OpenWhatsNew()
    if not whatsNewPane then whatsNewPane = A.CreateWhatsNewPage(panel) end
    SelectPage("whatsNew")
end
local function Current(prefix, button)
    if type(button) == "string" then return A.GetHoverBinding(button) end
    local custom = AggeHealBotDB.bindings[prefix .. button]
    if custom then return custom end
    for _, b in ipairs(A.GetBindings()) do
        if b.prefix == prefix and b.button == button then return b end
    end
    return {action = "none"}
end
local function Update()
    if not panel then return end
    if not AggeHealBotDB.hovercast and not A.IsWheelKey(selectedHoverKey) then selectedHoverKey = nil end
    panel.buffs:SetChecked(AggeHealBotDB.smartBuffs)
    panel.cures:SetChecked(AggeHealBotDB.cureWatch)
    if panel.combatCures then
        panel.combatCures:SetChecked(AggeHealBotDB.combatCures)
        panel.combatCures:SetEnabled(AggeHealBotDB.cureWatch)
        panel.combatCures:SetAlpha(AggeHealBotDB.cureWatch and 1 or 0.45)
    end
    panel.player:SetChecked(AggeHealBotDB.playerFrame)
    panel.target:SetChecked(AggeHealBotDB.targetFrame)
    panel.targetOfTarget:SetChecked(AggeHealBotDB.targetOfTargetFrame)
    panel.focus:SetChecked(AggeHealBotDB.focusFrame)
    panel.minimap:SetChecked(AggeHealBotDB.showMinimap)
    panel.targetOnCast:SetChecked(AggeHealBotDB.targetOnCast)
    panel.showTooltip:SetChecked(AggeHealBotDB.showTooltip)
    panel.hovercast:SetChecked(AggeHealBotDB.hovercast)
    panel.stopWanding:SetChecked(AggeHealBotDB.stopWanding)
    panel.suggestConsumables:SetChecked(AggeHealBotDB.suggestConsumables)
    panel.rightClickMenu:SetChecked(not AggeHealBotDB.rightClickMenu)
    panel.raidControls:SetChecked(AggeHealBotDB.hideRaidControls)
    panel.partyControls:SetChecked(AggeHealBotDB.hidePartyControls)
    local customMode = A.IsCustomFrameMode()
    local switchingMode = panel.pendingFrameMode ~= nil and panel.pendingFrameMode ~= customMode
    panel.frameMode:GenerateMenu()
    panel.applyFrameMode:SetShown(switchingMode)
    panel.applyFrameMode:SetEnabled(not InCombatLockdown())
    panel.applyFrameMode:Select(switchingMode)
    panel.applyFrameMode.disabledHelp:SetShown(switchingMode and InCombatLockdown())
    panel.done:SetText(switchingMode and "Cancel" or "Done")
    panel.editCustomLayout:SetShown(customMode)
    panel.editCustomLayout:SetEnabled(not InCombatLockdown())
    panel.editCustomLayout.disabledHelp:SetShown(customMode and InCombatLockdown())
    for _, control in ipairs(panel.blizzardControls) do
        control:SetEnabled(not customMode)
        control:SetAlpha(customMode and 0.45 or 1)
        control.disabledHelp:SetShown(customMode)
    end
    panel.fullReset:SetEnabled(not InCombatLockdown())
    local showPaladin = CanShowPaladin()
    panel.paladinDebug:SetChecked(AggeHealBotDB.showPaladinDebug)
    panel.nav.paladin:SetShown(showPaladin)
    PlacePageTab(panel.nav.advanced, showPaladin and 4 or 3)
    PlacePageTab(panel.nav.whatsNew, showPaladin and 5 or 4)
    SelectPage(panel.activePage or "home")
    for i, tab in ipairs(panel.tabs) do tab:Select(i == selected) end
    for i, row in ipairs(panel.rows) do
        local binding = Current(A.modifiers[selected].prefix, i)
        row.button:SetText(Value(binding))
        row.button:Select(i == selectedButton)
        row.button:SetBinding(binding)
    end
    local prefix = A.modifiers[selected].prefix
    panel.identifier:Render(A.GetMouseButtons(), prefix, selectedButton, Current)
    local keyboard = panel.hoverEditor
    panel.mouse:SetShown(not keyboard)
    panel.modifierTitle:SetShown(not keyboard)
    for _, tab in ipairs(panel.tabs) do tab:SetShown(not keyboard) end
    panel.hoverKeys:SetShown(keyboard)
    panel.bindingMode:SetText(AggeHealBotDB.hovercast and "Keys & wheel" or "Scroll wheel")
    panel.mouseMode:Select(not keyboard)
    panel.bindingMode:Select(keyboard)
    panel.addMouseButton:SetShown(not keyboard)
    panel.hoverKeys:Render(selectedHoverKey, Value)
    if keyboard and not selectedHoverKey and picker then picker:Hide() end
    local icon, alpha = A.GetBindingVisual(Current(prefix, selectedButton))
    panel.mouse:SetCaption(A.buttons[selectedButton], Value(Current(prefix, selectedButton)), icon, alpha)
    local extraHeight = panel.identifier.hasExtras and 62 or 0
    panel:SetSize(780, 680)
    panel.home:SetSize(780, 648)
    panel.advanced:SetSize(780, 648)
    panel.mouse:SetSize(315, 264 + extraHeight)
    if panel.embeddedHost and FitEditor then FitEditor(panel.embeddedHost) end
    if switchingMode then
        panel.status:SetText(InCombatLockdown() and "Save the frame mode after combat." or "Saving the frame mode reloads the UI.")
    else
        panel.status:SetText(InCombatLockdown() and "|cffffcc66Saved. Changes apply after combat.|r" or "Saved automatically for this character.")
    end
    if picker then
        picker.showUnlearned:SetChecked(AggeHealBotDB.showUnlearned)
        picker.showAllRanks:SetChecked(AggeHealBotDB.showAllRanks)
        picker.choices = A.GetSpellChoices(AggeHealBotDB.showUnlearned, AggeHealBotDB.showAllRanks)
        picker:Render()
    end
    if toolsPane and toolsPane:IsShown() then toolsPane:Render() end
    if buffPane and buffPane:IsShown() then buffPane:Render() end
    if recipientsPane and recipientsPane:IsShown() then recipientsPane:Render() end
end
OpenPicker = function(button)
    local keepItems = picker and panel.activePage == "home" and picker.filter == "items"
    if type(button) == "string" and not AggeHealBotDB.hovercast and not A.IsWheelKey(button) then button = selectedButton end
    SelectPage("home")
    if buffPane then buffPane:Hide() end
    if toolsPane then toolsPane:Hide() end
    if type(button) == "string" then selectedHoverKey = button; panel.hoverEditor = true
    else selectedButton = button; selectedHoverKey = nil; panel.hoverEditor = false end
    if not picker then
        -- Inline browser, not a second window covering the bindings.
        picker = CreateFrame("Frame", "AggeHealBotSpellPicker", panel.bindings)
        picker:SetSize(390, 454)
        picker:SetPoint("TOPLEFT", 365, -98)
        picker.heading = Text(picker, "", 0, 0)
        picker.heading:ClearAllPoints()
        picker.heading:SetPoint("LEFT", picker, "TOPLEFT", 0, -13.5)
        picker.heading:SetWidth(384)
        picker.heading:SetWordWrap(false)
        picker.showUnlearned = CreateFrame("CheckButton", nil, picker, "UICheckButtonTemplate")
        picker.showUnlearned:SetSize(24, 24)
        picker.showUnlearned:SetPoint("TOPLEFT", 190, -24)
        picker.showUnlearned:SetHitRectInsets(0, -100, 0, 0)
        local unlearnedLabel = picker.showUnlearned:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        unlearnedLabel:SetPoint("LEFT", picker.showUnlearned, "RIGHT", 2, 0)
        unlearnedLabel:SetText("Show unlearned")
        picker.showUnlearned:SetScript("OnClick", function(self)
            A.SetOption("showUnlearned", self:GetChecked())
            picker.page = 1
            Update()
        end)
        picker.showAllRanks = CreateFrame("CheckButton", nil, picker, "UICheckButtonTemplate")
        picker.showAllRanks:SetSize(24, 24)
        picker.showAllRanks:SetPoint("TOPLEFT", 0, -24)
        picker.showAllRanks:SetHitRectInsets(0, -100, 0, 0)
        local rankLabel = picker.showAllRanks:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        rankLabel:SetPoint("LEFT", picker.showAllRanks, "RIGHT", 2, 0)
        rankLabel:SetText("Show all ranks")
        picker.showAllRanks:SetScript("OnClick", function(self)
            A.SetOption("showAllRanks", self:GetChecked())
            picker.page = 1
            Update()
        end)
        picker.showAllRanks:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Show all ranks", 1, 0.82, 0)
            GameTooltip:AddLine("Bind a specific spell rank. Auto uses the highest learned rank. Hiding this list does not change saved rank bindings.", 1, 1, 1, true)
            GameTooltip:Show()
        end)
        picker.showAllRanks:SetScript("OnLeave", function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
        Text(picker, "Search", 0, -67, "GameFontHighlightSmall")
        picker.search = CreateFrame("EditBox", nil, picker, "InputBoxTemplate")
        picker.search:SetSize(323, 25)
        picker.search:SetPoint("TOPLEFT", 60, -60)
        picker.search:SetAutoFocus(false)
        picker.tabs = {}
        local tabX = 0
        for i, item in ipairs({{"suggested", "Suggested", 77}, {"heals", "Heals", 48}, {"buffs", "Buffs", 46},
            {"utility", "Utility", 53}, {"actions", "Actions", 60}, {"items", "Items", 50}, {"all", "All", 32}}) do
            local tab = Button(picker, item[2], item[3], tabX, -96, function()
                picker.filter, picker.page = item[1], 1
                picker:Render()
            end)
            tab.label:ClearAllPoints()
            tab.label:SetPoint("LEFT", 4, 0)
            tab.label:SetPoint("RIGHT", -4, 0)
            tabX = tabX + item[3] + 3
            tab.category = item[1]
            tab:EnableSelectionGlow()
            picker.tabs[i] = tab
        end
        picker.rows = {}
        for i = 1, 9 do
            local row = Button(picker, "", 384, 0, -132 - (i - 1) * 28, function(self)
                local choice = self.choice
                if choice and picker:Save(choice.action, choice.macroName or choice.spell, choice.itemID or choice.spellID, choice.rank) then
                    Update()
                    picker:Render()
                end
            end)
            row:SetSize(384, 27)
            row.fill:SetAtlas("UI-Character-Info-Line-Bounce")
            row.fill:SetVertexColor(0.55, 0.57, 0.62)
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(23, 23)
            row.icon:SetPoint("LEFT", 4, 0)
            row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            row.iconBorder = row:CreateTexture(nil, "OVERLAY")
            row.iconBorder:SetTexture("Interface\\Buttons\\UI-Quickslot2")
            row.iconBorder:SetSize(34, 34)
            row.iconBorder:SetPoint("CENTER", row.icon, "CENTER", 0, 0)
            row.label:ClearAllPoints()
            row.label:SetPoint("LEFT", 35, 0)
            row.label:SetPoint("RIGHT", -76, 0)
            row.label:SetJustifyH("LEFT")
            row.category = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.category:SetPoint("RIGHT", -7, 0)
            row:HookScript("OnEnter", function(self)
                if self.choice and self.choice.macroName then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText(self.choice.label, 1, 0.82, 0)
                    GameTooltip:AddLine(self.choice.duplicate and "Give this macro a unique name in /macro to bind it."
                        or "Runs as written. Use [@mouseover] to cast on the hovered unit.", 1, 1, 1, true)
                    GameTooltip:Show()
                    return
                end
                if not self.choice or not self.choice.unlearned then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(self.choice.label, 1, 0.82, 0)
                GameTooltip:AddLine("Not learned yet", 1, 0.6, 0.3)
                GameTooltip:AddLine("You can bind this now. It stays inactive until you learn the spell.", 1, 1, 1, true)
                GameTooltip:Show()
            end)
            local function HideTip(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
            row:HookScript("OnLeave", HideTip)
            row:HookScript("OnHide", HideTip)
            picker.rows[i] = row
        end
        picker.empty = Text(picker, "No matching spells.", 12, -153)
        picker.pageText = Text(picker, "", 166, -398, "GameFontHighlightSmall")
        local function Page(delta)
            picker.page = math.max(1, math.min(picker.pages, picker.page + delta))
            picker:Render()
        end
        Button(picker, "< Previous", 98, 0, -391, function() Page(-1) end)
        Button(picker, "Next >", 98, 286, -391, function() Page(1) end)
        local function Assign(action)
            picker:Save(action)
            Update()
            picker:Render()
        end
        picker.reset = Button(picker, "Reset this click", 186, 0, -427, function() Assign("default") end)
        picker.disable = Button(picker, "Disable this click", 186, 198, -427, function() Assign("none") end)
        A.StyleSettingsAction(picker.reset, "reset")
        function picker:Save(action, spell, spellID, rank)
            if type(self.button) == "string" then return A.SaveHoverBinding(self.button, action, spell, spellID, rank) end
            return A.SaveBinding(self.prefix, self.button, action, spell, spellID, rank)
        end
        picker:EnableMouseWheel(true)
        picker:SetScript("OnMouseWheel", function(_, delta) Page(-delta) end)
        picker.macroHint = Text(picker, "Use /macro to create macros and [@mouseover] to aim.", 0, -34, "GameFontHighlightSmall")
        function A.RefreshMacroPicker()
            if picker:IsVisible() and (picker.filter == "actions" or picker.filter == "all") then picker:Render() end
        end
        function picker:Render()
            if not self.choices then return end
            local query = self.search:GetText():lower()
            local source = self.filter == "actions" and self.actions or self.choices
            local itemsOnly = self.filter == "items"
            local items
            if itemsOnly or self.filter == "all" then
                items = A.GetConsumableChoices()
                if AggeHealBotDB.suggestConsumables and self:IsVisible() then
                    local ids = A.GetConsumableSuggestions()
                    local suggestedItems = {}
                    for _, id in ipairs(ids) do suggestedItems[id] = true end
                    for _, choice in ipairs(items) do
                        choice.suggested = suggestedItems[choice.itemID]
                    end
                end
                if itemsOnly then source = items end
            end
            self.macroHint:SetShown(self.filter == "actions")
            self.showAllRanks:SetShown(not itemsOnly and self.filter ~= "actions")
            self.showUnlearned:SetShown(not itemsOnly and self.filter ~= "actions")
            if self.filter == "all" then
                source = {}
                for _, choice in ipairs(self.choices) do
                    if not choice.unlearned then source[#source + 1] = choice end
                end
                for _, choice in ipairs(self.actions or {}) do source[#source + 1] = choice end
                for _, choice in ipairs(items) do source[#source + 1] = choice end
                for _, choice in ipairs(self.choices) do
                    if choice.unlearned then source[#source + 1] = choice end
                end
            end
            if self.filter == "actions" or self.filter == "all" then
                if self.filter == "actions" then
                    source = {}
                    for _, choice in ipairs(self.actions) do source[#source + 1] = choice end
                end
                A.AddMacroChoices(source)
            end
            local filtered = {}
            for _, choice in ipairs(source) do
                local suggested = self.filter == "suggested"
                    and (choice.category == "heals" or choice.category == "buffs" or choice.category == "utility")
                if (self.filter == "all" or self.filter == "actions" or suggested or choice.category == self.filter)
                    and (query == "" or choice.label:lower():find(query, 1, true)) then
                    filtered[#filtered + 1] = choice
                end
            end
            for _, tab in ipairs(self.tabs) do tab:Select(tab.category == self.filter) end
            self.pages = math.max(1, math.ceil(#filtered / 9))
            self.page = math.min(self.page, self.pages)
            local current = Current(self.prefix, self.button)
            local keyboard = type(self.button) == "string"
            self.reset:SetShown(keyboard or (self.button ~= nil and AggeHealBotDB.bindings[self.prefix .. self.button] ~= nil))
            for i, row in ipairs(self.rows) do
                row.choice = filtered[(self.page - 1) * 9 + i]
                if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
                if row.choice then
                    local choice = row.choice
                    row:SetText(choice.label)
                    row.icon:SetTexture(choice.icon or 134400)
                    row.category:SetText(choice.macroName and (choice.duplicate and "Duplicate" or "Macro") or choice.suggested and "Suggested" or categoryLabels[choice.category])
                    local color = choice.suggested and categoryColors.heals or categoryColors[choice.category]
                    row.category:SetTextColor(color[1], color[2], color[3])
                    row:SetAlpha(choice.unlearned and 0.45 or 1)
                    local same = current and ((choice.rank and current.rank == choice.rank and current.spellID == choice.spellID)
                        or (not choice.rank and not current.rank and current.spell == choice.spell and current.itemID == choice.itemID and current.macroName == choice.macroName))
                    row:Select(current and current.action == choice.action and same)
                    row:Show()
                else row:Hide() end
            end
            self.empty:SetText(self.filter == "items" and "No matching items." or "No matching spells.")
            self.empty:SetShown(#filtered == 0)
            self.pageText:SetText(self.page .. " / " .. self.pages)
        end
        picker.search:SetScript("OnTextChanged", function() picker.page = 1; picker:Render() end)
        picker.search:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        picker:SetScript("OnHide", function() picker.search:ClearFocus() end)
    end
    picker.prefix, picker.button = A.modifiers[selected].prefix, button
    local keyboard = type(button) == "string"
    picker.heading:SetText("Assign: " .. (keyboard and A.HoverKeyLabel(button) or A.modifiers[selected].label .. A.buttons[button]))
    picker.reset:SetText(keyboard and "Remove this key" or "Reset this click")
    picker.disable:SetText(keyboard and "Disable this key" or "Disable this click")
    picker.choices = A.GetSpellChoices(AggeHealBotDB.showUnlearned, AggeHealBotDB.showAllRanks)
    picker.actions = {}
    local actionIcons = {target = 132212, assist = 132179, togglemenu = 134331, settings = 136243, none = 132156}
    for _, action in ipairs({"target", "assist", "togglemenu", "settings", "none"}) do
        picker.actions[#picker.actions + 1] = {label = A.actionLabels[action], action = action, category = "actions", icon = actionIcons[action]}
    end
    if button == 1 and picker.prefix == "" then
        picker.actions[#picker.actions + 1] = {label = A.actionLabels.watch, action = "watch", category = "actions", icon = 136243}
    end
    if A.CanStartWanding() then
        picker.actions[#picker.actions + 1] = {label = A.actionLabels.wand, action = "wand", category = "actions", icon = 132317}
    end
    picker.filter, picker.page = keepItems and "items" or "suggested", 1
    if not keepItems then picker.search:SetText("") end
    picker:Render()
    picker:Show()
    Update()
end
local function OpenBlessings()
    if not CanShowPaladin() then return end
    SelectPage("paladin")
    if not toolsPane then
        toolsPane = CreateFrame("Frame", "AggeHealBotTools", panel)
        toolsPane:SetSize(732, 451)
        toolsPane:SetPoint("TOPLEFT", 24, -78)
        toolsPane.heading = Text(toolsPane, "", 0, 0)
        toolsPane.description = Text(toolsPane, "", 0, -33, "GameFontHighlightSmall")
        toolsPane.description:SetWidth(720)
        toolsPane.description:SetWordWrap(true)
        toolsPane.message = Text(toolsPane, "", 0, -380, "GameFontHighlightSmall")
        toolsPane.message:SetWidth(720)
        toolsPane.message:SetWordWrap(true)
        toolsPane.rows = {}
        for i = 1, 9 do
            local token = A.paladinClasses[i]
            local row = CreateFrame("Frame", nil, toolsPane)
            row:SetSize(732, 29)
            row:SetPoint("TOPLEFT", 0, -86 - (i - 1) * 32)
            row.class = token
            row.fill = row:CreateTexture(nil, "BACKGROUND")
            row.fill:SetAllPoints()
            row.fill:SetAtlas("UI-Character-Info-Line-Bounce")
            row.fill:SetVertexColor(0.3, 0.3, 0.34, 0.35)
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(18, 18)
            row.icon:SetPoint("LEFT", 14, 0)
            row.icon:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
            local coords = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[token] or classIcons[token]
            row.icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
            row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.label:SetPoint("LEFT", 42, 0)
            row.label:SetWidth(180)
            row.label:SetJustifyH("LEFT")
            row.label:SetWordWrap(false)
            local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
            if color then row.label:SetTextColor(color.r, color.g, color.b) end
            row.dropdown = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
            row.dropdown:SetSize(450, 24)
            row.dropdown:SetPoint("LEFT", 252, 0)
            row.dropdown.Text:SetJustifyH("LEFT")
            row.dropdown:SetDefaultText("Auto")
            row.dropdown:EnableMouseWheel(false)
            row.dropdown:SetupMenu(function(_, root)
                local suggested = (token == "WARRIOR" or token == "ROGUE") and "Might" or "Wisdom"
                for _, choice in ipairs({{"auto", "Auto: " .. suggested}, {"might", "Might"}, {"wisdom", "Wisdom"}, {"kings", "Kings"}, {"off", "Off"}}) do
                    root:CreateRadio(choice[2], function(rule) return A.GetPaladinRule(token) == rule end, function(rule)
                        A.SetPaladinRule(token, rule)
                        toolsPane:Render()
                    end, choice[1])
                end
            end)
            toolsPane.rows[i] = row
        end
        toolsPane.defaults = Button(toolsPane, "Reset blessings", 186, 0, -410, function()
            for _, token in ipairs(A.paladinClasses) do A.SetPaladinRule(token, "auto") end
            toolsPane:Render()
        end)
        toolsPane.defaults:ClearAllPoints()
        toolsPane.defaults:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 24, 13)
        toolsPane:SetScript("OnHide", function(self)
            for _, row in ipairs(self.rows) do row.dropdown:CloseMenu() end
        end)
        function toolsPane:Render()
            local names = LOCALIZED_CLASS_NAMES_MALE or {}
            for i, row in ipairs(self.rows) do
                local token = A.paladinClasses[i]
                row.class = token
                row.label:SetText(names[token] or token)
                row.dropdown:GenerateMenu()
                row:Show()
            end
        end
    end
    toolsPane.heading:SetText("Paladin blessings")
    toolsPane.description:SetText("Choose a blessing for each class. Auto suggests Might for warriors and rogues, Wisdom for everyone else including druids; Kings is a fallback if learned.")
    toolsPane.message:SetText("Single-target blessings; equal or stronger greater blessings count.")
    toolsPane:Render()
    toolsPane:Show()
end
local function OpenBuffRecipients(id, spell)
    local perPage = 20
    if not recipientsPane then
        local view = CreateFrame("Frame", "AggeHealBotBuffRecipients", panel)
        recipientsPane = view
        view:SetSize(732, 490)
        view:SetPoint("TOPLEFT", 24, -78)
        view.heading = Text(view, "", 0, 0)
        Text(view, "Check the players you want to watch. Any roles you chose to skip still apply.", 0, -31, "GameFontHighlightSmall")
        view.rows = {}
        for index = 1, perPage do
            local row = CreateFrame("CheckButton", nil, view, "UICheckButtonTemplate")
            row:SetSize(25, 25)
            row:SetPoint("TOPLEFT", index > 10 and 380 or 0, -84 - ((index - 1) % 10) * 32)
            row:SetHitRectInsets(0, -300, 0, 0)
            row.name = Text(row, "", 30, -5, "GameFontHighlight")
            row.name:SetWidth(305)
            row.name:SetWordWrap(false)
            row:SetScript("OnClick", function(self)
                if self.recipient then self.recipient.selected = self:GetChecked() end
            end)
            view.rows[index] = row
        end
        view.pageText = Text(view, "", 107, -424, "GameFontHighlightSmall")
        view.previous = Button(view, "Previous", 90, 0, -417, function()
            view.page = view.page - 1
            view:Render()
        end)
        view.next = Button(view, "Next", 90, 168, -417, function()
            view.page = view.page + 1
            view:Render()
        end)
        view.apply = Button(view, "Save player list", 170, 0, -457, function()
            if A.SaveBuffRecipients(view.id, view.recipients) then OpenBuffs() end
        end)
        view.back = Button(view, "Back to Watchers", 150, 182, -457, function() OpenBuffs() end)
        function view:Render()
            local pages = math.max(1, math.ceil(#self.recipients / perPage))
            self.page = math.max(1, math.min(self.page, pages))
            self.pageText:SetText(self.page .. " / " .. pages)
            self.pageText:SetShown(pages > 1)
            self.previous:SetShown(pages > 1)
            self.next:SetShown(pages > 1)
            self.previous:SetEnabled(self.page > 1)
            self.next:SetEnabled(self.page < pages)
            for index, row in ipairs(self.rows) do
                local recipient = self.recipients[(self.page - 1) * perPage + index]
                row.recipient = recipient
                row:SetShown(recipient ~= nil)
                if recipient then
                    row.name:SetText(recipient.name)
                    row:SetChecked(recipient.selected)
                end
            end
        end
    end
    recipientsPane.id = id
    recipientsPane.recipients = A.GetBuffRecipients(id)
    recipientsPane.page = 1
    recipientsPane.heading:SetText("Choose players for " .. spell)
    SelectPage("recipients")
    recipientsPane:Render()
end
OpenBuffs = function()
    SelectPage("buffs")
    if picker then picker:Hide() end
    if toolsPane then toolsPane:Hide() end
    if not buffPane then
        buffPane = CreateFrame("Frame", "AggeHealBotBuffSettings", panel)
        buffPane:SetSize(732, 451)
        buffPane:SetPoint("TOPLEFT", 24, -78)
        Text(buffPane, "Watcher priority", 0, 0)
        Text(buffPane, "Out-of-combat left click", 0, -21, "GameFontHighlightSmall")
        local watcherLabels = {cures = "Cures", buffs = "Buffs", food = "Well Fed"}
        local priorityTop, priorityStep = 41, 31
        buffPane.watcherRows = {}
        for index = 1, 3 do
            local row = CreateFrame("Frame", nil, buffPane)
            row:SetSize(218, 28)
            row:SetPoint("TOPLEFT", 0, -priorityTop - (index - 1) * priorityStep)
            local background = row:CreateTexture(nil, "BACKGROUND")
            background:SetAllPoints()
            background:SetColorTexture(0.06, 0.05, 0.04, 0.72)
            row.label = Text(row, "", 10, -8, "GameFontHighlightSmall")
            row.label:SetTextColor(1, 0.95, 0.85)
            local function Move(direction)
                if A.MoveWatcher(row.kind, direction) then buffPane:Render() end
            end
            row.up = PriorityArrow(row, 1, 158, 0, function() Move(-1) end)
            row.down = PriorityArrow(row, -1, 190, 0, function() Move(1) end)
            buffPane.watcherRows[index] = row
        end
        local spellSection = CreateFrame("Frame", nil, buffPane)
        spellSection:SetSize(732, 240)
        SectionRule(spellSection, 732, 0, 0)
        buffPane.buffHeading = Text(spellSection, "Buffs", 0, -13)
        buffPane.cureHeading = Text(spellSection, "Cures", 380, -13)
        buffPane.buffHeading:SetTextColor(0.5, 0.75, 1)
        buffPane.cureHeading:SetTextColor(1, 0.5, 0.4)
        buffPane.rows, buffPane.cureRows = {}, {}
        local spellListTop, spellRowStep = 66, 40
        buffPane.empty = Text(spellSection, "", 0, -spellListTop - 5, "GameFontHighlightSmall")
        buffPane.empty:SetWidth(345)
        buffPane.empty:SetWordWrap(true)
        buffPane.message = Text(buffPane, "", 0, 0, "GameFontHighlightSmall")
        buffPane.message:ClearAllPoints()
        buffPane.message:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 24, 58)
        buffPane.message:SetWidth(720)
        buffPane.message:SetWordWrap(true)
        buffPane.defaults = Button(buffPane, "Reset watcher settings", 210, 0, 0, function() A.ResetWatchers(); buffPane:Render() end)
        A.StyleSettingsAction(buffPane.defaults, "reset")
        buffPane.defaults:ClearAllPoints()
        buffPane.defaults:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 24, 13)
        buffPane.resHeading = Text(buffPane, "Resurrection", 0, -365)
        buffPane.resRule = SectionRule(buffPane, 732, 0, -351)
        buffPane.resHeading:SetTextColor(0.65, 0.85, 1)
        local function WatchCheck(key, label, x, description, y, parent)
            local check = CreateFrame("CheckButton", nil, parent or buffPane, "UICheckButtonTemplate")
            check:SetSize(26, 26)
            check:SetPoint("TOPLEFT", x, y or -390)
            check:SetHitRectInsets(0, -185, 0, 0)
            Text(check, label, 30, -6, "GameFontHighlightSmall"):SetTextColor(1, 0.95, 0.85)
            check:SetScript("OnClick", function(self) A.SetOption(key, self:GetChecked()); Update() end)
            check:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(label, 1, 0.82, 0)
                GameTooltip:AddLine(description, 1, 1, 1, true)
                GameTooltip:Show()
            end)
            check:SetScript("OnLeave", function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
            return check
        end
        buffPane.wellFed = WatchCheck("watchWellFed", "Well Fed watcher", 380,
            "Outside combat, left-click your own frame to eat when Well Fed is missing and food is next.", -41)
        Text(buffPane, "Preferred food", 410, -77, "GameFontHighlightSmall")
        buffPane.foodEmpty = Text(buffPane, "No Well Fed food found", 510, -77, "GameFontHighlightSmall")
        buffPane.foodChoices = {}
        buffPane.food = CreateFrame("DropdownButton", nil, buffPane, "WowStyle1DropdownTemplate")
        buffPane.food:SetSize(228, 24)
        buffPane.food:SetPoint("TOPLEFT", 504, -70)
        buffPane.food:SetupMenu(function(_, root)
            root:SetScrollMode(260)
            local function Add(id, label)
                root:CreateRadio(label, function(value) return (AggeHealBotDB.watchedFood or false) == value end,
                    function(value) A.SetPreferredFood(value); buffPane:Render() end, id)
            end
            Add(false, "Auto")
            for _, food in ipairs(buffPane.foodChoices) do Add(food.itemID, food.label) end
        end)
        buffPane.food:HookScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Preferred food")
            GameTooltip:AddLine("The watcher tries your preferred food first. Auto uses the first food in your bags that grants Well Fed.", 1, 1, 1, true)
            local nextFood = A.ConsumableInfo(A.GetWatchedFood())
            if nextFood then GameTooltip:AddLine("Food selected: " .. nextFood, 0.6, 0.9, 0.7) end
            GameTooltip:Show()
        end)
        local function HideFoodTooltip(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
        buffPane.food:HookScript("OnLeave", HideFoodTooltip)
        buffPane.food:HookScript("OnHide", function(self) self:CloseMenu(); HideFoodTooltip(self) end)
        buffPane.combatCures = WatchCheck("combatCures", "Combat cure alerts", 380,
            "Show combat cure alerts and the cure shortcut when debuff data is readable. In combat, use the shortcut you assigned in Home. Automatic left-click cure priority runs outside combat.", -34, spellSection)
        buffPane.combatCures:SetHitRectInsets(0, -110, 0, 0)
        panel.combatCures = buffPane.combatCures
        buffPane.watchPets = WatchCheck("watchPets", "Cure pets", 555,
            "Include friendly pets in cure watching. Pet click-healing works with this off. Off by default.", -34, spellSection)
        buffPane.watchPets:SetHitRectInsets(0, -80, 0, 0)
        buffPane.modifierWatchers = WatchCheck("watcherModifiers", "Use buff bindings", 0,
            "Keep watcher icons and glows visible while holding Shift, Ctrl or Alt. If a missing buff already has a binding, the reminder shows that shortcut and leaves your left-click spell in place. Off by default.", -34, spellSection)
        buffPane.modifierWatchers:SetHitRectInsets(0, -130, 0, 0)
        buffPane.buffPets = WatchCheck("buffPets", "Buff pets", 175,
            "Watch pet-compatible buffs such as Thorns on friendly pets. Requires Buff watcher. Player recipient filters apply separately. Off by default.", -34, spellSection)
        buffPane.buffPets:SetHitRectInsets(0, -75, 0, 0)
        buffPane.resurrection = WatchCheck("resurrectionWatch", "Resurrection watcher", 0,
            "Offer resurrection on dead friendly players. Resurrection takes priority over cures and buffs. On by default. Turning this off also disables the optional resurrection watchers.")
        buffPane.resurrection:SetHitRectInsets(0, -145, 0, 0)
        buffPane.jumperCables = WatchCheck("jumperCableWatch", "Jumper Cables", 190,
            "Offer ready, equipped Jumper Cables on dead friendly players outside combat when you have no regular resurrection spell for that frame. Off by default.")
        buffPane.jumperCables:SetHitRectInsets(0, -120, 0, 0)
        buffPane.combatRes = WatchCheck("combatResurrection", "Combat resurrection", 380,
            "Include learned combat resurrection spells. These may consume reagents. Requires Resurrection watcher. Off by default.")
        AddDisabledHelp(buffPane.combatCures, buffPane, "Combat cure alerts", "Enable Cure watcher on Home to use this option.", 110)
        AddDisabledHelp(buffPane.watchPets, buffPane, "Cure pets", "Enable Cure watcher on Home to use this option.", 80)
        AddDisabledHelp(buffPane.buffPets, buffPane, "Buff pets", "Enable Buff watcher on Home to use this option.", 75)
        AddDisabledHelp(buffPane.combatRes, buffPane, "Combat resurrection", "Enable Resurrection watcher to use this option.", 185)
        AddDisabledHelp(buffPane.jumperCables, buffPane, "Jumper Cables", "Enable Resurrection watcher to use this option.", 120)
        buffPane.resSpells = {}
        for index, x in ipairs({0, 380}) do
            local row = CreateFrame("Frame", nil, buffPane)
            row:SetSize(352, 78)
            row:SetPoint("TOPLEFT", x, -430)
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(26, 26)
            row.icon:SetPoint("TOPLEFT", 4, -3)
            row.name = Text(row, "", 40, -3, "GameFontHighlightSmall")
            row.note = Text(row, "", 40, -23, "GameFontHighlightSmall")
            row.rank = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
            row.rank:SetSize(300, 24)
            row.rank:SetPoint("TOPLEFT", 40, -44)
            row.rank:SetDefaultText("Auto (highest learned)")
            row.rank:SetupMenu(function(_, root)
                for _, choice in ipairs(A.GetResurrectionRankChoices(index == 2)) do
                    root:CreateRadio(choice.label,
                        function(value) return A.GetResurrectionRank(index == 2) == value end,
                        function(value) A.SetResurrectionRank(index == 2, value); buffPane:Render() end, choice.value)
                end
            end)
            buffPane.resSpells[index] = row
        end
        buffPane:SetScript("OnHide", function(self)
            for _, row in ipairs(self.resSpells) do row.rank:CloseMenu() end
            for _, row in ipairs(self.rows) do if row.scope then row.scope:CloseMenu() end end
        end)
        local function RenderList(kind, rows, x, list)
            for index, entry in ipairs(list) do
                local row = rows[index]
                if not row then
                    row = CreateFrame("Frame", nil, spellSection)
                    row:SetSize(352, spellRowStep - 1)
                    row:SetPoint("TOPLEFT", x, -spellListTop - (index - 1) * spellRowStep)
                    local fill = row:CreateTexture(nil, "BACKGROUND")
                    fill:SetAllPoints()
                    fill:SetAtlas("UI-Character-Info-Line-Bounce")
                    fill:SetVertexColor(0.3, 0.3, 0.34, 0.35)
                    row.check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
                    row.check:SetSize(26, 26)
                    row.check:SetPoint("LEFT", 0, 0)
                    row.check:SetScript("OnClick", function(button)
                        if kind == "cures" and not AggeHealBotDB.cureWatch then return end
                        A.SetBuffWatchEnabled(row.id, button:GetChecked(), kind)
                        buffPane:Render()
                    end)
                    row.icon = row:CreateTexture(nil, "ARTWORK")
                    row.icon:SetSize(26, 26)
                    row.icon:SetPoint("LEFT", 32, 0)
                    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                    row.name = Text(row, "", 66, -5, "GameFontHighlightSmall")
                    row.name:SetWidth(218)
                    row.note = Text(row, "", 66, -23, "GameFontHighlightSmall")
                    row.note:SetWidth(218)
                    if kind == "buffs" then
                        row.note:SetWidth(76)
                        row.scope = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
                        row.scope:SetSize(122, 24)
                        row.skipNote = Text(row, "", 166, -29, "GameFontHighlightSmall")
                        row.skipNote:SetWidth(118)
                        row.skipNote:SetWordWrap(false)
                        row.scope:SetSelectionText(function() return row.scopeLabel end)
                        row.scope:SetupMenu(function(_, root)
                            if root.SetScrollMode then root:SetScrollMode(300) end
                            local function AddMode(menu, mode, label, help, caption)
                                if not row.selfOnly and row.targetMode == mode then row.scopeLabel = caption or label end
                                local item = menu:CreateRadio(label, function(value) return row.targetMode == value end,
                                    function(value) A.SetBuffTargetMode(row.id, value); buffPane:Render() end, mode)
                                if help then
                                    item:SetTooltip(function(tooltip)
                                        GameTooltip_SetTitle(tooltip, label)
                                        GameTooltip_AddNormalLine(tooltip, help, true)
                                    end)
                                end
                            end
                            root:CreateTitle("Watch this buff on")
                            AddMode(root, "everyone", "Everyone")
                            AddMode(root, "self", "Only me")
                            root:CreateRadio("Specific players...", function() return row.targetMode == "selected" end, function()
                                OpenBuffRecipients(row.id, row.spell)
                            end)
                            if row.targetMode == "selected" then row.scopeLabel = "Player list" end
                            local roleMenu = root:CreateButton("By group role")
                            for _, choice in ipairs(A.buffTargetRoles) do
                                AddMode(roleMenu, choice[1], choice[2], "Matches the role assigned in your party or raid.")
                            end
                            local classMenu = root:CreateButton("By class")
                            for _, token in ipairs(A.paladinClasses) do
                                AddMode(classMenu, "class:" .. token, BuffClassLabel(token))
                            end
                            local groupMenu = root:CreateButton("By play style")
                            local powerMenu = root:CreateButton("By power type")
                            for _, choice in ipairs(A.buffTargetGroups) do
                                local classes = A.buffTargetClasses[choice[1]]
                                if classes then
                                    local names = {}
                                    for _, token in ipairs(classes) do names[#names + 1] = BuffClassLabel(token) end
                                    local help = table.concat(names, ", ")
                                    AddMode(groupMenu, choice[1], choice[2], help .. ".")
                                    AddMode(groupMenu, A.buffTargetDruidModes[choice[1]], choice[2] .. " + Druids",
                                        help .. ", plus Druids in any form.", choice[2] .. " + Druid")
                                else
                                    AddMode(powerMenu, choice[1], choice[2], "Matches the player's current power type. Forms and stances can change it.")
                                end
                            end
                            root:CreateDivider()
                            root:CreateTitle("Skip these group roles")
                            for _, choice in ipairs(A.buffTargetRoles) do
                                local item = root:CreateCheckbox(choice[2],
                                    function(mode) return A.IsBuffRoleExcluded(row.id, mode) end,
                                    function(mode)
                                        A.SetBuffRoleExcluded(row.id, mode, not A.IsBuffRoleExcluded(row.id, mode))
                                        buffPane:Render()
                                    end, choice[1])
                                item:SetTooltip(function(tooltip)
                                    GameTooltip_SetTitle(tooltip, "Skip " .. choice[2])
                                    GameTooltip_AddNormalLine(tooltip,
                                        "Skip players assigned this role even if they match your choice above.", true)
                                end)
                            end
                        end)
                        row.scope:HookScript("OnEnter", function(self)
                            if not row.skippedRoles or #row.skippedRoles == 0 then return end
                            GameTooltip:SetOwner(self, "ANCHOR_TOP")
                            GameTooltip:SetText("Watch on " .. row.scopeLabel)
                            GameTooltip:AddLine("Skip " .. table.concat(row.skippedRoles, ", "), 1, 1, 1, true)
                            GameTooltip:Show()
                        end)
                        row.scope:HookScript("OnLeave", function(self)
                            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
                        end)
                        row.scope:SetScript("OnHide", function(self) self:CloseMenu() end)
                    end
                    row.up = PriorityArrow(row, 1, 292, -8, function() A.MoveBuffWatch(row.id, -1, kind); buffPane:Render() end)
                    row.down = PriorityArrow(row, -1, 324, -8, function() A.MoveBuffWatch(row.id, 1, kind); buffPane:Render() end)
                    rows[index] = row
                end
                row.id = entry.id
                row.spell = entry.name
                local active = kind ~= "cures" or AggeHealBotDB.cureWatch
                row:SetAlpha(active and 1 or 0.4)
                row.check:SetEnabled(active)
                row.check:SetChecked(entry.enabled)
                row.icon:SetTexture(entry.icon)
                row.icon:SetDesaturated(not active)
                row.icon:SetAlpha(entry.enabled and entry.learned and 1 or 0.4)
                row.name:SetText(entry.name)
                if row.scope then row.name:SetWidth(92) end
                local note = not entry.enabled and "Off" or entry.learned and ("Priority " .. index) or "Not learned yet"
                if row.scope then
                    row.targetMode = entry.targetMode
                    row.selfOnly = entry.selfOnly
                    row.skippedRoles = {}
                    for _, choice in ipairs(A.buffTargetRoles) do
                        if A.IsBuffRoleExcluded(row.id, choice[1]) then
                            row.skippedRoles[#row.skippedRoles + 1] = choice[1] == "dps" and "DPS" or choice[2]:lower()
                        end
                    end
                    row.scopeLabel = entry.selfOnly and "Self only" or "Everyone"
                    local skipCount = #row.skippedRoles
                    row.scope:ClearAllPoints()
                    row.scope:SetPoint("LEFT", 162, skipCount > 0 and 5 or 0)
                    row.skipNote:SetText(skipCount == 1 and ("Skip " .. row.skippedRoles[1]) or ("Skip " .. skipCount .. " roles"))
                    row.skipNote:SetShown(skipCount > 0)
                    row.scope:SetDefaultText(row.scopeLabel)
                    row.scope:GenerateMenu()
                    row.scope:SetEnabled(not entry.selfOnly)
                    row.scope:SetAlpha(entry.selfOnly and 0.5 or 1)
                    note = ""
                end
                if kind == "cures" and entry.enabled and entry.learned then
                    note = (AggeHealBotDB.cureWatchRules and ("Priority " .. index) or "Default") .. " - " .. (entry.kinds or "")
                end
                row.note:SetText(note)
                if row.scope then
                    row.name:ClearAllPoints()
                    row.name:SetPoint("LEFT", row, "LEFT", 66, 0)
                    row.name:SetWordWrap(true)
                    row.name:SetAlpha(entry.enabled and entry.learned and 1 or 0.55)
                end
                row.up:SetAvailable(active and index > 1)
                row.down:SetAvailable(active and index < #list)
                row:Show()
            end
            for index = #list + 1, #rows do rows[index]:Hide() end
        end
        function buffPane:Render()
            local isPaladin = A.GetPlayerClass() == "PALADIN"
            self.modifierWatchers:SetChecked(AggeHealBotDB.watcherModifiers)
            self.buffPets:SetChecked(AggeHealBotDB.buffPets)
            self.buffPets:SetShown(not isPaladin)
            self.buffPets:SetEnabled(AggeHealBotDB.smartBuffs)
            self.buffPets:SetAlpha(AggeHealBotDB.smartBuffs and 1 or 0.45)
            self.buffPets.disabledHelp:SetShown(not isPaladin and not AggeHealBotDB.smartBuffs)
            self.watchPets:SetChecked(AggeHealBotDB.watchPets)
            self.watchPets:SetEnabled(AggeHealBotDB.cureWatch)
            self.watchPets:SetAlpha(AggeHealBotDB.cureWatch and 1 or 0.45)
            self.watchPets.disabledHelp:SetShown(not AggeHealBotDB.cureWatch)
            self.combatCures:SetChecked(AggeHealBotDB.combatCures)
            self.combatCures:SetEnabled(AggeHealBotDB.cureWatch)
            self.combatCures:SetAlpha(AggeHealBotDB.cureWatch and 1 or 0.45)
            self.combatCures.disabledHelp:SetShown(not AggeHealBotDB.cureWatch)
            local buffs, cures = A.GetBuffWatchList(), A.GetCureWatchList()
            RenderList("buffs", self.rows, 0, buffs)
            RenderList("cures", self.cureRows, 380, cures)
            local watchWellFed = AggeHealBotDB.watchWellFed
            local priorityCount = watchWellFed and 3 or 2
            local spellSectionTop = priorityTop + (priorityCount - 1) * priorityStep + 28 + 12
            spellSection:ClearAllPoints()
            spellSection:SetPoint("TOPLEFT", self, "TOPLEFT", 0, -spellSectionTop)
            local resY = spellSectionTop + spellListTop + math.max(#buffs, #cures, 1) * spellRowStep + 16
            self.resRule:ClearAllPoints()
            self.resRule:SetPoint("TOPLEFT", self, "TOPLEFT", 0, -resY + 13)
            self.resHeading:ClearAllPoints()
            self.resHeading:SetPoint("TOPLEFT", 0, -resY)
            for index, check in ipairs({self.resurrection, self.combatRes}) do
                check:ClearAllPoints()
                check:SetPoint("TOPLEFT", (index - 1) * 380, -resY - 25)
                self.resSpells[index]:ClearAllPoints()
                self.resSpells[index]:SetPoint("TOPLEFT", (index - 1) * 380, -resY - 62)
            end
            self.jumperCables:ClearAllPoints()
            self.jumperCables:SetPoint("TOPLEFT", 190, -resY - 25)
            local shown = 0
            for _, kind in ipairs(A.GetWatcherOrder()) do
                if kind ~= "food" or watchWellFed then
                    shown = shown + 1
                    local row = self.watcherRows[shown]
                    row.kind = kind
                    row.label:SetText(shown .. ". " .. watcherLabels[kind])
                    row.up:SetAvailable(shown > 1)
                    row.down:SetAvailable(shown < priorityCount)
                    row:Show()
                end
            end
            for index = shown + 1, #self.watcherRows do self.watcherRows[index]:Hide() end
            self.wellFed:SetChecked(AggeHealBotDB.watchWellFed)
            local foodChoices = A.GetConsumableChoices(true)
            local preferred = AggeHealBotDB.watchedFood
            if preferred then
                local found = false
                for _, item in ipairs(foodChoices) do
                    if item.itemID == preferred then found = true; break end
                end
                if not found then
                    local label = A.ConsumableInfo(preferred)
                    if label then foodChoices[#foodChoices + 1] = {itemID = preferred, label = label .. " (not in bags)"} end
                end
            end
            self.foodChoices = foodChoices
            self.foodEmpty:SetShown(#foodChoices == 0)
            self.food:SetShown(#foodChoices > 0)
            if #foodChoices > 0 then self.food:GenerateMenu() end
            local buffLabel = isPaladin and "Blessings" or "Buffs"
            self.buffHeading:SetText(buffLabel .. (AggeHealBotDB.smartBuffs and "" or " (off)"))
            self.cureHeading:SetText(AggeHealBotDB.cureWatch and "Cures" or "Cures (off)")
            self.cureHeading:SetAlpha(AggeHealBotDB.cureWatch and 1 or 0.4)
            if isPaladin then
                self.empty:SetText("Choose which blessing to watch for each class.")
            else
                self.empty:SetText(#buffs > 0 and "" or "This class has no automatic buff-watch list.")
            end
            self.resurrection:SetChecked(AggeHealBotDB.resurrectionWatch)
            self.jumperCables:SetChecked(AggeHealBotDB.jumperCableWatch)
            self.jumperCables:SetEnabled(AggeHealBotDB.resurrectionWatch)
            self.jumperCables:SetAlpha(AggeHealBotDB.resurrectionWatch and 1 or 0.45)
            self.jumperCables.disabledHelp:SetShown(not AggeHealBotDB.resurrectionWatch)
            self.combatRes:SetChecked(AggeHealBotDB.combatResurrection)
            self.combatRes:SetEnabled(AggeHealBotDB.resurrectionWatch)
            self.combatRes:SetAlpha(AggeHealBotDB.resurrectionWatch and 1 or 0.45)
            self.combatRes.disabledHelp:SetShown(not AggeHealBotDB.resurrectionWatch)
            for index, row in ipairs(self.resSpells) do
                local name, icon, learned = A.GetResurrectionSpell(index == 2)
                row:SetShown(name ~= nil)
                row.icon:SetTexture(icon)
                row.icon:SetAlpha(learned and 1 or 0.4)
                row.name:SetText(name or "")
                row.note:SetText(not learned and "Not learned yet" or index == 2 and "May use reagents" or "Outside combat; no reagents")
                local enabled = name ~= nil and AggeHealBotDB.resurrectionWatch and (index == 1 or AggeHealBotDB.combatResurrection)
                row.rank:SetEnabled(enabled)
                row.rank:SetAlpha(enabled and 1 or 0.45)
                row.rank:GenerateMenu()
            end
            self.message:SetText(InCombatLockdown() and "Saved. Changes apply after combat." or "Resurrection stays first. Cure defaults follow debuff order until customized. Unlearned spells activate when trained.")
        end
    end
    buffPane:Render()
    buffPane:Show()
end
FitEditor = function(host)
    if not panel or panel.embeddedHost ~= host then return end
    local width, height = host:GetWidth(), host:GetHeight()
    if width > 0 and height > 0 then panel:SetScale(math.min(1, width / 780, height / panel:GetHeight())) end
end
local function PlaceEditor(host)
    panel.embeddedHost = host
    panel:SetParent(host or UIParent)
    panel:ClearAllPoints()
    if host then panel:SetPoint("CENTER", host, "CENTER", 0, 0)
    else panel:SetPoint("CENTER") end
    panel:SetScale(1)
    panel:SetFrameStrata(host and host:GetFrameStrata() or "DIALOG")
    panel:SetToplevel(not host)
    panel:SetMovable(not host)
    panel:SetClampedToScreen(not host)
    -- The native Options window supplies its own frame and close controls.
    for _, key in ipairs({"NineSlice", "TitleContainer", "CloseButton", "Bg", "TopTileStreaks", "done"}) do
        local region = panel[key]
        if region then
            if host then region:Hide() else region:Show() end
        end
    end
    for i = #UISpecialFrames, 1, -1 do
        if UISpecialFrames[i] == "AggeHealBotSettings" then table.remove(UISpecialFrames, i) end
    end
    if host then FitEditor(host)
    else tinsert(UISpecialFrames, "AggeHealBotSettings") end
end
function A.CloseOptions()
    if not panel then return end
    -- The addon-owned frame can close during combat. HideUIPanel's stock
    -- combat guard must not leave our editor stuck open via its inherited X.
    panel:Hide()
    if panel.embeddedHost and not InCombatLockdown() and HideUIPanel then
        local root = SettingsPanel and SettingsPanel:IsShown() and SettingsPanel
            or InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() and InterfaceOptionsFrame
        if root then HideUIPanel(root) end
    end
end
function A.ShowOptions(host)
    if not host and panel and panel.embeddedHost and panel.embeddedHost:IsVisible() then host = panel.embeddedHost end
    if not panel then
        panel = CreateFrame("Frame", "AggeHealBotSettings", UIParent, "PortraitFrameTemplate")
        local close = panel.CloseButton or _G.AggeHealBotSettingsCloseButton
        if close then close:SetScript("OnClick", A.CloseOptions) end
        A.StyleSettingsWindow(panel, "AggeHealBot")
        local resetY = 582
        panel:SetSize(780, resetY + 98)
        panel:SetPoint("CENTER")
        panel:SetFrameStrata("DIALOG")
        panel:SetClampedToScreen(true)
        panel:EnableMouse(true)
        panel:SetScript("OnMouseDown", function(self)
            if not self.embeddedHost then self:Raise() end
        end)
        panel:SetMovable(true)
        panel:RegisterForDrag("LeftButton")
        panel:SetScript("OnDragStart", function(self) if not self.embeddedHost then self:StartMoving() end end)
        panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
        tinsert(UISpecialFrames, "AggeHealBotSettings")
        panel.home = CreateFrame("Frame", nil, panel)
        panel.home:SetSize(780, 648)
        panel.home:SetPoint("TOPLEFT", 0, -32)
        panel.bindings = CreateFrame("Frame", nil, panel.home)
        panel.bindings:SetSize(780, 612)
        panel.bindings:SetPoint("TOPLEFT", panel.home, "TOPLEFT", 0, 0)
        panel.advanced = CreateFrame("Frame", nil, panel)
        panel.advanced:SetSize(780, 648)
        panel.advanced:SetPoint("TOPLEFT", 0, -32)
        Text(panel.advanced, "Frame integration", 24, -51)
        Text(panel.home, "Mode", 25, -49, "GameFontHighlightSmall")
        panel.frameMode = CreateFrame("DropdownButton", nil, panel.home, "WowStyle1DropdownTemplate")
        panel.frameMode:SetPoint("TOPLEFT", 69, -40)
        panel.frameMode:SetSize(162, 26)
        panel.frameMode:SetupMenu(function(_, root)
            for _, mode in ipairs({{"Blizzard frames", false}, {"Custom frames", true}}) do
                root:CreateRadio(mode[1], function(custom)
                    local choice = panel.pendingFrameMode
                    if choice == nil then choice = A.IsCustomFrameMode() end
                    return choice == custom
                end, function(custom) panel.pendingFrameMode = custom; Update() end, mode[2])
            end
        end)
        panel.editCustomLayout = Button(panel.advanced, "Edit custom layout", 153, 607, -47, function()
            if A.OpenCustomLayoutEditor() then A.CloseOptions() end
        end)
        AddDisabledHelp(panel.editCustomLayout, panel.advanced, "Edit custom layout", "Available after combat ends.")
        for _, line in ipairs({-145, -253, -355, -429}) do SectionRule(panel.advanced, 732, 24, line) end
        Text(panel.advanced, "Interaction", 24, -158)
        Text(panel.advanced, "Wanding", 24, -267)
        Text(panel.advanced, "Blizzard controls", 24, -370)
        Text(panel.advanced, "Debug", 24, -444)
        Text(panel.advanced, "Consumables", 404, -444)
        panel.advancedReset = Button(panel.advanced, "Reset advanced settings", 210, 0, 0, function()
            A.ResetAdvancedOptions()
            Update()
        end)
        panel.advancedReset:ClearAllPoints()
        panel.advancedReset:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 24, 13)
        A.StyleSettingsAction(panel.advancedReset, "reset")
        local resetDialog = "AGGEHEALBOT_RESET_EVERYTHING"
        StaticPopupDialogs[resetDialog] = {
            text = "Reset all AggeHealBot settings and bindings for this character? This also resets watchers and the minimap icon position, then reloads the UI.",
            button1 = "Reset everything",
            button2 = CANCEL or "Cancel",
            OnAccept = function()
                if InCombatLockdown() then return end
                -- Reload to discard live secure bindings and cached state as well.
                wipe(AggeHealBotDB)
                ReloadUI()
            end,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
        }
        panel.fullReset = Button(panel.advanced, "Reset everything", 155, 0, 0, function()
            if not InCombatLockdown() then StaticPopup_Show(resetDialog) end
        end)
        panel.fullReset:ClearAllPoints()
        panel.fullReset:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 244, 13)
        A.StyleSettingsAction(panel.fullReset, "reset")
        panel.nav = {}
        local pages = {
            {"home", "Home", function() OpenPicker(selectedButton) end},
            {"buffs", "Watchers", OpenBuffs},
            {"paladin", "Paladin", OpenBlessings},
            {"advanced", "Advanced", function() SelectPage("advanced") end},
            {"whatsNew", "What's New", OpenWhatsNew},
        }
        for index, entry in ipairs(pages) do
            panel.nav[entry[1]] = PageTab(panel, entry[2], index, entry[3])
        end
        local divider = panel.bindings:CreateTexture(nil, "BACKGROUND")
        divider:SetColorTexture(0.65, 0.45, 0.2, 0.45)
        divider:SetWidth(1)
        divider:SetPoint("TOPLEFT", panel.bindings, "TOPLEFT", 349, -81)
        divider:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 349, 43)
        local function Check(key, label, x, y, description, inverted, parent)
            local check = CreateFrame("CheckButton", nil, parent or panel.home, "UICheckButtonTemplate")
            check:SetPoint("TOPLEFT", x, y)
            -- Include the label in the hover/click area without stretching the
            -- stock checkbox artwork or overlapping adjacent rows.
            check:SetHitRectInsets(0, -124, 2, 2)
            local text = check:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            text:SetPoint("LEFT", check, "RIGHT", 2, 0)
            text:SetText(label)
            check:SetScript("OnClick", function(self)
                local value = self:GetChecked()
                if inverted then value = not value end
                A.SetOption(key, value)
                Update()
            end)
            check:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(label, 1, 0.82, 0)
                GameTooltip:AddLine(description, 1, 1, 1, true)
                GameTooltip:Show()
            end)
            local function HideTip(self)
                if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            end
            check:SetScript("OnLeave", HideTip)
            check:SetScript("OnHide", HideTip)
            return check
        end
        panel.buffs = Check("smartBuffs", "Buff watcher", 18, -37,
            "Prioritize missing class buffs and known rank upgrades on plain left-click outside combat. Below 90% health, your assigned heal takes priority over buffs. The icon and glow show the next buff; an unavailable spell is dimmed.")
        panel.cures = Check("cureWatch", "Cure watcher", 182, -37,
            "Prioritize a learned cure on plain left-click when a removable debuff is present. Runs outside combat while aura data is readable.")
        panel.player = Check("playerFrame", "Player frame", 24, -75,
            "Use AggeHealBot on your player frame. Shift + middle-click opens the settings by default.", false, panel.advanced)
        panel.target = Check("targetFrame", "Target frame", 404, -75,
            "Use AggeHealBot on the target frame. Target of target has its own setting.", false, panel.advanced)
        panel.targetOfTarget = Check("targetOfTargetFrame", "Target of target", 404, -109,
            "Use AggeHealBot on the target-of-target frame independently of the target frame.", false, panel.advanced)
        panel.focus = Check("focusFrame", "Focus frame", 24, -109,
            "Use AggeHealBot on the focus frame.", false, panel.advanced)
        panel.targetOnCast = Check("targetOnCast", "Target on cast", 404, -182,
            "Select the friendly unit you click when using a spell binding, including buff, cure and resurrection clicks. Off by default. This changes your current target; failed casts in combat can still select the clicked unit.", false, panel.advanced)
        panel.minimap = Check("showMinimap", "Minimap icon", 18, -73,
            "Show AggeHealBot's spellbook icon beside the minimap for quick access to settings. Drag it around the minimap to move it. On by default.")
        panel.showTooltip = Check("showTooltip", "Replace tooltip", 24, -182,
            "Use AggeHealBot's tooltip in the HUD tooltip area when hovering a supported frame showing a player. Turn off to show only Blizzard's tooltip. On by default.", false, panel.advanced)
        panel.rightClickMenu = Check("rightClickMenu", "Override rightclick", 24, -216,
            "Use your assigned plain right-click binding instead of the native unit menu on player, target and focus frames. On by default. Turn this off to open the unit menu instead. Party and raid frames always use their assigned bindings; modifier bindings are unchanged.", true, panel.advanced)
        panel.stopWanding = Check("stopWanding", "Stop wanding first", 24, -291,
            "Enable this setting, click Copy wand macro and press Ctrl+C. Open /macro, create a new macro, paste the text and drag it onto your action bar. Bind it to your wand key. Use that macro or the Start wanding action to start Shoot. Your next spell binding stops the wand. Press again to cast. Changes apply after combat. Off by default.", false, panel.advanced)
        panel.copyWandMacro = AddCopyPopup(panel.advanced,
            Button(panel.advanced, "Copy wand macro", 152, 195, -291), 334, 94, A.GetWandMacroText, "LEFT")
        Text(panel.advanced, "Start Shoot with the copied macro or the Start wanding binding.", 24, -328, "GameFontHighlightSmall")
        panel.raidControls = Check("hideRaidControls", "Hide raid controls", 404, -394,
            "Hide Blizzard's group-control side panel and tab while in a raid. Raid unit frames stay visible. On by default.", false, panel.advanced)
        panel.partyControls = Check("hidePartyControls", "Hide party controls", 24, -394,
            "Hide Blizzard's group-control side panel and tab while outside a raid, including raid-style party frames. Party unit frames stay visible. On by default.", false, panel.advanced)
        panel.blizzardControls = {panel.player, panel.target, panel.focus, panel.targetOfTarget, panel.partyControls, panel.raidControls}
        for _, control in ipairs({panel.player, panel.target, panel.focus, panel.targetOfTarget}) do
            AddDisabledHelp(control, panel.advanced, "Blizzard frames only",
                "Use Edit custom layout in Advanced to show or hide custom frame groups.", 124)
        end
        for _, control in ipairs({panel.partyControls, panel.raidControls}) do
            AddDisabledHelp(control, panel.advanced, "Blizzard frames only",
                "On the Home tab, choose Blizzard frames under Mode and save to use this setting.", 124)
        end
        panel.paladinDebug = Check("showPaladinDebug", "Preview Paladin tab", 24, -468,
            "Show the Paladin tab on other classes for testing. Off by default.", false, panel.advanced)
        panel.suggestConsumables = Check("suggestConsumables", "Suggest bag buffs", 404, -468,
            "Mark supported scrolls and elixirs as Suggested in the Home item picker when their buffs are missing.", false, panel.advanced)
        panel.hovercast = Check("hovercast", "Hovercast", 182, -109,
            "Use keyboard shortcuts while hovering supported unit frames. Off by default. Scroll wheel bindings work independently.")
        -- Keep Home options in a single toolbar, above both binding columns.
        local optionsStrip = panel.home:CreateTexture(nil, "BACKGROUND")
        optionsStrip:SetPoint("TOPLEFT", 18, -34)
        optionsStrip:SetSize(744, 39)
        optionsStrip:SetColorTexture(0.025, 0.035, 0.045, 0.4)
        local rule = panel.home:CreateTexture(nil, "BORDER")
        rule:SetPoint("TOPLEFT", 18, -81)
        rule:SetSize(744, 1)
        rule:SetColorTexture(0.65, 0.45, 0.2, 0.45)
        for index, check in ipairs({panel.buffs, panel.cures, panel.minimap, panel.hovercast}) do
            check:ClearAllPoints()
            check:SetPoint("TOPLEFT", 242 + (index - 1) * 128, -37)
            check:SetHitRectInsets(0, -90, 2, 2)
        end
        panel.modifierTitle = Text(panel.bindings, "MODIFIERS", 24, -137, "GameFontHighlightSmall")
        panel.mouseMode = Button(panel.bindings, "Mouse bindings", 155, 24, -98, function() OpenPicker(selectedButton) end)
        panel.mouseMode:EnableSelectionGlow()
        panel.bindingMode = Button(panel.bindings, "Scroll wheel", 155, 184, -98, function()
            panel.hoverEditor = not panel.hoverEditor
            panel.identifier:Stop()
            if panel.hoverEditor then
                local keys = A.GetHoverKeys()
                if keys[1] then
                    local key = keys[1]
                    for _, eligible in ipairs(keys) do if eligible == selectedHoverKey then key = eligible; break end end
                    OpenPicker(key)
                else Update() end
            else OpenPicker(selectedButton) end
        end)
        panel.bindingMode:EnableSelectionGlow()
        panel.hoverKeys = A.CreateHoverKeyEditor(panel.bindings, Button, Text, OpenPicker, Update)
        panel.hoverKeys:ClearAllPoints()
        panel.hoverKeys:SetPoint("TOPLEFT", 24, -145)
        panel.tabs = {}
        local labels = {"None", "Shift", "Ctrl", "Alt", "Ctrl+Shift", "Alt+Shift", "Alt+Ctrl", "All 3"}
        for i, label in ipairs(labels) do
            panel.tabs[i] = Button(panel.bindings, label, 75, 24 + ((i - 1) % 4) * 78, -157 - math.floor((i - 1) / 4) * 30, function()
                selected = i
                OpenPicker(selectedButton)
            end)
            panel.tabs[i]:EnableSelectionGlow()
        end
        panel.mouse = A.CreateMouseBindings(panel.bindings, OpenPicker, function(button, index)
            GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
            GameTooltip:SetText(A.modifiers[selected].label .. A.buttons[index], 1, 0.82, 0)
            GameTooltip:AddLine(Value(Current(A.modifiers[selected].prefix, index)), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.mouse:SetPoint("TOPLEFT", 24, -268)
        panel.identifier = A.CreateButtonIdentifier(panel.mouse, Button, function(number, prefix)
            if not A.RememberMouseButton(number) then return end
            for index, mod in ipairs(A.modifiers) do if mod.prefix == prefix then selected = index; break end end
            OpenPicker(number)
        end, OpenPicker, function(owner, number)
            GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
            GameTooltip:SetText(A.modifiers[selected].label .. A.buttons[number], 1, 0.82, 0)
            GameTooltip:AddLine(Value(Current(A.modifiers[selected].prefix, number)), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.identifier.identify:ClearAllPoints()
        panel.identifier.identify:SetPoint("TOPLEFT", panel.bindings, "TOPLEFT", 24, -230)
        panel.identifier.identify:SetSize(155, 27)
        panel.addMouseButton = CreateFrame("DropdownButton", nil, panel.bindings, "WowStyle1DropdownTemplate")
        panel.addMouseButton:SetPoint("TOPLEFT", 184, -230)
        panel.addMouseButton:SetSize(155, 27)
        panel.addMouseButton:SetDefaultText("Add button...")
        panel.addMouseButton:SetupMenu(function(_, root)
            if root.SetScrollMode then root:SetScrollMode(300) end
            for number = 6, 12 do
                root:CreateRadio(A.buttons[number], function() return false end, function(value)
                    if A.RememberMouseButton(value) then OpenPicker(value) end
                end, number)
            end
        end)
        panel.addMouseButton:SetScript("OnHide", function(self) self:CloseMenu() end)
        panel.identifier.onStart = function() if picker then picker.search:ClearFocus() end end
        panel.rows = {}
        for i, button in ipairs(panel.mouse.buttons) do
            panel.rows[i] = {button = button}
        end
        panel.resetHome = Button(panel.home, "Reset defaults", 155, 0, 0, function()
            panel.pendingFrameMode = A.ResetHomeOptions()
            selected, selectedButton = 1, 1
            OpenPicker(selectedButton)
        end)
        panel.resetHome:ClearAllPoints()
        panel.resetHome:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 24, 13)
        A.StyleSettingsAction(panel.resetHome, "reset")
        panel.done = Button(panel, "Done", 100, 655, -resetY - 58, A.CloseOptions)
        panel.done:ClearAllPoints()
        panel.done:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -25, 13)
        panel.status = Text(panel, "", 0, 0, "GameFontHighlightSmall")
        panel.status:ClearAllPoints()
        panel.status:SetPoint("BOTTOMRIGHT", panel.done, "TOPRIGHT", 0, 7)
        panel.status:SetJustifyH("RIGHT")
        panel.applyFrameMode = Button(panel, "Save", 100, 0, 0, function()
            if InCombatLockdown() or panel.pendingFrameMode == nil then return end
            A.SetOption("customFrames", panel.pendingFrameMode)
            ReloadUI()
        end)
        panel.applyFrameMode:ClearAllPoints()
        panel.applyFrameMode:SetPoint("RIGHT", panel.done, "LEFT", -10, 0)
        A.StyleSettingsAction(panel.applyFrameMode, "save")
        panel.applyFrameMode:EnableSelectionGlow()
        AddDisabledHelp(panel.applyFrameMode, panel, "Save frame mode", "Available after combat ends.")
        panel:SetScript("OnHide", function()
            panel.pendingFrameMode = nil
            panel.identifier:Stop()
            if picker then picker:Hide() end
            if toolsPane then toolsPane:Hide() end
            if buffPane then buffPane:Hide() end
        end)
        for _, event in ipairs({"PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "SPELLS_CHANGED", "BAG_UPDATE_DELAYED",
            "PLAYER_EQUIPMENT_CHANGED", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT"}) do panel:RegisterEvent(event) end
        panel:RegisterUnitEvent("UNIT_AURA", "player")
        panel:SetScript("OnEvent", function(_, event)
            if event ~= "UNIT_AURA" then Update()
            elseif picker and picker:IsVisible() and AggeHealBotDB.suggestConsumables
                and (picker.filter == "items" or picker.filter == "all") then picker:Render() end
        end)
    end
    PlaceEditor(host)
    panel:Show()
    OpenPicker(selectedButton)
    if not host then panel:Raise() end
end
function A.ToggleOptions()
    if panel and panel:IsVisible() then
        A.CloseOptions()
    else A.ShowOptions() end
end

function A.RegisterOptionsCategory()
    if optionsCategory then return optionsCategory end
    local modern = Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory
    if not modern and not InterfaceOptions_AddCategory then return end
    optionsCanvas = CreateFrame("Frame", "AggeHealBotOptionsCanvas", UIParent)
    optionsCanvas.name = "AggeHealBot"
    optionsCanvas:Hide()
    optionsCanvas:SetScript("OnShow", function(self) A.ShowOptions(self) end)
    optionsCanvas:SetScript("OnHide", function(self)
        if panel and panel.embeddedHost == self then panel:Hide() end
    end)
    optionsCanvas:SetScript("OnSizeChanged", function(self) FitEditor(self) end)
    if modern then
        optionsCategory = Settings.RegisterCanvasLayoutCategory(optionsCanvas, "AggeHealBot")
        Settings.RegisterAddOnCategory(optionsCategory)
    else
        InterfaceOptions_AddCategory(optionsCanvas)
        optionsCategory = optionsCanvas
    end
    return optionsCategory
end
local registration = CreateFrame("Frame")
registration:RegisterEvent("PLAYER_LOGIN")
registration:RegisterEvent("ADDON_LOADED")
registration:SetScript("OnEvent", function() A.RegisterOptionsCategory() end)
A.RegisterOptionsCategory()
