--[[
    OVHL SERVER CORE MODULE
    ========================================

    PATH (VS Code): src/ServerScriptService/OVHL/Core/PermissionService.lua
    PATH (Studio):  ServerScriptService.OVHL.Core.PermissionService

    VERSION: 1.0.0
    COMPILED: Rojo preserves structure

    PURPOSE: User permission management with Kohls Admin integration
    DEPENDENCIES: OVHL.Core.ServiceRegistry, OVHL.Core.Logger

    NOTE:
    - Auto-required by OVHL bootstrapper
    - Access via: OVHL.ServerScriptService.OVHL.Core.PermissionService
]]

--[[
    PERMISSION SERVICE (Server) - FIXED VERSION 2.0
    Path: src/ServerScriptService/Modules/Core/PermissionService.lua
    Version: 2.0

    CHANGES:
    - ✅ Fix #6: 10-minute permission cache (600s TTL)
    - ✅ Fix #6: Granular per-action permissions
    - ✅ Fix #6: Multi-rank support (admin, dj, moderator, custom)
    - ✅ Fix #6: AUTO-DETECT Kohls (_K, kohls module, atau fallback)
    - ✅ Fix #6: Drastically reduced HTTP spam
]]

local ServiceRegistry = require(game.ReplicatedStorage.OVHL.Core.ServiceRegistry)
local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)

local PermissionService = {}
PermissionService._rankCache = {} -- {userId: {roles: {}, timestamp: number}}
PermissionService._kohlsAdmin = nil
PermissionService._kohlsType = nil -- "infinity", "classic", or "none"
PermissionService.CACHE_TTL = 600 -- 10 minutes

-- ⚡ GRANULAR PERMISSION CONFIG (editable!)
PermissionService.PERMISSIONS = {
    playSong = { "admin", "dj", "moderator" },
    playManual = { "admin" },
    togglePlay = { "admin", "dj" },
    stop = { "admin" },
    next = { "admin", "dj", "moderator" },
    previous = { "admin", "dj", "moderator" },
    setVolume = { "admin", "dj" },
    refreshPlaylist = { "admin" },
}

-- ⚡ RANK DEFINITIONS (editable!)
PermissionService.RANKS = {
    admin = {
        kohlsRank = { 255, 4 }, -- Creator (255) or Admin (4)
        hardcoded = { 9438052970 }, -- Hardcoded admin UserIDs
    },
    dj = {
        kohlsRank = { 3, 2 }, -- Moderator (3) or custom DJ role (2)
        hardcoded = {},
    },
    moderator = {
        kohlsRank = { 3 },
        hardcoded = {},
    },
}

-- ⚡ AUTO-DETECT KOHLS ADMIN
function PermissionService:InitializeKohlsAdmin()
    if self._kohlsAdmin then
        return self._kohlsAdmin, self._kohlsType
    end

    -- Check for Kohls Infinity (_K global)
    if _G._K and type(_G._K) == "table" then
        Logger:Info("PERMISSION", "✅ Detected: Kohls Admin Infinity (_K)")

        if _G._K.Auth and type(_G._K.Auth.getRank) == "function" then
            self._kohlsAdmin = _G._K
            self._kohlsType = "infinity"
            Logger:Info("PERMISSION", "✅ Kohls Infinity loaded successfully")
            return self._kohlsAdmin, self._kohlsType
        end
    end

    -- Check for Kohls Classic (module in ServerScriptService)
    local kohlsFolder = game.ServerScriptService:FindFirstChild("KohlsAdmin")
    if kohlsFolder then
        Logger:Info("PERMISSION", "🔍 Detected: Kohls Admin Classic folder")

        -- Try different module paths
        local pathsToTry = {
            kohlsFolder:FindFirstChild("MainModule"),
            kohlsFolder:FindFirstChild("Loader"),
            kohlsFolder:FindFirstChildWhichIsA("ModuleScript"),
        }

        for _, modulePath in ipairs(pathsToTry) do
            if modulePath then
                local success, module = pcall(require, modulePath)
                if success and module then
                    if module.Auth and type(module.Auth.getRank) == "function" then
                        self._kohlsAdmin = module
                        self._kohlsType = "classic"
                        Logger:Info("PERMISSION", "✅ Kohls Classic loaded successfully")
                        return self._kohlsAdmin, self._kohlsType
                    end
                end
            end
        end
    end

    -- No Kohls Admin found
    Logger:Warn("PERMISSION", "⚠️ No Kohls Admin detected - using hardcoded permissions only")
    self._kohlsType = "none"
    return nil, "none"
end

-- ⚡ GET KOHLS RANK (Auto-detect method)
function PermissionService:GetKohlsRank(userId)
    local kohls, kohlsType = self:InitializeKohlsAdmin()

    if not kohls or kohlsType == "none" then
        return nil
    end

    local success, rank = pcall(function()
        if kohlsType == "infinity" then
            -- Kohls Infinity: _K.Auth.getRank(userId)
            return kohls.Auth.getRank(userId)
        elseif kohlsType == "classic" then
            -- Kohls Classic: kohls.Auth.getRank(userId)
            return kohls.Auth.getRank(userId)
        end
    end)

    if success and rank then
        Logger:Debug("PERMISSION", "Kohls rank for UserID " .. userId .. ": " .. tostring(rank))
        return rank
    else
        Logger:Warn("PERMISSION", "Failed to get Kohls rank for UserID " .. userId .. ": " .. tostring(rank))
        return nil
    end
end

