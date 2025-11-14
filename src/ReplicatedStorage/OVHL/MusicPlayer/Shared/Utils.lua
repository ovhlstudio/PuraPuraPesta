--[[
    SHARED UTILS
    Helper functions
]]

local Utils = {}

function Utils.FormatTime(seconds)
    if not seconds then return "00:00" end
    local minutes = math.floor(seconds / 60)
    local secs = math.floor(seconds % 60)
    return string.format("%02d:%02d", minutes, secs)
end

function Utils.ValidateSoundId(soundId)
    return type(soundId) == "string" and #soundId > 0 and tonumber(soundId) ~= nil
end

return Utils
