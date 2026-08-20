local frame = CreateFrame("Frame")
local startTime, startXP, currentZone = nil, 0, "Unknown"
local wasInInstance = false
local accumulatedXP = 0 

-- Use PLAYER_ENTERING_WORLD to guarantee player data is fully loaded from the server
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_LEVEL_UP")

-- Core helper to safely fetch the exact current zone text
local function GetCurrentZoneName()
    local zone = GetRealZoneText()
    if not zone or zone == "" then
        zone = GetZoneText()
    end
    if not zone or zone == "" then
        zone = "Unknown Zone"
    end
    return zone
end

-- Core helper to calculate active stats
local function GetSessionStats()
    if not startTime then return 0, 0, 0, 0, 0, 0 end
    local elapsed = math.max(1, GetTime() - startTime)
    
    local currentXP = UnitXP("player")
    -- Calculate ONLY what was earned after startXP was recorded
    local gained = math.max(0, (currentXP + accumulatedXP) - startXP)
    local hourly = (gained / elapsed) * 3600
    
    local maxXP = UnitXPMax("player")
    local needed = math.max(0, maxXP - currentXP)
    
    local percentPerHour = 0
    if maxXP > 0 then
        percentPerHour = (hourly / maxXP) * 100
    end
    
    return elapsed, gained, hourly, needed, maxXP, percentPerHour
end

-- Save the current active data into our permanent history list
local function SaveCurrentSessionToHistory()
    if not startTime then return end
    local elapsed, gained, hourly, _, _, percentPerHour = GetSessionStats()
    
    -- Only save if you actually earned XP during this specific block
    if elapsed > 10 and gained > 0 then
        local minutes = math.floor(elapsed / 60)
        local timeStamp = date("%H:%M") 
        
        table.insert(SimpleXPSavedHistory, {
            zone = currentZone,
            time = timeStamp,
            duration = minutes,
            xp = gained,
            rate = hourly,
            pctRate = percentPerHour
        })
        
        print(string.format("|cFFFFD700[Run Completed - %s]|r Time: %d mins | +%d XP | Rate: |cFF00FF00%.0f XP/h (%.1f%%/h)|r", 
            currentZone, minutes, gained, hourly, percentPerHour))
        
        if #SimpleXPSavedHistory > 15 then
            table.remove(SimpleXPSavedHistory, 1)
        end
    end
end

-- Function to spin up a completely fresh baseline session
local function StartNewSession(reason)
    SaveCurrentSessionToHistory() 
    
    -- Set the new baseline to EXACTLY what the player has right now
    startXP = UnitXP("player")
    startTime = GetTime()
    accumulatedXP = 0 
    currentZone = GetCurrentZoneName()
    
    print("|cFF00FF00[XP Tracker]|r Session started: " .. currentZone .. " (" .. reason .. ")")
end

-- Create the Options Panel inside the Interface -> AddOns Menu
local function CreateOptionsPanel()
    local panel = CreateFrame("Frame", "SimpleXPOptionsPanel", UIParent)
    panel.name = "Simple XP Tracker"
    
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Simple XP Session Tracker")
    
    local desc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    desc:SetWidth(380)
    desc:SetJustifyH("LEFT")
    desc:SetText("A lightweight session tracker optimized for Project Ascension (WotLK 3.3.5a). Automatically tracks and stores dungeon and zone efficiency logs.")

    local cmdHeader = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    cmdHeader:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -20)
    cmdHeader:SetText("Available Chat Commands:")

    local commands = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    commands:SetPoint("TOPLEFT", cmdHeader, "BOTTOMLEFT", 0, -8)
    commands:SetWidth(400)
    commands:SetJustifyH("LEFT")
    commands:SetText(
        "|cFFFFD700/sxp|r\nDisplays your current live session status, hourly rate, and % level/hr speed.\n\n" ..
        "|cFFFFD700/sxp start|r  (or  |cFFFFD700/sxp reset|r)\nInstantly wipes travel/AFK time and forces a clean tracking start.\n\n" ..
        "|cFFFFD700/sxp list|r\nDisplays a structured list of your last 15 saved session logs.\n\n" ..
        "|cFFFFD700/sxp clear|r\nCompletely wipes out your saved session history."
    )
    
    InterfaceOptions_AddCategory(panel)
end

-- Universal Event Engine
frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == "SimpleXPSession" then
        if not SimpleXPSavedHistory then SimpleXPSavedHistory = {} end
        CreateOptionsPanel()
        
    elseif event == "PLAYER_ENTERING_WORLD" then
        -- This event fires AFTER loading screens completely finish, ensuring player data is valid
        local _, instanceType = IsInInstance()
        local nowInInstance = (instanceType == "party" or instanceType == "raid" or instanceType == "pvp")
        
        if not startTime then
            -- Initial game login execution
            wasInInstance = nowInInstance
            StartNewSession("Login")
        else
            -- Loading screen transition check
            if nowInInstance and not wasInInstance then
                StartNewSession("Entered Instance")
            elseif wasInInstance and not nowInInstance then
                StartNewSession("Exited Instance")
            end
            wasInInstance = nowInInstance
        end

    elseif event == "PLAYER_LEVEL_UP" then
        local previousMax = UnitXPMax("player")
        accumulatedXP = accumulatedXP + previousMax
        print("|cFF00FF00[XP Tracker]|r Level Up detected! Continuing session smoothly...")
    end
end)

-- User Commands (/sxp)
SLASH_SIMPLE_XP1 = "/sxp"
SlashCmdList["SIMPLE_XP"] = function(msg)
    if msg == "start" or msg == "reset" then
        StartNewSession("Manual Start")
        
    elseif msg == "list" then
        print("|cFFFFD700=== SAVED XP SESSIONS (Last 15) ===|r")
        if #SimpleXPSavedHistory == 0 then
            print(" No saved sessions found yet.")
            return
        end
        for i, session in ipairs(SimpleXPSavedHistory) do
            print(string.format("[%d] |cFFFFFFFF%s|r (%s) -> %d mins | +%d XP | |cFF00FF00%.0f XP/h (%.1f%%/h)|r", 
                i, session.zone, session.time, session.duration, session.xp, session.rate, session.pctRate or 0))
        end
        print("|cFFFFD700===================================|r")
        
    elseif msg == "clear" then
        SimpleXPSavedHistory = {}
        print("|cFF00FF00[XP Tracker]|r History cleared!")
        
    else
        local elapsed, gained, hourly, needed, maxXP, percentPerHour = GetSessionStats()
        local currentXP = UnitXP("player")
        
        print(string.format("|cFFFFD700[Current Run - %s]|r Time: %d mins | Gained: %d XP", currentZone, math.floor(elapsed / 60), gained))
        print(string.format("   Live Rate: |cFF00FF00%.0f XP/h|r ( |cFF00FF00%.1f%%/h|r )", hourly, percentPerHour))
        print(string.format("   Level Progress: %d / %d XP (Need: |cFFFF0000%d XP|r)", currentXP, maxXP, needed))
    end
end
