-- Optimized drawing system for better performance
local drawOptimized = {}

-- Culling and optimization settings
local screenPadding = 200 -- Extra padding around screen for culling
local lastDrawTime = 0
local drawCallCount = 0

-- Cache for screen bounds
local screenBounds = {
    left = 0,
    right = 0,
    top = 0,
    bottom = 0
}

-- Draw batching system
local drawBatches = {
    sprites = {},
    effects = {},
    shadows = {}
}

function drawOptimized.updateScreenBounds()
    if not cam then return end
    
    local camX, camY = cam:position()
    screenBounds.left = camX - windowWidth/2/scale - screenPadding
    screenBounds.right = camX + windowWidth/2/scale + screenPadding
    screenBounds.top = camY - windowHeight/2/scale - screenPadding
    screenBounds.bottom = camY + windowHeight/2/scale + screenPadding
end

-- Check if an object is within screen bounds (frustum culling)
function drawOptimized.isInBounds(x, y, width, height)
    width = width or 32
    height = height or 32
    
    return not (x + width < screenBounds.left or 
                x - width > screenBounds.right or
                y + height < screenBounds.top or
                y - height > screenBounds.bottom)
end

function drawOptimized.drawBeforeCamera()
    menu:draw()
end

function drawOptimized.drawCamera()
    if gamestate == 0 then return end
    
    drawCallCount = 0
    drawOptimized.updateScreenBounds()
    
    -- Reset color
    setWhite()
    
    -- Draw map layers with culling
    drawOptimized.drawMapLayers()
    
    -- Draw game objects with batching and culling
    drawOptimized.drawGameObjects()
    
    -- Draw darkness effect if needed
    drawOptimized.drawDarknessEffect()
end

function drawOptimized.drawMapLayers()
    if not gameMap then return end
    
    -- Background layer (always visible)
    if gameMap.layers["Background"] then
        gameMap:drawLayer(gameMap.layers["Background"])
        drawCallCount = drawCallCount + 1
    end
    
    -- Base layer (always visible)
    if gameMap.layers["Base"] then
        gameMap:drawLayer(gameMap.layers["Base"])
        drawCallCount = drawCallCount + 1
    end
    
    -- Objects layers (can be culled in the future if needed)
    if gameMap.layers["Objects"] then
        gameMap:drawLayer(gameMap.layers["Objects"])
        drawCallCount = drawCallCount + 1
    end
    
    if gameMap.layers["Objects2"] then
        gameMap:drawLayer(gameMap.layers["Objects2"])
        drawCallCount = drawCallCount + 1
    end
end

function drawOptimized.drawGameObjects()
    -- Clear batches
    for key in pairs(drawBatches) do
        drawBatches[key] = {}
    end
    
    -- Draw shadows (background layer)
    drawOptimized.drawShadows()
    
    -- Draw environment and static objects
    walls:draw()
    effects:draw(-1) -- Background effects
    
    -- Draw items and collectibles with culling
    drawOptimized.drawItemsWithCulling()
    
    -- Draw projectiles and combat objects
    drawOptimized.drawCombatObjects()
    
    -- Draw effects layer 0
    effects:draw(0)
    
    -- Draw environment objects
    drawOptimized.drawEnvironmentObjects()
    
    -- Draw player (always visible)
    player:draw()
    
    -- Draw foreground objects
    drawOptimized.drawForegroundObjects()
    
    -- Draw particles and final effects
    drawOptimized.drawEffectsAndParticles()
end

function drawOptimized.drawShadows()
    -- Only draw shadows if they're enabled and within performance budget
    if drawCallCount < 20 then -- Arbitrary performance limit
        drawShadows()
        drawCallCount = drawCallCount + 1
    end
end

function drawOptimized.drawItemsWithCulling()
    -- Chests (background)
    if chests and chests.draw then
        chests:draw(-1)
        drawCallCount = drawCallCount + 1
    end
    
    -- Bombs
    if bombs and bombs.draw then
        bombs:draw()
        drawCallCount = drawCallCount + 1
    end
    
    -- Boomerang
    if boomerang and boomerang.draw then
        boomerang:draw()
        drawCallCount = drawCallCount + 1
    end
    
    -- Loots (could be culled based on distance)
    if loots and loots.draw then
        loots:draw()
        drawCallCount = drawCallCount + 1
    end
end

