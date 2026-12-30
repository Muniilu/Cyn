local temple = require("yeva.backgrounds.temple")
local stage_manager = require("cyn.gameplay.scene_manager")
local reimu = require("yeva.players.reimu")
local task = require("cyn.foundation.task")
local power = require("yeva.objs.items.power")
local large_power = require("yeva.objs.items.large_power")
local bullets = require("yeva.bullets")
local input = require("cyn.engine.input")

local colliders = require("cyn.tools.colliders_debug")

local entry = stage_manager:new_stage("loading", { entry_point = true })
function entry:init()
    lstg.Log(LOG.DEBUG, "Hello from loading stage")
    temple:new()
    reimu:new()

    task.new(self, function()
        for _ = 1, math.INF do
            power:new(-100, 220)
            large_power:new(100, 220)

            bullets.fire("square", lstg.Color(255, 255, 0, 0), 0, 0, 1.8, -45, false)

            task.wait(30)
        end
    end)

    task.new(self, function()
        while true do
            if input:is_pressed("special") then
                stage_manager:go_to("Normal")
                break
            end
            task.wait()
        end
    end)
end

local stggrp = stage_manager:new_group("Normal", { after = entry.name })
local st1 = stggrp:new_stage("1")
function st1:init()
    lstg.Log(LOG.DEBUG, "Hello from Normal stage 1")
    temple:new()
    reimu:new()

    task.new(self, function()
        for _ = 1, math.INF do
            power:new(-100, 220)
            large_power:new(100, 220)

            for i = 0, 360, 45 do
                bullets.fire("square", lstg.Color(255, 255, 0, 0), 0, 0, 1.8, i, false)
            end

            task.wait(30)
        end
    end)
end