local P = 'ctrl+space' -- tmux-style prefix (leader)

rex.bind('cmd+a', 'pane.send_key', { key = 'alt+a' })
rex.bind('cmd+s', 'pane.send_key', { key = 'alt+s' })
rex.bind('cmd+d', 'pane.send_key', { key = 'alt+d' })

-- Resize commands
rex.bind('cmd+r', 'client.mode.enter', { name = 'resize' })
rex.bind('resize/left', 'pane.resize', { direction = 'left' })
rex.bind('resize/right', 'pane.resize', { direction = 'right' })
rex.bind('resize/up', 'pane.resize', { direction = 'up' })
rex.bind('resize/down', 'pane.resize', { direction = 'down' })

rex.bind(P .. '>shift+5', 'pane.split', { direction = 'right' }) -- %
rex.bind(P .. ">shift+'", 'pane.split', { direction = 'down' }) -- "
rex.bind(P .. '>v', 'pane.split', { direction = 'down' })

rex.bind(P .. '>f', 'pane.float')

rex.bind('cmd+l', 'pane.split', { direction = 'right' })

rex.action {
  name = 'focus_pane',
  title = 'Focus Pane in Direction',
  category = 'Panes',
  args = { direction = 'string' },
  run = function(ctx, args)
    local _, err = rex.session.focus_direction {
      block_id = ctx.block_id,
      direction = args.direction,
    }
    if err ~= nil then error(err, 0) end
  end,
}

rex.action {
  name = 'focus_next_pane',
  title = 'Focus Next Pane',
  category = 'Panes',
  run = function(ctx, args)
    local _, err = rex.session.focus_next_pane {}
    if err ~= nil then error(err, 0) end
  end,
}

rex.action {
  name = 'browse_here',
  title = 'File Browser: Open Here',
  run = function(ctx)
    local info = rex.session.describe_block { block_id = ctx.block_id }
    local res = rex.block.call('com.superlogical.terminal', 'pwd', { block_id = ctx.block_id })

    local dir = res and res.pwd
    if res and res.owner and res.owner.name == 'ssh' then
      dir = nil -- plain SSH: the path is on another machine
    elseif dir and dir:match '^file://' then
      dir = dir:gsub('^file://[^/]*', ''):gsub('%%(%x%x)', function(h) return string.char(tonumber(h, 16)) end)
    end

    local ok, err = rex.session.new_split {
      anchor_id = ctx.block_id,
      direction = 'horizontal',
      side = 'after',
      focus = true,
      layout = {
        block = {
          flavor = 'com.superlogical.fs.browser',
          options = dir and { working_dir = dir } or nil,
          host = info and info.block.host, -- nil means this server
        },
      },
    }
    if not ok then rex.log('browse_here: ' .. tostring(err)) end
  end,
}

rex.bind('cmd+shift+e', 'browse_here')
rex.bind(P .. '>e', 'browse_here')

rex.bind(P .. '>h', 'focus_pane', { direction = 'left' })
rex.bind(P .. '>j', 'focus_pane', { direction = 'down' })
rex.bind(P .. '>k', 'focus_pane', { direction = 'up' })
rex.bind(P .. '>l', 'focus_pane', { direction = 'right' })
rex.bind(P .. '>o', 'focus_next_pane')

rex.bind(P .. '>z', 'pane.zoom')
rex.bind(P .. '>x', 'pane.close')
-- Ghostty's equalize_splits (prefix + =) has no documented Rex equivalent yet.

rex.bind(P .. '>c', 'client.tab.new')
rex.bind(P .. '>n', 'client.tab.next')
rex.bind(P .. '>p', 'client.tab.previous')
rex.bind(P .. '>shift+.', 'client.palette.toggle')

for i = 1, 9 do
  rex.bind(P .. '>' .. i, 'client.tab.goto', { index = i })
end

rex.bind(P .. '>' .. P, 'pane.send_key', { key = 'ctrl+space' })
