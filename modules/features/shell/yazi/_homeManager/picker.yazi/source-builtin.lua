-- The sources that need no setup.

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

return { sources = sources }
