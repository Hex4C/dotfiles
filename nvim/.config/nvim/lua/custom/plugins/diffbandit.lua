return {
  lazy = true,
  'CoreyKaylor/diffbandit.nvim',
  -- Optional: fetch the ~250 KB prebuilt Rust core (pure Lua works without this)
  -- build = ':DiffBandit native install',
  cmd = { 'DiffBandit', 'DiffBanditLaunch' },
  init = function()
    vim.g.diffbandit_native = false -- never load the native library
  end,
  keys = {
    {
      '<leader>hh',
      function()
        local ok, err = require('diffbandit').git_panel()
        if not ok and err then vim.notify(err, vim.log.levels.WARN) end
      end,
      desc = 'Diffbandit changes [hh]',
    },
  },
  config = function(_, opts)
    vim.api.nvim_create_user_command('DiffBanditOpenAndClose', function(cmd_opts)
      require('diffbandit').close()
      vim.cmd('edit ' .. cmd_opts.args)
    end, { nargs = 1, complete = 'file' })
    require('diffbandit').setup(opts)
  end,
  opts = {
    -- Already defaults in diffbandit.nvim:
    --   navigation.close_key = 'q'         (single key only; no secondary '<Esc>')
    --   navigation.hunk_keys = { next = ']c', prev = '[c' }
    --   navigation.help_key = 'g?'
    --   navigation.open_file_key = 'gf'
    --   git.file_keys = { next = ']f', prev = '[f' } (single key only; no '<Tab>'/'<S-Tab>')
    --   git.panel.view = 'list'
    --   git.panel.focus_on_open = 'panel'
    diff = {
      ignore_whitespace = true,
    },
    navigation = {
      open_file_cmd = 'DiffBanditOpenAndClose',
    },
    actions = {
      keys = {
        toggle_stage = '-',
      },
    },
    git = {
      panel = {
        width = 25,
        keys = {
          toggle_stage = '-',
          toggle_panel = '<leader>b',
          focus_panel = '<leader>e',
        },
      },
    },
  },
}
