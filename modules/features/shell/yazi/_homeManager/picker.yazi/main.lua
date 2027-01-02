--- @since 26.9.1
--- @sync entry
-- Pick an item in a popup over yazi: type to filter, with a preview. See README.md.

local presets = require(".presets")
local finder = require(".finder").finder
local matcher = require(".matcher").matcher
local view = require(".view").view

local M = { width = 0.9, height = 0.9, sources = {} }
for name, source in pairs(presets.sources) do
	M.sources[name] = source
end

-- ui.render() alone does not wake yazi up when called from ya.async()
local redraw = ya.sync(function() ui.render() end)

local function fail(s, ...)
	ya.notify { title = "Picker", content = string.format(s, ...), timeout = 5, level = "error" }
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
		local text = finder.preview(source, item, ctx)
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
		local items, err = finder.find(source, ctx)
		if err then
			fail("%s", err)
		end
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

	self.style = view.styles()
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
			self.cursor = ya.clamp(0, self.cursor + step, math.max(0, math.min(#self.items, view.ROWS) - 1))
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

function M:new(area)
	self.area, self.narrow = view.layout(area, self.width, self.height)
	return self
end

function M:reflow() return { self } end

function M:redraw() return view.draw(self) end

return M
