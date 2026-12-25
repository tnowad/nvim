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

-- Search hidden files too
vim.env.RIPGREP_CONFIG_PATH = vim.fs.joinpath(vim.fn.stdpath('config'), 'ripgreprc')

-- Project files, plus .env files even though they're usually gitignored
local function files()
  local env = "rg --files --no-ignore --max-depth 4 -g '.env*' -g '!{node_modules,.venv,target}'"
  pick.cli({ command = { 'sh', '-c', "{ rg --files; " .. env .. "; } | awk '!seen[$0]++'" } }, {
    source = {
      name = 'Files',
      show = function(buf, items, query)
        MiniPick.default_show(buf, items, query, { show_icons = true })
      end,
    },
  })
end

local function map(lhs, fn, desc)
  vim.keymap.set('n', '<leader>' .. lhs, function()
    local ok, err = pcall(fn)
    if not ok then -- e.g. git pickers outside a repo: one line, not a stack trace
      vim.notify(tostring(err):match('[^\n]*'), vim.log.levels.WARN)
    end
  end, { desc = desc })
end

map('ff', files, 'find files')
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
