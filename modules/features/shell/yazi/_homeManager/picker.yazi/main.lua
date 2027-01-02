--- @since 26.9.1
--- @sync entry
-- Pick an item in a popup over yazi: type to filter, with a preview. See README.md.

local presets = require(".presets")
local matcher = require(".matcher").matcher

local LIMIT = 100000 -- items read from a finder
local LIMIT_LIVE = 200 -- the same for a live one, which runs on every key
local ROWS = 200 -- items drawn
local NARROW = 120 -- below this many columns the preview goes under the list

local M = { width = 0.9, height = 0.9, sources = {} }
for name, source in pairs(presets.sources) do
	M.sources[name] = source
end

-- ui.render() alone does not wake yazi up when called from ya.async()
local redraw = ya.sync(function() ui.render() end)

local function fail(s, ...)
	ya.notify { title = "Picker", content = string.format(s, ...), timeout = 5, level = "error" }
end

local function sh(script, cwd, ...)
	local output, err = Command("sh"):arg({ "-c", script, "sh", ... }):cwd(cwd):output()
	return output and output.stdout or "", output and output.stderr or tostring(err)
end

function M:setup(opts)
	opts = opts or {}
	self.width, self.height = opts.width or self.width, opts.height or self.height
	for name, source in pairs(opts.sources or {}) do
		local merged = {}
		for _, from in ipairs { self.sources[name] or { title = name }, source } do
			for key, value in pairs(from) do
				merged[key] = value
			end
		end
		self.sources[name] = merged
	end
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

-- Runs in ya.async()
local function find(source, ctx)
	if source.live and ctx.query == "" then
		return {}
	elseif type(source.finder) == "function" then
		return to_items(source, source.finder(ctx))
	end
	local script = string.format("{ %s\n} | head -n %d", source.finder, source.live and LIMIT_LIVE or LIMIT)
	local stdout, stderr = sh(script, ctx.cwd, ctx.query)
	-- What is typed in a live source is often invalid on the way
	if stdout == "" and stderr ~= "" and (not source.live or stderr:find("not found", 1, true)) then
		fail("%s", stderr)
	end
	return to_items(source, stdout)
end

local function preview(source, item, ctx)
	local script = source.preview
	if type(script) == "function" then
		return script(item, ctx) or ""
	elseif not script and not item.file then
		return ""
	end
	return (sh(script or presets.scripts.preview, ctx.cwd, item.file or item.text, item.line and tostring(item.line)))
end

function M:ctx() return { cwd = self.cwd, query = self.query } end

-- Keep the old preview on screen until the new one is ready, so that it does
-- not flicker, and do nothing while the same item stays selected
function M:preview()
	local item, source, id, ctx = self.items[self.cursor + 1], self.source, self.id, self:ctx()
	if item == self.wanted then
		return
	end
	self.wanted = item
	if not item then
		self.previewed, self.text = nil, nil
		return
	end
	ya.async(function()
		local text = preview(source, item, ctx)
		if id == self.id and item == self.wanted then
			self.previewed, self.text = item, text
			redraw()
		end
	end)
end

function M:show(items)
	self.items, self.cursor, self.loading = items, 0, false
	if self.submitted then
		return self:accept()
	end
	self:preview()
end

