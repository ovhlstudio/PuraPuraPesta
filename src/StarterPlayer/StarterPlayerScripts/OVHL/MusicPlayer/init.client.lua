--[[
    MUSIC PLAYER CLIENT ENTRY - NO SPAM
]]

local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)
local UIService = require(game.ReplicatedStorage.OVHL.MusicPlayer.Client.UIService)
local UIController = require(game.ReplicatedStorage.OVHL.MusicPlayer.Client.UIController)
local ClientConfig = require(game.ReplicatedStorage.OVHL.MusicPlayer.ClientConfig)

-- Configure logger to reduce spam
Logger:Configure({
    level = "INFO", -- Change to "WARN" untuk less logs
    categories = {
        SYSTEM = "INFO",
        AUDIO = "INFO",
        UI = "INFO",
        PERMISSION = "WARN",
        API = "WARN",
    },
})

Logger:Info("SYSTEM", "🎵 Music Player Client starting...")

Logger:Info("UI", "UI Mode: " .. (ClientConfig.UI.HARDCODE and "HARDCODE" or "SCREEN_GUI"))

-- DI init.client.lua - MODIFY
local musicPlayerUI = UIService:getMusicPlayerUI(game.Players.LocalPlayer)

if musicPlayerUI then
    Logger:Info("UI", "✅ UI ready: " .. musicPlayerUI:GetFullName())
    UIService:SetupUIHandlers()

    local success, err = pcall(function()
        UIController:Initialize()
    end)

    if not success then
        Logger:Error("UI", "UIController init failed: " .. tostring(err))
    end
else
    Logger:Error(
        "UI",
        "❌ NO UI AVAILABLE - Please create ScreenGui '" .. ClientConfig.UI.SCREEN_GUI_NAME .. "' in StarterGui"
    )
    Logger:Info("UI", "💡 Create ScreenGui manually or set HARDCODE = true in ClientConfig")
end

-- Topbar integration (silent fail)
if ClientConfig.UI.TOPBAR.ENABLED then
    local success, topbar = pcall(function()
        local iconModule = game.ReplicatedStorage:FindFirstChild("Icon")
        return iconModule and require(iconModule)
    end)

    if success and topbar then
        local icon = topbar.new()
        icon:setImage(ClientConfig.UI.TOPBAR.ICON_ACTIVE)
        icon:setLabel(ClientConfig.UI.TOPBAR.TEXT)
        icon:setCaption(ClientConfig.UI.TOPBAR.CAPTION)
        icon:bindToggleKey(ClientConfig.UI.TOPBAR.BIND_KEY)

        icon:bindEvent("selected", function()
            UIService:ToggleUI()
        end)

        icon:bindEvent("deselected", function()
            UIService:ToggleUI()
        end)
    end
end

-- Keyboard shortcut
game:GetService("UserInputService").InputBegan:Connect(function(input)
    if input.KeyCode == ClientConfig.UI.TOPBAR.BIND_KEY then
        UIService:ToggleUI()
    end
end)

Logger:Info("SYSTEM", "✅ Music Player Client initialized")
