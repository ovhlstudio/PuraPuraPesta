--[[
    OVHL SERVER BOOTSTRAPPER
    ========================================

    PATH (VS Code): src/ServerScriptService/OVHL/MusicPlayer/init.server.lua
    PATH (Studio):  ServerScriptService.OVHL.MusicPlayer.init.server

    VERSION: 1.0.0
    COMPILED: Rojo preserves structure

    PURPOSE: Server-side music player initialization
    DEPENDENCIES: OVHL.Core.ServiceRegistry, OVHL.Core.Logger

    NOTE:
    - Auto-required by OVHL bootstrapper
    - Access via: OVHL.ServerScriptService.OVHL.MusicPlayer.init.server
]]

--[[
    MUSIC PLAYER SERVER ENTRY - FIXED REMOTEEVENT
]]

local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)
local ServiceRegistry = require(game.ReplicatedStorage.OVHL.Core.ServiceRegistry)

Logger:Info("SYSTEM", "🎵 Music Player Server starting...")

-- Load core services
require(game.ServerScriptService.OVHL.Core.PermissionService)
require(game.ServerScriptService.OVHL.Core.APIService)

-- Load MusicPlayer services
require(game.ServerScriptService.OVHL.MusicPlayer.Services.AudioService)
require(game.ServerScriptService.OVHL.MusicPlayer.Services.PlaylistService)
local MusicController = require(game.ServerScriptService.OVHL.MusicPlayer.Controllers.MusicController)

-- Initialize playlist and AutoDJ dengan delay lebih pendek
task.spawn(function()
    wait(2) -- Wait 2 seconds for services to initialize

    local PlaylistService = ServiceRegistry:GetService("PlaylistService")
    local AudioService = ServiceRegistry:GetService("AudioService")

    if PlaylistService and AudioService then
        -- HAPUS: PlaylistService:RefreshPlaylist() - SUDAH DIHANDLE OLEH PlaylistService.lua
        AudioService:SetPlaylist(PlaylistService.filteredSongs)

        -- Start AutoDJ immediately if enabled
        if AudioService.autoDJEnabled and #PlaylistService.filteredSongs > 0 then
            Logger:Info("SYSTEM", "🤖 AutoDJ starting in 2 seconds...")
            wait(2)
            if not AudioService.isPlaying then
                AudioService:PlayNextSong()
            end
        end
    end
end)

-- ⚡ FIX: REMOTEEVENT SETUP YANG BENER!
local EventsFolder = game.ReplicatedStorage:FindFirstChild("MusicPlayerEvents")
if not EventsFolder then
    EventsFolder = Instance.new("Folder")
    EventsFolder.Name = "MusicPlayerEvents"
    EventsFolder.Parent = game.ReplicatedStorage
    Logger:Info("SYSTEM", "✅ Created MusicPlayerEvents folder")
end

local MusicControlEvent = EventsFolder:FindFirstChild("MusicControl")
if not MusicControlEvent then
    MusicControlEvent = Instance.new("RemoteEvent")
    MusicControlEvent.Name = "MusicControl"
    MusicControlEvent.Parent = EventsFolder
    Logger:Info("SYSTEM", "✅ Created MusicControl RemoteEvent")
end

local UpdateUIEvent = EventsFolder:FindFirstChild("UpdateUI")
if not UpdateUIEvent then
    UpdateUIEvent = Instance.new("RemoteEvent")
    UpdateUIEvent.Name = "UpdateUI"
    UpdateUIEvent.Parent = EventsFolder
    Logger:Info("SYSTEM", "✅ Created UpdateUI RemoteEvent")
end

-- ⚡ FIX: PASTIKAN REMOTEEVENTS SUDAH DI-SET SEBELUM DIPAKAI!
local remoteEventsReady = false

-- Function untuk check remote events
local function ensureRemoteEvents()
    if remoteEventsReady then
        return true
    end

    MusicControlEvent = EventsFolder:FindFirstChild("MusicControl")
    UpdateUIEvent = EventsFolder:FindFirstChild("UpdateUI")

    if MusicControlEvent and UpdateUIEvent then
        remoteEventsReady = true
        Logger:Info("SYSTEM", "✅ RemoteEvents ready to use")
        return true
    else
        Logger:Error("SYSTEM", "❌ RemoteEvents not ready!")
        return false
    end
end

