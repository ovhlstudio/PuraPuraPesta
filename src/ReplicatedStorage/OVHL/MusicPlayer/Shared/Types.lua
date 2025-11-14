--[[
    SHARED TYPES
    Data structures and type definitions
]]

local Types = {}

Types.SongData = {
    id = "string",
    title = "string",
    artist = "string",
    assetId = "string",
    albumArtId = "string?",
    genre = "string"
}

Types.PlaybackState = {
    isPlaying = "boolean",
    currentTime = "number",
    totalTime = "number",
    volume = "number"
}

return Types
