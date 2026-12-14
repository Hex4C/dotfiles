-- Rex keybindings for Windows
local P = "ctrl+space" -- tmux-style prefix (leader)

for _, key in ipairs({
	"ctrl+d",
	"ctrl+shift+d",
    "ctrl+n",
    "ctrl+p"
}) do
	rex.unbind(key)
end

-- Resize mode (was Cmd+R)
rex.bind("ctrl+shift+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/right", "pane.resize", { direction = "right" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/down", "pane.resize", { direction = "down" })

-- Splits
rex.bind(P .. ">shift+5", "pane.split", { direction = "right" }) -- %
rex.bind(P .. ">shift+'", "pane.split", { direction = "down" }) -- "
rex.bind(P .. ">v", "pane.split", { direction = "down" })
rex.bind("ctrl+shift+l", "pane.split", { direction = "right" }) -- was Cmd+L

rex.action({
	name = "focus_pane",
	title = "Focus Pane in Direction",
	category = "Panes",
	args = { direction = "string" },
	run = function(ctx, args)
		local _, err = rex.session.focus_direction({
			block_id = ctx.block_id,
			direction = args.direction,
		})
		if err ~= nil then
			error(err, 0)
		end
	end,
})

rex.action({
	name = "focus_next_pane",
	title = "Focus Next Pane",
	category = "Panes",
	run = function(ctx, args)
		local _, err = rex.session.focus_next_pane({})
		if err ~= nil then
			error(err, 0)
		end
	end,
})

-- Pane focus (behind the prefix, so h/j/k/l stay free for nvim)
rex.bind(P .. ">h", "focus_pane", { direction = "left" })
rex.bind(P .. ">j", "focus_pane", { direction = "down" })
rex.bind(P .. ">k", "focus_pane", { direction = "up" })
rex.bind(P .. ">l", "focus_pane", { direction = "right" })
rex.bind(P .. ">o", "focus_next_pane")

rex.bind(P .. ">z", "pane.zoom")
rex.bind(P .. ">x", "pane.close")

rex.bind(P .. ">f", "pane.float")
rex.bind(P .. ">p", "pane.go_to")

-- Ghostty's equalize_splits (prefix + =) has no documented Rex equivalent yet.

-- Tabs
rex.bind(P .. ">c", "client.tab.new")
-- rex.bind(P .. ">n", "client.tab.next")
-- rex.bind(P .. ">p", "client.tab.previous")
rex.bind(P .. ">shift+.", "client.palette.toggle")

for i = 1, 9 do
	rex.bind(P .. ">" .. i, "client.tab.goto", { index = i })
end

-- Press the prefix twice to send a real Ctrl+Space (for example, to trigger
-- nvim-cmp completion)
rex.bind(P .. ">" .. P, "pane.send_key", { key = "ctrl+space" })