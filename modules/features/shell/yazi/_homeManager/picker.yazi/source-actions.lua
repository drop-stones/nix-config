-- The named things that Enter does.

local actions = {
	reveal = function(item, ctx) ya.emit("reveal", { Url(ctx.cwd):join(item.file), raw = true }) end,
	cd = function(item, ctx) ya.emit("cd", { Url(ctx.cwd):join(item.file), raw = true }) end,
	edit = function(item, ctx)
		local line = item.line and "+" .. item.line .. " " or ""
		ya.emit("shell", { "${EDITOR:-vi} " .. line .. ya.quote(item.file), block = true, cwd = Url(ctx.cwd) })
	end,
}

return { actions = actions }
