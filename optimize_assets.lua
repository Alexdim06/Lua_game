-- Asset optimization script for Legend of Lua
-- This script helps remove unused assets and optimize the project structure

local lfs = love.filesystem

-- List of unused/development assets to remove
local assetsToRemove = {
    "sprites/_edit/",
    "sprites/_shelf/",
    "sprites/luap-edit.png",
    -- Add other unused assets here
}

-- List of large audio files that could be compressed
local audioToOptimize = {
    "sounds/player/playerHurt.wav",  -- 326K
    "sounds/items/coin.wav",         -- 288K  
    "sounds/items/explosion.wav",    -- 186K
    "sounds/enemies/projectile.wav", -- 173K
    "sounds/items/arrow.wav"         -- 127K
}

-- Asset usage tracking
local usedAssets = {}
local unusedAssets = {}

-- Function to scan for asset usage in code
function scanAssetUsage()
    print("Scanning for asset usage...")
    
    -- Scan all Lua files for asset references
    local function scanFile(filePath)
        local file = io.open(filePath, "r")
        if not file then return end
        
        local content = file:read("*all")
        file:close()
        
        -- Look for sprite/sound references
        for path in content:gmatch([["([^"]*%.png)"]]) do
            usedAssets[path] = true
        end
        
        for path in content:gmatch([["([^"]*%.wav)"]]) do
            usedAssets[path] = true
        end
        
        for path in content:gmatch([['([^']*%.png)']]) do
            usedAssets[path] = true
        end
        
        for path in content:gmatch([['([^']*%.wav)']]) do
            usedAssets[path] = true
        end
    end
    
    -- Scan main files
    scanFile("main.lua")
    scanFile("conf.lua")
    
    -- Scan source files
    local function scanDirectory(dir)
        local pfile = io.popen('find "' .. dir .. '" -name "*.lua"')
        if pfile then
            for file in pfile:lines() do
                scanFile(file)
            end
            pfile:close()
        end
    end
    
    scanDirectory("src/")
    scanDirectory("utilities/")
end

-- Function to find unused assets
function findUnusedAssets()
    print("Finding unused assets...")
    
    local function checkDirectory(dir, extension)
        local pfile = io.popen('find "' .. dir .. '" -name "*' .. extension .. '"')
        if pfile then
            for file in pfile:lines() do
                local relativePath = file:gsub("^%./", "")
                if not usedAssets[relativePath] then
                    table.insert(unusedAssets, relativePath)
                end
            end
            pfile:close()
        end
    end
    
    checkDirectory("sprites/", ".png")
    checkDirectory("sounds/", ".wav")
end

-- Function to show optimization recommendations
function showOptimizationReport()
    print("\n=== ASSET OPTIMIZATION REPORT ===")
    
    -- Count total assets
    local totalPNGs = 0
    local totalWAVs = 0
    
    local pfile = io.popen('find sprites/ -name "*.png" | wc -l')
    if pfile then
        totalPNGs = tonumber(pfile:read("*all"):trim()) or 0
        pfile:close()
    end
    
    pfile = io.popen('find sounds/ -name "*.wav" | wc -l')
    if pfile then
        totalWAVs = tonumber(pfile:read("*all"):trim()) or 0
        pfile:close()
    end
    
    print("Total PNG files: " .. totalPNGs)
    print("Total WAV files: " .. totalWAVs)
    print("Used assets: " .. #usedAssets)
    print("Unused assets: " .. #unusedAssets)
    
    if #unusedAssets > 0 then
        print("\nUnused assets that can be removed:")
        for _, asset in ipairs(unusedAssets) do
            print("  - " .. asset)
        end
    end
    
    print("\nLarge audio files to optimize:")
    for _, audio in ipairs(audioToOptimize) do
        print("  - " .. audio)
    end
    
    print("\nOptimization recommendations:")
    print("1. Remove unused assets from sprites/_edit/ and sprites/_shelf/")
    print("2. Compress large audio files (use OGG format instead of WAV)")
    print("3. Consider using sprite atlases for better performance")
    print("4. Implement texture compression for larger sprites")
    print("5. Use lazy loading system (resourcesLazy.lua)")
end

-- Performance optimization suggestions
function showPerformanceOptimizations()
    print("\n=== PERFORMANCE OPTIMIZATION SUGGESTIONS ===")
    
    print("1. ASSET LOADING:")
    print("   - Implement lazy loading (use resourcesLazy.lua)")
    print("   - Load assets only when needed")
    print("   - Use sprite atlases for small sprites")
    
    print("2. RENDERING:")
    print("   - Implement frustum culling")
    print("   - Batch draw calls")
    print("   - Use draw call limits based on performance")
    
    print("3. UPDATE LOOPS:")
    print("   - Skip heavy updates when FPS is low") 
    print("   - Use distance-based culling for enemies")
    print("   - Cache frequently accessed values")
    
    print("4. MEMORY:")
    print("   - Use object pooling for projectiles/effects")
    print("   - Release unused textures")
    print("   - Avoid creating temporary objects in update loops")
    
    print("5. AUDIO:")
    print("   - Convert WAV files to OGG for smaller size")
    print("   - Use lower quality for ambient sounds")
    print("   - Preload only essential sounds")
end

-- Main execution
function main()
    print("Legend of Lua - Asset Optimization Tool")
    print("=====================================")
    
    scanAssetUsage()
    findUnusedAssets()
    showOptimizationReport()
    showPerformanceOptimizations()
    
    print("\nTo apply optimizations:")
    print("1. Replace src/startup/resources.lua with resourcesLazy.lua")
    print("2. Use updateOptimized.lua instead of update.lua")
    print("3. Use drawOptimized.lua instead of draw.lua")
    print("4. Remove unused assets manually")
    print("5. Compress audio files")
end

-- String trim function
function string:trim()
    return self:match("^%s*(.-)%s*$")
end

-- Run if executed directly
if arg and arg[0] then
    main()
end

return {
    scanAssetUsage = scanAssetUsage,
    findUnusedAssets = findUnusedAssets,
    showOptimizationReport = showOptimizationReport,
    showPerformanceOptimizations = showPerformanceOptimizations,
    main = main
}