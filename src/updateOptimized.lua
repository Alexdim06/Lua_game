-- Optimized update system for better performance
local updateOptimized = {}

-- Frame timing and optimization
local frameTime = 0
local targetFPS = 60
local frameSkipThreshold = 1/30 -- Skip heavy updates if below 30 FPS
local updateSkipCounter = 0

-- Update frequency control for non-critical systems
local slowUpdateTimer = 0
local slowUpdateInterval = 1/30 -- 30 FPS for slow updates

-- Cache frequently accessed values
local cachedPlayerPos = {x = 0, y = 0}
local cacheUpdateTimer = 0
local cacheUpdateInterval = 1/60 -- Update cache 60 times per second

function updateOptimized.updateAll(dt)
    frameTime = frameTime + dt
    
    -- Update frame timing
    if frameTime >= 1 then
        frameTime = 0
    end
    
    -- Update cached values periodically
    cacheUpdateTimer = cacheUpdateTimer + dt
    if cacheUpdateTimer >= cacheUpdateInterval then
        if player then
            cachedPlayerPos.x, cachedPlayerPos.y = player:getPosition()
        end
        cacheUpdateTimer = 0
    end
    
    -- Core game updates (always run)
    updateOptimized.updateGame(dt)
    
    -- UI and less critical updates
    pause:update(dt)
    
    -- Slow updates (run at reduced frequency)
    slowUpdateTimer = slowUpdateTimer + dt
    if slowUpdateTimer >= slowUpdateInterval then
        dj.cleanup()
        if gameMap then gameMap:update(slowUpdateTimer) end
        checkWindowSize()
        slowUpdateTimer = 0
    end
end

function updateOptimized.updateGame(dt)
    -- Early exit for paused state or invalid game state
    if globalStun > 0 or gamestate == 0 then 
        miscUpdate(dt)
        return 
    end
    
    -- Performance monitoring - skip heavy updates if FPS is too low
    local shouldSkipHeavyUpdates = false
    if dt > frameSkipThreshold then
        updateSkipCounter = updateSkipCounter + 1
        if updateSkipCounter % 2 == 0 then -- Skip every other heavy update
            shouldSkipHeavyUpdates = true
        end
    else
        updateSkipCounter = 0
    end
    
    -- Essential updates (always run)
    miscUpdate(dt)
    flux.update(dt)
    player:update(dt)
    world:update(dt)
    
    -- Physics and collision (critical, always run)
    walls:update(dt)
    
    -- Combat and projectiles (high priority)
    if not shouldSkipHeavyUpdates then
        blasts:update(dt)
        arrows:update(dt)
        fireballs:update(dt)
        bombs:update(dt)
        boomerang:update(dt)
        grapple:update(dt)
        projectiles:update(dt)
    end
    
    -- Effects and visual updates (can be skipped if performance is poor)
    if not shouldSkipHeavyUpdates then
        effects:update(dt)
        flames:update(dt)
        particles:update(dt)
        particleWorld:update(dt)
        shaders:update(dt)
    end
    
    -- Environment updates (lower priority)
    waters:update(dt)
    trees:update(dt)
    
    -- Item and loot updates (can be batched)
    chests:update(dt)
    loots:update(dt)
    
    -- Enemy updates (expensive, optimize with distance culling)
    updateOptimized.updateEnemies(dt, shouldSkipHeavyUpdates)
    
    -- Camera and screen effects
    cam:update(dt)
    shake:update(dt)
    triggers:update(dt)
end

-- Optimized enemy update with distance culling
function updateOptimized.updateEnemies(dt, skipHeavyUpdates)
    if not enemies or skipHeavyUpdates then return end
    
    -- Distance-based culling for enemy updates
    local maxUpdateDistance = 800 -- Only update enemies within this distance
    local maxUpdateDistanceSquared = maxUpdateDistance * maxUpdateDistance
    
    -- Use cached player position to avoid repeated function calls
    local playerX, playerY = cachedPlayerPos.x, cachedPlayerPos.y
    
    -- Update enemies with distance culling
    if enemies.update then
        -- This would need to be implemented in the enemies system
        -- enemies:updateWithCulling(dt, playerX, playerY, maxUpdateDistanceSquared)
        enemies:update(dt)
    end
    
    -- Clean up dead enemies less frequently
    if not skipHeavyUpdates and enemies.destroyDead then
        enemies:destroyDead()
    end
end

-- Optimized miscellaneous updates
function updateOptimized.miscUpdate(dt)
    if globalStun > 0 then
        globalStun = math.max(0, globalStun - dt)
    end
end

-- Performance monitoring utilities
function updateOptimized.getPerformanceStats()
    return {
        frameTime = frameTime,
        updateSkipCounter = updateSkipCounter,
        slowUpdateTimer = slowUpdateTimer
    }
end

-- Entity pooling system for better memory management
updateOptimized.pools = {
    projectiles = {},
    effects = {},
    particles = {}
}

function updateOptimized.getFromPool(poolName)
    local pool = updateOptimized.pools[poolName]
    if pool and #pool > 0 then
        return table.remove(pool)
    end
    return nil
end

function updateOptimized.returnToPool(poolName, object)
    local pool = updateOptimized.pools[poolName]
    if pool and object then
        -- Reset object state here if needed
        table.insert(pool, object)
    end
end

return updateOptimized