-- Music Control Event Handler
MusicControlEvent.OnServerEvent:Connect(function(player, action, data)
    -- ⚡ FIX: CHECK REMOTEEVENTS SEBELUM DIPAKAI
    if not ensureRemoteEvents() then
        Logger:Error("SYSTEM", "RemoteEvents not available for: " .. action)
        return
    end

    Logger:Debug("SYSTEM", "Music control: " .. player.Name .. " -> " .. tostring(action))

    local success, result = pcall(function()
        if action == "playSong" then
            return MusicController:PlaySong(data.songData, player)
        elseif action == "playManual" then
            return MusicController:PlayManual(data.assetId, player)
        elseif action == "togglePlay" then
            return MusicController:TogglePlayback(player)
        elseif action == "stop" then
            return MusicController:StopPlayback(player)
        elseif action == "next" then
            return MusicController:NextSong(player)
        elseif action == "previous" then
            return MusicController:PreviousSong(player)
        elseif action == "setVolume" then
            return MusicController:SetVolume(data.volume, player)
        elseif action == "toggleAutoDJ" then
            return MusicController:ToggleAutoDJ(player)
        elseif action == "refresh" then
            return MusicController:RefreshPlaylist(player)
        elseif action == "refreshPlaylist" then
            Logger:Info("SYSTEM", "🔄 RefreshPlaylist received from " .. player.Name)
            return MusicController:RefreshPlaylist(player)
        elseif action == "searchSongs" then
            local results = MusicController:SearchSongs(data.query)
            UpdateUIEvent:FireClient(player, "SearchResults", results)
            return true, "Search completed"
        elseif action == "applyGenreFilter" then
            return MusicController:ApplyGenreFilter(data.genre)
        elseif action == "getPlaylistData" then
            local playlistData = MusicController:GetPlaylistData()
            UpdateUIEvent:FireClient(player, "PlaylistData", playlistData)
            return true, "Playlist data sent"
        elseif action == "getPlaybackInfo" then
            local playbackInfo = MusicController:GetPlaybackInfo()
            if playbackInfo then
                UpdateUIEvent:FireClient(player, "NowPlaying", playbackInfo.songData)
                UpdateUIEvent:FireClient(player, "PlaybackInfo", playbackInfo)
            end
            return true, "Playback info sent"
        elseif action == "getAdminStatus" then
            local PermissionService = ServiceRegistry:GetService("PermissionService")
            local isAdmin = PermissionService and PermissionService:IsAdmin(player) or false
            UpdateUIEvent:FireClient(player, "AdminStatus", isAdmin)
            return true, "Admin status sent"
        end

        return false, "Unknown action"
    end)

    if not success then
        Logger:Error("SYSTEM", "Error in music control: " .. tostring(result))
    end
end)

-- Player connection handling
game.Players.PlayerAdded:Connect(function(player)
    Logger:Info("SYSTEM", "Player joined: " .. player.Name)

    -- Send initial data dengan delay
    task.delay(1, function()
        -- ⚡ FIX: CHECK REMOTEEVENTS SEBELUM FIRE CLIENT
        if not ensureRemoteEvents() then
            Logger:Error("SYSTEM", "Cannot send initial data - RemoteEvents not ready")
            return
        end

        -- ⚡ DEBUG: Check playlist data
        local playlistData = MusicController:GetPlaylistData()
        Logger:Info("SYSTEM", "🔥 DEBUG: Sending playlist data to " .. player.Name)
        Logger:Info("SYSTEM", "🔥 DEBUG: Songs count: " .. #playlistData.songs)
        Logger:Info("SYSTEM", "🔥 DEBUG: Genres count: " .. #playlistData.genres)

        UpdateUIEvent:FireClient(player, "PlaylistData", playlistData)

        -- Send current playback info
        local playbackInfo = MusicController:GetPlaybackInfo()
        if playbackInfo then
            UpdateUIEvent:FireClient(player, "NowPlaying", playbackInfo.songData)
            UpdateUIEvent:FireClient(player, "PlaybackInfo", playbackInfo)
        end

        -- Send admin status
        local PermissionService = ServiceRegistry:GetService("PermissionService")
        local isAdmin = PermissionService and PermissionService:IsAdmin(player) or false
        UpdateUIEvent:FireClient(player, "AdminStatus", isAdmin)

        -- Send current volume
        local AudioService = ServiceRegistry:GetService("AudioService")
        UpdateUIEvent:FireClient(player, "VolumeUpdate", AudioService.currentVolume)
    end)
end)

-- Broadcast playback updates to all clients
local function broadcastPlaybackUpdate()
    -- ⚡ FIX: CHECK REMOTEEVENTS SEBELUM FIRE ALL CLIENTS
    if not ensureRemoteEvents() then
        return
    end

    local AudioService = ServiceRegistry:GetService("AudioService")
    if not AudioService then
        return
    end

    local playbackInfo = AudioService:GetCurrentPlaybackInfo()
    if playbackInfo then
        UpdateUIEvent:FireAllClients("NowPlaying", playbackInfo.songData)
        UpdateUIEvent:FireAllClients("PlaybackInfo", playbackInfo)
    else
        UpdateUIEvent:FireAllClients("PlaybackStopped")
    end
end

-- Periodic playback updates
task.spawn(function()
    while true do
        wait(1) -- Update every second
        broadcastPlaybackUpdate()
    end
end)

Logger:Info("SYSTEM", "✅ Complete Music Player Server initialized")
