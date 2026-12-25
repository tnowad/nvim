local o = vim.o

vim.cmd.colorscheme('catppuccin') -- bundled with Nvim

o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = 'yes'
o.wrap = false
o.scrolloff = 5
o.splitright = true
o.splitbelow = true
o.ignorecase = true
o.smartcase = true
o.confirm = true -- ask to save instead of failing on :q
o.winborder = 'rounded'
o.pumborder = 'rounded'

o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2

o.clipboard = 'unnamedplus'
o.writebackup = false
o.swapfile = false
o.undofile = true
o.updatetime = 300
o.timeoutlen = 500

-- Treesitter folds, everything open by default
o.foldmethod = 'expr'
o.foldexpr = vim.treesitter.foldexpr
o.foldtext = ''
o.foldlevelstart = 99

-- Default statusline plus the git branch
o.statusline = o.statusline:gsub('%%=', function()
  return " %{get(b:, 'gitsigns_head', '')}%="
end, 1)
