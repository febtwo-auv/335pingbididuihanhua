local enabled = true
local blocked = 0
local debugMode = false


local myFaction = UnitFactionGroup("player")

local enemyLangPatterns
if myFaction == "Alliance" then
    enemyLangPatterns = { "兽人", "orcish" }
else
    enemyLangPatterns = { "通用", "common" }
end

local function chatMsg(msg)
    DEFAULT_CHAT_FRAME:AddMessage(msg)
end

local function isEnemyLang(lang)
    if not lang or lang == "" then return false end
    local lower = lang:lower()
    for i = 1, #enemyLangPatterns do
        if lower:find(enemyLangPatterns[i], 1, true) then return true end
    end
    return false
end


local function getFaction(guid)
    if not guid or guid == "" then return nil end
    if guid == UnitGUID("player") then return nil end
    local ok, r1, r2, r3, r4, r5, r6 = pcall(GetPlayerInfoByGUID, guid)
    if not ok then return nil end
    local vals = { r1, r2, r3, r4, r5, r6 }
    for i = 1, 6 do
        if vals[i] == "Alliance" or vals[i] == "Horde" then return vals[i] end
    end
    return nil
end

local function filter(_, _, _, sender, languageName, _, _, flags, _, _, _, _, _, guid)
    if not enabled then return false end
    if flags == "GM" or flags == "DEV" then return false end
    local byLang = isEnemyLang(languageName)
    local fac = getFaction(guid)
    local byRace = fac ~= nil and fac ~= myFaction
    if debugMode then
        chatMsg(string.format("|cff88aaff[61pb调试]|r lang=%s fac=%s sender=%s => lang:%s fac:%s",
            tostring(languageName), tostring(fac), tostring(sender),
            tostring(byLang), tostring(byRace)))
    end
    if byLang or byRace then
        blocked = blocked + 1
        return true
    end
    return false
end

local EVENTS = {
    "CHAT_MSG_SAY",
    "CHAT_MSG_YELL",
    "CHAT_MSG_EMOTE",
    "CHAT_MSG_TEXT_EMOTE",
    "CHAT_MSG_CHANNEL",
    "CHAT_MSG_WHISPER",
}

for i = 1, #EVENTS do
    ChatFrame_AddMessageEventFilter(EVENTS[i], filter)
end

SLASH_61PINGBI1 = "/61pingbi"
SLASH_61PINGBI2 = "/61pb"
SlashCmdList["61PINGBI"] = function(msg)
    msg = (msg or ""):lower()
    if msg == "debug" then
        debugMode = not debugMode
        chatMsg("|cff00ff00[61pingbi]|r 调试: " .. (debugMode and "开（每条聊天都会打印判定依据）" or "关"))
        return
    end
    enabled = not enabled
    chatMsg("|cff00ff00[61pingbi]|r " .. (enabled and "已启用（屏蔽敌对阵营聊天）" or "已禁用") .. " 本次登录已屏蔽 " .. blocked .. " 条")
end
