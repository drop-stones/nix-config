--- @since 26.9.1
--- @sync entry
-- Pick an item in a popup over yazi: type to filter, with a preview. See README.md.

-- The other files return their module in a table: yazi makes the functions
-- directly in a required table async, and sync code could not call them
local config = require(".config").config
local picker = require(".picker").picker

local M = {}

function M:setup(opts) config.set(opts or {}) end

-- `plugin picker <source>`, or a number of items to move by in the open popup
function M:entry(job)
	local arg = job.args[1]
	if tonumber(arg) then
		picker:move(tonumber(arg))
	elseif config.sources[arg] then
		picker:open(config.sources[arg])
	else
		local content = string.format("No source named `%s`", tostring(arg))
		ya.notify { title = "Picker", content = content, timeout = 5, level = "error" }
	end
end

return M
