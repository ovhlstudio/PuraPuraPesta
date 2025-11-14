--[[
    UI SERVICE (Client) - FIXED VERSION 2.0
    Path: src/ReplicatedStorage/Modules/MusicPlayer/Client/UIService.lua
    Version: 2.0

    CHANGES:
    - ✅ Fix #4: Volume slider immediate update (optimistic UI)
    - ✅ Fix #4: VolFill size updated instantly on drag
    - ✅ Fix #4: No wait for server response for visual feedback
]]

local ClientConfig = require(script.Parent.Parent.ClientConfig)
local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)
local UIBuilder = require(script.Parent.UIBuilder)
local SmartScanService = require(script.Parent.SmartScanService)

local UIService = {}
UIService.isVisible = false
UIService.currentUI = nil
UIService.currentVolume = ClientConfig.AUDIO.DEFAULT_VOLUME
UIService.isAdmin = false
UIService._handlersSetup = false
UIService._components = {}

function UIService:getMusicPlayerUI(player)
    if ClientConfig.UI.HARDCODE then
        Logger:Info("UI", "Using hardcode UI mode")
        return UIBuilder:CreateMusicPlayerUI()
    else
        Logger:Info("UI", "Using ScreenGui mode: " .. ClientConfig.UI.SCREEN_GUI_NAME)
        return self:smartScanUI(player)
    end
end

function UIService:smartScanUI(player)
    Logger:Debug("UI", "🔍 Scanning for ScreenGui: '" .. ClientConfig.UI.SCREEN_GUI_NAME .. "'")

    if not player then
        Logger:Error("UI", "No player provided for smartScanUI")
        return nil
    end

    local playerGUI = player:FindFirstChild("PlayerGui")
    if not playerGUI then
        Logger:Error("UI", "PlayerGui not found for player: " .. player.Name)
        return nil
    end

    local screenGui = playerGUI:FindFirstChild(ClientConfig.UI.SCREEN_GUI_NAME)

    if not screenGui then
        Logger:Debug("UI", "ScreenGui not found in PlayerGui, checking StarterGui...")
        local starterGUI = game.StarterGui:FindFirstChild(ClientConfig.UI.SCREEN_GUI_NAME)

        if starterGUI then
            Logger:Info("UI", "🔥 Cloning ScreenGui from StarterGui...")
            screenGui = starterGUI:Clone()
            screenGui.Parent = playerGUI
            Logger:Info("UI", "✅ ScreenGui cloned to PlayerGui")
        else
            Logger:Warn("UI", "'" .. ClientConfig.UI.SCREEN_GUI_NAME .. "' not found in PlayerGui or StarterGui")
            return nil
        end
    end

    if screenGui then
        Logger:Info("UI", "✅ Found ScreenGui: " .. screenGui:GetFullName())
        screenGui.Enabled = ClientConfig.UI.START_VISIBLE

        self.currentUI = screenGui
        self.isVisible = ClientConfig.UI.START_VISIBLE

        -- SMART SCAN SETUP
        self:SetupUIHandlers()

        Logger:Info("UI", "✅ ScreenGui mode activated")
        return screenGui
    end

    return nil
end

function UIService:SetupUIHandlers()
    if self._handlersSetup then
        Logger:Debug("UI", "🔄 Handlers already setup, skipping...")
        return
    end

    if not self.currentUI then
        Logger:Error("UI", "❌ No current UI for SetupUIHandlers")
        return
    end

    Logger:Info("UI", "🎯 Setting up UI handlers with SMART SCAN...")

    -- SCAN SEMUA COMPONENTS SEKALI
    self._components = SmartScanService:ScanAllComponents(self.currentUI)

    -- SETUP HANDLERS
    self:SetupButtonHandlers()
    self:SetupVolumeHandlers()
    self:SetupInputHandlers()

    self._handlersSetup = true
    Logger:Info("UI", "✅ SMART SCAN handlers setup completed")
end

function UIService:SetupButtonHandlers()
    local UIController = require(script.Parent.UIController)

    -- MAIN ACTION BUTTON
    local mainActionBtn = self._components.PLAY_PAUSE
    if mainActionBtn then
        mainActionBtn.MouseButton1Click:Connect(function()
            Logger:Info("UI", "🎵 MainActionButton clicked")
            UIController:HandleMainActionButton()
        end)
        Logger:Debug("UI", "✅ MainActionButton handler connected")
    end

    -- PREVIOUS BUTTON
    local prevBtn = self._components.PREVIOUS
    if prevBtn then
        prevBtn.MouseButton1Click:Connect(function()
            Logger:Info("UI", "⏮️ Previous clicked")
            UIController:PreviousSong()
        end)
        Logger:Debug("UI", "✅ Previous button handler connected")
    end

    -- NEXT BUTTON
    local nextBtn = self._components.NEXT
    if nextBtn then
        nextBtn.MouseButton1Click:Connect(function()
            Logger:Info("UI", "⏭️ Next clicked")
            UIController:NextSong()
        end)
        Logger:Debug("UI", "✅ Next button handler connected")
    end

    -- REFRESH BUTTON
    local refreshBtn = self._components.REFRESH
    if refreshBtn then
        refreshBtn.MouseButton1Click:Connect(function()
            Logger:Info("UI", "🔄 Refresh clicked")
            UIController:RefreshPlaylist()
        end)
        Logger:Debug("UI", "✅ Refresh button handler connected")
    end
