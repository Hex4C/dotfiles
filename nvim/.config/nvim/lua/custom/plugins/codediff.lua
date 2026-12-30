return {
  'esmuellert/codediff.nvim',
  cmd = 'CodeDiff',
  keys = {
    { '<leader>cd', '<cmd>CodeDiff<cr>', desc = '[C]ode[D]iff: changes' },
    -- { '<leader>zh', '<cmd>CodeDiff history<cr>', desc = 'CodeDiff: history' },
  },
  commit = '5e9cbc13c5b542813a43217cb2d8d4cd30854899', -- v4.2.2
  init = function()
    -- Don't download the optional file watcher
    vim.env.CODEDIFF_WATCHER_NO_AUTO_INSTALL = '1'
  end,
  opts = {
    diff = {
      layout = 'inline',
    },
    explorer = {
      position = 'left',
      width = 30,
      view_mode = 'list',
      initial_focus = 'explorer',
      auto_refresh = false,
    },
    keymaps = {
      view = {
        quit = { 'q', '<Esc>' },
        toggle_explorer = '<leader>b',
        focus_explorer = '<leader>e',
        next_file = { ']f', '<Tab>' },
        prev_file = { '[f', '<S-Tab>' },
        next_hunk = ']c',
        prev_hunk = '[c',
        toggle_stage = '-',
        show_help = 'g?',
        close_on_open_in_prev_tab = true, -- close CodeDiff tab after gf
      },
    },
  },
}
