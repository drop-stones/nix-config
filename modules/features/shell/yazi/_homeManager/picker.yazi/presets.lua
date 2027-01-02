-- What the names in a source stand for, and the built-in sources.

local HOME = os.getenv("HOME") or ""

local function shorten(path)
	if path == HOME then
		return "~"
	end
	return path:sub(1, #HOME + 1) == HOME .. "/" and "~" .. path:sub(#HOME + 1) or path
end

local transforms = {
	-- A path, which is a directory if it ends in a slash
	file = function(line)
		local path = #line > 1 and line:match("^(.*)/$") or line
		return { text = shorten(path), file = path, dir = path ~= line }
	end,
	-- path:line:content
	grep = function(line)
		local file, number = line:match("^(.-):(%d+):")
		return file and { text = line, file = file, line = tonumber(number) } or nil
	end,
}

-- Shell scripts that get the path as $1 and the line as $2
local PREVIEW = [[
if [ -d "$1" ]; then
	if command -v eza >/dev/null; then eza -1 --color=always --icons=always -- "$1"; else ls -- "$1"; fi
elif command -v bat >/dev/null; then
	from=$((${2:-1} > 6 ? $2 - 6 : 1))
	bat --style=numbers --color=always --paging=never ${2:+-H "$2"} --line-range "$from:+200" -- "$1"
else
	tail -n "+$((${2:-1} > 6 ? $2 - 6 : 1))" -- "$1" | head -n 200
fi
]]

local actions = {
	reveal = function(item, ctx) ya.emit("reveal", { Url(ctx.cwd):join(item.file), raw = true }) end,
	cd = function(item, ctx) ya.emit("cd", { Url(ctx.cwd):join(item.file), raw = true }) end,
	edit = function(item, ctx)
		local line = item.line and "+" .. item.line .. " " or ""
		ya.emit("shell", { "${EDITOR:-vi} " .. line .. ya.quote(item.file), block = true, cwd = Url(ctx.cwd) })
	end,
}

local sources = {
	files = {
		title = "Files",
		finder = "fd -t f",
		transform = "file",
		confirm = "reveal",
	},
	text = {
		title = "Text",
		-- Only the matches are colored: the picker highlights what is
		finder = [[rg -S -n --no-heading --color=always \
			--colors path:none --colors line:none --colors match:none --colors match:fg:red -- "$1"]],
		transform = "grep",
		confirm = "edit",
		live = true,
	},
	zoxide = {
		title = "Zoxide",
		finder = "zoxide query -l | sed 's|$|/|'",
		transform = "file",
		confirm = "cd",
	},
}

return { transforms = transforms, actions = actions, sources = sources, scripts = { preview = PREVIEW } }