-- Filter the items that were read when the popup opened
function M:filter()
	local words, query = matcher.parse(self.query), self.query
	-- What is typed after a query can only match some of its items
	local narrower = self.filtered and query:sub(1, #self.filtered) == self.filtered
	self.matched = matcher.filter(narrower and self.matched or self.all, words)
	self.words, self.filtered = words, query
	self:show(self.matched)
end

-- Run the finder: once for a list, for every query if the source is live
function M:load()
	self.loading, self.run = true, (self.run or 0) + 1
	local run, source, ctx = self.run, self.source, self:ctx()
	ya.async(function()
		local items = find(source, ctx)
		if run ~= self.run then
			return
		elseif source.live then
			self:show(items)
		else
			self.all = items
			self:filter()
		end
		redraw()
	end)
end

function M:open(source)
	self.source, self.cwd, self.query, self.submitted = source, tostring(cx.active.current.cwd), "", false
	self.all, self.items, self.cursor = nil, {}, 0
	self.words, self.matched, self.filtered = {}, nil, nil
	self.wanted, self.previewed, self.text = nil, nil, nil

	self.style = self:styles()
	self.input = ui.Input { realtime = true, styles = { normal = self.style.input } }
	self.keys = {
		km.input.rules:insert(1, { on = "<Down>", run = "app:plugin picker -- 1", desc = "Next item" }),
		km.input.rules:insert(1, { on = "<Up>", run = "app:plugin picker -- -1", desc = "Previous item" }),
	}
	self.id = Modal:children_add(self, 10)
	self:load()
	ui.render()
end

function M:close()
	for _, key in ipairs(self.keys) do
		km.input.rules:remove { id = key.id }
	end
	Modal:children_remove(self.id)
	self.id = nil
	ui.render()
end

function M:accept()
	local item, ctx, confirm = self.items[self.cursor + 1], self:ctx(), self.source.confirm
	self.submitted = false
	if type(confirm) == "string" then
		confirm = presets.actions[confirm]
	end
	if item and confirm then
		ya.async(function() confirm(item, ctx) end)
	end
end

function M:on_input(event)
	if not self.id then
		return -- another input
	elseif event.type == "type" and event.value ~= self.query then
		self.query = event.value
		if self.source.live then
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

function M:install()
	if self.installed then
		return
	end
	self.installed = true
	ps.sub("input", function(event) self:on_input(event) end)

	-- yazi 26.9.1 takes the focus from an input when it redraws only the task
	-- progress and the notifications, and the keys would reach the file list
	local redraw_progress = Progress.redraw
	Progress.redraw = function(progress)
		local elements = redraw_progress(progress)
		if self.id then
			elements[#elements + 1] = self.input
		end
		return elements
	end
end

-- `plugin picker <source>`, or a number of items to move by in the open popup
function M:entry(job)
	local arg = job.args[1]
	local step = tonumber(arg)
	if step then
		if self.id then
			self.cursor = ya.clamp(0, self.cursor + step, math.max(0, math.min(#self.items, ROWS) - 1))
			self:preview()
			ui.render()
		end
		return
	elseif not self.sources[arg] then
		return fail("No source named `%s`", tostring(arg))
	end

	self:install()
	self:open(self.sources[arg])
end

-- The theme's colors, or those in the [picker] section of theme.toml
function M:styles()
	local custom = th.picker or {}
	local selected = th.spot.tbl_cell:raw().bg
	return {
		border = custom.border or th.input.border,
		title = custom.title or th.pick.active,
		prompt = custom.prompt or th.pick.active,
		input = custom.input or th.input.value,
		count = custom.count or ui.Style():dim(),
		dir = custom.dir or ui.Style():dim(),
		match = custom.match or th.pick.active,
		selected = custom.selected or (selected and ui.Style():bg(selected) or ui.Style():reverse()),
	}
end

function M:new(area)
	local w, h = math.floor(area.w * self.width), math.floor(area.h * self.height)
	self.area = ui.Rect { x = area.x + (area.w - w) // 2, y = area.y + (area.h - h) // 2, w = w, h = h }
	self.narrow = area.w < NARROW
	return self
end

function M:reflow() return { self } end

function M:box(area, title)
	local line = ui.Line({ ui.Span(" " .. title .. " "):style(self.style.title) }):align(ui.Align.CENTER)
	return ui.Border(ui.Edge.ALL):area(area):style(self.style.border):title(line)
end

-- The icon, and the text with the directory dimmed and the matches highlighted
function M:line(item)
	local text, spans = item.text, {}
	if item.file then
		local mode = tonumber(item.dir and "40755" or "100644", 8)
		local icon = th.icon:match(File { url = Url(item.file), cha = Cha { mode = mode } })
		if icon then
			spans[1] = ui.Span(icon.text .. " "):style(icon.style)
		end
	end

	local hits = item.hits or matcher.hits(item, self.words)
	local name = item.file and not item.line and #text - #text:match("[^/]*$") + 1 or 1
	local function style(i) return hits[i] and self.style.match or i < name and self.style.dir or nil end
	local start = 1
	for i = 2, #text + 1 do
		if i > #text or style(i) ~= style(start) then
			local span = ui.Span(text:sub(start, i - 1))
			spans[#spans + 1] = style(start) and span:style(style(start)) or span
			start = i
		end
	end
	return ui.Line(spans)
end

function M:redraw()
	local a, style = self.area, self.style
	local w = self.narrow and a.w or a.w // 2
	local h = self.narrow and a.h // 2 or a.h
	local prompt = ui.Rect { x = a.x, y = a.y, w = w, h = 3 }
	local list = ui.Rect { x = a.x, y = a.y + 3, w = w, h = h - 3 }
	local side = self.narrow and ui.Rect { x = a.x, y = a.y + h, w = w, h = a.h - h }
		or ui.Rect { x = a.x + w, y = a.y, w = a.w - w, h = h }

	local rows = {}
	for i = 1, math.min(#self.items, ROWS) do
		local pointer = ui.Span(i == self.cursor + 1 and ">" or " "):style(style.prompt)
		rows[i] = ui.Row { ui.Line { pointer }, self:line(self.items[i]) }
	end

	local shown = self.previewed
	local title = shown and (shown.file or shown.text) .. (shown.line and ":" .. shown.line or "") or "Preview"
	local count = string.format("%d / %d ", #rows > 0 and self.cursor + 1 or 0, #self.items)

	return {
		ui.Clear(a),
		self:box(prompt, self.source.title),
		ui.Line({ ui.Span("> "):style(style.prompt) }):area(ui.Rect { x = a.x + 1, y = a.y + 1, w = 2, h = 1 }),
		self.input:area(ui.Rect { x = a.x + 3, y = a.y + 1, w = w - 5 - #count, h = 1 }):focus(true),
		ui.Line({ ui.Span(count):style(style.count) })
			:area(ui.Rect { x = a.x + w - 1 - #count, y = a.y + 1, w = #count, h = 1 }),
		self:box(list, "Results"),
		ui.Table(rows)
			:area(list:pad(ui.Pad(1, 1, 1, 1)))
			:row(self.cursor)
			:row_style(style.selected)
			:spacing(1)
			:widths { ui.Constraint.Length(1), ui.Constraint.Fill(1) },
		self:box(side, title),
		ui.Text.parse(self.text or ""):area(side:pad(ui.Pad(1, 1, 1, 1))),
	}
end

return M