-- ⚡ GET USER ROLES WITH CACHE
function PermissionService:GetUserRoles(player)
    if not player then
        return {}
    end

    local userId = player.UserId
    local now = os.time()

    -- Check cache first
    if self._rankCache[userId] then
        local cached = self._rankCache[userId]
        if now - cached.timestamp < self.CACHE_TTL then
            Logger:Debug("PERMISSION", "✅ Using cached roles for: " .. player.Name)
            return cached.roles
        end
    end

    -- Determine roles
    local roles = {}

    -- 1. Check hardcoded users first (fastest)
    for roleName, roleConfig in pairs(self.RANKS) do
        for _, hardcodedId in ipairs(roleConfig.hardcoded) do
            if userId == hardcodedId then
                table.insert(roles, roleName)
                Logger:Debug("PERMISSION", "✅ " .. player.Name .. " has hardcoded role: " .. roleName)
            end
        end
    end

    -- 2. Check Kohls Admin (if available)
    local kohlsRank = self:GetKohlsRank(userId)
    if kohlsRank then
        -- Match Kohls rank to roles
        for roleName, roleConfig in pairs(self.RANKS) do
            if roleConfig.kohlsRank then
                for _, requiredRank in ipairs(roleConfig.kohlsRank) do
                    if kohlsRank == requiredRank then
                        if not table.find(roles, roleName) then
                            table.insert(roles, roleName)
                            Logger:Debug(
                                "PERMISSION",
                                "✅ "
                                    .. player.Name
                                    .. " has Kohls role: "
                                    .. roleName
                                    .. " (rank "
                                    .. kohlsRank
                                    .. ")"
                            )
                        end
                    end
                end
            end
        end
    end

    -- Cache the result
    self._rankCache[userId] = {
        roles = roles,
        timestamp = now,
    }

    Logger:Info("PERMISSION", "🎯 " .. player.Name .. " roles: " .. table.concat(roles, ", "))
    return roles
end

-- ⚡ CHECK IF USER HAS PERMISSION FOR ACTION
function PermissionService:CanUseAction(player, action)
    if not player then
        return false
    end

    local requiredRoles = self.PERMISSIONS[action]
    if not requiredRoles then
        Logger:Warn("PERMISSION", "⚠️ Unknown action: " .. tostring(action))
        return false
    end

    local userRoles = self:GetUserRoles(player)

    -- Check if user has any required role
    for _, userRole in ipairs(userRoles) do
        if table.find(requiredRoles, userRole) then
            Logger:Debug(
                "PERMISSION",
                "✅ " .. player.Name .. " authorized for " .. action .. " (role: " .. userRole .. ")"
            )
            return true
        end
    end

    Logger:Warn("PERMISSION", "❌ " .. player.Name .. " NOT authorized for " .. action)
    return false
end

-- ⚡ LEGACY COMPATIBILITY: IsAdmin (checks if user has "admin" role)
function PermissionService:IsAdmin(player)
    local userRoles = self:GetUserRoles(player)
    local isAdmin = table.find(userRoles, "admin") ~= nil

    Logger:Debug("PERMISSION", player.Name .. " IsAdmin: " .. tostring(isAdmin))
    return isAdmin
end

-- ⚡ LEGACY COMPATIBILITY: CanUseCommand (with cooldown)
PermissionService._cooldowns = {}

function PermissionService:CanUseCommand(player, command)
    if not self:CanUseAction(player, command) then
        return false
    end

    -- Cooldown check (prevent spam)
    local key = player.UserId .. "_" .. command
    local lastTime = self._cooldowns[key] or 0
    if os.time() - lastTime < 2 then
        Logger:Warn("PERMISSION", "⏱️ Cooldown: " .. player.Name .. " -> " .. command)
        return false
    end

    self._cooldowns[key] = os.time()
    return true
end

-- ⚡ CLEAR CACHE (useful for promote/demote)
function PermissionService:ClearCache(player)
    if player then
        self._rankCache[player.UserId] = nil
        Logger:Info("PERMISSION", "🗑️ Cache cleared for: " .. player.Name)
    else
        self._rankCache = {}
        Logger:Info("PERMISSION", "🗑️ All permission cache cleared")
    end
end

-- ⚡ GET DEBUG INFO (for troubleshooting)
function PermissionService:GetDebugInfo()
    return {
        kohlsType = self._kohlsType or "not initialized",
        kohlsLoaded = self._kohlsAdmin ~= nil,
        cachedUsers = 0, -- will be calculated below
        cacheTTL = self.CACHE_TTL,
    }
end

-- Register service
ServiceRegistry:RegisterService("PermissionService", PermissionService)

-- Initialize and show debug info
task.spawn(function()
    wait(2) -- Wait for server to fully start
    local kohls, kohlsType = PermissionService:InitializeKohlsAdmin()

    Logger:Info(
        "PERMISSION",
        "═══════════════════════════════════════"
    )
    Logger:Info("PERMISSION", "🔐 PermissionService v2.0 initialized")
    Logger:Info(
        "PERMISSION",
        "═══════════════════════════════════════"
    )
    Logger:Info("PERMISSION", "Kohls Type: " .. (kohlsType or "none"))
    Logger:Info("PERMISSION", "Cache TTL: " .. PermissionService.CACHE_TTL .. " seconds")
    Logger:Info("PERMISSION", "Granular Permissions: ENABLED")
    Logger:Info(
        "PERMISSION",
        "═══════════════════════════════════════"
    )
end)

return PermissionService
