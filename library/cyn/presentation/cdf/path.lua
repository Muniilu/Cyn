---@class cyn.cdf.path
local M = {}

local EXT = ".cdf"
local EXT_LENGTH = #EXT

---Strips a trailing ".cdf" if present.
---@param relative_path string
---@return string
function M.strip(relative_path)
    local start = relative_path:find(EXT, -EXT_LENGTH, true)

    if start then
        return relative_path:sub(1, start -1)
    end
    return relative_path
end

---Returns the normalized path with the ".cdf" extension, whether it was already present or not.
---@param relative_path string
---@return string
function M.with_extension(relative_path)
    return M.strip(relative_path) .. EXT
end

return M