-- Turtle 3D Portraits
-- simple 3D models for player / target / party

local ADDON_NAME = "Turtle3DPortraits"

local function CreateModelFrame(name, parent, width, height, point, relTo, relPoint, xOfs, yOfs)
    local f = CreateFrame("PlayerModel", name, parent)
    f:SetWidth(width)
    f:SetHeight(height)
    f:SetPoint(point, relTo or UIParent, relPoint or point, xOfs or 0, yOfs or 0)

    -- transparent backdrop so you can click/drag
    f:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = false, edgeSize = 8,
        insets = { left = 1, right = 1, top = 1, bottom = 1 }
    })
    f:SetBackdropColor(0, 0, 0, 0.3)
    f:SetBackdropBorderColor(0, 0, 0, 0.6)

    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

    f:Hide()
    return f
end

local function SetUnitModel(frame, unit)
    if UnitExists(unit) and UnitIsConnected(unit) and UnitIsVisible(unit) then
        frame:SetUnit(unit)
        -- camera 0 = full body on vanilla; adjust if you want closer
        frame:SetCamera(0)
        frame:SetRotation(0)
        frame:Show()
    else
        frame:Hide()
    end
end

-- main frames
local playerModel  = CreateModelFrame("T3DP_PlayerModel",  UIParent, 220, 320, "BOTTOMLEFT", UIParent, "BOTTOM", -260, 20)
local targetModel  = CreateModelFrame("T3DP_TargetModel",  UIParent, 220, 320, "BOTTOMRIGHT", UIParent, "BOTTOM", 260, 20)

-- party frames (smaller, bottom-right cluster)
local partyModels = {}
for i = 1, 4 do
    partyModels[i] = CreateModelFrame("T3DP_PartyModel"..i, UIParent, 120, 180,
        "BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -20 - (i-1)*125, 20)
end

local eventFrame = CreateFrame("Frame", ADDON_NAME.."EventFrame", UIParent)

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:RegisterEvent("UNIT_PORTRAIT_UPDATE")
eventFrame:RegisterEvent("PARTY_MEMBERS_CHANGED")

eventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "PLAYER_ENTERING_WORLD" then
        SetUnitModel(playerModel, "player")
        SetUnitModel(targetModel, "target")
        for i = 1, 4 do
            SetUnitModel(partyModels[i], "party"..i)
        end

    elseif event == "PLAYER_TARGET_CHANGED" then
        SetUnitModel(targetModel, "target")

    elseif event == "UNIT_PORTRAIT_UPDATE" then
        if arg1 == "player" then
            SetUnitModel(playerModel, "player")
        elseif arg1 == "target" then
            SetUnitModel(targetModel, "target")
        else
            for i = 1, 4 do
                if arg1 == "party"..i then
                    SetUnitModel(partyModels[i], "party"..i)
                end
            end
        end

    elseif event == "PARTY_MEMBERS_CHANGED" then
        for i = 1, 4 do
            SetUnitModel(partyModels[i], "party"..i)
        end
    end
end)
