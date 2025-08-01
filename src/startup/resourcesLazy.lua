-- Lazy loading sprite system for better performance
sprites = {}
sprites.loaded = {}

-- Core sprites that must be loaded immediately
sprites.core = {
    "sprites/player/playerSheet1.png",
    "sprites/ui/heart.png",
    "sprites/ui/itemBox.png"
}

-- Sprite categories for lazy loading
sprites.categories = {
    player = {
        "sprites/player/playerSheet1.png",
        "sprites/player/playerSheet2.png", 
        "sprites/player/playerSheet3.png",
        "sprites/player/playerSheet4.png",
        "sprites/player/playerShadow.png"
    },
    effects = {
        "sprites/effects/darkness-wide.png",
        "sprites/effects/slice.png",
        "sprites/effects/sliceAnim.png",
        "sprites/effects/explosion.png",
        "sprites/effects/rock.png",
        "sprites/effects/fuseSmoke.png",
        "sprites/effects/scorch3.png",
        "sprites/effects/scorch/triangle.png",
        "sprites/effects/darkMagicB.png",
        "sprites/effects/darkMagicW.png",
        "sprites/effects/death.png",
        "sprites/effects/shadows/arrow.png",
        "sprites/effects/shadows/boomerang.png",
        "sprites/effects/shadows/tree.png",
        "sprites/effects/fireball.png",
        "sprites/effects/blobs/blob1.png",
        "sprites/effects/blobs/blob2.png",
        "sprites/effects/blobs/blob3.png",
        "sprites/effects/blobs/blob4.png"
    },
    environment = {
        "sprites/environment/breakableRock.png",
        "sprites/environment/breakableWall.png",
        "sprites/environment/lockedDoor.png",
        "sprites/environment/tree.png",
        "sprites/environment/tree2.png",
        "sprites/environment/wave.png"
    },
    enemies = {
        "sprites/enemies/alert.png",
        "sprites/enemies/shadow.png",
        "sprites/enemies/shadowMed.png",
        "sprites/enemies/eye/eye1.png",
        "sprites/enemies/eye/eye2.png",
        "sprites/enemies/eye/eye3.png",
        "sprites/enemies/eye/eyeShadow.png",
        "sprites/enemies/eye/eyeDead1.png",
        "sprites/enemies/eye/eyeDead2.png",
        "sprites/enemies/eye/eyeDead3.png",
        "sprites/enemies/eye2/eyeBody.png",
        "sprites/enemies/eye2/iris1.png",
        "sprites/enemies/bat.png",
        "sprites/enemies/batDead.png",
        "sprites/enemies/skeleton/knife2.png",
        "sprites/enemies/skeleton/mage.png",
        "sprites/enemies/skeleton/skeletonStun.png"
    },
    items = {
        "sprites/items/sword.png",
        "sprites/items/sword2.png",
        "sprites/items/arrow.png",
        "sprites/items/bow1.png",
        "sprites/items/bow2.png",
        "sprites/items/bowIcon.png",
        "sprites/items/bomb.png",
        "sprites/items/bombSheet.png",
        "sprites/items/boomerang.png",
        "sprites/items/fire-icon.png",
        "sprites/items/grapple.png",
        "sprites/items/grapple-armed.png",
        "sprites/items/grapple-chain.png",
        "sprites/items/grapple-handle.png",
        "sprites/items/grapple-head.png",
        "sprites/items/key.png",
        "sprites/items/coin.png",
        "sprites/items/coin1Sheet.png",
        "sprites/items/coin2Sheet.png",
        "sprites/items/coin3Sheet.png",
        "sprites/items/heart.png",
        "sprites/items/container.png",
        "sprites/items/quiver.png",
        "sprites/items/lantern.png",
        "sprites/items/lootShadow.png",
        "sprites/items/lootShadow2.png",
        "sprites/environment/chestClosed.png",
        "sprites/environment/chestOpen.png",
        "sprites/environment/chestBigClosed.png",
        "sprites/environment/chestBigOpen.png"
    },
    ui = {
        "sprites/ui/heart.png",
        "sprites/ui/heart-half.png",
        "sprites/ui/heart-empty.png",
        "sprites/ui/itemBox.png",
        "sprites/ui/ammoBox.png",
        "sprites/items/coinIcon.png",
        "sprites/ui/pause/equipBox.png",
        "sprites/ui/pause/wideBox.png",
        "sprites/ui/pause/itemPanel.png",
        "sprites/ui/pause/itemPanelL.png",
        "sprites/ui/pause/itemPanelR.png",
        "sprites/ui/pause/itemPanelFade.png",
        "sprites/ui/pause/mouse.png",
        "sprites/ui/pause/cursor.png"
    },
    npc = {
        "sprites/npc/merchant.png"
    }
}

-- Lazy loading function
function sprites:load(path)
    if not self.loaded[path] then
        self.loaded[path] = love.graphics.newImage(path)
    end
    return self.loaded[path]
