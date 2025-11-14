-- Test script to verify config loading
print("=== TESTING CONFIG PATHS ===")

-- Test 1: Direct require
local success1, config1 = pcall(function()
    return require(script.Parent.Config)
end)
print("Test 1 - Direct require:", success1 and "✅ PASS" or "❌ FAIL")

-- Test 2: Absolute path
local success2, config2 = pcall(function()
    return require(game.ServerScriptService.OVHL.MusicPlayer.Config)
end)
print("Test 2 - Absolute path:", success2 and "✅ PASS" or "❌ FAIL")

if success1 and config1 then
    print("Config contents:")
    print("DEBUG_MODE:", config1.DEBUG_MODE)
    print("AUTO_DJ.ENABLED:", config1.AUTO_DJ.ENABLED)
end

print("=== CONFIG TEST COMPLETE ===")