end

-- ⚡ FIX #4: VOLUME SLIDER IMMEDIATE UPDATE
function UIService:SetupVolumeHandlers()
    local UIController = require(script.Parent.UIController)

    -- VOLUME UP
    local volUp = self._components.VOLUME_UP
    if volUp then
        volUp.MouseButton1Click:Connect(function()
            Logger:Info("UI", "🔊 Volume Up")
            local newVolume = math.clamp(self.currentVolume + 0.1, 0, 1)

            -- ⚡ IMMEDIATE UI UPDATE
            local volFill = self._components.VOL_FILL
            if volFill then
                volFill.Size = UDim2.new(newVolume, 0, 1, 0)
                self.currentVolume = newVolume
            end

            -- Then fire to server
            UIController:AdjustVolume(0.1)
        end)
        Logger:Debug("UI", "✅ Volume Up handler connected")
    end

    -- VOLUME DOWN
    local volDown = self._components.VOLUME_DOWN
    if volDown then
        volDown.MouseButton1Click:Connect(function()
            Logger:Info("UI", "🔉 Volume Down")
            local newVolume = math.clamp(self.currentVolume - 0.1, 0, 1)

            -- ⚡ IMMEDIATE UI UPDATE
            local volFill = self._components.VOL_FILL
            if volFill then
                volFill.Size = UDim2.new(newVolume, 0, 1, 0)
                self.currentVolume = newVolume
            end

            -- Then fire to server
            UIController:AdjustVolume(-0.1)
        end)
        Logger:Debug("UI", "✅ Volume Down handler connected")
    end

    -- ⚡ FIX #4: VOLUME SLIDER DRAG WITH IMMEDIATE UPDATE
    local volSlider = self._components.VOL_SLIDER
    local volFill = self._components.VOL_FILL

    if volSlider and volFill then
        local dragging = false

        local function updateVolumeFromMouse()
            local mouse = game.Players.LocalPlayer:GetMouse()
            local sliderAbsolutePos = volSlider.AbsolutePosition.X
            local sliderAbsoluteSize = volSlider.AbsoluteSize.X
            local mouseX = mouse.X

            local relativeX = mouseX - sliderAbsolutePos
            local volume = math.clamp(relativeX / sliderAbsoluteSize, 0, 1)

            -- ⚡ IMMEDIATE UI UPDATE (OPTIMISTIC)
            volFill.Size = UDim2.new(volume, 0, 1, 0)
            self.currentVolume = volume

            -- Then fire to server (async)
            UIController:SetVolume(volume)
        end

        -- Mouse down
        volSlider.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                updateVolumeFromMouse()
            end
        end)

        -- Mouse drag
        game:GetService("UserInputService").InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                updateVolumeFromMouse()
            end
        end)

        -- Mouse up
        game:GetService("UserInputService").InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)

        Logger:Debug("UI", "✅ Volume Slider draggable connected (with immediate update)")
    end
end

function UIService:SetupInputHandlers()
    local UIController = require(script.Parent.UIController)

    -- PLAY EXTERNAL BUTTON + MANUAL INPUT
    local playExternalBtn = self._components.PLAY_EXTERNAL
    local manualInput = self._components.MANUAL_INPUT

    if playExternalBtn and manualInput then
        playExternalBtn.MouseButton1Click:Connect(function()
            if manualInput.Text ~= "" then
                Logger:Info("UI", "🎧 PlayExternal: " .. manualInput.Text)
                UIController:PlayManual(manualInput.Text)
                manualInput.Text = ""
            else
                Logger:Warn("UI", "PlayExternal clicked but input is empty")
            end
        end)
        Logger:Debug("UI", "✅ PlayExternal handler connected")
    elseif playExternalBtn and not manualInput then
        Logger:Warn("UI", "❌ PlayExternal found but ManualInput not found")
    elseif not playExternalBtn and manualInput then
        Logger:Warn("UI", "❌ ManualInput found but PlayExternal not found")
    end
end

function UIService:ToggleUI()
    Logger:Debug("UI", "Toggling UI...")

    if not self.currentUI then
        Logger:Debug("UI", "No current UI, creating...")
        self:getMusicPlayerUI(game.Players.LocalPlayer)
    end

    if self.currentUI then
        self.isVisible = not self.isVisible
        self.currentUI.Enabled = self.isVisible

        if self.isVisible then
            -- Request fresh data when UI is opened
            local UIController = require(script.Parent.UIController)
            UIController:RequestInitialData()
        end

        Logger:Debug("UI", "UI toggled: " .. tostring(self.isVisible))
        return self.isVisible
    end

    return false
