--[[
    OVHL SERVER CORE MODULE
    ========================================

    PATH (VS Code): src/ServerScriptService/OVHL/Core/APIService.lua
    PATH (Studio):  ServerScriptService.OVHL.Core.APIService

    VERSION: 1.0.0
    COMPILED: Rojo preserves structure

    PURPOSE: Google Sheets integration with DataStore cache
    DEPENDENCIES: OVHL.Core.ServiceRegistry, OVHL.Core.Logger

    NOTE:
    - Auto-required by OVHL bootstrapper
    - Access via: OVHL.ServerScriptService.OVHL.Core.APIService
]]

--[[
    API SERVICE (Server-only) - WITH DATASTORE CACHE
    Google Sheets integration with 24-hour cache
]]

local ServiceRegistry = require(game.ReplicatedStorage.OVHL.Core.ServiceRegistry)
local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")

local APIService = {}
APIService._cache = {}
APIService._lastFetch = 0
APIService.CACHE_DURATION = 300 -- 5 minutes memory cache
APIService.DATASTORE_CACHE_DURATION = 86400 -- 24 hours datastore cache
APIService.DATASTORE_KEY = "music_cache_v1"

APIService.API_URL =
    "https://script.googleusercontent.com/macros/echo?user_content_key=AehSKLgX1qYuFCL9kQs-rB_1wW2E4vZl57ztSv0fxM9AJQVsg1vkWYcRZjHSjR0maUW8sPNteGqEqlBqDtQruicJtVCS9gup-1zIEbK_C4BvX3FUF-Ed_ZTuvCcQrjkjy6mmBL__FE-rZ0mrJYxznkcGuvdO2unCRGK0KBm3tWVGtknDJtCk0AYFYb9iZ4F3Mo1aM4GohEyItTb87o-suycg1es28JonZQtxymrCLVRecXPehTG2ntCDjpEuim3cw15reqpKTtQUZehN-rbn60g91ya_SYF3EK_onVjlxQkb&lib=MLg2Vo_VvIFIWoKs1Ef_EnmvoM8vupKNJ"

-- DataStore functions
function APIService:LoadFromDataStore()
    local success, data = pcall(function()
        local MusicCacheStore = DataStoreService:GetDataStore("MusicPlayerCache")
        return MusicCacheStore:GetAsync(self.DATASTORE_KEY)
    end)

    if success and data then
        Logger:Info("API", "📦 Loaded cache from DataStore")
        return data
    else
        Logger:Warn("API", "❌ No DataStore cache found")
        return nil
    end
end

function APIService:SaveToDataStore(songsData)
    local cacheData = {
        songs = songsData,
        lastUpdated = os.time(),
        durationPreloaded = false,
    }

    local success, error = pcall(function()
        local MusicCacheStore = DataStoreService:GetDataStore("MusicPlayerCache")
        MusicCacheStore:SetAsync(self.DATASTORE_KEY, cacheData)
    end)

    if success then
        Logger:Info("API", "💾 Saved cache to DataStore")
        return true
    else
        Logger:Error("API", "❌ Failed to save to DataStore: " .. tostring(error))
        return false
    end
end

function APIService:FetchSongs(forceRefresh)
    -- ⚡ Priority 1: Memory Cache (5 minutes)
    if not forceRefresh and self._cache.data and os.time() - self._lastFetch < self.CACHE_DURATION then
        Logger:Debug("API", "Using memory cached data")
        return self._cache.data
    end

    -- ⚡ Priority 2: DataStore Cache (24 hours)
    if not forceRefresh then
        local dataStoreData = self:LoadFromDataStore()
        if dataStoreData and os.time() - dataStoreData.lastUpdated < self.DATASTORE_CACHE_DURATION then
            Logger:Info("API", "🔄 Using DataStore cached data")
            self._cache.data = dataStoreData.songs
            self._lastFetch = os.time()
            return dataStoreData.songs
        end
    end

    -- ⚡ Priority 3: Fetch from API
    Logger:Info("API", "🌐 Fetching from Google Sheets...")

    local success, result = pcall(function()
        return HttpService:GetAsync(self.API_URL)
    end)

    if not success then
        Logger:Error("API", "HTTP Request failed: " .. tostring(result))
        -- Fallback to cached data if available
        return self._cache.data or {}
    end

    local parseSuccess, parsedData = pcall(function()
        return HttpService:JSONDecode(result)
    end)

    if not parseSuccess or not parsedData.songs then
        Logger:Error("API", "Invalid API response")
        return self._cache.data or {}
    end

    -- Update both caches
    self._cache.data = parsedData.songs
    self._lastFetch = os.time()
    self:SaveToDataStore(parsedData.songs)

    -- Log stats
    local totalSongs = 0
    for _, songs in pairs(parsedData.songs) do
        if type(songs) == "table" then
            totalSongs = totalSongs + #songs
        end
    end

    Logger:Info("API", "✅ Fetched " .. totalSongs .. " songs")
    return parsedData.songs
end

function APIService:GetAllSongs()
    local songsData = self:FetchSongs(false)
    local allSongs = {}
    local uniqueIds = {}

    for genre, songs in pairs(songsData) do
        if type(songs) == "table" then
            for _, song in ipairs(songs) do
                if not uniqueIds[song.id] then
                    song.genre = genre
                    table.insert(allSongs, song)
                    uniqueIds[song.id] = true
                end
            end
        end
    end

    return allSongs
end

function APIService:ForceRefresh()
    Logger:Info("API", "🔄 Force refreshing cache...")
    local newData = self:FetchSongs(true) -- true = force refresh
    return newData
end

-- Start background auto-refresh
function APIService:StartAutoRefresh()
    task.spawn(function()
        while true do
            wait(self.DATASTORE_CACHE_DURATION) -- 24 hours
            Logger:Info("API", "🔄 Auto-refreshing cache...")
            self:FetchSongs(true)
        end
    end)
end

-- Register service
ServiceRegistry:RegisterService("APIService", APIService)

-- Preload data and start auto-refresh
task.spawn(function()
    wait(10) -- Wait for server to fully start
    APIService:FetchSongs(false) -- Initial load
    APIService:StartAutoRefresh() -- Start background refresh
end)

Logger:Info("API", "🔄 APIService with DataStore cache initialized")

return APIService
