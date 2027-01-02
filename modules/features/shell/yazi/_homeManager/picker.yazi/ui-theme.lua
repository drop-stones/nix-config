-- The colors of the popup.

local M = {}

-- The theme's colors, or those in the [picker] section of theme.toml
function M.styles()
	local custom = th.picker or {}
	local selected = th.spot.tbl_cell:raw().bg
	return {
		border = custom.border or th.input.border,
		title = custom.title or th.pick.active,
		prompt = custom.prompt or th.pick.active,
		input = custom.input or th.input.value,
		count = custom.count or ui.Style():dim(),
		dir = custom.dir or ui.Style():dim(),
		match = custom.match or th.pick.active,
		selected = custom.selected or (selected and ui.Style():bg(selected) or ui.Style():reverse()),
	}
end

return { theme = M }
