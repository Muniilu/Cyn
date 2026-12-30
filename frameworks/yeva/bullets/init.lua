local object = require("cyn.engine.objects")
local atlas = require("cyn.engine.resources.image_atlas")
local ani = require("cyn.engine.resources.animation")
local tex = require("cyn.engine.resources.texture")
local img = require("cyn.engine.resources.image")
local ran = require("cyn.foundation.random")
local world = require("cyn.engine.viewport.world")
local audio = require("cyn.engine.resources.audio_manager")

---TODO: Allow for LuaLS to recognize this correctly in fire function
---@class yeva.bullet.list : string
local bullet_list = {
    "arrow_big",
    "gun_bullet",
    "butterfly",
    "square",
    "ball_mid",
    "mildew",
    "ellipse",

    "star_small",
    "star_big",
    "ball_big",
    "ball_small",
    "grain_a",
    "grain_b",

    "knife",
    "grain_c",
    "arrow_small",
    "kite",

    "star_big_b",
    "ball_mid_b",
    "arrow_mid",
    "heart",
    "knife_b",
    "ball_mid_c",
    "money",
    "ball_mid_d",

    "music",

    "silence",
}

lstg.IPC.register("list_bullets", function()
    return bullet_list
end)

local res_handler = {}

function res_handler:init()
    self.preimg = img.from_file("assets/yeva/bullets/preimg.png", true)

    --#region bulletNew1
    self.bulletNew1 = atlas.from_file("assets/yeva/bullets/bulletNew1.png", true)
    self.arrow_big_imgs = self.bulletNew1:add_image_group("arrow_big", 0, 0, 129, 132, 1, 16, 2.5, 2.5):set_scale(1/8.25)
    self.gun_bullet_imgs = self.bulletNew1:add_image_group("gun_bullet", 129, 0, 123, 65, 1, 16, 2.5, 2.5):set_scale(1/7.69)
    self.butterfly_imgs = self.bulletNew1:add_image_group("butterfly", 252, 0, 250, 300, 1, 8, 4, 4):set_scale(1/9.38)
    self.square_imgs = self.bulletNew1:add_image_group("square", 502, 0, 179, 156, 1, 16, 5, 4, true):set_scale(1/11.19)
    self.ball_mid_imgs = self.bulletNew1:add_image_group("ball_mid", 681, 0, 206, 206, 1, 8, 4, 4):set_scale(1/6.44)
    self.mildew_imgs = self.bulletNew1:add_image_group("mildew", 1075, 0, 192, 192, 1, 16, 2, 2):set_scale(1/12)
    self.ellipse_imgs = self.bulletNew1:add_image_group("ellipse", 887, 0, 188, 114, 1, 8, 4.5, 4.5):set_scale(1/5.88)
    --#endregion

    --#region bulletNew3
    self.bulletNew3 = atlas.from_file("assets/yeva/bullets/bulletNew3.png", true)
    self.star_small_imgs = self.bulletNew3:add_image_group("star_small", 300, 0, 172, 173, 1, 16, 3, 3):set_scale(1/10.75)
    self.star_big_imgs = self.bulletNew3:add_image_group("star_big", 472, 0, 177, 180, 1, 8, 5.5, 5.5):set_scale(1/5.53)
    self.ball_big_imgs = self.bulletNew3:add_image_group("ball_big", 1213, 0, 211, 211, 1, 8, 8, 8):set_scale(1/6.59)
    self.ball_small_imgs = self.bulletNew3:add_image_group("ball_small", 1012, 0, 201, 201, 1, 16, 2, 2):set_scale(1/22.5)
    self.grain_a_imgs = self.bulletNew3:add_image_group("grain_a", 832, 0, 180, 99, 1, 16, 2.5, 2.5):set_scale(1/11.25)
    self.grain_b_imgs = self.bulletNew3:add_image_group("grain_b", 649, 0, 183, 84, 1, 16, 2.5, 2.5):set_scale(1/11.44)
    --#endregion

    --#region bulletNew4
    self.bulletNew4 = atlas.from_file("assets/yeva/bullets/bulletNew4.png", true)
    self.knife_imgs = self.bulletNew4:add_image_group("knife", 0, 0, 233, 135, 1, 8, 4, 4):set_scale(1/6)
    self.grain_c_imgs = self.bulletNew4:add_image_group("grain_c", 233, 0, 223, 126, 1, 16, 2.5, 2.5):set_scale(1/13.94)
    self.arrow_small_imgs = self.bulletNew4:add_image_group("arrow_small", 456, 0, 142, 74, 1, 16, 2.5, 2.5):set_scale(1/8)
    self.kite_imgs = self.bulletNew4:add_image_group("kite", 598, 0, 187, 119, 1, 16, 2.5, 2.5):set_scale(1/11.69)
    --#endregion

    --#region bulletNew5
    self.bulletNew5 = atlas.from_file("assets/yeva/bullets/bulletNew5.png", true)
    self.star_big_b_imgs = self.bulletNew5:add_image_group("star_big_b", 0, 0, 146, 146, 1, 8, 6, 6):set_scale(1/4.56)

    self.ball_mid_b_imgs = self.bulletNew5:add_image_group("ball_mid_b", 146, 0, 188, 188, 1, 8, 4, 4):set_scale(1/5.88):set_blendmode("mul+add"):set_color(lstg.Color(200, 200, 200, 200))

    self.arrow_mid_imgs = self.bulletNew5:add_image_group("arrow_mid", 334, 0, 154, 60, 1, 8, 3.5, 3.5):set_scale(1/4.81)
    self.heart_imgs = self.bulletNew5:add_image_group("heart", 488, 0, 158, 158, 1, 8, 9, 9):set_scale(1/4.94)
    self.knife_b_imgs = self.bulletNew5:add_image_group("knife_b", 877, 0, 233, 135, 1, 8, 3.5, 3.5):set_scale(1/6)
    self.ball_mid_c_imgs = self.bulletNew5:add_image_group("ball_mid_c", 1110, 0, 141, 141, 1, 8, 4, 4):set_scale(1/8.81)
    self.money_imgs = self.bulletNew5:add_image_group("money", 646, 0, 145, 145, 1, 8, 4, 4):set_scale(1/9.06)

    self.ball_mid_d_imgs = self.bulletNew5:add_image_group("ball_mid_d", 791, 0, 86, 86, 1, 8, 3, 3):set_scale(1/5.38):set_blendmode("mul+add")
    --#endregion

    --#region bulletNew8
    self.bulletNew8 = tex.from_file("assets/yeva/bullets/bulletNew8.png", true)
    self.music_imgs = {}
    for i = 1, 8 do
        self.music_imgs[i] = ani.from_texture(self.bulletNew8, 157 * (i - 1), 0, 157, 157, 1, 3, 8, 4, 4, false, "music_" .. i):set_scale(1/4.91)
    end
    --#endregion

    --#region bulletNew7
    self.bulletNew7 = atlas.from_file("assets/yeva/bullets/bulletNew7.png", true)
    self.silence_imgs = self.bulletNew7:add_image_group("silence", 0, 0, 126, 55, 1, 8, 4.5, 4.5):set_scale(1/3.94)
    --#endregion
