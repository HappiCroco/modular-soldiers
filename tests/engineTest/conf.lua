function love.conf(t)
    t.window.width, t.window.height = 64, 64 -- baking needs graphics, so a small window
    t.window.title = "engineTest"
    t.modules.audio, t.modules.sound = false, false
end
