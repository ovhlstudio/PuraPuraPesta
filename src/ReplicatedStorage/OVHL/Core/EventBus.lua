--[[
    OVHL CORE MODULE
    ========================================

    PATH (VS Code): src/ReplicatedStorage/OVHL/Core/EventBus.lua
    PATH (Studio):  ReplicatedStorage.OVHL.Core.EventBus

    VERSION: 1.0.0
    COMPILED: Rojo preserves structure

    PURPOSE: Cross-module communication system
    DEPENDENCIES: None

    NOTE:
    - Auto-required by OVHL bootstrapper
    - Access via: OVHL.Core.EventBus
]]

--[[
    EVENT BUS
    Cross-module communication system
]]

local EventBus = {}
EventBus._events = {}
EventBus._listeners = {}

function EventBus:CreateEvent(eventName)
    local event = {
        name = eventName,
        listeners = {}
    }

    self._events[eventName] = event
    return event
end

function EventBus:Subscribe(eventName, callback)
    if not self._events[eventName] then
        self:CreateEvent(eventName)
    end

    table.insert(self._events[eventName].listeners, callback)
    return function()
        self:Unsubscribe(eventName, callback)
    end
end

function EventBus:Unsubscribe(eventName, callback)
    if self._events[eventName] then
        local listeners = self._events[eventName].listeners
        for i, listener in ipairs(listeners) do
            if listener == callback then
                table.remove(listeners, i)
                break
            end
        end
    end
end

function EventBus:Publish(eventName, ...)
    if self._events[eventName] then
        for _, listener in ipairs(self._events[eventName].listeners) do
            task.spawn(listener, ...)
        end
    end
end

return EventBus