end

---@return resource_base
function res_handler:get(name)
    return self[name .. "_imgs"]
end

res_handler:init()

---Objects have two mode: Legacy and New.
---- Legacy is the THlib way (multiple colors without blendmodes)
---- New mode uses blendmodes for more advanced visual effects (but requires more involved sheets).
---@class yeva.bullet : cyn.object
local M = object.define()

---@class yeva.bullet.colors : integer
M.colors = {
    DEEP_RED = 1,
    RED = 2,
    DEEP_PURPLE = 3,
    PURPLE = 4,
    DEEP_BLUE = 5,
    BLUE = 6,
    ROYAL_BLUE = 7,
    CYAN = 8,
    DEEP_GREEN = 9,
    GREEN = 10,
    CHARTREUSE = 11,
    YELLOW = 12,
    GOLDEN_YELLOW = 13,
    ORANGE = 14,
    DEEP_GRAY = 15,
    GRAY = 16,
}

local spawn_sizes = {
    arrow_big = 0.6, gun_bullet = 0.4, butterfly = 0.7, square = 0.8,
    ball_mid = 0.75, mildew = 0.401, ellipse = 0.701,
    star_small = 0.5, star_big = 0.998, ball_big = 1.0, ball_small = 0.402,
    grain_a = 0.403, grain_b = 0.404, knife = 0.754, grain_c = 0.405,
    arrow_small = 0.407, kite = 0.406, star_big_b = 0.999,
    ball_mid_b = 0.751, arrow_mid = 0.61, heart = 1.0, knife_b = 0.755,
    ball_mid_c = 0.752, money = 0.753, ball_mid_d = 0.753,
    music = 0.8, silence = 0.8,
}

local spawn_duration = 11

