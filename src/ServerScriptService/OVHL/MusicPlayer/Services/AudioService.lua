--[[
    AUDIO SERVICE (Server) - FIXED VERSION 2.0
    Path: src/ServerScriptService/Modules/MusicPlayer/Services/AudioService.lua
    Version: 2.0

    CHANGES:
    - ✅ Fix #2: AutoDJ _isTransitioning flag (prevent double-trigger)
    - ✅ Fix #2: PlayNextSong increment ONLY on success
    - ✅ Fix #2: PlayPreviousSong decrement BEFORE play
    - ✅ Fix #3: Asset validation + default album art
    - ✅ Fix #5: Next/Prev button fixed via AutoDJ fix
    - ✅ Fade duration 0.5s, AutoDJ gap 0s
]]

local ServiceRegistry = require(game.ReplicatedStorage.OVHL.Core.ServiceRegistry)
local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)
local Config = require(script.Parent.Parent.Config)

local AudioService = {}
AudioService.currentSound = nil
AudioService.currentPart = nil
AudioService.currentVolume = Config.AUDIO.DEFAULT_VOLUME
AudioService.isPlaying = false
AudioService.currentSongData = nil
AudioService.autoDJEnabled = Config.AUTO_DJ.ENABLED
AudioService.playlist = {}
AudioService.currentIndex = 1
AudioService._autoDJTask = nil
AudioService.failedAttempts = 0
AudioService._isTransitioning = false -- ⚡ FIX #2: Prevent double-trigger

