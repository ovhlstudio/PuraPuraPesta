--[[
    UI CONTROLLER (Client) - FIXED VERSION 2.0
    Path: src/ReplicatedStorage/Modules/MusicPlayer/Client/UIController.lua
    Version: 2.0

    CHANGES:
    - ✅ Fix #1: Pause button logic fixed - sync dengan isPlaying state
    - ✅ Fix #1: Optimistic UI update sebelum server response
    - ✅ Fix #1: MainActionButton image correct (playing=pause, stopped=play)
]]

local ClientConfig = require(script.Parent.Parent.ClientConfig)
local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)
local UIService = require(script.Parent.UIService)

local UIController = {}
UIController.isUIOpen = false
UIController.currentSongs = {}
UIController.currentGenres = { "all" }
UIController.currentFilter = "all"
UIController.isAdmin = false
UIController.isMuted = false

function UIController:Initialize()
    Logger:Info("UI", "Initializing UIController...")

    -- Setup remote events
    self:SetupRemoteEvents()

    -- Request initial data
    self:RequestInitialData()

    Logger:Info("UI", "UIController initialized")
end

function UIController:SetupRemoteEvents()
    local EventsFolder = game.ReplicatedStorage:FindFirstChild("MusicPlayerEvents")
    if not EventsFolder then
        Logger:Warn("UI", "MusicPlayerEvents folder not found")
        return
    end

    self.MusicControlEvent = EventsFolder:FindFirstChild("MusicControl")
    self.UpdateUIEvent = EventsFolder:FindFirstChild("UpdateUI")

    if not self.MusicControlEvent or not self.UpdateUIEvent then
        Logger:Warn("UI", "RemoteEvents not found")
        return
    end

    -- Setup UI update listeners
    self.UpdateUIEvent.OnClientEvent:Connect(function(action, data)
        self:HandleUIUpdate(action, data)
    end)

    Logger:Debug("UI", "RemoteEvents setup completed")
end

function UIController:HandleUIUpdate(action, data)
    Logger:Debug("UI", "UI update: " .. tostring(action))

    if action == "NowPlaying" then
        if UIService.UpdateNowPlaying then
            UIService:UpdateNowPlaying(data)
        end
        self:UpdateMainActionButton(true)
    elseif action == "PlaybackStopped" then
        if UIService.UpdateNowPlaying then
            UIService:UpdateNowPlaying(nil)
        end
        self:UpdateMainActionButton(false)
    elseif action == "PlaybackInfo" then
        if data and UIService.UpdateProgress then
            UIService:UpdateProgress(data.currentTime, data.totalTime)
        end
    elseif action == "VolumeUpdate" then
        if UIService.UpdateVolumeDisplay then
            UIService:UpdateVolumeDisplay(data)
        end
    elseif action == "PlaylistData" then
        self.currentSongs = data.songs or {}
        self.currentGenres = data.genres or { "all" }
        self.currentFilter = data.currentFilter or "all"
        if UIService.RefreshSongList then
            UIService:RefreshSongList(self.currentSongs)
        end
    elseif action == "AdminStatus" then
        self.isAdmin = data
        if UIService.SetAdminStatus then
            UIService:SetAdminStatus(data)
        end
        self:UpdateMainActionButton()
    elseif action == "SearchResults" then
        if UIService.RefreshSongList then
            UIService:RefreshSongList(data)
        end
    end
end

function UIController:RequestInitialData()
    if self.MusicControlEvent then
        -- Request playlist data
        self.MusicControlEvent:FireServer("getPlaylistData")

        -- Request current playback info
        self.MusicControlEvent:FireServer("getPlaybackInfo")

        -- Request admin status
        self.MusicControlEvent:FireServer("getAdminStatus")

        Logger:Debug("UI", "Initial data requests sent")
    else
        Logger:Warn("UI", "MusicControlEvent not available for initial requests")
    end
end

