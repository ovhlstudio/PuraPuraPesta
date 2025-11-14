--[[
    OVHL BOOTSTRAPPER
    ========================================

    PATH (VS Code): src/ReplicatedStorage/OVHL/init.lua
    PATH (Studio):  ReplicatedStorage.OVHL.init

    VERSION: 1.0.0
    COMPILED: Rojo preserves structure

    PURPOSE: Global framework entry point
    DEPENDENCIES: None

    NOTE:
    - Auto-required by OVHL bootstrapper
    - Access via: OVHL.init
]]

-- OVHL Framework Global Bootstrapper
-- Auto-load semua modules

_G.OVHL = {
    Core = {},
    Modules = {},
    Services = {},
    Config = {},
}

local function loadRecursive(parent, target)
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("ModuleScript") then
            local success, result = pcall(require, child)
            if success then
                target[child.Name] = result
            else
                warn("[OVHL] Failed to load: " .. child.Name .. " - " .. result)
            end
        elseif child:IsA("Folder") then
            target[child.Name] = {}
            loadRecursive(child, target[child.Name])
        end
    end
end

-- Auto-load semua
loadRecursive(script.Parent, OVHL)

-- Export shortcuts
OVHL.Logger = OVHL.Core.Logger
OVHL.EventBus = OVHL.Core.EventBus
OVHL.ServiceRegistry = OVHL.Core.ServiceRegistry

print("🎯 OVHL Framework Loaded")
return OVHL
