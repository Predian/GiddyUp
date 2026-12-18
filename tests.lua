SlashCmdList, UISpecialFrames = {}, {}
local frames, body, combat, full = {}, nil, false, false
local methods = setmetatable({}, {__index=function() return function() end end})
function CreateFrame(kind)
    local f = setmetatable({scripts={}}, {__index=methods})
    frames[kind] = frames[kind] or {}
    table.insert(frames[kind], f)
    return f
end
function methods:CreateFontString() return CreateFrame("Label") end
function methods:CreateTexture() return CreateFrame("Texture") end
function methods:SetTexture(texture) self.texture=texture end
function methods:SetHighlightTexture(texture) self.highlight=texture end
function methods:SetShown(v) self.visible=v end
function methods:IsShown() return self.visible~=false end
methods.IsVisible=methods.IsShown
local focused, shift, hooks = nil, false, {}
function methods:HasFocus() return focused==self end
function methods:ClearFocus() if focused==self then focused=nil end end
function methods:SetupMenu(fn) self.generate=fn end
function IsShiftKeyDown() return shift end
function HandleModifiedItemClick() end
ChatFrameUtil={InsertLink=function() end}
function hooksecurefunc(a,b,c)
    if c then hooks[b]=c else hooks[a]=b end
end
C_Item={
    GetItemInfoInstant=function(link)
        return 1,nil,nil,link:find("item:3") and "INVTYPE_HEAD" or "INVTYPE_TRINKET"
    end,
    GetItemInfo=function(link) if link:find("item:1") then return "Lucky Charm" end end,
}
function methods:SetPoint(_,_,_,x,y) self.x,self.y=x,y end
function methods:HookScript(k,v) self.scripts[k]=v end
function methods:GetFrameLevel() return 1 end
function methods:GetCenter() return 100,100 end
function methods:GetEffectiveScale() return 2 end
function methods:GetWidth() return 150 end
function methods:GetHeight() return 150 end
Minimap=CreateFrame("Minimap")
GameTooltip=CreateFrame("Tooltip")
function GetCursorPosition() return 400,200 end
math.atan2=math.atan2 or math.atan
function methods:SetScript(k,v) self.scripts[k]=v end
function methods:SetText(t) self.text=t end
function methods:GetText() return self.text end
function InCombatLockdown() return combat end
local equipped, mounted = {[14]={200,"Zarla's Snack Pouch"}}, false
function IsMounted() return mounted end
function GetInventoryItemID(unit,index)
    assert(unit=="player")
    return equipped[index] and equipped[index][1]
end
function GetInventoryItemLink(unit,index)
    local row=equipped[index]
    if row and row[2] then return "|Hitem:"..row[1].."|h["..row[2].."]|h" end
end
function GetMacroIndexByName() return body and 121 or 0 end
function GetMacroInfo() return "Giddy Up!",134400,body end
function CreateMacro(n,i,b,personal)
    assert(n=="Giddy Up!" and personal and not body)
    if full then error("full") end
    body=b
