-- Needs the tree-sitter CLI (pacman -S tree-sitter-cli). No-op once installed.
-- c, lua, markdown, vim and friends ship with Nvim.
local ts = require('nvim-treesitter')
ts.install({
  'astro', 'bash', 'c_sharp', 'comment', 'css', 'diff', 'dockerfile', 'fish', 'git_rebase', 'gitcommit', 'go',
  'gomod', 'html', 'javascript', 'json', 'python', 'rust', 'sql', 'toml', 'tsx', 'typescript', 'yaml',
})
ts.update() -- finish rebuilds that were cut short by quitting after :packupdate

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('my.treesitter', {}),
  callback = function(ev)
    if not pcall(vim.treesitter.start, ev.buf) then
      return
    end
    -- Treesitter indent rereads the whole file for every new line, so big files use Vim's
    local bytes = vim.api.nvim_buf_get_offset(ev.buf, vim.api.nvim_buf_line_count(ev.buf))
    local lang = vim.treesitter.language.get_lang(ev.match)
    if lang and bytes < 100 * 1024 and vim.treesitter.query.get(lang, 'indents') then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
