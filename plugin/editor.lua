local group = vim.api.nvim_create_augroup('my.editor', {})
local map = vim.keymap.set

-- A lone leader press shouldn't move the cursor
map({ 'n', 'x' }, '<Space>', '<Nop>')

-- Reopen files at the last cursor position
vim.api.nvim_create_autocmd('BufWinEnter', {
  group = group,
  callback = function(ev)
    if vim.b[ev.buf].my_restored or vim.bo[ev.buf].buftype ~= '' then
      return
    end
    vim.b[ev.buf].my_restored = true
    local line = vim.api.nvim_buf_get_mark(ev.buf, '"')[1]
    local at_top = vim.api.nvim_win_get_cursor(0)[1] == 1 -- keep nvim +123 file
    if at_top and line > 1 and line <= vim.api.nvim_buf_line_count(ev.buf) and vim.bo.filetype ~= 'gitcommit' then
      vim.cmd('normal! g`"zv')
    end
  end,
})

-- Flash whatever was just yanked or put
vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  group = group,
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Files: "-" browses with the built-in dir listing (read-only), <leader>e opens
-- mini.files, where you edit the listing like text and "=" applies the changes.
require('mini.icons').setup()
require('mini.files').setup({ options = { use_as_default_explorer = false } })

map('n', '-', '<Plug>(nvim-dir-up)', { desc = 'browse parent directory' })
map('n', '<leader>e', function()
  local name = vim.api.nvim_buf_get_name(0)
  MiniFiles.open(vim.uv.fs_stat(name) and name or nil)
end, { desc = 'edit files' })

-- netrw habits
for _, name in ipairs({ 'E', 'Ex' }) do
  vim.api.nvim_create_user_command(name, function(cmd)
    local dir = cmd.args ~= '' and cmd.args or vim.fn.expand('%:p:h')
    vim.cmd.edit(vim.fn.fnameescape(dir))
  end, { nargs = '?', complete = 'dir', desc = 'Browse directory' })
end

-- Don't leave copies of secrets in the undo directory
vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
  group = group,
  pattern = { '.env', '.env.*', '*.env' },
  callback = function()
    vim.bo.undofile = false
  end,
})

-- Compare the buffer with what is on disk
vim.api.nvim_create_user_command('DiffDisk', function()
  local file, ft = vim.api.nvim_buf_get_name(0), vim.bo.filetype
  if not vim.uv.fs_stat(file) then
    vim.notify('DiffDisk: buffer has no file on disk', vim.log.levels.WARN)
    return
  end
  vim.cmd('tab split | diffthis | vnew')
  vim.api.nvim_buf_set_lines(0, 0, -1, true, vim.fn.readfile(file))
  vim.bo.buftype = 'nofile'
  vim.bo.bufhidden = 'wipe'
  vim.bo.filetype = ft
  vim.bo.modifiable = false
  vim.cmd('diffthis | wincmd p')
end, { desc = 'Diff buffer against the file on disk' })
map('n', '<leader>df', '<cmd>DiffDisk<cr>', { desc = 'diff vs disk' })

vim.cmd.packadd('nvim.undotree') -- bundled with Nvim
map('n', '<leader>tu', '<cmd>Undotree<cr>', { desc = 'toggle undo tree' })

-- Key hints
local clue = require('mini.clue')
clue.setup({
  triggers = {
    { mode = { 'n', 'x' }, keys = '<leader>' },
    { mode = { 'n', 'x' }, keys = 'g' },
    { mode = { 'n', 'x' }, keys = 'z' },
    { mode = { 'n', 'x' }, keys = '[' },
    { mode = { 'n', 'x' }, keys = ']' },
    { mode = 'n', keys = '<C-w>' },
    { mode = 'i', keys = '<C-x>' },
  },
  clues = {
    clue.gen_clues.g(),
    clue.gen_clues.z(),
    clue.gen_clues.square_brackets(),
    clue.gen_clues.windows(),
    clue.gen_clues.builtin_completion(),
    { mode = 'n', keys = '<leader>f', desc = '+find' },
    { mode = 'n', keys = '<leader>s', desc = '+search' },
    { mode = 'n', keys = '<leader>t', desc = '+toggle' },
    { mode = { 'n', 'x' }, keys = '<leader>g', desc = '+git' },
    { mode = { 'n', 'x' }, keys = '<leader>gs', desc = '+stage' },
    { mode = { 'n', 'x' }, keys = '<leader>gr', desc = '+reset' },
    { mode = 'n', keys = '<leader>gp', desc = '+preview' },
    { mode = 'n', keys = '<leader>gb', desc = '+blame' },
    { mode = 'n', keys = '<leader>gd', desc = '+diff' },
    { mode = 'n', keys = '<leader>gt', desc = '+toggle' },
    { mode = 'n', keys = '<leader>gu', desc = '+undo' },
  },
})
