-- Default keys: grn rename, gra action, grr references, gri implementation,
-- grt type, grx codelens, gO symbols, K hover, <C-]> definition, [d ]d diagnostics
--
-- Install servers with:
--   npm i -g pyright bash-language-server yaml-language-server @vtsls/language-server
--     dockerfile-language-server-nodejs vscode-langservers-extracted
--     @tailwindcss/language-server @astrojs/language-server
--   go install golang.org/x/tools/gopls@latest github.com/sqls-server/sqls@latest (one at a time)
--   dotnet tool install -g csharpier
--   dotnet tool install -g csharp-ls --version 0.28.0 (newer ones need .NET 11)
--   rustup component add rust-analyzer
--   pacman -S clang lua-language-server shellcheck
-- Settings live in after/lsp/<name>.lua
vim.env.PATH = vim.env.PATH .. ':' .. vim.fs.normalize('~/.dotnet/tools')

vim.lsp.enable({
  'astro', 'bashls', 'biome', 'clangd', 'csharp_ls', 'cssls', 'dockerls', 'eslint', 'gopls',
  'html', 'jsonls', 'lua_ls', 'pyright', 'rust_analyzer', 'sqls', 'tailwindcss', 'vtsls',
  'yamlls',
})

vim.lsp.linked_editing_range.enable() -- rename matching tags together
vim.lsp.codelens.enable()

vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  jump = {
    on_jump = function(diagnostic, buf)
      if diagnostic then
        vim.diagnostic.open_float({ bufnr = buf, scope = 'cursor', focus = false })
      end
    end,
  },
})

vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, { desc = 'diagnostic float' })
vim.keymap.set('n', '<leader>th', function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = 'toggle inlay hints' })
