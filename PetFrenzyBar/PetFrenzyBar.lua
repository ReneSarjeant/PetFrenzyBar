-- PetFrenzyBar: independent, supported aura lookup; never compares secret values.
local SPELL = 19615
local frame = CreateFrame("Frame", nil, UIParent)
frame:SetSize(220, 22)
frame:SetFrameStrata("MEDIUM")
frame:SetMovable(true)
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
local bar = CreateFrame("StatusBar", nil, frame)
bar:SetAllPoints()
bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
bar:SetMinMaxValues(0, 8)
local bg = bar:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetColorTexture(.07,.07,.07,.9)
local label = bar:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
label:SetPoint("CENTER")
local testing, elapsed = nil, 0
local known, active = 0, 0
local function accessible(v)
    return not (type(issecretvalue) == "function" and issecretvalue(v))
end
local function readAura()
    if not C_UnitAuras or not C_UnitAuras.GetUnitAuraBySpellID then return "unknown" end
    local a = C_UnitAuras.GetUnitAuraBySpellID("pet", SPELL)
    if not accessible(a) then return "unknown" end
    if not a then
        if C_Secrets and C_Secrets.ShouldSpellAuraBeSecret then
            local secret = C_Secrets.ShouldSpellAuraBeSecret(SPELL)
            if not accessible(secret) or secret then return "unknown" end
        elseif InCombatLockdown() then
            return "unknown"
        end
        return "inactive"
    end
    local expiry = a.expirationTime
    if not accessible(expiry) or type(expiry) ~= "number" or expiry <= 0 then return "active" end
    return "active", math.max(0, expiry - GetTime())
end
local function render(state,left)
    if state == "active" then
        bar:SetStatusBarColor(.16,.64,.32)
        bar:SetValue(left and math.min(8,left) or 8)
        label:SetText(left and string.format("Frenzy ACTIVE | %.1fs",left) or "Frenzy ACTIVE")
    elseif state == "inactive" then
        bar:SetStatusBarColor(.35,.35,.35)
        bar:SetValue(8)
        label:SetText("Frenzy inactive")
    else
        bar:SetStatusBarColor(.65,.43,.12)
        bar:SetValue(8)
        label:SetText("Frenzy unavailable")
    end
end
frame:SetScript("OnDragStart",function(self)
    if IsShiftKeyDown() then self:StartMoving() end
end)
frame:SetScript("OnDragStop",function(self)
    self:StopMovingOrSizing()
    local x,y = self:GetCenter()
    local cx,cy = UIParent:GetCenter()
    PetFrenzyBarPosition = {x=x-cx,y=y-cy}
end)
frame:SetScript("OnHide",function(self) self:StopMovingOrSizing() end)
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:SetScript("OnEvent",function(self,event)
    if event == "PLAYER_LOGIN" then
        local p = PetFrenzyBarPosition or {x=0,y=-220}
        self:SetPoint("CENTER",UIParent,"CENTER",p.x,p.y)
    elseif event == "PLAYER_REGEN_DISABLED" then
        known,active = 0,0
    end
end)
-- The frame stays visible for easy positioning; no protected combat log events.
frame:SetScript("OnUpdate",function(_,dt)
    elapsed = elapsed + dt
    if elapsed < .1 then return end
    local tick=elapsed
    elapsed=0
    if testing then
        local remaining=testing-GetTime()
        if remaining > 0 then render("active",remaining); return end
        testing=nil
    end
    if not UnitExists("pet") then
        bar:SetStatusBarColor(.35,.35,.35)
        bar:SetValue(8)
        label:SetText("Frenzy | no pet")
        return
    end
    local ok,state,left=pcall(readAura)
    if not ok then state,left="unknown",nil end
    render(state,left)
    if InCombatLockdown() and state ~= "unknown" then
        known=known+tick
        if state=="active" then active=active+tick end
    end
end)
SLASH_PETFRENZYBAR1="/pfrenzy"
SlashCmdList.PETFRENZYBAR=function(msg)
    if msg=="test" then testing=GetTime()+8
    elseif msg=="stats" then
        if known>0 then print(string.format("Frenzy: %.1f%% of %.1fs readable combat time",100*active/known,known))
        else print("Frenzy: no readable combat samples yet.") end
    else print("PetFrenzyBar: Shift-drag to move; /pfrenzy test; /pfrenzy stats") end
end
render("unknown")