function AudioService:FindSoundParts()
    local parts = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Part") and obj:GetAttribute("MusicPlayerPart") then
            table.insert(parts, obj)
        end
    end
    Logger:Debug("AUDIO", "Found " .. #parts .. " music player parts")
    return parts
end

function AudioService:GetAvailablePart()
    local parts = self:FindSoundParts()
    return #parts > 0 and parts[1] or nil
end

function AudioService:CreateSoundInPart(part, assetId)
    local customRange = part:GetAttribute("Range")

    local existingSound = part:FindFirstChildOfClass("Sound")

    if existingSound then
        existingSound.SoundId = "rbxassetid://" .. assetId
        existingSound.Volume = self.currentVolume
        existingSound.Looped = false

        if customRange then
            existingSound.MaxDistance = customRange
            existingSound.RollOffMode = Enum.RollOffMode.Linear
        else
            existingSound.MaxDistance = Config.AUDIO.MAX_DISTANCE
            existingSound.RollOffMode = Enum.RollOffMode.InverseTapered
        end

        existingSound.MinDistance = Config.AUDIO.MIN_DISTANCE
        return existingSound
    else
        local sound = Instance.new("Sound")
        sound.SoundId = "rbxassetid://" .. assetId
        sound.Volume = self.currentVolume
        sound.Looped = false

        if customRange then
            sound.MaxDistance = customRange
            sound.RollOffMode = Enum.RollOffMode.Linear
        else
            sound.MaxDistance = Config.AUDIO.MAX_DISTANCE
            sound.RollOffMode = Enum.RollOffMode.InverseTapered
        end

        sound.MinDistance = Config.AUDIO.MIN_DISTANCE
        sound.Parent = part

        return sound
    end
end

function AudioService:GetSoundDuration(assetId)
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://" .. assetId

    local duration = 0
    local durationDetected = false

    sound.Loaded:Connect(function()
        if sound.TimeLength > 0 then
            duration = sound.TimeLength
            durationDetected = true
        end
    end)

    local startTime = os.clock()
    while not durationDetected and os.clock() - startTime < 2 do
        wait(0.1)
    end

    sound:Destroy()
    return duration
end

-- ⚡ FIX #3: ASSET VALIDATION + DEFAULT ALBUM ART
function AudioService:PlaySong(songData)
    -- ⚡ VALIDATE ASSET ID
    if not songData or not songData.assetId or songData.assetId == "" then
        Logger:Error("AUDIO", "❌ Invalid song data - missing assetId")
        return false
    end

    -- ⚡ SET DEFAULT ALBUM ART IF MISSING
    if not songData.albumArtId or songData.albumArtId == "" then
        songData.albumArtId = Config.AUDIO.DEFAULT_ALBUM_ART
        Logger:Debug("AUDIO", "🖼️ Set default album art for: " .. (songData.title or "Unknown"))
    end

    -- Stop current song with fade
    if self.isPlaying and self.currentSound then
        self:StopSong()
        wait(Config.AUDIO.FADE_DURATION)
    end

    local part = self:GetAvailablePart()
    if not part then
        Logger:Error("AUDIO", "❌ No available sound part")
        return false
    end

    local sound = self:CreateSoundInPart(part, songData.assetId)

    -- Wait for sound to load
    local loaded = false
    sound.Loaded:Connect(function()
        loaded = true
    end)

    local startTime = os.clock()
    while not loaded and os.clock() - startTime < 2 do
        wait(0.1)
    end

    -- ⚡ FIX #3: HANDLE LOAD FAILURE
    if not loaded then
        Logger:Error("AUDIO", "❌ Sound failed to load: " .. songData.assetId)
        sound:Destroy()

        self.failedAttempts = self.failedAttempts + 1

        if self.failedAttempts >= Config.AUTO_DJ.MAX_FAILED_ATTEMPTS then
            Logger:Warn("AUDIO", "⚠️ Too many failed attempts, skipping to next song")
            self.failedAttempts = 0
            if self.autoDJEnabled then
                task.delay(1, function()
                    self:PlayNextSong()
                end)
            end
        end

        return false
    end

    self.failedAttempts = 0

    -- ⚡ FADE IN (0.5 seconds)
    sound.Volume = 0
    sound:Play()

    local fadeDuration = Config.AUDIO.FADE_DURATION
    local fadeSteps = 5
    local fadeInterval = fadeDuration / fadeSteps

    for i = 1, fadeSteps do
        sound.Volume = self.currentVolume * (i / fadeSteps)
        wait(fadeInterval)
    end

    self.currentSound = sound
    self.currentPart = part
    self.currentSongData = songData
    self.isPlaying = true
    self._isTransitioning = false -- ⚡ FIX #2: Reset transition flag

    Logger:Info(
        "AUDIO",
        "🎵 Now Playing: " .. (songData.title or "Manual") .. " - " .. (songData.artist or "Unknown")
    )

    -- ⚡ FIX #2: PREVENT DOUBLE-TRIGGER WITH _isTransitioning
    sound.Ended:Connect(function()
        if self._isTransitioning then
            Logger:Debug("AUDIO", "⏭️ Already transitioning, ignoring Ended event")
            return
        end

        Logger:Debug("AUDIO", "🏁 Song ended: " .. (songData.title or "Manual"))
        self._isTransitioning = true
        self.isPlaying = false
        self.currentSongData = nil

        -- AutoDJ next song
        if self.autoDJEnabled then
            local gap = Config.AUTO_DJ.GAP_BETWEEN_SONGS or 0
            wait(gap)
            self:PlayNextSong()
        else
            self._isTransitioning = false
        end
    end)

    return true
end

function AudioService:StopSong()
    if self.currentSound then
        -- Fade out
        local fadeDuration = Config.AUDIO.FADE_DURATION
        local fadeSteps = 4
        local fadeInterval = fadeDuration / fadeSteps

        for i = fadeSteps, 0, -1 do
            if self.currentSound then
                self.currentSound.Volume = self.currentVolume * (i / fadeSteps)
            end
            wait(fadeInterval)
        end

        if self.currentSound then
            self.currentSound:Stop()
            self.currentSound:Destroy()
            self.currentSound = nil
        end
    end

    self.isPlaying = false
    self.currentSongData = nil
    self._isTransitioning = false
    Logger:Info("AUDIO", "⏹️ Playback stopped")
end

function AudioService:PauseSong()
    if self.currentSound and self.isPlaying then
        self.currentSound:Pause()
        self.isPlaying = false
        Logger:Info("AUDIO", "⏸️ Playback paused")
    end
end

function AudioService:ResumeSong()
    if self.currentSound and not self.isPlaying then
        self.currentSound:Play()
        self.isPlaying = true
        Logger:Info("AUDIO", "▶️ Playback resumed")
    end
end

function AudioService:SetVolume(volume)
    self.currentVolume = math.clamp(volume, 0, 1)
    if self.currentSound then
        self.currentSound.Volume = self.currentVolume
    end
    Logger:Debug("AUDIO", "🔊 Volume set to: " .. math.floor(self.currentVolume * 100) .. "%")
    return self.currentVolume
end

function AudioService:SetPlaylist(songs)
    self.playlist = songs
    self.currentIndex = 1
    self.failedAttempts = 0
    Logger:Info("AUDIO", "📋 Playlist set with " .. #songs .. " songs")

    if self.autoDJEnabled and #songs > 0 and not self.isPlaying then
        self:StartAutoDJ()
    end
end

-- ⚡ FIX #2 & #5: PLAYNEXTSONG - INCREMENT ONLY ON SUCCESS
function AudioService:PlayNextSong()
    if #self.playlist == 0 then
        Logger:Warn("AUDIO", "⚠️ Playlist is empty")
        return false
    end

    local song = self.playlist[self.currentIndex]

    if song then
        Logger:Debug("AUDIO", "⏭️ AutoDJ next: " .. song.title)
        local success = self:PlaySong(song)

        if success then
            -- ⚡ INCREMENT ONLY AFTER SUCCESSFUL PLAY
            self.currentIndex = self.currentIndex + 1
            if self.currentIndex > #self.playlist then
                self.currentIndex = 1
                Logger:Debug("AUDIO", "🔄 Playlist loop - back to start")
            end
            return true
        else
            -- ⚡ SKIP FAILED SONG
            Logger:Warn("AUDIO", "⚠️ Skipping failed song: " .. song.title)
            self.currentIndex = self.currentIndex + 1
            if self.currentIndex > #self.playlist then
                self.currentIndex = 1
            end
            return self:PlayNextSong() -- Recursive retry
        end
    end

    return false
end

-- ⚡ FIX #2 & #5: PLAYPREVIOUSSONG - DECREMENT BEFORE PLAY
function AudioService:PlayPreviousSong()
    if #self.playlist == 0 then
        Logger:Warn("AUDIO", "⚠️ Playlist is empty")
        return false
    end

    -- ⚡ DECREMENT FIRST
    self.currentIndex = self.currentIndex - 1
    if self.currentIndex < 1 then
        self.currentIndex = #self.playlist
        Logger:Debug("AUDIO", "🔄 Playlist loop - jump to end")
    end

    local song = self.playlist[self.currentIndex]
    if song then
        Logger:Debug("AUDIO", "⏮️ AutoDJ previous: " .. song.title)
        local success = self:PlaySong(song)

        if not success then
            -- ⚡ SKIP FAILED SONG
            Logger:Warn("AUDIO", "⚠️ Skipping failed song: " .. song.title)
            return self:PlayPreviousSong() -- Recursive retry
        end
        return success
    end

    return false
end

function AudioService:ShufflePlaylist()
    if #self.playlist == 0 then
        return
    end

    for i = #self.playlist, 2, -1 do
        local j = math.random(i)
        self.playlist[i], self.playlist[j] = self.playlist[j], self.playlist[i]
    end

    self.currentIndex = 1
    Logger:Info("AUDIO", "🔀 Playlist shuffled")
end

function AudioService:StartAutoDJ()
    if self._autoDJTask then
        return
    end

    self._autoDJTask = task.spawn(function()
        while self.autoDJEnabled do
            if not self.isPlaying and not self._isTransitioning and #self.playlist > 0 then
                Logger:Debug("AUDIO", "🤖 AutoDJ starting next song...")
                self:PlayNextSong()
            end
            wait(3)
        end
        self._autoDJTask = nil
    end)

    Logger:Info("AUDIO", "🤖 AutoDJ started")
end

function AudioService:ToggleAutoDJ()
    self.autoDJEnabled = not self.autoDJEnabled

    if self.autoDJEnabled then
        self:StartAutoDJ()
        Logger:Info("AUDIO", "🤖 AutoDJ enabled")
    else
        Logger:Info("AUDIO", "⏸️ AutoDJ disabled")
    end

    return self.autoDJEnabled
end

function AudioService:GetCurrentPlaybackInfo()
    if not self.currentSound or not self.isPlaying then
        return nil
    end

    local currentTime = self.currentSound.TimePosition
    local totalTime = self.currentSound.TimeLength

    return {
        currentTime = currentTime,
        totalTime = totalTime,
        progress = totalTime > 0 and (currentTime / totalTime) or 0,
        songData = self.currentSongData,
        volume = self.currentVolume,
        isPlaying = self.isPlaying,
    }
end

-- Register service
ServiceRegistry:RegisterService("AudioService", AudioService)

Logger:Info("AUDIO", "🎵 AudioService v2.0 initialized (FIXED)")

return AudioService
