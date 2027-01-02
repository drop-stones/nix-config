-- The preview of an item, as text with colors.

local M = {}

-- Gets the path as $1 and the line as $2
local DEFAULT = [[
if [ -d "$1" ]; then
	if command -v eza >/dev/null; then eza -1 --color=always --icons=always -- "$1"; else ls -- "$1"; fi
elif command -v bat >/dev/null; then
	from=$((${2:-1} > 6 ? $2 - 6 : 1))
	bat --style=numbers --color=always --paging=never ${2:+-H "$2"} --line-range "$from:+200" -- "$1"
else
	tail -n "+$((${2:-1} > 6 ? $2 - 6 : 1))" -- "$1" | head -n 200
fi
]]

-- Runs a command, so it has to be called from ya.async()
function M.read(source, item, ctx)
	local script = source.preview
	if type(script) == "function" then
		return script(item, ctx) or ""
	elseif not script and not item.file then
		return ""
	end
	local output = Command("sh")
		:arg({ "-c", script or DEFAULT, "sh", item.file or item.text, item.line and tostring(item.line) })
		:cwd(ctx.cwd)
		:output()
	return output and output.stdout or ""
end

return { preview = M }
