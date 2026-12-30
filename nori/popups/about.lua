local imgui_ext = require("nori.imgui_ext")
local imgui = require("imgui")
local ImGui = imgui.ImGui
local ImVec2 = imgui.ImVec2
local bor = bit.bor

---@class nori.window.about : nori.window
local about = {}

function about:init()
    self.name = "about"

    ---@type imgui.ImGuiWindowFlags
    self.flags = bor(imgui.ImGuiWindowFlags.NoDocking, imgui.ImGuiWindowFlags.AlwaysAutoResize, imgui.ImGuiWindowFlags.NoSavedSettings)

    self.is_open = false
    self.open_popup_cmd = false

    self._window_name = "About Nori##NoriAbout"
end

function about:render()
    if not ImGui.IsPopupOpen(self._window_name) and self.is_open then
        ImGui.OpenPopup(self._window_name)
        imgui_ext.CenterNextWindow(imgui.ImGuiCond.Appearing)
    end

    local success, is_open = ImGui.BeginPopupModal(self._window_name, self.is_open, self.flags)
    if success then
        ImGui.Text("A file/project editor for LuaSTG's Cyn library - " .. CynVersion)
        ImGui.NewLine()
        ImGui.Text("(c) 2026 Rül Hölos - BSD-2-Clause license")

        ImGui.Bullet()
        ImGui.TextLinkOpenURL("Github", "https://github.com/RulHolos/Cyn")

        ImGui.Bullet()
        ImGui.TextLinkOpenURL("Credits", "CREDITS.md")

        ImGui.Text("This editor is not meant for doing anything else than bosses, patterns, stages and related content. This is NOT a system-complete editor.")

        --TODO: New version (Flux/Cyn) notice

        ImGui.EndPopup()
    end
    self.is_open = is_open
end

return about