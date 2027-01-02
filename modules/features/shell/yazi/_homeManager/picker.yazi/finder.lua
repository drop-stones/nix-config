-- Runs a source's commands: its items, and the preview of one.

local presets = require(".presets")

local LIMIT = 100000 -- items read from a finder
local LIMIT_LIVE = 200 -- the same for a live one, which runs on every key

local M = {}

local function sh(script, cwd, ...)
	local output, err = Command("sh"):arg({ "-c", script, "sh", ... }):cwd(cwd):output()
	return output and output.stdout or "", output and output.stderr or tostring(err)
end

-- A line without its colors, and the bytes that had one
local function uncolor(line)
	local text, hits, at, colored = "", {}, 1, false
	while true do
		local from, to, code = line:find("\27%[([%d;]*)m", at)
		local part = line:sub(at, (from or 0) - 1)
		if colored then
			for i = #text + 1, #text + #part do
				hits[i] = true
			end
		end
		text = text .. part
		if not from then
			return text, hits
		end
		colored, at = code ~= "" and code ~= "0", to + 1
	end
end

local function to_items(source, output)
	local transform = source.transform
	if type(transform) == "string" then
		transform = presets.transforms[transform]
	end

	local items = {}
	local function add(line)
		local item = line
		if type(line) == "string" then
			local text, hits = uncolor(line)
			item = transform and transform(text) or not transform and { text = text } or nil
			if item then
				item.text = item.text or text
				-- A live source is filtered by its finder, so it also tells the matches
				item.hits = source.live and hits or nil
			end
		end
		items[#items + 1] = item
	end
	if type(output) == "table" then
		for _, line in ipairs(output) do
			add(line)
		end
	else
		for line in (output or ""):gmatch("[^\n]+") do
			add(line)
		end
	end
	return items
end

-- The items of a source, and an error to show. Like `preview`, it runs commands,
-- so it has to be called from ya.async().
function M.find(source, ctx)
	if source.live and ctx.query == "" then
		return {}
	elseif type(source.finder) == "function" then
		return to_items(source, source.finder(ctx))
	end
	local script = string.format("{ %s\n} | head -n %d", source.finder, source.live and LIMIT_LIVE or LIMIT)
	local stdout, stderr = sh(script, ctx.cwd, ctx.query)
	-- What is typed in a live source is often invalid on the way
	if stdout == "" and stderr ~= "" and (not source.live or stderr:find("not found", 1, true)) then
		return {}, stderr
	end
	return to_items(source, stdout)
end

function M.preview(source, item, ctx)
	local script = source.preview
	if type(script) == "function" then
		return script(item, ctx) or ""
	elseif not script and not item.file then
		return ""
	end
	return (sh(script or presets.scripts.preview, ctx.cwd, item.file or item.text, item.line and tostring(item.line)))
end

return { finder = M } -- in a table for the same reason as the matcher
