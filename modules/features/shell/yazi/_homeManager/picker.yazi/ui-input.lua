-- The text input of the popup and its keys. What depends most on yazi's
-- internals is here.

local M = {}

-- The input, and the arrow keys while it is open
function M.open(style)
	return {
		element = ui.Input { realtime = true, styles = { normal = style } },
		keys = {
			km.input.rules:insert(1, { on = "<Down>", run = "app:plugin picker -- 1", desc = "Next item" }),
			km.input.rules:insert(1, { on = "<Up>", run = "app:plugin picker -- -1", desc = "Previous item" }),
		},
	}
end

function M.close(input)
	for _, key in ipairs(input.keys) do
		km.input.rules:remove { id = key.id }
	end
end

-- Call `on_event` with the events of the input that `current` returns, if any.
-- It has an effect only once.
function M.listen(current, on_event)
	if M.listening then
		return
	end
	M.listening = true

	ps.sub("input", function(event)
		if current() then
			on_event(event)
		end
	end)

	-- yazi 26.9.1 takes the focus from an input when it redraws only the task
	-- progress and the notifications, and the keys would reach the file list
	local redraw = Progress.redraw
	Progress.redraw = function(progress)
		local elements, input = redraw(progress), current()
		if input then
			elements[#elements + 1] = input.element
		end
		return elements
	end
end

return { input = M }