end

-- Load a category of sprites
function sprites:loadCategory(category)
    if self.categories[category] then
        for _, path in ipairs(self.categories[category]) do
            self:load(path)
        end
    end
end

-- Get sprite with lazy loading
function sprites:get(path)
    return self:load(path)
end

-- Preload core sprites
function sprites:init()
    -- Load only core sprites initially
    for _, path in ipairs(self.core) do
        self:load(path)
    end
    
    -- Set up the sprite structure for compatibility
    self.playerSheet = self:get('sprites/player/playerSheet1.png')
    self.playerShadow = self:get('sprites/player/playerShadow.png')
    
    -- Initialize nested tables
    self.effects = {}
    self.environment = {}
    self.enemies = {}
    self.items = {}
    self.hud = {}
    self.pause = {}
    self.npc = {}
end

-- Wrapper functions for backward compatibility with lazy loading
function sprites:getEffect(name)
    local path_map = {
        darkness = 'sprites/effects/darkness-wide.png',
        slice = 'sprites/effects/slice.png',
        sliceAnim = 'sprites/effects/sliceAnim.png',
        explosion = 'sprites/effects/explosion.png',
        rock = 'sprites/effects/rock.png',
        fuseSmoke = 'sprites/effects/fuseSmoke.png',
        scorch = 'sprites/effects/scorch3.png',
        triangleScorch = 'sprites/effects/scorch/triangle.png',
        darkMagicB = 'sprites/effects/darkMagicB.png',
        darkMagicW = 'sprites/effects/darkMagicW.png',
        death = 'sprites/effects/death.png',
        arrowShadow = 'sprites/effects/shadows/arrow.png',
        boomerangShadow = 'sprites/effects/shadows/boomerang.png',
        treeShadow = 'sprites/effects/shadows/tree.png',
        fireball = 'sprites/effects/fireball.png'
    }
    
    if path_map[name] then
        return self:get(path_map[name])
    end
    return nil
end

-- Initialize the sprite system
sprites:init()

-- Metatable for lazy loading access
setmetatable(sprites.effects, {
    __index = function(table, key)
        local sprite = sprites:getEffect(key)
        if sprite then
            rawset(table, key, sprite)
            return sprite
        end
        return nil
    end
})

-- Initialize font loading (needs to be optimized too)
function initFonts()
    fonts = {}
    fonts.debug = love.graphics.newFont("fonts/vt323/VT323-Regular.ttf", 15*scale)
    fonts.debug2 = love.graphics.newFont(10*scale)
    fonts.debugSmall = love.graphics.newFont("fonts/vt323/VT323-Regular.ttf", 10*scale)
    fonts.ammo = love.graphics.newFont("fonts/kenney-pixel-square/Kenney-Pixel-Square.ttf", 4.5*scale)
    fonts.coins = love.graphics.newFont("fonts/kenney-pixel-square/Kenney-Pixel-Square.ttf", 6.5*scale)
    fonts.shop = love.graphics.newFont("fonts/kenney-pixel-square/Kenney-Pixel-Square.ttf", 8)
    fonts.pause1 = love.graphics.newFont("fonts/vt323/VT323-Regular.ttf", 12*scale)
    fonts.pause2 = love.graphics.newFont("fonts/vt323/VT323-Regular.ttf", 9*scale)
    fonts.pauseTop = love.graphics.newFont("fonts/vt323/VT323-Regular.ttf", 10*scale)
end

-- Sound paths (unchanged, but could be optimized similarly)
sounds = {}
sounds.enemies = {}
sounds.enemies.die = 'sounds/enemies/enemyDie.wav'
sounds.enemies.hurt = 'sounds/enemies/enemyHurt.wav'
sounds.enemies.projectile = 'sounds/enemies/projectile.wav'
sounds.items = {}
sounds.items.arrow = 'sounds/items/arrow.wav'
sounds.items.boomerang = 'sounds/items/boomerang.wav'
sounds.items.chest = 'sounds/items/chest.wav'
sounds.items.coin = 'sounds/items/coin-edit.wav'
sounds.items.explosion = 'sounds/items/explosion.wav'
sounds.items.fire = 'sounds/items/fire.wav'
sounds.items.grapple = 'sounds/items/grapple.wav'
sounds.items.set = 'sounds/items/set.wav'
sounds.items.sword = 'sounds/items/sword.wav'
sounds.player = {}
sounds.player.hurt = 'sounds/player/playerHurt.wav'
sounds.player.roll = 'sounds/player/roll.wav'
sounds.ui = {}
sounds.ui.click = 'sounds/ui/click.wav'
sounds.ui.select = 'sounds/ui/select.wav'
sounds.ui.menuOpen = 'sounds/ui/menu-open.wav'
sounds.ui.menuClose = 'sounds/ui/menu-close.wav'