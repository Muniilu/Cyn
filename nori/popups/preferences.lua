local imgui_ext = require("nori.imgui_ext")
local imgui = require("imgui")
local ImGui = imgui.ImGui
local ImVec2 = imgui.ImVec2
local bor = bit.bor

---@class nori.window.preferences : nori.window
local preferences = {}

function preferences:init()
    self.name = "preferences"

    ---@type imgui.ImGuiWindowFlags
    self.flags = imgui.ImGuiWindowFlags.NoDocking

    self.is_open = false
    self.open_popup_cmd = false

    self.nav_tabs = { "General", "Interface", "Shortcuts", "Compilation" }
    self.selected_nav_tab = 1
end

function preferences:render()
    local just_opened = false

    if self.open_popup_cmd then
        just_opened = true
        self.open_popup_cmd = false
        self.is_open = true

        imgui_ext.CenterNextWindow(imgui.ImGuiCond.Appearing)
        ImGui.SetNextWindowSize(ImVec2(ImGui.GetTextLineHeight() * 50, ImGui.GetTextLineHeight() * 30), imgui.ImGuiCond.FirstUseEver)
    end

    if self.is_open then
        local lastNavTab = self.selected_nav_tab

        local w_ok, is_open = ImGui.Begin("Preferences##NoriPreferences", self.is_open, self.flags)
        if w_ok then
            ImGui.BeginChild("Nav", ImVec2(ImGui.GetTextLineHeight() * 12, ImGui.GetContentRegionAvail().y), imgui.ImGuiChildFlags.Borders)
            for i = 1, #self.nav_tabs do
                if ImGui.Selectable(self.nav_tabs[i], i == self.selected_nav_tab) then
                    self.selected_nav_tab = i
                end
            end
            ImGui.EndChild()

            ImGui.SameLine()
            ImGui.BeginChild("Controls", ImGui.GetContentRegionAvail())
            do
                if self.selected_nav_tab == 1 then
                    self:general_tab(just_opened or lastNavTab ~= self.selected_nav_tab)
                elseif self.selected_nav_tab == 2 then
                    ImGui.Text("TODO: Interface")
                elseif self.selected_nav_tab == 3 then
                    ImGui.Text("TODO: Shortcuts")
                elseif self.selected_nav_tab == 4 then
                    ImGui.Text("TODO: Compilation")
                end
            end
            ImGui.EndChild()
        end
        ImGui.End()
        self.is_open = is_open

        if not self.is_open then
            --TODO
        end
    else
        --TODO
    end
end

---@param entered boolean
function preferences:general_tab(entered)
    ImGui.PushItemWidth(ImGui.GetTextLineHeight() * 10)

    ImGui.SeparatorText("Files")
    do
        local changed, new_val = ImGui.Checkbox("Remember last opened files", self.parent.config.remember_open_files)
        if changed then
            self.parent.config.remember_open_files = new_val
            self.parent.dirty_config = true
        end

        local changed, new_val = ImGui.Checkbox("Save backup of files", self.parent.config.save_backups)
        if changed then
            self.parent.config.save_backups = new_val
            self.parent.dirty_config = true
        end

        ImGui.SameLine()
        ImGui.TextDisabled("(?)")
        if ImGui.BeginItemTooltip() then
            ImGui.PushTextWrapPos(ImGui.GetFontSize() * 20.0)
            ImGui.TextWrapped("When you save a file, enabling this will make Nori move the previously saved version of the file to a different file which serves as the backup.\n\nWith no backup directory given, the backup will save in the same directory and appended with a tilde (~) at the end.")
            ImGui.PopTextWrapPos()
            ImGui.EndTooltip()
        end

        ImGui.AlignTextToFramePadding()
        ImGui.Text("Backup directory")
        ImGui.SameLine()

        --TODO: Implement FileBrowser
        ImGui.Text("TODO: Implement FileBrowser")

        local changed, new_val = ImGui.Combo("Backup overwrite policy", self.parent.config.backup_policy, "Move to trash\0Delete\0")
        if changed then
            self.parent.config.backup_policy = new_val
            self.parent.dirty_config = true
        end

        ImGui.SameLine()
        ImGui.TextDisabled("(?)")
        if ImGui.BeginItemTooltip() then
            ImGui.PushTextWrapPos(ImGui.GetFontSize() * 20.0)
            ImGui.TextWrapped("When creating a backup of a file that already has a backup, this controls what should be done to the old file before creating the new backup.")
            ImGui.PopTextWrapPos()
            ImGui.EndTooltip()
        end

        ImGui.Separator()
    end

    ImGui.SeparatorText("Miscellaneous")
    do

    end
end

return preferences