end

function UIService:UpdateNowPlaying(songData)
    if not self.currentUI then
        return
    end

    Logger:Debug("UI", "Updating Now Playing: " .. (songData and songData.title or "None"))

    -- ALBUM ART
    local albumArt = self._components.ALBUM_ART
    if albumArt then
        if songData and songData.albumArtId and songData.albumArtId ~= "" then
            albumArt.Image = "rbxassetid://" .. songData.albumArtId
            Logger:Debug("UI", "Album art updated: " .. songData.albumArtId)
        else
            albumArt.Image = ClientConfig.AUDIO.DEFAULT_ALBUM_ART
            Logger:Debug("UI", "Album art set to default")
        end
    end

    -- SONG TITLE
    local nowPlayingTitle = self._components.NOW_PLAYING_TITLE
    if nowPlayingTitle then
        nowPlayingTitle.Text = songData and songData.title or "No song playing"
        Logger:Debug("UI", "NowPlaying title updated: " .. nowPlayingTitle.Text)
    end

    -- SONG ARTIST
    local songArtist = self._components.SONG_ARTIST
    if songArtist then
        if songData then
            local artistText = songData.artist or "Unknown Artist"
            local genreText = songData.genre or "Unknown Genre"
            songArtist.Text = artistText .. " • " .. genreText
        else
            songArtist.Text = "Select a song to play"
        end
        Logger:Debug("UI", "Song artist updated: " .. songArtist.Text)
    end

    Logger:Debug("UI", "Now Playing updated successfully")
end

function UIService:UpdateProgress(currentTime, totalTime)
    if not self.currentUI then
        return
    end

    -- TIME LABEL
    local timeLabel = self._components.TIME_LABEL
    if timeLabel then
        local currentStr = string.format("%02d:%02d", math.floor(currentTime / 60), math.floor(currentTime % 60))
        local totalStr = string.format("%02d:%02d", math.floor(totalTime / 60), math.floor(totalTime % 60))
        timeLabel.Text = currentStr .. "/" .. totalStr
    end

    -- PROGRESS BAR
    local seekFill = self._components.SEEK_FILL
    if seekFill and totalTime > 0 then
        local progress = currentTime / totalTime
        seekFill.Size = UDim2.new(progress, 0, 1, 0)
    end
end

function UIService:UpdateVolumeDisplay(volume)
    self.currentVolume = volume
    if not self.currentUI then
        return
    end

    local volFill = self._components.VOL_FILL
    if volFill then
        volFill.Size = UDim2.new(volume, 0, 1, 0)
        Logger:Debug("UI", "Volume display updated: " .. volume)
    end
end

function UIService:RefreshSongList(songs)
    if not self.currentUI then
        Logger:Error("UI", "❌ No current UI for RefreshSongList")
        return
    end

    local songList = self._components.SONG_LIST
    local songTemplate = self._components.SONG_TEMPLATE

    if not songList then
        Logger:Error("UI", "❌ SongList not found!")
        return
    end

    if not songTemplate then
        Logger:Error("UI", "❌ SongTemplate not found!")
        return
    end

    -- Pastikan template invisible
    songTemplate.Visible = false

    -- Clear existing items
    local itemsRemoved = 0
    for _, child in ipairs(songList:GetChildren()) do
        if child:IsA("Frame") and child.Name ~= "SongTemplate" then
            child:Destroy()
            itemsRemoved = itemsRemoved + 1
        end
    end
    Logger:Debug("UI", "Cleared " .. itemsRemoved .. " existing song items")

    -- Populate new songs
    if songs and #songs > 0 then
        Logger:Info("UI", "🎵 Populating song list with " .. #songs .. " songs")

        for i, song in ipairs(songs) do
            local songItem = songTemplate:Clone()
            songItem.Name = "SongItem_" .. i
            songItem.Visible = true
            songItem.LayoutOrder = i
            songItem.Parent = songList

            -- Update song info
            local songInfo = songItem:FindFirstChild("SongInfo")
            if songInfo then
                songInfo.Text = song.title .. " - " .. song.artist .. " • " .. (song.genre or "Unknown")
            end

            -- Connect play button
            local playButton = songItem:FindFirstChild("PlayButton")
            if playButton then
                playButton.MouseButton1Click:Connect(function()
                    Logger:Info("UI", "🎵 Song item clicked: " .. song.title)
                    local UIController = require(script.Parent.UIController)
                    UIController:OnSongItemClick(song)
                end)
            end
        end

        -- Update canvas size
        local listLayout = songList:FindFirstChild("UIListLayout")
        if listLayout then
            wait(0.1)
            songList.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y)
        end

        Logger:Info("UI", "✅ Song list populated with " .. #songs .. " songs")
    else
        Logger:Warn("UI", "⚠️ No songs to display")
    end
end

function UIService:SetAdminStatus(isAdmin)
    self.isAdmin = isAdmin
    Logger:Debug("UI", "Admin status: " .. tostring(isAdmin))
end

return UIService
