-- Performance monitoring system for Legend of Lua
local monitor = {}

-- Performance tracking variables
local fpsHistory = {}
local memoryHistory = {}
local drawCallHistory = {}
local updateTimeHistory = {}
local drawTimeHistory = {}

-- Monitoring settings
local maxHistorySize = 300 -- 5 seconds at 60 FPS
local monitoringEnabled = true
local showPerformanceOverlay = false

-- Performance thresholds
local targetFPS = 60
local lowFPSThreshold = 30
local highMemoryThreshold = 100 * 1024 * 1024 -- 100MB

-- Timing variables
local lastUpdateTime = 0
local lastDrawTime = 0
local frameStartTime = 0

function initPerformanceMonitor()
    print("Performance monitor initialized")
    monitor.reset()
end

function monitor.reset()
    fpsHistory = {}
    memoryHistory = {}
    drawCallHistory = {}
    updateTimeHistory = {}
    drawTimeHistory = {}
end

function monitor.update(dt)
    if not monitoringEnabled then return end
    
    -- Record frame timing
    frameStartTime = love.timer.getTime()
    
    -- Track FPS
    local fps = love.timer.getFPS()
    table.insert(fpsHistory, fps)
    if #fpsHistory > maxHistorySize then
        table.remove(fpsHistory, 1)
    end
    
    -- Track memory usage
    local memoryUsage = collectgarbage("count") * 1024 -- Convert to bytes
    table.insert(memoryHistory, memoryUsage)
    if #memoryHistory > maxHistorySize then
        table.remove(memoryHistory, 1)
    end
    
    -- Track update time
    local updateTime = love.timer.getTime() - frameStartTime
    table.insert(updateTimeHistory, updateTime)
    if #updateTimeHistory > maxHistorySize then
        table.remove(updateTimeHistory, 1)
    end
    
    lastUpdateTime = updateTime
end

function monitor.drawStart()
    if not monitoringEnabled then return end
    lastDrawTime = love.timer.getTime()
end

function monitor.drawEnd()
    if not monitoringEnabled then return end
    
    local drawTime = love.timer.getTime() - lastDrawTime
    table.insert(drawTimeHistory, drawTime)
    if #drawTimeHistory > maxHistorySize then
        table.remove(drawTimeHistory, 1)
    end
    
    -- Track draw calls if optimized system is being used
    if drawOptimized and drawOptimized.getDrawStats then
        local stats = drawOptimized.getDrawStats()
        table.insert(drawCallHistory, stats.drawCalls or 0)
        if #drawCallHistory > maxHistorySize then
            table.remove(drawCallHistory, 1)
        end
    end
end

function monitor.getAverageValue(history, count)
    if #history == 0 then return 0 end
    
    count = count or math.min(60, #history) -- Default to 1 second of data
    local sum = 0
    local startIndex = math.max(1, #history - count + 1)
    
    for i = startIndex, #history do
        sum = sum + history[i]
    end
    
    return sum / count
end

function monitor.getStats()
    return {
        averageFPS = monitor.getAverageValue(fpsHistory),
        minimumFPS = math.min(unpack(fpsHistory)),
        maximumFPS = math.max(unpack(fpsHistory)),
        averageMemory = monitor.getAverageValue(memoryHistory),
        currentMemory = memoryHistory[#memoryHistory] or 0,
        averageUpdateTime = monitor.getAverageValue(updateTimeHistory),
        averageDrawTime = monitor.getAverageValue(drawTimeHistory),
        averageDrawCalls = monitor.getAverageValue(drawCallHistory),
        isPerformanceGood = monitor.isPerformanceGood()
    }
end

function monitor.isPerformanceGood()
    local avgFPS = monitor.getAverageValue(fpsHistory)
    local currentMemory = memoryHistory[#memoryHistory] or 0
    
    return avgFPS >= lowFPSThreshold and currentMemory < highMemoryThreshold
end

function monitor.getOptimizationRecommendations()
    local recommendations = {}
    local stats = monitor.getStats()
    
    if stats.averageFPS < lowFPSThreshold then
        table.insert(recommendations, "Low FPS detected - Consider reducing visual effects")
        table.insert(recommendations, "Enable optimized update/draw systems")
    end
    
    if stats.currentMemory > highMemoryThreshold then
        table.insert(recommendations, "High memory usage - Run garbage collection")
        table.insert(recommendations, "Consider asset pooling for projectiles/effects")
    end
    
    if stats.averageDrawCalls and stats.averageDrawCalls > 30 then
        table.insert(recommendations, "High draw calls - Enable draw call batching")
        table.insert(recommendations, "Implement frustum culling")
    end
    
    if stats.averageUpdateTime > 1/60 then
        table.insert(recommendations, "Slow update loop - Enable update optimization")
        table.insert(recommendations, "Consider distance-based enemy culling")
    end
    
    return recommendations
end

function monitor.drawOverlay()
    if not showPerformanceOverlay then return end
    
    local stats = monitor.getStats()
    
    -- Background
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 10, 10, 300, 200)
    
    -- Text
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(fonts.debug or love.graphics.getFont())
    
    local y = 20
    love.graphics.print(string.format("FPS: %.1f (avg: %.1f)", love.timer.getFPS(), stats.averageFPS), 20, y)
    y = y + 20
    
    love.graphics.print(string.format("Memory: %.1f MB", stats.currentMemory / 1024 / 1024), 20, y)
    y = y + 20
    
    love.graphics.print(string.format("Update: %.2f ms", stats.averageUpdateTime * 1000), 20, y)
    y = y + 20
    
    love.graphics.print(string.format("Draw: %.2f ms", stats.averageDrawTime * 1000), 20, y)
    y = y + 20
    
    if stats.averageDrawCalls then
        love.graphics.print(string.format("Draw calls: %.0f", stats.averageDrawCalls), 20, y)
        y = y + 20
    end
    
    -- Performance indicator
    local color = stats.isPerformanceGood and {0, 1, 0} or {1, 0, 0}
    love.graphics.setColor(color)
    love.graphics.print(stats.isPerformanceGood and "GOOD" or "POOR", 20, y)
    
    love.graphics.setColor(1, 1, 1, 1)
end

function monitor.toggleOverlay()
    showPerformanceOverlay = not showPerformanceOverlay
end

function monitor.enable()
    monitoringEnabled = true
end

function monitor.disable()
    monitoringEnabled = false
end

function monitor.forceGarbageCollection()
    collectgarbage("collect")
    print("Garbage collection forced - Memory usage: " .. string.format("%.1f MB", collectgarbage("count") / 1024))
end

-- Global functions for easy access
function getPerformanceStats()
    return monitor.getStats()
end

function showPerformanceOverlay()
    monitor.toggleOverlay()
end

function optimizeMemory()
    monitor.forceGarbageCollection()
end

return monitor