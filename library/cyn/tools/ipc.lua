---Creates a new game object.
lstg.IPC.register("New", function(obj_name, ...)
    local obj = lstg.New(_G[obj_name], ...)
    return lstg.IsValid(obj)
end)

---Executes lua code.
---
---Be VERY careful with this, this is very dangerous if you let that stay in your game.
lstg.IPC.register("exec", function(code)
    return assert(load(code))()
end)

---Switches to another stage
lstg.IPC.register("stage_go_to", function(name)
    --cyn.stage_manager:go_to(name)
end)

lstg.IPC.register("quit", function()
    QuitFlag = true
end)

local signals = require("cyn.foundation.signals")

signals:Register("ipc_start", signals.known_signals.GameInit, function()
    --Starts a new Windows named pipe tunnel available from outside of the game.

    --Currently, no existing tool can interact with this channel, but maybe that'll change later.
    --But since I've stopped maintaining SharpX....probably not.
    lstg.IPC.start("LuaSTGFlux")
end)