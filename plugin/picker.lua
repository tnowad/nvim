-- Also provides vim.ui.select (code actions, z=, :tselect, ...)
require('mini.pick').setup({
  window = {
    config = function()
      return { width = math.floor(0.85 * vim.o.columns), height = math.floor(0.6 * vim.o.lines) }
    end,
  },
})
require('mini.extra').setup()

local pick, extra = MiniPick.builtin, MiniExtra.pickers

local function map(lhs, fn, desc)
  vim.keymap.set('n', '<leader>' .. lhs, function() fn() end, { desc = desc })
end

map('ff', pick.files, 'find files')
map('fb', pick.buffers, 'find buffers')
map('fr', extra.oldfiles, 'find recent')
map('fs', function() extra.lsp({ scope = 'document_symbol' }) end, 'find symbols')
map('fS', function() extra.lsp({ scope = 'workspace_symbol_live' }) end, 'find workspace symbols')

map('ss', pick.grep_live, 'search project')
map('sw', function() pick.grep({ pattern = vim.fn.expand('<cword>') }) end, 'search word')
map('sb', function() extra.buf_lines({ scope = 'current' }) end, 'search buffer')
map('sd', extra.diagnostic, 'search diagnostics')
map('sr', pick.resume, 'resume search')

-- Review what changed in the repo, e.g. after an agent edited files
map('gh', extra.git_hunks, 'git changed hunks')
map('gf', function() extra.git_files({ scope = 'modified' }) end, 'git changed files')
