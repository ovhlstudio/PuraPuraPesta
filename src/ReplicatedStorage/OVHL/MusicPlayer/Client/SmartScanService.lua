--[[
    SMART SCAN SERVICE - Component-Based UI Discovery
]]

local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)

local SmartScanService = {}

-- Helper function untuk count table
local function countTable(tbl)
    local count = 0
    for _ in pairs(tbl) do
        count = count + 1
    end
    return count
end

-- COMPONENT REGISTRY - Semua possible names untuk setiap component
SmartScanService.ComponentRegistry = {
    -- BUTTONS
    PLAY_PAUSE = { "MainActionButton", "PlayPauseButton", "PlayButton", "PauseButton" },
    PREVIOUS = { "PrevButton", "PreviousButton", "BackButton" },
    NEXT = { "NextButton", "SkipButton", "ForwardButton" },
    REFRESH = { "RefreshPlaylist", "RefreshButton", "UpdateButton", "ReloadButton" },
    PLAY_EXTERNAL = { "PlayExternal", "ManualPlay", "ExternalPlay" },

    -- VOLUME CONTROLS
    VOLUME_UP = { "VolUp", "VolumeUp", "VolumeIncrease" },
    VOLUME_DOWN = { "VolDown", "VolumeDown", "VolumeDecrease" },

    -- DISPLAY ELEMENTS
    NOW_PLAYING_TITLE = { "NowPlayingTitle", "SongTitle", "CurrentTitle" },
    SONG_ARTIST = { "SongArtist", "ArtistName", "CurrentArtist" },
    ALBUM_ART = { "AlbumArt", "AlbumCover", "SongImage" },
    TIME_LABEL = { "TimeLabel", "ProgressTime", "SongTime" },

    -- PROGRESS BARS
    SEEK_FRAME = { "SeekFrame", "ProgressFrame", "SongProgress" },
    SEEK_BAR = { "SeekBar", "ProgressBar", "SongBar" },
    SEEK_FILL = { "SeekFill", "ProgressFill", "SongFill" },

    -- VOLUME DISPLAY
    VOLUME_FRAME = { "VolumeFrame", "VolumeControl", "VolControl" },
    VOL_SLIDER = { "VolSlider", "VolumeSlider", "VolumeBar" },
    VOL_FILL = { "VolFill", "VolumeFill", "VolumeLevel" },

    -- INPUTS
    MANUAL_INPUT = { "ManualInputBox", "AssetIdInput", "SongInput" },

    -- LISTS & TEMPLATES
    SONG_LIST = { "SongList", "MusicList", "Playlist" },
    SONG_TEMPLATE = { "SongTemplate", "SongItemTemplate", "TrackTemplate" },

    -- MAIN CONTAINERS
    MAIN_FRAME = { "MainFrame", "PlayerFrame", "MusicFrame" },
    NOW_PLAYING = { "NowPlaying", "CurrentSong", "NowPlayingFrame" },
    RIGHT_SECTION = { "RightSection", "PlaylistSection", "SongListSection" },
    CONTROLS_FRAME = { "ControlsFrame", "ControlButtons", "PlayerControls" },
}

-- SMART FINDER - Cari component berdasarkan possible names
function SmartScanService:FindComponent(parent, componentKey)
    local possibleNames = self.ComponentRegistry[componentKey]
    if not possibleNames then
        Logger:Warn("SMART_SCAN", "❌ Unknown component key: " .. tostring(componentKey))
        return nil
    end

    -- Recursive search function
    local function searchRecursive(obj)
        if not obj then
            return nil
        end

        -- Check direct children first
        for _, child in ipairs(obj:GetChildren()) do
            for _, name in ipairs(possibleNames) do
                if child.Name == name then
                    Logger:Debug("SMART_SCAN", "✅ Found: " .. componentKey .. " -> " .. child:GetFullName())
                    return child
                end
            end

            -- Search recursively
            local found = searchRecursive(child)
            if found then
                return found
            end
        end

        return nil
    end

    local found = searchRecursive(parent)
    if not found then
        Logger:Warn(
            "SMART_SCAN",
            "❌ Not found: " .. componentKey .. " (tried: " .. table.concat(possibleNames, ", ") .. ")"
        )
    end

    return found
end

-- SCAN ALL COMPONENTS - Scan sekali untuk semua components
function SmartScanService:ScanAllComponents(uiRoot)
    Logger:Info("SMART_SCAN", "🔍 Scanning all UI components...")

    local components = {}
    local foundCount = 0

    for componentKey, possibleNames in pairs(self.ComponentRegistry) do
        local element = self:FindComponent(uiRoot, componentKey)
        if element then
            components[componentKey] = element
            foundCount = foundCount + 1
        end
    end

    Logger:Info(
        "SMART_SCAN",
        "🎯 Scan completed: " .. foundCount .. "/" .. countTable(self.ComponentRegistry) .. " components found"
    )
    return components
end

return SmartScanService
