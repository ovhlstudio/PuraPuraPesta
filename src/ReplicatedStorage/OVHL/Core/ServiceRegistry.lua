--[[
    OVHL CORE MODULE
    ========================================

    PATH (VS Code): src/ReplicatedStorage/OVHL/Core/ServiceRegistry.lua
    PATH (Studio):  ReplicatedStorage.OVHL.Core.ServiceRegistry

    VERSION: 1.0.0
    COMPILED: Rojo preserves structure

    PURPOSE: Central service discovery and access point
    DEPENDENCIES: None

    NOTE:
    - Auto-required by OVHL bootstrapper
    - Access via: OVHL.Core.ServiceRegistry
]]

--[[
    SERVICE REGISTRY
    Central service discovery and access point
]]

local ServiceRegistry = {}
ServiceRegistry._services = {}
ServiceRegistry._pendingRequests = {}

-- Remote communication setup
local EventsFolder = game.ReplicatedStorage:FindFirstChild("ServiceEvents") or Instance.new("Folder")
EventsFolder.Name = "ServiceEvents"
EventsFolder.Parent = game.ReplicatedStorage

local ServiceRequestEvent = Instance.new("RemoteFunction")
ServiceRequestEvent.Name = "ServiceRequest"
ServiceRequestEvent.Parent = EventsFolder

local ServiceResponseEvent = Instance.new("RemoteEvent")
ServiceResponseEvent.Name = "ServiceResponse"
ServiceResponseEvent.Parent = EventsFolder

function ServiceRegistry:RegisterService(serviceName, serviceObject)
    self._services[serviceName] = serviceObject
    print("🔧 [ServiceRegistry] Registered: " .. serviceName)
end

function ServiceRegistry:GetService(serviceName)
    -- Server: Direct access
    if game:GetService("RunService"):IsServer() then
        return self._services[serviceName]
    end

    -- Client: Request via RemoteFunction
    local success, result = pcall(function()
        return ServiceRequestEvent:InvokeServer("GetService", serviceName)
    end)

    return success and result or nil
end

-- Server-side request handler
ServiceRequestEvent.OnServerInvoke = function(player, action, serviceName)
    if action == "GetService" then
        return ServiceRegistry._services[serviceName]
    end
end

return ServiceRegistry