---@param bullet_type yeva.bullet.list
---@param color yeva.bullet.colors|lstg.Color Changes display mode based on the argument's type
---@param x number
---@param y number
---@param vel number
---@param rot number
---@param indes boolean?
---@param stay boolean? Keep a bullet stationary until its spawn effect finishes.
function M:init(bullet_type, color, x, y, vel, rot, indes, stay)
    self.group = object.group.ENEMY_BULLET
    self.x = x
    self.y = y
    self.vel = vel
    self.rot = rot
    self.color = color
    lstg.SetV(self, vel, rot, true)

    if indes then
        self.group = object.group.INDES
    end

    ---@type "direct"|"blend"
    self.type = nil
    if type(color) == "number" then
        self.type = "direct"

        local bullet_res = res_handler:get(bullet_type)
        if bullet_res.type == "imggrp" then
            bullet_res = bullet_res --[[@as resource.image_group]]
            self.img = bullet_res:get(color).name
        end
    else
        self.type = "blend"
        local bullet_res = res_handler:get(bullet_type)
        if bullet_res.type == "imggrp" then
            bullet_res = bullet_res --[[@as resource.image_group]]
            self.img = bullet_res:get(bullet_res.count == 16 and 15 or bullet_res.count).name
        else
            self.animation = bullet_res[#bullet_res]
            self.img = self.animation.name
        end
        self.spawn_size = spawn_sizes[bullet_type]
        self.spawning = true
        self.stay = stay
        self.colli = true
        self.layer = object.layer.ENEMY_BULLETS_EF - self.spawn_size * 0.001
    end
end

function M:frame()
    if self.type ~= "blend" then return end
    if self.spawning and self.stay then
        self.x = self.x - self.vx
        self.y = self.y - self.vy
        self.rot = self.rot - self.omiga
    else
        object.base.frame(self)
    end
    if self.spawning and self.timer >= spawn_duration then
        self.spawning = false
        self.layer = object.layer.ENEMY_BULLETS - self.spawn_size * 0.001
        if self.stay then
            self.timer = -1
        end
    end
end

function M:render()
    if self.type == "blend" then
        if self.spawning then
            local color = self.color --[[@as lstg.Color]]
            local progress = math.max(0, math.min(self.timer / spawn_duration, 1))
            local scale = (1 + 3 * (1 - progress)) * self.spawn_size * 0.6
            lstg.SetImageState(res_handler.preimg.name, "add+alpha",
                lstg.Color(math.floor(color.a * progress), color.r, color.g, color.b))
            res_handler.preimg:render(self.x, self.y, self.rot, scale, scale)
            return
        elseif self.animation then
            lstg.SetAnimationState(self.img, "add+alpha", self.color --[[@as lstg.Color]])
            self.animation:render(self.timer, self.x, self.y, self.rot, self.hscale, self.vscale)
            return
        end
        lstg.SetImageState(self.img, "add+alpha", self.color --[[@as lstg.Color]])
    end
    lstg.Render(self.img, self.x, self.y, self.rot, self.hscale, self.vscale)
end

local spawn_fade = object.define()

function spawn_fade:init(bullet)
    self.x, self.y = bullet.x, bullet.y
    self.vx, self.vy = bullet.dx, bullet.dy
    self.group = object.group.GHOST
    self.layer = bullet.layer
    self.world = bullet.world
    self.bound = false
    self.color = bullet.color
    self.size = bullet.spawn_size
end

function spawn_fade:frame()
    if self.timer >= spawn_duration - 1 then
        lstg.Del(self)
    end
end

function spawn_fade:render()
    local scale = self.size * (1 - self.timer / spawn_duration)
    lstg.SetImageState(res_handler.preimg.name, "add+alpha", self.color)
    res_handler.preimg:render(self.x, self.y, 0, scale, scale)
end

local function spawn_bullet_break(self)
    local w = world.current
    if self.color and self.x >= w.boundl and self.x <= w.boundr
        and self.y >= w.boundb and self.y <= w.boundt then
        M.bullet_break:new(self.x, self.y, self.color)
    end
end

function M:kill()
    if self.type == "blend" and self.spawning then
        spawn_fade:new(self)
    end
    spawn_bullet_break(self)
end

function M:del()
    if self.type == "blend" and self.spawning then
        spawn_fade:new(self)
    else
        spawn_bullet_break(self)
    end
end

---@param bullet_type yeva.bullet.list
---@param color yeva.bullet.colors|lstg.Color Changes display mode based on the argument's type
---@param x number
---@param y number
---@param vel number
---@param rot number
---@param indes boolean?
---@param stay boolean? Keep a bullet stationary until its spawn effect finishes.
function M.fire(bullet_type, color, x, y, vel, rot, indes, stay)
    M:new(bullet_type, color, x, y, vel, rot, indes or false, stay)
end

---@class yeva.bullet_break : cyn.object
local bullet_break = object.define()
M.bullet_break = bullet_break
M.etbreak = ani.from_file("assets/yeva/bullets/etbreak_new.png", 0, 0, 175, 175, 4, 2, 3, true):set_scale(0.4):set_blendmode("mul+add")

---@param x number
---@param y number
---@param color lstg.Color
function bullet_break:init(x, y, color)
    self.x = x
    self.y = y
    self.group = object.group.GHOST
    self.layer = object.layer.ENEMY_BULLETS - 50
    local s = ran:Float(0.5, 0.75)
    self.hscale = s
    self.vscale = s
    self.rot = ran:Float(0, 360)
    self.color = color
    audio.play_se("etbreak", 0.6)
end
function bullet_break:frame()
    if self.timer >= 23 then
        lstg.Del(self)
    end
end
function bullet_break:render()
    M.etbreak:set_color(self.color)
    M.etbreak:render(self.timer, self.x, self.y, self.rot, self.hscale, self.vscale)
end

return M