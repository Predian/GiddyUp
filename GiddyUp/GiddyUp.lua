local name = "Giddy Up!"
local logo = "Interface\\AddOns\\GiddyUp\\Logo"
local defaults = {
    riding = "Carrot on a Stick",
    regular = "",
    mount = "Black Skeletal Horse",
    slot = 14,
}

local function build(c)
    if c.slot ~= 13 and c.slot ~= 14 then return nil, "Choose a trinket slot." end
    local pairsToSwap = {{c.slot, "riding", "regular"}}
    if c.both then
        pairsToSwap[2] = {27 - c.slot, "otherRiding", "otherRegular"}
    end
    local function valid(value)
        return value and value ~= "" and not value:find("[%c|;%[%]]") and not value:match("^/")
    end
    if not valid(c.mount) then return nil, "Enter a plain mount name." end
    local items, seen = {}, {}
    for _, pair in ipairs(pairsToSwap) do
        for i = 2, 3 do
            local key = pair[i]
            local value = c[key]
            if not valid(value) then return nil, "Enter both trinket names for slot " .. pair[1] .. "." end
            if seen[value:lower()] then return nil, "Choose a different trinket for each active field." end
            seen[value:lower()] = true
            items[key] = value
        end
    end
    local function render(compact)
        local lines = {"#showtooltip " .. c.mount}
        if not compact then
            lines[#lines + 1] = "/dismount [combat,mounted]"
            lines[#lines + 1] = "/stopmacro [combat]"
        end
        -- An empty combat branch skips the equip command without blocking dismount.
        local guard = compact and "[combat];" or ""
        for _, pair in ipairs(pairsToSwap) do
            local slot = pair[1] .. " "
            lines[#lines + 1] = "/equipslot " .. guard .. "[mounted][mod:shift] " .. slot .. items[pair[3]]
                .. ";" .. slot .. items[pair[2]]
        end
        local cast = compact and "/cast [nomounted,nomod:shift,nocombat] " or "/cast [nomounted,nomod:shift] "
        lines[#lines + 1] = cast .. c.mount
        lines[#lines + 1] = "/dismount [mounted]"
        return table.concat(lines, "\n")
    end
    local body = render()
    if #body > 255 then body = render(true) end
    if #body > 255 then
        for key, value in pairs(items) do
            local id = c.ids[key] or C_Item.GetItemInfoInstant(value)
            if id and #("item:" .. id) < #value then items[key] = "item:" .. id end
        end
        body = render(true)
    end
    if #body > 255 then
        return nil, "Macro too long. Shift-click the trinkets for shorter item IDs or choose a shorter mount name."
    end
    return body
end

local function normalize(text)
    if type(text) ~= "string" then return nil end
    return (text:gsub("\r\n", "\n"):gsub("\r", "\n"):gsub("[ \t]+\n", "\n"):gsub("%s+$", ""))
end

local function readBody(index)
    local _, _, text = GetMacroInfo(index)
    return normalize(text or (GetMacroBody and GetMacroBody(index)))
end

-- Recover a generated macro if the character's saved settings were lost.
-- Match every command, including the slot numbers, before accepting it.
local function generated(text)
    local lines = {}
    for line in text:gmatch("[^\n]+") do lines[#lines + 1] = line end
    local mount = lines[1] and lines[1]:match("^#showtooltip (.+)$")
    if mount or lines[1] == "#showtooltip" then table.remove(lines, 1) end
    if lines[#lines] ~= "/dismount [mounted]" then return false end
    local value = "([^%c|;%[%]]+)$"
    if mount then
        local cast = lines[#lines - 1] or ""
        if cast:match("^/cast %[[^%]]+%] " .. value) ~= mount then return false end
        if #lines == 3 or #lines == 4 then
            for i = 1, #lines - 2 do
                if not lines[i]:match("^/equipslot %[combat%];%[mounted%]%[mod:shift%] (1[34]) [^%c|;%[%]]+;%1 " .. value) then return false end
            end
            return cast:match("^/cast %[nomounted,nomod:shift,nocombat%] " .. value)
        end
    end
    if #lines == 4 then
        local slot = lines[1]:match("^/equipslot %[nomounted,nocombat,nomod:shift%] (1[34]) " .. value)
        return slot and lines[2]:match("^/equipslot %[mounted,nocombat%]%[mod:shift,nocombat%] " .. slot .. " " .. value)
            and lines[3]:match("^/cast %[nomounted,nomod:shift,nocombat%] " .. value)
    end
    if #lines ~= 5 and #lines ~= 6 then return false end
    if lines[1] ~= "/dismount [combat,mounted]" or lines[2] ~= "/stopmacro [combat]" then return false end
    for i = 3, #lines - 2 do
        if not lines[i]:match("^/equipslot %[mounted%]%[mod:shift%] (1[34]) [^%c|;%[%]]+;%1 " .. value) then return false end
    end
    return lines[#lines - 1]:match("^/cast %[nomounted,nomod:shift%] " .. value)
end

local function save(c)
    if InCombatLockdown() then return nil, "Leave combat before saving." end
    local body, err = build(c)
    if not body then return nil, err end
    local index = GetMacroIndexByName(name)
    local updating = index and index > 0
    if updating then
        local current = readBody(index)
        if not current then return nil, "Unable to read the existing macro. Try /reload." end
        local saved = normalize(GiddyUpDB and GiddyUpDB.body)
        if current ~= body and current ~= saved and not generated(current) then
            return nil, "Custom macro found. Rename it in /macro to keep it before saving."
        end
        if current ~= body then
            index = EditMacro(index, nil, nil, body) or index
        end
    else
        index = CreateMacro(name, 134400, body, true) or GetMacroIndexByName(name)
    end
    if not index or index == 0 or readBody(index) ~= body then
        return nil, "Could not verify the saved macro. Check /macro."
    end
    c.body = body
    GiddyUpDB = c
    if updating then return true, "Saved. Your existing macro is up to date." end
    return true, "Saved! Drag Giddy Up! from /macro to your action bar."
end

local function enableTrinketLinks(panel, fields, status)
    local function insert(link)
        if not panel:IsVisible() or not IsShiftKeyDown() then return end
        local target
        for key, box in pairs(fields) do
            if key ~= "mount" and box:IsVisible() and box:HasFocus() then target = box end
        end
        if not target or type(link) ~= "string" then return end
        if issecretvalue and issecretvalue(link) then return end
        if not link:find("item:", 1, true) then return end
        local id, _, _, equip = C_Item.GetItemInfoInstant(link)
        if equip ~= "INVTYPE_TRINKET" then
            status:SetText("Choose a trinket from your bags or character panel.")
            return
        end
        local item = C_Item.GetItemInfo(link) or link:match("|h%[(.-)%]|h")
        if not item or item == "" then
            status:SetText("Item name unavailable. Shift-click again or type the name.")
            return
        end
        target:SetText(item)
        target.manual = true
        target.linkName, target.linkID = item, id
        target:SetCursorPosition(0)
        target:ClearFocus()
        status:SetText("Trinket selected. Save to update your macro.")
    end
    -- Observe standard clicks and links forwarded directly by bag addons.
    if HandleModifiedItemClick then hooksecurefunc("HandleModifiedItemClick", insert) end
    if ChatFrameUtil and ChatFrameUtil.InsertLink then
        hooksecurefunc(ChatFrameUtil, "InsertLink", insert)
    elseif ChatEdit_InsertLink then
        hooksecurefunc("ChatEdit_InsertLink", insert)
    end
end

local function collectionMenu(panel, fields, status)
    local dropdown = CreateFrame("DropdownButton", nil, panel, "WowStyle1DropdownTemplate")
    dropdown:SetSize(132, 26)
    dropdown:SetPoint("LEFT", fields.mount, "RIGHT", 10, 0)
    dropdown:SetDefaultText("Collection")
    local function choose(mount)
        fields.mount:SetText(mount)
        fields.mount:SetCursorPosition(0)
        status:SetText("Mount selected. Save to update your macro.")
    end
    dropdown:HookScript("OnMouseDown", function()
        for _, box in pairs(fields) do box:ClearFocus() end
    end)
    dropdown:SetupMenu(function(_, root)
        local mounts, seen = {}, {}
        local journal = C_MountJournal
        if journal and journal.GetMountIDs and journal.GetMountInfoByID then
            for _, id in ipairs(journal.GetMountIDs() or {}) do
                local mount, _, _, _, _, _, _, _, _, hidden, collected = journal.GetMountInfoByID(id)
                if mount and collected and not hidden and not seen[mount] then
                    seen[mount] = true
                    mounts[#mounts + 1] = mount
                end
            end
        end
        if #mounts == 0 then
            root:CreateTitle("No mounts found. Enter a name manually.")
            return
        end
        table.sort(mounts)
        root:SetScrollMode(260)
        for _, mount in ipairs(mounts) do
            root:CreateButton(mount, choose, mount)
        end
    end)
end

local panel
local function open()
    if panel then
        panel:SetShown(not panel:IsShown())
        return
    end
    panel = CreateFrame("Frame", "GiddyUpWindow", UIParent, "BasicFrameTemplateWithInset")
    panel:SetSize(446, 500)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetMovable(true)
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    table.insert(UISpecialFrames, "GiddyUpWindow")

    local function label(text, y, font)
        local t = panel:CreateFontString(nil, "OVERLAY", font or "GameFontNormal")
        t:SetPoint("TOPLEFT", 24, -y)
        t:SetWidth(396)
        t:SetJustifyH("LEFT")
        t:SetText(text)
        return t
    end
    label(name, 5)
    local badge = panel:CreateTexture(nil, "ARTWORK")
    badge:SetTexture(logo)
    badge:SetSize(64, 64)
    badge:SetPoint("TOPLEFT", 22, -34)
    local heading = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    heading:SetPoint("LEFT", badge, "RIGHT", 14, 10)
    heading:SetText("Mount and trinket settings")
    local hint = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -6)
    hint:SetText("Click a trinket field, then Shift-click a trinket.")
    local fields = {}
    local function field(key, title, y, x)
        local caption = label(title, y)
        caption:ClearAllPoints()
        caption:SetPoint("TOPLEFT", x - 5, -y)
        caption:SetWidth(194)
        local box = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
        box.caption = caption
        box:SetSize(178, 26)
        box:SetPoint("TOPLEFT", x, -y - 16)
        box:SetAutoFocus(false)
        box:SetScript("OnTextChanged", function(self, userInput)
            if userInput then self.manual = true end
        end)
        box:SetScript("OnEscapePressed", box.ClearFocus)
        box:SetScript("OnEnterPressed", box.ClearFocus)
        fields[key] = box
    end
    field("riding", "", 154, 30)
    field("regular", "", 154, 236)
    field("mount", "Mount", 266, 30)
    field("otherRiding", "", 210, 30)
    field("otherRegular", "", 210, 236)
    fields.mount:SetWidth(244)
    local function button(title, x, y, width, click)
        local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        b:SetPoint("TOPLEFT", x, -y)
        b:SetSize(width, 26)
        b:SetText(title)
        b:SetScript("OnClick", click)
        return b
    end
    local singleHint = label("Select Both slots to swap a second pair of trinkets.", 222, "GameFontHighlightSmall")
    local status = label("", 396)
    local slot, both, top, bottom, dual
    local function detectRegular(changedSlot)
        if IsMounted() then
            status:SetText("Mounted. Keeping your regular trinkets unchanged.")
            return
        end
        local count, skipped = 0, false
        local function read(index, box)
            if (changedSlot and changedSlot ~= index) or box.manual or box:HasFocus() then return end
            local id = GetInventoryItemID("player", index)
            if not id then skipped = true; return end
            local link = GetInventoryItemLink("player", index)
            local item = link and link:match("|h%[(.-)%]|h") or C_Item.GetItemInfo(id)
            if not item or item == "" then skipped = true; return end
            -- A cancelled cast or automatic dismount can leave riding gear equipped.
            local function riding(value, itemID)
                return value and (value:lower() == item:lower() or itemID == id)
            end
            if id == 11122 then skipped = true; return end
            for _, key in ipairs({"riding", "otherRiding"}) do
                local field = fields[key]
                local value = field:GetText():match("^%s*(.-)%s*$")
                local saved = GiddyUpDB
                if riding(value, field.linkName == value and field.linkID)
                    or (saved and riding(saved[key], saved.ids and saved.ids[key])) then
                    skipped = true
                    return
                end
            end
            box:SetText(item)
            box:SetCursorPosition(0)
            box.linkName, box.linkID = item, id
            count = count + 1
        end
        read(slot, fields.regular)
        if both then read(14, fields.otherRegular) end
        if skipped then
            status:SetText("Skipped empty, unavailable or riding slots. Check the regular trinkets before saving.")
        elseif count > 0 then
            status:SetText("Filled from equipped gear. Save to update your macro.")
        end
    end
    local function swapFields(a, b)
        local text = a:GetText()
        a:SetText(b:GetText())
        b:SetText(text)
        a.linkName, b.linkName = b.linkName, a.linkName
        a.linkID, b.linkID = b.linkID, a.linkID
        a.manual, b.manual = b.manual, a.manual
        a:SetCursorPosition(0)
        b:SetCursorPosition(0)
    end
    local function selectSlot(value, useBoth, loading)
        -- In dual mode the first row is always the top slot.
        local hasOther = fields.otherRiding:GetText() ~= "" or fields.otherRegular:GetText() ~= ""
        if not loading and slot ~= value and (both or useBoth or hasOther) then
            swapFields(fields.riding, fields.otherRiding)
            swapFields(fields.regular, fields.otherRegular)
        elseif not loading and slot ~= value then
            fields.regular.manual = false
            fields.regular:ClearFocus()
        end
        slot, both = value, useBoth
        top:SetEnabled(both or slot ~= 13)
        bottom:SetEnabled(both or slot ~= 14)
        dual:SetEnabled(not both)
        singleHint:SetShown(not both)
        local prefix = slot == 13 and "Top" or "Bottom"
        fields.riding.caption:SetText(prefix .. " riding trinket")
        fields.regular.caption:SetText(prefix .. " regular trinket")
        fields.otherRiding.caption:SetText("Bottom riding trinket")
        fields.otherRegular.caption:SetText("Bottom regular trinket")
        for _, box in ipairs({fields.otherRiding, fields.otherRegular}) do
            box:ClearFocus()
            box:SetShown(both)
            box.caption:SetShown(both)
        end
        if not loading then detectRegular() end
    end
    top = button("Top (13)", 22, 112, 128, function() selectSlot(13, false) end)
    bottom = button("Bottom (14)", 158, 112, 128, function() selectSlot(14, false) end)
    label("Press to ride. Press again to restore your trinkets and dismount. Shift-press to restore them after an automatic dismount.", 330, "GameFontHighlight")
    enableTrinketLinks(panel, fields, status)
    collectionMenu(panel, fields, status)
    local function populate(c)
        for key, box in pairs(fields) do
            box:ClearFocus()
            box:SetText(c[key] or "")
            box.manual = false
            box.linkName, box.linkID = c[key], c.ids and c.ids[key]
            box:SetCursorPosition(0)
        end
        selectSlot(c.slot, c.both or false, true)
        status:SetText("Save outside combat to update your character macro.")
        detectRegular()
    end
    button("Defaults", 22, 444, 118, function() populate(defaults) end)
    button("Save & update macro", 150, 444, 272, function()
        local c = {slot = slot, both = both, ids = {}}
        for key, box in pairs(fields) do
            box:ClearFocus()
            c[key] = box:GetText():match("^%s*(.-)%s*$")
            if box.linkName == c[key] then c.ids[key] = box.linkID end
        end
        local ok, saved, message = pcall(save, c)
        if not ok then message = "Save failed. Check available character macros in /macro." end
        status:SetText((ok and saved and "|cff55ff88" or "|cffff7777") .. message .. "|r")
    end)
    dual = button("Both slots", 294, 112, 128, function() selectSlot(13, true) end)
    panel:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    panel:SetScript("OnEvent", function(self, _, index)
        if self:IsVisible() and (index == slot or (both and index == 14)) then
            detectRegular(index)
        end
    end)
    panel:SetScript("OnShow", function() populate(GiddyUpDB or defaults) end)
    populate(GiddyUpDB or defaults)
end

SLASH_GIDDYUP1 = "/giddyup"
SlashCmdList.GIDDYUP = open

local function createMinimapButton()
    local icon = CreateFrame("Button", "GiddyUpMinimapButton", Minimap)
    icon:SetSize(31, 31)
    icon:SetFrameStrata("MEDIUM")
    icon:SetFrameLevel(Minimap:GetFrameLevel() + 10)
    -- The classic tracking border has transparent padding on its right and bottom.
    local background = icon:CreateTexture(nil, "BACKGROUND")
    background:SetTexture(136467)
    background:SetSize(20, 20)
    background:SetPoint("TOPLEFT", 7, -5)
    local carrot = icon:CreateTexture(nil, "ARTWORK")
    carrot:SetTexture((C_Item.GetItemIconByID and C_Item.GetItemIconByID(11122))
        or "Interface\\Icons\\INV_Misc_Food_54")
    carrot:SetSize(17, 17)
    carrot:SetPoint("TOPLEFT", 7, -6)
    carrot:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local border = icon:CreateTexture(nil, "OVERLAY")
    border:SetTexture(136430)
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT", 0, 0)
    icon:SetHighlightTexture(136477, "ADD")
    icon:RegisterForClicks("LeftButtonUp")
    icon:RegisterForDrag("LeftButton")
    icon:SetScript("OnClick", open)
    icon:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(name)
        GameTooltip:AddLine("Click to toggle settings.", 1, 1, 1)
        GameTooltip:AddLine("Drag to move around the minimap.", 1, 1, 1)
        GameTooltip:Show()
    end)
    icon:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local function position()
        local angle = GiddyUpAngle or math.rad(215)
        local x = math.cos(angle) * (Minimap:GetWidth() / 2 + 5)
        local y = math.sin(angle) * (Minimap:GetHeight() / 2 + 5)
        icon:ClearAllPoints()
        icon:SetPoint("CENTER", Minimap, "CENTER", x, y)
    end
    local function drag()
        local x, y = GetCursorPosition()
        local mx, my = Minimap:GetCenter()
        if not mx then return end
        local scale = Minimap:GetEffectiveScale()
        GiddyUpAngle = math.atan2(y / scale - my, x / scale - mx)
        position()
    end
    icon:SetScript("OnDragStart", function(self)
        GameTooltip:Hide()
        self:SetScript("OnUpdate", drag)
    end)
    local function stop(self) self:SetScript("OnUpdate", nil) end
    icon:SetScript("OnDragStop", stop)
    icon:SetScript("OnHide", stop)
    Minimap:HookScript("OnSizeChanged", position)
    position()
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    createMinimapButton()
end)
