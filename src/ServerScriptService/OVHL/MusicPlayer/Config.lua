--[[
    SERVER CONFIG - ULTIMATE FIX
]]

local Config = {}

Config.DEBUG_MODE = true

Config.ADMIN = {
    HARDCODED_ADMINS = { 9438052970 },
    COOLDOWN_DURATION = 2,
}

Config.API = {
    URL = "https://script.googleusercontent.com/macros/echo?user_content_key=AehSKLgX1qYuFCL9kQs-rB_1wW2E4vZl57ztSv0fxM9AJQVsg1vkWYcRZjHSjR0maUW8sPNteGqEqlBqDtQruicJtVCS9gup-1zIEbK_C4BvX3FUF-Ed_ZTuvCcQrjkjy6mmBL__FE-rZ0mrJYxznkcGuvdO2unCRGK0KBm3tWVGtknDJtCk0AYFYb9iZ4F3Mo1aM4GohEyItTb87o-suycg1es28JonZQtxymrCLVRecXPehTG2ntCDjpEuim3cw15reqpKTtQUZehN-rbn60g91ya_SYF3EK_onVjlxQkb&lib=MLg2Vo_VvIFIWoKs1Ef_EnmvoM8vupKNJ",
    CACHE_DURATION = 300,
}

Config.AUDIO = {
    SOUND_PART_ATTRIBUTE = "MusicPlayerPart",
    RANGE_ATTRIBUTE = "Range",
    FADE_DURATION = 1,
    SYNC_BUFFER_TIME = 2,
    DEFAULT_ALBUM_ART = "rbxassetid://83203054023341",
    DEFAULT_VOLUME = 1.0, -- ⚡ MAX VOLUME 100%
    VOLUME_RANGE = { min = 0, max = 1 },
    MAX_DISTANCE = 500,
    MIN_DISTANCE = 5,
}

Config.AUTO_DJ = {
    ENABLED = true,
    SHUFFLE = false,
    MAX_FAILED_ATTEMPTS = 5,
    RETRY_DELAY = 3,
}

Config.ASSETS = {
    PLAY = "rbxassetid://99826974586084",
    PAUSE = "rbxassetid://115098700388769",
    MUTE = "rbxassetid://107958927873632",
    UNMUTE = "rbxassetid://89022457631617",
    PREV = "rbxassetid://79670251694622",
    NEXT = "rbxassetid://90318609454611",
    VOL_DOWN = "rbxassetid://107958927873632",
    VOL_UP = "rbxassetid://89022457631617",
}

return Config
