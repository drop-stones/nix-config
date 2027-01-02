--- @since 26.9.1
--- @sync entry
-- Pick a file, a directory or a matching line in a popup that looks like tv.

local SOURCES = require(".sources")
local LIMIT = 200

-- tv's fzf-tokyonight theme (television/_homeManager/theme.nix)
local BORDER, TEXT, DIM, TITLE, INPUT, SELECTED = "#27a1b9", "#c0caf5", "#545c7e", "#ff9e64", "#2ac3de", "#283457"

local M = {}

-- ui.render() alone does not wake yazi up when called from ya.async()
local redraw = ya.sync(function() ui.render() end)

local function match(item, words)
	local lower = item:lower()
	for _, word in ipairs(words) do
		if not lower:find(word, 1, true) then
			return false
		end
	end
	return true
end

-- The item with every occurrence of the words highlighted
local function highlight(item, words)
	local lower, hit = item:lower(), {}
	for _, word in ipairs(words) do
		local from, to = lower:find(word, 1, true)
		while from do
			for i = from, to do
				hit[i] = true
			end
			from, to = lower:find(word, to + 1, true)
		end
	end

	local spans, start = {}, 1
	for i = 2, #item + 1 do
		if i > #item or hit[i] ~= hit[start] then
			local span = ui.Span(item:sub(start, i - 1))
			spans[#spans + 1] = hit[start] and span:fg(INPUT):bold() or span:fg(TEXT)
			start = i
		end
	end
	return ui.Line(spans)
end

-- Keep the old preview on screen until the new one is ready, so that it does
-- not flicker, and do nothing while the same item stays selected
function M:preview()
	local item, source, id = self.items[self.cursor + 1], self.source, self.id
	if item == self.wanted then
		return
	end
	self.wanted = item
	if not item then
		self.previewed, self.text = nil, nil
		return
	end
	ya.async(function()
		local text = source.preview(item, self.cwd)
		if id == self.id and item == self.wanted then
			self.previewed, self.text = item, text
			redraw()
		end
	end)
end

function M:show(items, lines, total)
	self.items, self.lines, self.total, self.cursor, self.loading = items, lines, total, 0, false
	if self.submitted then
		return self:accept()
	end
	self:preview()
end

-- How well the last part of a path fits: 1 is a word itself (with or without
-- the extension), 2 starts with one, 3 contains one, 4 only matches further up
local function rank(item, words)
	local name, best = item:lower():match("[^/]*$"), 4
	for _, word in ipairs(words) do
		local from, to = name:find(word, 1, true)
		if from == 1 and (to == #name or name:match("^(.+)%.[^.]*$") == word) then
			return 1
		elseif from then
			best = math.min(best, from == 1 and 2 or 3)
		end
	end
	return best
end

-- Filter the list that was read when the popup opened, the best names first and
-- otherwise in the order of the list
function M:filter()
	local words, ranks, total = {}, { {}, {}, {}, {} }, 0
	for word in self.query:lower():gmatch("%S+") do
		words[#words + 1] = word
	end
	for _, item in ipairs(self.all) do
		if match(item, words) then
			total = total + 1
			local found = ranks[rank(item, words)]
			found[#found + 1] = item
		end
	end

	local items, lines = {}, {}
	for _, found in ipairs(ranks) do
		for _, item in ipairs(found) do
			if #items < LIMIT then
				items[#items + 1] = item
				lines[#lines + 1] = function() return highlight(item, words) end
			end
		end
	end
	self:show(items, lines, total)
end

-- Run the source's command: once for a list, for every query for a search
function M:load()
	self.loading, self.run = true, (self.run or 0) + 1
	local run, source, query = self.run, self.source, self.query
	ya.async(function()
		local output = source.search and query == "" and "" or source.list(self.cwd, query)
		if run ~= self.run then
			return
		end
		local items, lines = {}, {}
		for line in output:gmatch("[^\n]+") do
			items[#items + 1] = source.search and line:gsub("\27%[[%d;]*m", "") or line
			if source.search then
				-- keep the text color after rg's resets
				local text = line:gsub("\27%[0m", "\27[0;38;2;192;202;245m")
				lines[#lines + 1] = function() return ui.Line.parse(text) end
			end
		end
		if source.search then
			self:show(items, lines, #items)
		else
			self.all = items
			self:filter()
		end
		redraw()
	end)
end

function M:close()
	Modal:children_remove(self.id)
	self.id = nil
	ui.render()
end

function M:accept()
	local item = self.items[self.cursor + 1]
	self.submitted = false
	if item then
		self.source.accept(item, self.cwd)
	end
end

function M:on_input(event)
	if not self.id then
		return -- another input
	elseif event.type == "type" and event.value ~= self.query then
		self.query = event.value
		if self.source.search then
			self:load()
		elseif self.all then
			self:filter()
			ui.render()
		end
	elseif event.type == "submit" then
		self:close()
		self.submitted = true
		if not self.loading then
			self:accept()
		end
	elseif event.type == "cancel" then
		self:close()
		self.run = self.run + 1
	end
end

function M:entry(job)
	local arg = job.args[1]
	local step = tonumber(arg)
	if step then
		if self.id then
			self.cursor = ya.clamp(0, self.cursor + step, math.max(0, #self.items - 1))
			self:preview()
			ui.render()
		else
			ya.emit("input:recall", { step })
		end
		return
	end

	if not self.subscribed then
		self.subscribed = true
		ps.sub("input", function(event) self:on_input(event) end)
	end
	self.source, self.cwd, self.query, self.submitted = SOURCES[arg], tostring(cx.active.current.cwd), "", false
	self.all, self.items, self.lines, self.total, self.cursor = nil, {}, {}, 0, 0
	self.wanted, self.previewed, self.text = nil, nil, nil
	self.input = ui.Input { realtime = true, styles = { normal = ui.Style():fg(INPUT) } }
	self.id = Modal:children_add(self, 10)
	self:load()
	ui.render()
end

function M:new(area)
	local w, h = area.w * 9 // 10, area.h * 9 // 10
	self.area = ui.Rect { x = area.x + (area.w - w) // 2, y = area.y + (area.h - h) // 2, w = w, h = h }
	return self
end

function M:reflow() return { self } end

local function box(area, title)
	local line = ui.Line({ ui.Span(" " .. title .. " "):fg(TITLE) }):align(ui.Align.CENTER)
	return ui.Border(ui.Edge.ALL):area(area):style(ui.Style():fg(BORDER)):title(line)
end

function M:redraw()
	local a, w = self.area, self.area.w // 2
	local prompt = ui.Rect { x = a.x, y = a.y, w = w, h = 3 }
	local list = ui.Rect { x = a.x, y = a.y + 3, w = w, h = a.h - 3 }
	local preview = ui.Rect { x = a.x + w, y = a.y, w = a.w - w, h = a.h }

	local rows = {}
	for i, line in ipairs(self.lines) do
		rows[i] = ui.Row { ui.Line { ui.Span(i == self.cursor + 1 and ">" or " "):fg(INPUT) }, line() }
	end
	local item = self.items[self.cursor + 1]
	local count = string.format("%d / %d ", item and self.cursor + 1 or 0, self.total)

	return {
		ui.Clear(a),
		box(prompt, self.source.title),
		ui.Line({ ui.Span("> "):fg(INPUT) }):area(ui.Rect { x = a.x + 1, y = a.y + 1, w = 2, h = 1 }),
		self.input:area(ui.Rect { x = a.x + 3, y = a.y + 1, w = w - 5 - #count, h = 1 }):focus(true),
		ui.Line({ ui.Span(count):fg(DIM) }):area(ui.Rect { x = a.x + w - 1 - #count, y = a.y + 1, w = #count, h = 1 }),
		box(list, "Results"),
		ui.Table(rows)
			:area(list:pad(ui.Pad(1, 1, 1, 1)))
			:row(self.cursor)
			:row_style(ui.Style():bg(SELECTED))
			:spacing(1)
			:widths { ui.Constraint.Length(1), ui.Constraint.Fill(1) },
		box(preview, self.previewed and self.source.name(self.previewed) or "Preview"),
		ui.Text.parse(self.text or ""):area(preview:pad(ui.Pad(1, 1, 1, 1))),
	}
end

return M
