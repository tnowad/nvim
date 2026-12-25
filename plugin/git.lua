local gs = require('gitsigns')

gs.setup({
  on_attach = function(buf)
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buf = buf, silent = true, desc = desc })
    end

    for key, direction in pairs({ [']c'] = 'next', ['[c'] = 'prev' }) do
      map('n', key, function()
        if vim.wo.diff then
          vim.cmd.normal({ key, bang = true }) -- built-in motion inside diffs
        else
          gs.nav_hunk(direction)
        end
      end, direction .. ' change')
    end

    -- As commands so they also work on a visual selection
    map({ 'n', 'x' }, '<leader>gsh', ':Gitsigns stage_hunk<cr>', 'stage hunk')
    map({ 'n', 'x' }, '<leader>grh', ':Gitsigns reset_hunk<cr>', 'reset hunk')
    map('n', '<leader>gsb', gs.stage_buffer, 'stage buffer')
    map('n', '<leader>grb', gs.reset_buffer, 'reset buffer')
    map('n', '<leader>guh', gs.stage_hunk, 'unstage hunk') -- on a staged hunk, staging toggles it off
    map('n', '<leader>gph', gs.preview_hunk, 'preview hunk')
    map('n', '<leader>gbl', function() gs.blame_line({ full = true }) end, 'blame line')
    map('n', '<leader>gdf', gs.diffthis, 'diff file')
    map('n', '<leader>gdh', function() gs.diffthis('~') end, 'diff last commit')
    map('n', '<leader>gtb', gs.toggle_current_line_blame, 'toggle blame')
    map('n', '<leader>gtd', gs.preview_hunk_inline, 'show deleted lines')
  end,
})

vim.keymap.set('n', '<leader>gg', function()
  local cwd = vim.fs.root(0, '.git') or vim.fn.getcwd()
  if vim.env.TMUX then
    vim.system({ 'tmux', 'display-popup', '-E', '-w', '90%', '-h', '90%', '-d', cwd, 'lazygit' })
  else
    vim.cmd.tabnew()
    vim.fn.jobstart({ 'lazygit' }, { term = true, cwd = cwd })
    vim.cmd.startinsert()
  end
end, { desc = 'lazygit' })
