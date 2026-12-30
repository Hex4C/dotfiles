-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Add better navigation for nordic keyboard layout
vim.keymap.set({ 'n', 'v' }, 'ö', '[', { remap = true, desc = 'Map ö to [' })
vim.keymap.set({ 'n', 'v' }, 'ä', ']', { remap = true, desc = 'Map ä to ]' })

-- Easier to type : when not on a good keyboard
-- vim.keymap.set('n', '.', ':')

-- This only rempas ctrl + c to esc and not the other way around
vim.keymap.set('i', '<C-c>', '<Esc>')
vim.keymap.set('n', '<C-c>', '<Esc>')

-- Move codeblocks when in visual mode
-- vim.keymap.set('v', '<S-J>', ":m '>+1<CR>gv=gv", { silent = true })
-- vim.keymap.set('v', '<S-K>', ":m '<-2<CR>gv=gv", { silent = true })

vim.keymap.set('v', 'x', '"_d', { silent = true })
vim.keymap.set('v', 'p', 'P')
vim.keymap.set('v', 'P', 'p')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
vim.keymap.set('n', '<leader>Q', vim.diagnostic.setqflist, { desc = 'Open diagnostic [PROJECT]' })

vim.keymap.set('n', 'T', vim.diagnostic.open_float, { desc = 'Show diagnostics under the cursor' })

-- Diagnostic toggle virtual lines feedback
vim.keymap.set('n', '<leader>tv', function()
  local config = vim.diagnostic.config()
  -- Check the current state and invert it
  ---@diagnostic disable-next-line: need-check-nil
  local new_state = not config.virtual_lines

  vim.diagnostic.config { virtual_lines = new_state, virtual_text = not new_state }

  -- Optional: Print a status message
  print('Virtual lines: ' .. (new_state and 'On' or 'Off'))
end, { desc = '[T]oggle [V]irtual Lines' })

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'qf',
  callback = function()
    vim.keymap.set('n', '<CR>', '<CR>', { buffer = true })
    vim.keymap.set('n', 'k', '<Up><CR><C-w>p', { buffer = true, remap = false, desc = 'Navigate up quickfix' })
    vim.keymap.set('n', 'j', '<Down><CR><C-w>p', { buffer = true, remap = false, desc = 'Navigate down quickfix' })
  end,
})

-- Behöver inte riktigt det här, overkill
-- -- Enable diagnostics automatically for all buffers
-- vim.api.nvim_create_autocmd('BufEnter', {
--   callback = function()
--     print(vim.diagnostic.is_enabled())
--     if not vim.diagnostic.is_enabled() then
--       vim.diagnostic.enable()
--     end
--   end,
-- })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc.
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.hl_op() end,
})

-- Yoinked from HermanKassler to change cd
-- vim.keymap.set('n', '<leader>cd', '<cmd>cd %:p:h<CR><cmd>pwd<cr>', { desc = '[C][D] to directory of open file' })
vim.api.nvim_create_user_command('Ccwd', function()
  vim.cmd 'cd %:p:h'
  vim.cmd 'pwd'
end, {})

-- Remove default vim.lsp kebinds which are already implemented with telescope keybinds.
vim.keymap.del('n', 'grn')
vim.keymap.del('n', 'grt')
vim.keymap.del('n', 'grr')
vim.keymap.del('n', 'gri')
vim.keymap.del('n', 'gra')

-- Merge conflict keymaps
vim.api.nvim_create_autocmd('VimEnter', {
  callback = function()
    if not vim.wo.diff then return end

    vim.opt.diffopt:remove 'linematch:40'

    vim.keymap.set('n', '<leader>mo', '<cmd>diffget LO<cr>', { desc = '[m]erge take [o]urs' })
    vim.keymap.set('n', '<leader>mt', '<cmd>diffget RE<cr>', { desc = '[m]erge take [t]heirs' })
    vim.keymap.set('n', '<leader>mb', '<cmd>diffget BA<cr>', { desc = '[m]erge take [b]ase' })
  end,
})

-- Multicursor keymaps from Herman
vim.keymap.set('n', '<Esc>', function()
  local ns = vim.api.nvim_create_namespace 'nvim.multicursor'
  local has_cursors = #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, { limit = 1 }) > 0

  if has_cursors then
    vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
  else
    vim.cmd 'nohlsearch'
  end
end, { desc = 'Clear multicursors (or search highlight)' })
