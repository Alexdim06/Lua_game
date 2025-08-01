function requireAll()

    require("src/startup/collisionClasses")
    createCollisionClasses()

    -- Load assets, resources, data
    -- Use optimized resource loading if available
    local resourceFile = "src/startup/resourcesLazy"
    local success, result = pcall(require, resourceFile)
    if not success then
        -- Fall back to original resources
        require("src/startup/resources")
    end
    
    require("src/startup/data")
    
    require("src/utilities/cam")
    require("src/utilities/destroyAll")
    require("src/utilities/misc")
    require("src/utilities/shaders")
    require("src/utilities/shake")
    require("src/utilities/triggers")
    require("src/utilities/utils")

    require("src/player")
    
    -- Load optimized update and draw systems
    local updateOptSuccess, updateOpt = pcall(require, "src/updateOptimized")
    if updateOptSuccess then
        updateOptimized = updateOpt
    end
    
    local drawOptSuccess, drawOpt = pcall(require, "src/drawOptimized")
    if drawOptSuccess then
        drawOptimized = drawOpt
    end
    
    -- Original update and draw as fallback
    require("src/update")
    require("src/draw")

    require("src/effects/blast")
    require("src/effects/effect")
    require("src/effects/shadows")
    require("src/effects/particles/particle")
    require("src/effects/particles/particleEvent")

    require("src/enemies/projectile")
    require("src/enemies/enemy")

    require("src/environment/tree")
    require("src/environment/water")

    require("src/items/item")
    require("src/items/loot")
    require("src/items/arrow")
    require("src/items/bomb")
    require("src/items/boomerang")
    require("src/items/grapple")
    require("src/items/chest")

    require("src/spells/fireball")
    require("src/spells/flame")
    
    require("src/levels/curtain")
    require("src/levels/loadMap")
    require("src/levels/npc")
    require("src/levels/transition")
    require("src/levels/wall")

    require("src/ui/hud")
    require("src/ui/menu")
    require("src/ui/pause")

    -- Initialize performance monitoring
    require("src/performance/monitor")
    initPerformanceMonitor()

end