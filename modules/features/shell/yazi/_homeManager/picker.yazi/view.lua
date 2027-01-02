-- Draws the popup from the picker's state.

local matcher = require(".matcher").matcher

local NARROW = 120 -- below this many columns the preview goes under the list

local M = { ROWS = 200 } -- items drawn

-- The theme's colors, or those in the [picker] section of theme.toml
function M.styles()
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

-- Where the popup goes in the terminal, and whether it is too narrow for two columns
function M.layout(area, width, height)
	local w, h = math.floor(area.w * width), math.floor(area.h * height)
	local popup = ui.Rect { x = area.x + (area.w - w) // 2, y = area.y + (area.h - h) // 2, w = w, h = h }
	return popup, area.w < NARROW
end

local function box(area, title, style)
	local line = ui.Line({ ui.Span(" " .. title .. " "):style(style.title) }):align(ui.Align.CENTER)
	return ui.Border(ui.Edge.ALL):area(area):style(style.border):title(line)
end

-- The icon, and the text with the directory dimmed and the matches highlighted
local function draw_item(item, words, style)
	local text, spans = item.text, {}
	if item.file then
		local mode = tonumber(item.dir and "40755" or "100644", 8)
		local icon = th.icon:match(File { url = Url(item.file), cha = Cha { mode = mode } })
		if icon then
			spans[1] = ui.Span(icon.text .. " "):style(icon.style)
		end
	end

	local hits = item.hits or matcher.hits(item, words)
	local name = item.file and not item.line and #text - #text:match("[^/]*$") + 1 or 1
	local function style_at(i) return hits[i] and style.match or i < name and style.dir or nil end
	local start = 1
	for i = 2, #text + 1 do
		if i > #text or style_at(i) ~= style_at(start) then
			local span = ui.Span(text:sub(start, i - 1))
			spans[#spans + 1] = style_at(start) and span:style(style_at(start)) or span
			start = i
		end
	end
	return ui.Line(spans)
end

-- The elements that show the picker's state
function M.draw(picker)
	local a, style = picker.area, picker.style
	local w = picker.narrow and a.w or a.w // 2
	local h = picker.narrow and a.h // 2 or a.h
	local prompt = ui.Rect { x = a.x, y = a.y, w = w, h = 3 }
	local list = ui.Rect { x = a.x, y = a.y + 3, w = w, h = h - 3 }
	local side = picker.narrow and ui.Rect { x = a.x, y = a.y + h, w = w, h = a.h - h }
		or ui.Rect { x = a.x + w, y = a.y, w = a.w - w, h = h }

	local rows = {}
	for i = 1, math.min(#picker.items, M.ROWS) do
		local pointer = ui.Span(i == picker.cursor + 1 and ">" or " "):style(style.prompt)
		rows[i] = ui.Row { ui.Line { pointer }, draw_item(picker.items[i], picker.words, style) }
	end

	local shown = picker.previewed
	local title = shown and (shown.file or shown.text) .. (shown.line and ":" .. shown.line or "") or "Preview"
	local count = string.format("%d / %d ", #rows > 0 and picker.cursor + 1 or 0, #picker.items)

	return {
		ui.Clear(a),
		box(prompt, picker.source.title, style),
		ui.Line({ ui.Span("> "):style(style.prompt) }):area(ui.Rect { x = a.x + 1, y = a.y + 1, w = 2, h = 1 }),
		picker.input:area(ui.Rect { x = a.x + 3, y = a.y + 1, w = w - 5 - #count, h = 1 }):focus(true),
		ui.Line({ ui.Span(count):style(style.count) })
			:area(ui.Rect { x = a.x + w - 1 - #count, y = a.y + 1, w = #count, h = 1 }),
		box(list, "Results", style),
		ui.Table(rows)
			:area(list:pad(ui.Pad(1, 1, 1, 1)))
			:row(picker.cursor)
			:row_style(style.selected)
			:spacing(1)
			:widths { ui.Constraint.Length(1), ui.Constraint.Fill(1) },
		box(side, title, style),
		ui.Text.parse(picker.text or ""):area(side:pad(ui.Pad(1, 1, 1, 1))),
	}
end

return { view = M } -- in a table for the same reason as the matcher
