--[[
    PLAYLIST SERVICE (Server)
    Playlist management and AutoDJ logic
]]

local ServiceRegistry = require(game.ReplicatedStorage.OVHL.Core.ServiceRegistry)
local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)

local PlaylistService = {}
PlaylistService.songs = {}
PlaylistService.filteredSongs = {}
PlaylistService.currentFilter = "all"

function PlaylistService:RefreshPlaylist()
    local APIService = ServiceRegistry:GetService("APIService")
    if not APIService then
        Logger:Error("PLAYLIST", "APIService not available")
        self.songs = {}
        self:ApplyFilter(self.currentFilter)
        return
    end

    self.songs = APIService:GetAllSongs()
    self:ApplyFilter(self.currentFilter)

    -- ⚡ FIX: SET PLAYLIST KE AUDIOSERVICE!
    local AudioService = ServiceRegistry:GetService("AudioService")
    if AudioService then
        AudioService:SetPlaylist(self.filteredSongs)
        Logger:Info("PLAYLIST", "🎵 Playlist set to AudioService: " .. #self.filteredSongs .. " songs")
    end

    if self.songs and #self.songs > 0 then
        Logger:Info("PLAYLIST", "✅ Playlist refreshed: " .. #self.songs .. " total songs")
    else
        Logger:Warn("PLAYLIST", "⚠️ No songs loaded, playlist empty")
    end
end

function PlaylistService:ApplyFilter(filter)
    self.currentFilter = filter

    if filter == "all" then
        self.filteredSongs = self.songs
    else
        self.filteredSongs = {}
        for _, song in ipairs(self.songs) do
            if song.genre and song.genre:lower() == filter:lower() then
                table.insert(self.filteredSongs, song)
            end
        end
    end

    Logger:Debug("PLAYLIST", "Filter applied: " .. filter .. " -> " .. #self.filteredSongs .. " songs")
end

function PlaylistService:GetGenres()
    local genres = {}
    for _, song in ipairs(self.songs) do
        if song.genre and not genres[song.genre] then
            genres[song.genre] = true
        end
    end

    local genreList = { "all" }
    for genre in pairs(genres) do
        table.insert(genreList, genre)
    end

    return genreList
end

function PlaylistService:SearchSongs(query)
    if not query or #query < 2 then
        return self.filteredSongs
    end

    local results = {}
    local lowerQuery = query:lower()

    for _, song in ipairs(self.filteredSongs) do
        if
            (song.title and song.title:lower():find(lowerQuery))
            or (song.artist and song.artist:lower():find(lowerQuery))
        then
            table.insert(results, song)
        end
    end

    return results
end

function PlaylistService:GetSongById(songId)
    for _, song in ipairs(self.songs) do
        if tostring(song.id) == tostring(songId) then
            return song
        end
    end
    return nil
end

-- Register service
ServiceRegistry:RegisterService("PlaylistService", PlaylistService)

-- Initial load dengan delay lebih pendek
task.spawn(function()
    wait(3) -- Tunggu services lain initialize
    PlaylistService:RefreshPlaylist()
end)

Logger:Info("PLAYLIST", "PlaylistService initialized")

return PlaylistService
