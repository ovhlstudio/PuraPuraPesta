--[[
    OVHL CLIENT BOOTSTRAPPER
    ========================================

    PATH (VS Code): src/StarterPlayer/StarterPlayerScripts/init.client.lua
    PATH (Studio):  StarterPlayer.StarterPlayerScripts.init.client

    VERSION: 1.0.0
    COMPILED: Rojo preserves structure

    PURPOSE: Client-side music player initialization
    DEPENDENCIES: OVHL.Core.Logger, OVHL.MusicPlayer.Client.UIService

    NOTE:
    - Auto-required by OVHL bootstrapper
    - Access via: OVHL.StarterPlayer.StarterPlayerScripts.init.client
]]

-- OVHL Client Bootstrapper
-- Auto-load client modules

local OVHL = require(game.ReplicatedStorage.OVHL)

local function loadClientModules()
    for _, child in ipairs(script.Parent:GetChildren()) do
        if child:IsA("ModuleScript") then
            local success, result = pcall(require, child)
            if success then
                OVHL.Client = OVHL.Client or {}
                OVHL.Client[child.Name] = result
            else
                warn("[OVHL Client] Failed: " .. child.Name .. " - " .. result)
            end
        elseif child:IsA("Folder") then
            for _, module in ipairs(child:GetDescendants()) do
                if module:IsA("ModuleScript") then
                    pcall(require, module) -- Auto-require semua
                end
            end
        end
    end
end

loadClientModules()
print("🎯 OVHL Client Modules Loaded")
