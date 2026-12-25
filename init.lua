-- Requires Nvim 0.13+. Everything under plugin/ is sourced automatically and
-- after/lsp/ holds per-server overrides, so nothing here needs to require() them.
vim.loader.enable()
vim.g.mapleader = ' '
vim.g.load_black = 1 -- skip Arch's python-black plugin, it doubles startup time

-- New message/cmdline UI: no more "Press ENTER". See :h ui2
require('vim._core.ui2').enable()

-- Parsers must match the nvim-treesitter revision, so rebuild them on update.
-- Registered before the first vim.pack call so it also sees lockfile installs.
vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('my.pack', {}),
  callback = function(ev)
    if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
      if not ev.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      require('nvim-treesitter').update()
    end
  end,
})

-- Only what Nvim doesn't ship itself. Manage with :packupdate / :packdel.
vim.pack.add({
  'https://github.com/neovim/nvim-lspconfig', -- lsp/*.lua server definitions
  'https://github.com/nvim-treesitter/nvim-treesitter', -- parsers and queries
  'https://github.com/nvim-mini/mini.nvim', -- pick, files, clue, icons
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/tnowad/nvim-mono-colors',
})
