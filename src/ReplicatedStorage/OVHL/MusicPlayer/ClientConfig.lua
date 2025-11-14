--[[
    CLIENT CONFIG (Client-only) - VERIFIED
]]

local ClientConfig = {}

ClientConfig.UI = {
    HARDCODE = false, -- FALSE = Use ScreenGui, TRUE = Use hardcode UI
    SCREEN_GUI_NAME = "MusicPlayerSystem",
    START_VISIBLE = false,

    -- Colors
    COLORS = {
        BACKGROUND = Color3.fromRGB(0, 0, 0),
        SURFACE = Color3.fromRGB(40, 40, 50),
        PRIMARY = Color3.fromRGB(100, 150, 255),
        SECONDARY = Color3.fromRGB(70, 130, 230),
        TEXT = Color3.fromRGB(255, 255, 255),
        TEXT_SECONDARY = Color3.fromRGB(180, 180, 190),
        ACCENT = Color3.fromRGB(255, 100, 150),
    },

    FONT = Enum.Font.SourceSansBold,

    -- Topbar Integration
    TOPBAR = {
        ENABLED = true,
        ICON_ACTIVE = "rbxassetid://79260292833382",
        ICON_INACTIVE = "rbxassetid://127964228924717",
        TEXT = "Musik Player",
        CAPTION = "Tampilkan Musik Player",
        BIND_KEY = Enum.KeyCode.M,
        MODULE_PATH = "ReplicatedStorage.Icon",
    },
}

ClientConfig.AUDIO = {
    DEFAULT_VOLUME = 1.0, -- ⚡ MAX VOLUME 100%
    VOLUME_STEP = 0.1,
    DEFAULT_ALBUM_ART = "rbxassetid://83203054023341",
}

ClientConfig.ASSETS = {
    PLAY = "rbxassetid://89914489526642",
    PAUSE = "rbxassetid://115098700388769",
    MUTE = "rbxassetid://107958927873632",
    UNMUTE = "rbxassetid://89022457631617",
    PREV = "rbxassetid://79670251694622",
    NEXT = "rbxassetid://90318609454611",
    VOL_DOWN = "rbxassetid://107958927873632",
    VOL_UP = "rbxassetid://89022457631617",
}

return ClientConfig
