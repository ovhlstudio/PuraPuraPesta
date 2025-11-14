-- OVHL Server Bootstrapper
-- Auto-load server modules

local OVHL = require(game.ReplicatedStorage.OVHL)

local function loadServerModules()
    for _, child in ipairs(script.Parent:GetChildren()) do
        if child:IsA("ModuleScript") then
            local success, result = pcall(require, child)
            if success then
                OVHL.Server = OVHL.Server or {}
                OVHL.Server[child.Name] = result
            else
                warn("[OVHL Server] Failed: " .. child.Name .. " - " .. result)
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

loadServerModules()
print("🎯 OVHL Server Modules Loaded")
