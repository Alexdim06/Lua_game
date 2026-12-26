function love.conf(t)
    t.window.title = "Legend of Lua"
    t.window.highdpi = true
    t.window.resizable = true
    t.window.icon = "sprites/icon.png"
    
    -- Performance optimizations
    t.window.vsync = 1 -- Enable VSync for consistent frame rates
    t.window.msaa = 0  -- Disable MSAA for better performance
    t.window.depth = nil -- Disable depth buffer (not needed for 2D)
    t.window.stencil = nil -- Disable stencil buffer (not needed)
    
    -- Audio optimizations
    t.audio.mixwithsystem = true -- Allow mixing with system audio
    
    -- Memory and performance
    t.modules.joystick = false -- Disable joystick if not used
    t.modules.physics = false  -- Disable built-in physics (using Windfield)
    t.modules.video = false    -- Disable video module if not used
    
    -- Graphics settings for better performance
    t.graphics.default_filter = "nearest" -- Better for pixel art
    
    -- Console settings (disable in release)
    t.console = false -- Disable console for release builds
    
    -- Version settings
    t.version = "11.4" -- Specify LÖVE version for compatibility
end