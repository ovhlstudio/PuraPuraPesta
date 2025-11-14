--[[
    OVHL CORE MODULE
    ========================================

    PATH (VS Code): src/ReplicatedStorage/OVHL/Core/Logger.lua
    PATH (Studio):  ReplicatedStorage.OVHL.Core.Logger

    VERSION: 1.0.0
    COMPILED: Rojo preserves structure

    PURPOSE: Centralized logging with levels and categories
    DEPENDENCIES: None

    NOTE:
    - Auto-required by OVHL bootstrapper
    - Access via: OVHL.Core.Logger
]]

--[[
    LOGGER SERVICE
    Centralized logging with levels and categories
]]

local Logger = {}
Logger.LEVELS = {SILENT=0, ERROR=1, WARN=2, INFO=3, DEBUG=4}
Logger._config = {
    level = "INFO",
    categories = {
        SYSTEM = "INFO",
        AUDIO = "INFO",
        UI = "INFO",
        PERMISSION = "DEBUG",
        API = "INFO"
    }
}

function Logger:Configure(config)
    self._config = config or self._config
end

function Logger:ShouldLog(category, level)
    local categoryLevel = self._config.categories[category] or self._config.level
    return self.LEVELS[level] <= self.LEVELS[categoryLevel]
end

function Logger:Log(category, level, message)
    if not self:ShouldLog(category, level) then return end

    local prefix = "[" .. category .. "] [" .. level .. "]"
    local emoji = {
        SYSTEM = "⚙️", AUDIO = "🔊", UI = "🎨",
        PERMISSION = "👑", API = "🌐"
    }

    print((emoji[category] or "🔍") .. " " .. prefix .. " " .. message)
end

-- Convenience methods
function Logger:Info(category, message)
    self:Log(category, "INFO", message)
end

function Logger:Warn(category, message)
    self:Log(category, "WARN", message)
end

function Logger:Error(category, message)
    self:Log(category, "ERROR", message)
end

function Logger:Debug(category, message)
    self:Log(category, "DEBUG", message)
end

return Logger