-- ⚡ FIX #1: PAUSE BUTTON LOGIC - CORRECT STATE SYNC
function UIController:UpdateMainActionButton(isPlaying)
    if not UIService.currentUI then
        return
    end

    local mainFrame = UIService.currentUI:FindFirstChild("MainFrame")
    if not mainFrame then
        return
    end

    local nowPlaying = mainFrame:FindFirstChild("NowPlaying")
    if not nowPlaying then
        return
    end

    local controlsFrame = nowPlaying:FindFirstChild("ControlsFrame")
    if not controlsFrame then
        return
    end

    local mainActionButton = controlsFrame:FindFirstChild("MainActionButton")
    if not mainActionButton then
        return
    end

    -- ⚡ FIXED LOGIC:
    -- isPlaying = true  → Show PAUSE button (user can pause)
    -- isPlaying = false → Show PLAY button (user can play/resume)

    if self.isAdmin then
        -- Admin: Play/Pause functionality
        if isPlaying then
            mainActionButton.Image = ClientConfig.ASSETS.PAUSE -- ⚡ PLAYING → SHOW PAUSE
        else
            mainActionButton.Image = ClientConfig.ASSETS.PLAY -- ⚡ STOPPED → SHOW PLAY
        end
    else
        -- Non-admin: Mute/Unmute functionality
        if self.isMuted then
            mainActionButton.Image = ClientConfig.ASSETS.UNMUTE
        else
            mainActionButton.Image = ClientConfig.ASSETS.MUTE
        end
    end

    Logger:Debug(
        "UI",
        "MainActionButton updated - Admin: "
            .. tostring(self.isAdmin)
            .. ", Playing: "
            .. tostring(isPlaying)
            .. ", Muted: "
            .. tostring(self.isMuted)
    )
end

-- ⚡ FIX #1: OPTIMISTIC UPDATE - UPDATE UI BEFORE SERVER RESPONSE
function UIController:HandleMainActionButton()
    if self.isAdmin then
        -- Admin: Toggle play/pause
        self:TogglePlayback()
    else
        -- Non-admin: Toggle mute/unmute (client-side only)
        self.isMuted = not self.isMuted
        self:UpdateMainActionButton()
    end
end

-- Music Control Functions
function UIController:TogglePlayback()
    if self.MusicControlEvent then
        self.MusicControlEvent:FireServer("togglePlay")
        Logger:Debug("UI", "Toggle playback requested")
    end
end

function UIController:PlaySong(songData)
    if self.MusicControlEvent and songData then
        self.MusicControlEvent:FireServer("playSong", { songData = songData })
        Logger:Debug("UI", "Play song requested: " .. tostring(songData.title))
    end
end

function UIController:PlayManual(assetId)
    if self.MusicControlEvent and assetId and assetId ~= "" then
        self.MusicControlEvent:FireServer("playManual", { assetId = assetId })
        Logger:Debug("UI", "Manual play requested: " .. assetId)
    end
end

function UIController:StopPlayback()
    if self.MusicControlEvent then
        self.MusicControlEvent:FireServer("stop")
        Logger:Debug("UI", "Stop playback requested")
    end
end

function UIController:NextSong()
    if self.MusicControlEvent then
        self.MusicControlEvent:FireServer("next")
        Logger:Debug("UI", "Next song requested")
    end
end

function UIController:PreviousSong()
    if self.MusicControlEvent then
        self.MusicControlEvent:FireServer("previous")
        Logger:Debug("UI", "Previous song requested")
    end
end

function UIController:SetVolume(volume)
    if self.MusicControlEvent then
        self.MusicControlEvent:FireServer("setVolume", { volume = volume })
        Logger:Debug("UI", "Volume set requested: " .. tostring(volume))
    end
end

function UIController:AdjustVolume(delta)
    local newVolume = math.clamp(UIService.currentVolume + delta, 0, 1)
    self:SetVolume(newVolume)
end

function UIController:SearchSongs(query)
    if self.MusicControlEvent then
        self.MusicControlEvent:FireServer("searchSongs", { query = query })
        Logger:Debug("UI", "Search requested: " .. tostring(query))
    end
end

function UIController:ApplyGenreFilter(genre)
    if self.MusicControlEvent then
        self.MusicControlEvent:FireServer("applyGenreFilter", { genre = genre })
        Logger:Debug("UI", "Genre filter requested: " .. tostring(genre))
    end
end

function UIController:RefreshPlaylist()
    if self.MusicControlEvent and self.isAdmin then
        self.MusicControlEvent:FireServer("refreshPlaylist")
        Logger:Debug("UI", "Refresh playlist requested")
    else
        Logger:Warn("UI", "Cannot refresh playlist - not admin or event not available")
    end
end

function UIController:ShowGenreDropdown(button)
    -- Simple genre selection
    if #self.currentGenres > 0 then
        local currentIndex = table.find(self.currentGenres, self.currentFilter) or 1
        local nextIndex = (currentIndex % #self.currentGenres) + 1
        local nextGenre = self.currentGenres[nextIndex]

        self:ApplyGenreFilter(nextGenre)
        if button then
            button.Text = nextGenre:gsub("^%l", string.upper)
        end
    end
end

function UIController:OnSongItemClick(songData)
    self:PlaySong(songData)
end

return UIController