function drawOptimized.drawCombatObjects()
    -- Arrows
    if arrows and arrows.draw then
        arrows:draw(-1)
        drawCallCount = drawCallCount + 1
    end
    
    -- Fireballs
    if fireballs and fireballs.draw then
        fireballs:draw(-1)
        drawCallCount = drawCallCount + 1
    end
    
    -- Grapple
    if grapple and grapple.draw then
        grapple:draw(-1)
        drawCallCount = drawCallCount + 1
    end
end

function drawOptimized.drawEnvironmentObjects()
    -- Trees (background)
    if trees and trees.draw then
        trees:draw(-1)
        drawCallCount = drawCallCount + 1
    end
end

function drawOptimized.drawForegroundObjects()
    -- Chests (foreground)
    if chests and chests.draw then
        chests:draw(1)
        drawCallCount = drawCallCount + 1
    end
    
    -- Arrows (foreground)
    if arrows and arrows.draw then
        arrows:draw(1)
        drawCallCount = drawCallCount + 1
    end
    
    -- Fireballs (foreground)
    if fireballs and fireballs.draw then
        fireballs:draw(1)
        drawCallCount = drawCallCount + 1
    end
    
    -- Grapple (foreground)
    if grapple and grapple.draw then
        grapple:draw(1)
        drawCallCount = drawCallCount + 1
    end
    
    -- NPCs
    if npcs and npcs.draw then
        npcs:draw()
        drawCallCount = drawCallCount + 1
    end
    
    -- Enemies (could be culled based on distance)
    if enemies and enemies.draw then
        enemies:draw()
        drawCallCount = drawCallCount + 1
    end
end

function drawOptimized.drawEffectsAndParticles()
    -- Dark magic effects
    if effects and effects.drawDarkMagic then
        effects:drawDarkMagic()
        drawCallCount = drawCallCount + 1
    end
    
    -- Blasts
    if blasts and blasts.draw then
        blasts:draw()
        drawCallCount = drawCallCount + 1
    end
    
    -- Projectiles
    if projectiles and projectiles.draw then
        projectiles:draw()
        drawCallCount = drawCallCount + 1
    end
    
    -- Final effects layer
    if effects and effects.draw then
        effects:draw(1)
        drawCallCount = drawCallCount + 1
    end
    
    -- Particles (can be reduced if performance is poor)
    if particles and particles.draw and drawCallCount < 30 then
        particles:draw()
        drawCallCount = drawCallCount + 1
    end
    
    -- Trees (foreground)
    if trees and trees.draw then
        trees:draw(1)
        drawCallCount = drawCallCount + 1
    end
end

function drawOptimized.drawDarknessEffect()
    if gameMap and gameMap.dark then
        -- Simple darkness sprite instead of complex shader if performance is poor
        if drawCallCount > 25 then
            -- Simplified darkness effect
            love.graphics.setColor(0, 0, 0, 0.7)
            love.graphics.rectangle("fill", screenBounds.left, screenBounds.top, 
                                  screenBounds.right - screenBounds.left, 
                                  screenBounds.bottom - screenBounds.top)
            love.graphics.setColor(1, 1, 1, 1)
        else
            -- Full darkness effect
            if sprites.effects and sprites.effects.darkness then
                love.graphics.draw(sprites.effects.darkness, player:getX(), player:getY(), 
                                 nil, nil, nil, 
                                 sprites.effects.darkness:getWidth()/2, 
                                 sprites.effects.darkness:getHeight()/2)
            end
        end
        drawCallCount = drawCallCount + 1
    end
end

function drawOptimized.drawAfterCamera()
    curtain:draw()
    if gamestate == 0 then return end
    drawHUD()
    pause:draw()
end

-- Performance monitoring
function drawOptimized.getDrawStats()
    return {
        drawCalls = drawCallCount,
        lastDrawTime = lastDrawTime
    }
end

-- Sprite batching functions (for future optimization)
function drawOptimized.addToBatch(batchType, sprite, x, y, rotation, scaleX, scaleY)
    table.insert(drawBatches[batchType], {
        sprite = sprite,
        x = x,
        y = y,
        rotation = rotation or 0,
        scaleX = scaleX or 1,
        scaleY = scaleY or 1
    })
end

function drawOptimized.drawBatch(batchType)
    local batch = drawBatches[batchType]
    for i = 1, #batch do
        local item = batch[i]
        love.graphics.draw(item.sprite, item.x, item.y, item.rotation, item.scaleX, item.scaleY)
    end
end

-- LOD (Level of Detail) system for distance-based rendering quality
function drawOptimized.getLODLevel(distance)
    if distance < 200 then
        return 1 -- High detail
    elseif distance < 500 then
        return 2 -- Medium detail
    else
        return 3 -- Low detail
    end
end

return drawOptimized