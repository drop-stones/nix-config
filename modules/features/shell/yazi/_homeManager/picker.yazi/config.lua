-- The options: their defaults, and what `setup` changes.

local M = { width = 0.9, height = 0.9, sources = {} }

local function merge(...)
	local merged = {}
	for _, from in ipairs { ... } do
		for key, value in pairs(from) do
			merged[key] = value
		end
	end
	return merged
end

-- A source with a known name keeps the fields that are not given
function M.set(opts)
	M.width, M.height = opts.width or M.width, opts.height or M.height
	for name, source in pairs(opts.sources or {}) do
		M.sources[name] = merge(M.sources[name] or { title = name }, source)
	end
end

M.set { sources = require(".source-builtin").sources }

return { config = M }
