-- The named ways to read a line of a finder: each returns an item, or nil to skip it.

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

return { transforms = transforms }
