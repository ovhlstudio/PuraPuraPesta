--[[
    MUSIC CONTROLLER (Server) - ENHANCED
    Complete business logic for music player
]]

local ServiceRegistry = require(game.ReplicatedStorage.OVHL.Core.ServiceRegistry)
local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)
local Config = require(script.Parent.Parent.Config)

local MusicController = {}

function MusicController:PlaySong(songData, player)
    local PermissionService = ServiceRegistry:GetService("PermissionService")
    if not PermissionService:IsAdmin(player) then
        return false, "Admin permission required"
    end

    local AudioService = ServiceRegistry:GetService("AudioService")
    local success = AudioService:PlaySong(songData)

    if success then
        Logger:Info("SYSTEM", "🎵 Admin play: " .. player.Name .. " -> " .. (songData.title or "Unknown"))
        return true, "Now playing: " .. (songData.title or "Unknown")
    else
        return false, "Failed to play song"
    end
end

function MusicController:PlayManual(assetId, player)
    local PermissionService = ServiceRegistry:GetService("PermissionService")
    if not PermissionService:CanUseCommand(player, "playManual") then
        return false, "No permission"
    end

    local AudioService = ServiceRegistry:GetService("AudioService")
    local duration = AudioService:GetSoundDuration(assetId)

    local songData = {
        id = assetId,
        title = "Manual: " .. assetId,
        artist = "User Input",
        assetId = assetId,
        albumArtId = Config.AUDIO.DEFAULT_ALBUM_ART, -- ⚡ PASTIKAN INI ADA!
        genre = "MANUAL",
        duration = duration,
    }

    local success = AudioService:PlaySong(songData)

    if success then
        Logger:Info("SYSTEM", "🔧 Manual play: " .. player.Name .. " -> " .. assetId)
        return true, "Playing manual input"
    else
        return false, "Failed to play sound"
    end
end

function MusicController:TogglePlayback(player)
    local PermissionService = ServiceRegistry:GetService("PermissionService")
    if not PermissionService:IsAdmin(player) then
        return false, "Admin only"
    end

    local AudioService = ServiceRegistry:GetService("AudioService")
    if AudioService.isPlaying then
        AudioService:PauseSong()
        return true, "Playback paused"
    else
        AudioService:ResumeSong()
        return true, "Playback resumed"
    end
end

function MusicController:StopPlayback(player)
    local PermissionService = ServiceRegistry:GetService("PermissionService")
    if not PermissionService:CanUseCommand(player, "stop") then
        return false, "No permission"
    end

    local AudioService = ServiceRegistry:GetService("AudioService")
    AudioService:StopSong()
    return true, "Playback stopped"
end

function MusicController:NextSong(player)
    local PermissionService = ServiceRegistry:GetService("PermissionService")
    if not PermissionService:CanUseCommand(player, "next") then
        return false, "No permission"
    end

    local AudioService = ServiceRegistry:GetService("AudioService")
    local success = AudioService:PlayNextSong()
    return success, success and "Next song" or "No next song"
end

function MusicController:PreviousSong(player)
    local PermissionService = ServiceRegistry:GetService("PermissionService")
    if not PermissionService:CanUseCommand(player, "previous") then
        return false, "No permission"
    end

    local AudioService = ServiceRegistry:GetService("AudioService")
    local success = AudioService:PlayPreviousSong()
    return success, success and "Previous song" or "No previous song"
end

function MusicController:SetVolume(volume, player)
    local AudioService = ServiceRegistry:GetService("AudioService")
    local newVolume = AudioService:SetVolume(volume)
    return true, "Volume set to " .. math.floor(newVolume * 100) .. "%"
end

function MusicController:ToggleAutoDJ(player)
    local PermissionService = ServiceRegistry:GetService("PermissionService")
    if not PermissionService:CanUseCommand(player, "toggleAutoDJ") then
        return false, "No permission"
    end

    local AudioService = ServiceRegistry:GetService("AudioService")
    local enabled = AudioService:ToggleAutoDJ()
    return true, "AutoDJ " .. (enabled and "enabled" or "disabled")
end

function MusicController:RefreshPlaylist(player)
    local PermissionService = ServiceRegistry:GetService("PermissionService")
    if not PermissionService:CanUseCommand(player, "refresh") then
        return false, "No permission"
    end

    local APIService = ServiceRegistry:GetService("APIService")
    local PlaylistService = ServiceRegistry:GetService("PlaylistService")

    if APIService and PlaylistService then
        -- Force refresh from API
        APIService:ForceRefresh()
        PlaylistService:RefreshPlaylist()

        local AudioService = ServiceRegistry:GetService("AudioService")
        AudioService:SetPlaylist(PlaylistService.filteredSongs)

        return true, "Playlist refreshed from API"
    else
        return false, "Services not available"
    end
end

function MusicController:GetPlaybackInfo()
    local AudioService = ServiceRegistry:GetService("AudioService")
    return AudioService:GetCurrentPlaybackInfo()
end

function MusicController:GetPlaylistData()
    local PlaylistService = ServiceRegistry:GetService("PlaylistService")
    return {
        songs = PlaylistService.filteredSongs,
        genres = PlaylistService:GetGenres(),
        currentFilter = PlaylistService.currentFilter,
    }
end

function MusicController:SearchSongs(query)
    local PlaylistService = ServiceRegistry:GetService("PlaylistService")
    return PlaylistService:SearchSongs(query)
end

function MusicController:ApplyGenreFilter(genre)
    local PlaylistService = ServiceRegistry:GetService("PlaylistService")
    PlaylistService:ApplyFilter(genre)

    local AudioService = ServiceRegistry:GetService("AudioService")
    AudioService:SetPlaylist(PlaylistService.filteredSongs)

    return true, "Filter applied: " .. genre
end

Logger:Info("SYSTEM", "🎵 Enhanced MusicController initialized")

return MusicController
