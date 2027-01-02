-- The popup's state, from opening it to what Enter does.

local actions = require(".source-actions").actions
local config = require(".config").config
local finder = require(".finder").finder
local input = require(".ui-input").input
local matcher = require(".matcher").matcher
local preview = require(".preview").preview
local theme = require(".ui-theme").theme
local view = require(".ui-view").view

local M = { _id = "picker" } -- yazi needs an id to draw it

-- ui.render() alone does not wake yazi up when called from ya.async()
local redraw = ya.sync(function() ui.render() end)

function M:ctx() return { cwd = self.cwd, query = self.query } end

-- Keep the old preview on screen until the new one is ready, so that it does
-- not flicker, and do nothing while the same item stays selected
function M:update_preview()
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
		local text = preview.read(source, item, ctx)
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
	self:update_preview()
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
			ya.notify { title = "Picker", content = err, timeout = 5, level = "error" }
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
	input.listen(function() return self.input end, function(event) self:on_input(event) end)

	self.source, self.cwd, self.query, self.submitted = source, tostring(cx.active.current.cwd), "", false
	self.all, self.items, self.cursor = nil, {}, 0
	self.words, self.matched, self.filtered = {}, nil, nil
	self.wanted, self.previewed, self.text = nil, nil, nil

	self.style = theme.styles()
	self.input = input.open(self.style.input)
	self.id = Modal:children_add(self, 10)
	self:load()
	ui.render()
end

function M:close()
	input.close(self.input)
	Modal:children_remove(self.id)
	self.id, self.input = nil, nil
	ui.render()
end

function M:accept()
	local item, ctx, confirm = self.items[self.cursor + 1], self:ctx(), self.source.confirm
	self.submitted = false
	if type(confirm) == "string" then
		confirm = actions[confirm]
	end
	if item and confirm then
		ya.async(function() confirm(item, ctx) end)
	end
end

function M:on_input(event)
	if event.type == "type" and event.value ~= self.query then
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

function M:move(step)
	if self.id then
		self.cursor = ya.clamp(0, self.cursor + step, math.max(0, math.min(#self.items, view.ROWS) - 1))
		self:update_preview()
		ui.render()
	end
end

-- What yazi calls to draw a child of Modal
function M:new(area)
	self.area, self.narrow = view.layout(area, config.width, config.height)
	return self
end

function M:reflow() return { self } end

function M:redraw() return view.draw(self) end

return { picker = M }
