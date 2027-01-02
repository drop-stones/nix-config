-- Filters items by what is typed and orders them by how well they match:
-- a name that is a word, starts with one, contains one, a path that contains
-- them, and last items that only match fuzzily.

local M = {}

local EXACT, PREFIX, NAME, PATH, FUZZY = 1, 2, 3, 4, 5

-- Words without capitals ignore case
function M.parse(query)
	local words = {}
	for word in query:gmatch("%S+") do
		words[#words + 1] = { text = word, lower = word == word:lower() }
	end
	return words
end

-- Prepared once per item, as every key reads them again
local function prepare(item)
	if not item.lower then
		item.lower = item.text:lower()
		item.name = #item.text - #item.text:match("[^/]*$") + 1
	end
end

-- Positions of the word's characters in order, as close together as possible
local function fuzzy(text, word)
	local first, rest = word:match("^(" .. utf8.charpattern .. ")(.*)$")
	if not first then
		return nil
	end

	local best, best_length
	local start = text:find(first, 1, true)
	while start do
		local positions, at = { { start, start + #first - 1 } }, start + #first
		for char in rest:gmatch(utf8.charpattern) do
			local from, to = text:find(char, at, true)
			if not from then
				return best, best_length -- nor will it from a later start
			end
			positions[#positions + 1], at = { from, to }, to + 1
		end
		if not best or at - start < best_length then
			best, best_length = positions, at - start
		end
		start = text:find(first, start + 1, true)
	end
	return best, best_length
end

-- The class of a match and, within the fuzzy ones, its length
local function rank(item, words)
	prepare(item)
	local class, length, is_fuzzy = PATH, 0, false
	for _, word in ipairs(words) do
		local text = word.lower and item.lower or item.text
		local from, to = text:find(word.text, item.name, true)
		if from == item.name then
			local is_name = to == #text or text:match("^(.+)%.[^.]*$", from) == word.text
			class = math.min(class, is_name and EXACT or PREFIX)
		elseif from then
			class = math.min(class, NAME)
		elseif not text:find(word.text, 1, true) then
			local _, n = fuzzy(text, word.text)
			if not n then
				return nil
			end
			is_fuzzy, length = true, length + n
		end
	end
	return is_fuzzy and FUZZY or class, length
end

-- The matching items, the best first and otherwise in their own order
function M.filter(items, words)
	if #words == 0 then
		return items
	end

	local classes = { {}, {}, {}, {}, {} }
	for i, item in ipairs(items) do
		local class, length = rank(item, words)
		if class then
			table.insert(classes[class], class == FUZZY and { item, length, i } or item)
		end
	end
	table.sort(classes[FUZZY], function(a, b)
		if a[2] ~= b[2] then
			return a[2] < b[2]
		end
		return a[3] < b[3]
	end)

	local found = {}
	for class, matches in ipairs(classes) do
		for _, match in ipairs(matches) do
			found[#found + 1] = class == FUZZY and match[1] or match
		end
	end
	return found
end

-- The set of bytes to highlight
function M.hits(item, words)
	prepare(item)
	local hits = {}
	local function add(from, to)
		for i = from, to do
			hits[i] = true
		end
	end
	for _, word in ipairs(words) do
		local text = word.lower and item.lower or item.text
		local from, to = text:find(word.text, 1, true)
		if not from then
			for _, position in ipairs(fuzzy(text, word.text) or {}) do
				add(position[1], position[2])
			end
		end
		while from do
			add(from, to)
			from, to = text:find(word.text, to + 1, true)
		end
	end
	return hits
end

-- In a table, since yazi wraps the functions of a required module itself to be
-- async, and the picker calls these from sync code
return { matcher = M }