end
function EditMacro(index,n,i,b) assert(index==121) body=b end
dofile("GiddyUp/GiddyUp.lua")
SlashCmdList.GIDDYUP()
local function click(i) frames.Button[i].scripts.OnClick() end
local function save() click(4) end
full=true
save()
assert(not GiddyUpDB)
full=false
save()
assert(body==GiddyUpDB.body and #body<=255)
assert(body:match("^#showtooltip Black Skeletal Horse\n"))
print(body)
local initial=body
click(1)
local fields=frames.EditBox
fields[1]:SetText(" Riding ")
fields[2]:SetText("Regular")
fields[3]:SetText("Horse")
combat=true
save()
assert(body==initial)
combat=false
save()
assert(body:find("13 Riding",1,true) and body:find("13 Regular",1,true) and body:find("] Horse",1,true))
for _,s in ipairs({"", "a\n/run bad", "[combat]", "x;y",string.rep("x",150)}) do
    fields[3]:SetText(s)
    save()
    assert(GiddyUpDB.mount=="Horse")
end
body="unrelated"
click(3)
save()
assert(body=="unrelated")
body=nil
save()
assert(body==initial)
local loader, panel=frames.Frame[1],frames.Frame[2]
GiddyUpAngle=math.pi/2
C_Item.GetItemIconByID=function(id) assert(id==11122) return 123456 end
loader.scripts.OnEvent(loader,"PLAYER_LOGIN")
local icon=frames.Button[6]
assert(frames.Texture[1].texture=="Interface\\AddOns\\GiddyUp\\Logo")
assert(frames.Texture[2].texture==136467 and frames.Texture[3].texture==123456)
assert(frames.Texture[4].texture==136430 and icon.highlight==136477)
assert(math.abs(icon.y-80)<0.001)
icon.scripts.OnEnter(icon)
assert(GameTooltip.text=="Giddy Up!")
icon.scripts.OnClick(icon)
assert(not panel:IsShown())
icon.scripts.OnClick(icon)
assert(panel:IsShown() and #frames.Frame==2)
icon.scripts.OnDragStart(icon)
icon.scripts.OnUpdate(icon)
icon.scripts.OnDragStop(icon)
assert(not icon.scripts.OnUpdate and icon.x==80 and icon.y==0)
save()
assert(GiddyUpAngle==0 and body==initial)
function Minimap:GetWidth() return 200 end
Minimap.scripts.OnSizeChanged()
assert(icon.x==105)
equipped={}
local ride, regular, mount=fields[1],fields[2],fields[3]
focused=ride
hooks.HandleModifiedItemClick("item:1")
assert(ride.text=="Carrot on a Stick")
shift=true
hooks.HandleModifiedItemClick("item:3")
assert(ride.text=="Carrot on a Stick" and focused==ride)
hooks.HandleModifiedItemClick("item:1")
assert(ride.text=="Lucky Charm" and not focused)
hooks.InsertLink("item:1")
assert(regular.text=="Zarla's Snack Pouch")
focused=regular
panel:SetShown(false)
hooks.InsertLink("item:1")
assert(regular.text=="Zarla's Snack Pouch")
panel:SetShown(true)
hooks.InsertLink("|cff00ff00|Hitem:2|h[Hero's Token]|h|r")
assert(regular.text=="Hero's Token" and not focused)
local dropdown=frames.DropdownButton[1]
local menu={}
function menu:CreateTitle(t) self.title=t end
function menu:SetScrollMode(h) self.height=h end
function menu:CreateButton(t,fn,data) table.insert(self,{text=t,click=function() fn(data) end}) end
dropdown:generate(menu)
assert(menu.title and #menu==0)
local names={"Zebra","Hidden","Unknown","Black Horse","Zebra"}
C_MountJournal={
    GetMountIDs=function() return {1,2,3,4,5} end,
    GetMountInfoByID=function(id)
        return names[id],id,nil,false,false,nil,false,false,nil,id==2,id~=3
    end,
}
dropdown:generate(menu)
assert(#menu==2 and menu[1].text=="Black Horse" and menu[2].text=="Zebra" and menu.height)
menu[1].click()
assert(mount.text=="Black Horse" and body==initial)
save()
assert(GiddyUpDB.mount=="Black Horse" and GiddyUpDB.riding=="Lucky Charm" and GiddyUpDB.regular=="Hero's Token")
assert(body:match("^#showtooltip Black Horse\n"))
assert(body:find("14 Lucky Charm",1,true) and body:find("14 Hero's Token",1,true) and body:find("] Black Horse",1,true))


local old=body
click(5)
assert(ride.text=="" and fields[4].text=="Lucky Charm" and fields[5].text=="Hero's Token")
save()
assert(body==old)
ride:SetText("Lucky Charm")
regular:SetText("Top Charm")
save()
assert(body==old)
ride:SetText("Spurs")
save()
print(body)
assert(GiddyUpDB.both and #body<=255)
assert(body:find("[mounted][mod:shift] 13 Top Charm;13 Spurs",1,true))
assert(body:find("[mounted][mod:shift] 14 Hero's Token;14 Lucky Charm",1,true))
assert(body:find("/stopmacro [combat]",1,true)<body:find("/equipslot",1,true))
panel.scripts.OnShow()
assert(ride.text=="Spurs" and fields[4].text=="Lucky Charm")
focused=fields[4]
hooks.HandleModifiedItemClick("|Hitem:2|h[Boot Charm]|h")
focused=fields[5]
hooks.InsertLink("|Hitem:2|h[Other Charm]|h")
assert(fields[4].text=="Boot Charm" and fields[5].text=="Other Charm")
click(2)
assert(ride.text=="Boot Charm" and not fields[4]:IsShown())
save()
assert(not body:find("13 Spurs",1,true) and body:find("14 Boot Charm",1,true))
click(5)
assert(ride.text=="Spurs" and fields[4].text=="Boot Charm")
C_Item.GetItemInfoInstant=function(link)
    return tonumber(link:match("item:(%d+)")),nil,nil,"INVTYPE_TRINKET"
end
for n,i in ipairs({1,2,4,5}) do
    focused=fields[i]
    hooks.InsertLink("|Hitem:2"..n.."1234|h[Trinket "..n..string.rep("x",40).."]|h")
end
mount:SetText("Black Skeletal Horse")
save()
print(body)
assert(body:find("13 item:221234;13 item:211234",1,true) and body:find("14 item:241234;14 item:231234",1,true) and #body<=255)
local dual=body
assert(dual:match("^#showtooltip Black Skeletal Horse\n"))
assert(dual:find("/equipslot [combat];",1,true))
panel.scripts.OnShow()
save()
assert(body==dual)
ride:SetText(string.rep("a",140))
save()
assert(body==dual)
equipped={[13]={123,"First Charm"},[14]={456,"Second Charm"}}
panel.scripts.OnShow()
assert(regular.text=="First Charm" and fields[5].text=="Second Charm" and body==dual)
assert(regular.linkID==123 and fields[5].linkID==456)
local function change(index,id,text)
    equipped[index]=id and {id,text}
    panel.scripts.OnEvent(panel,"PLAYER_EQUIPMENT_CHANGED",index)
end
change(13,211234,"Riding by ID")
change(14,11122,"Carrot on a Stick")
assert(regular.text=="First Charm" and fields[5].text=="Second Charm")
mounted=true
change(14,777,"Mounted")
assert(fields[5].text=="Second Charm")
mounted=false
change(13,nil)
assert(regular.text=="First Charm")
change(14,789,"Replacement")
assert(fields[5].text=="Replacement")
regular:SetText("Manual")
regular.scripts.OnTextChanged(regular,true)
change(13,222,"New Charm")
assert(regular.text=="Manual")
panel.scripts.OnShow()
assert(regular.text=="New Charm")
click(2)
assert(regular.text=="Replacement")
click(5)
assert(regular.text=="New Charm" and fields[5].text=="Replacement")
save()
assert(GiddyUpDB.ids.regular==222 and GiddyUpDB.ids.otherRegular==789)
assert(body:find("13 New Charm",1,true) or body:find("13 item:222",1,true))
-- WoW may return a trailing newline and CRLF after a reload.
local legacy = table.concat({
    "#showtooltip",
    "/equipslot [nomounted,nocombat,nomod:shift] 14 Carrot on a Stick",
    "/equipslot [mounted,nocombat][mod:shift,nocombat] 14 Zarla's Snack Pouch",
    "/cast [nomounted,nomod:shift,nocombat] Black Skeletal Horse",
    "/dismount [mounted]",
}, "\n")
GiddyUpDB.body=legacy
body=legacy:gsub("\n","\r\n").."\r\n"
local edits=0
function EditMacro(index,n,i,b)
    assert(index==121)
    edits=edits+1
    body=b:gsub("\n","\r\n").."\r\n"
end
mount:SetText("New Mount")
save()
assert(edits==1 and GiddyUpDB.mount=="New Mount","legacy update failed")
mount:SetText("Another Mount")
save()
assert(edits==2 and GiddyUpDB.mount=="Another Mount","repeat update failed")
assert(body:match("^#showtooltip Another Mount\r\n"))
GiddyUpDB.body=nil
body=legacy
save()
assert(edits==3 and GiddyUpDB.body,"lost registration")
body=body.."/say unrelated"
save()
assert(edits==3,"custom edit overwritten")
body=dual
GiddyUpDB.body=nil
save()
assert(edits==4 and GiddyUpDB.body,"dual macro recovery failed")
save()
assert(edits==4,"unchanged macro rewritten")
body="an unrelated macro"
GiddyUpDB=nil
save()
assert(edits==4 and not GiddyUpDB,"unrelated macro replaced")
print("PASS")
