-- What the popup lists, how it previews an item, and what Enter does.

local function sh(cwd, script, ...)
	local output = Command("sh"):arg({ "-c", script, "sh", ... }):cwd(cwd):output()
	return output and output.stdout or ""
end

local function itself(item) return item end

local function expand(dir) return (dir:gsub("^~", os.getenv("HOME"))) end

local function location(item) return item:match("^(.-):(%d+):") end

return {
	files = {
		title = "Files",
		name = itself,
		list = function(cwd) return sh(cwd, "fd -t f | head -n 100000") end,
		preview = function(item, cwd) return sh(cwd, 'bat -n --color=always --line-range :100 -- "$1"', item) end,
		accept = function(item, cwd) ya.emit("reveal", { Url(cwd):join(item), raw = true }) end,
	},

	dirs = {
		title = "Directories",
		name = itself,
		-- zoxide's directories, the most used first, then the repositories not among them
		list = function(cwd)
			return sh(cwd, [[{ zoxide query -l; ghq list -p; } | awk '!seen[$0]++' | sed "s|^$HOME/|~/|"]])
		end,
		preview = function(item, cwd) return sh(cwd, 'eza -1 --color=always --icons=always -- "$1"', expand(item)) end,
		accept = function(item) ya.emit("cd", { Url(expand(item)), raw = true }) end,
	},

	text = {
		title = "Text",
		search = true,
		name = function(item) return table.concat({ location(item) }, ":") end,
		list = function(cwd, query)
			return sh(
				cwd,
				[[rg -S -n --no-heading --color=always --colors path:fg:0xc0,0xca,0xf5 --colors line:fg:0xff,0x9e,0x64 \
				--colors match:fg:0x2a,0xc3,0xde --colors match:style:bold -- "$1" | head -n 200]],
				query
			)
		end,
		preview = function(item, cwd)
			local file, line = location(item)
			local from = tostring(math.max(1, tonumber(line) - 6))
			return sh(cwd, 'bat -n --color=always -H "$2" --line-range "$3":+100 -- "$1"', file, line, from)
		end,
		accept = function(item, cwd)
			local file, line = location(item)
			ya.emit("shell", { "${EDITOR:-nvim} +" .. line .. " " .. ya.quote(file), block = true, cwd = Url(cwd) })
		end,
	},
}
