-- Prose: wrap at words and move by screen line
vim.wo[0][0].wrap = true
vim.wo[0][0].linebreak = true
vim.wo[0][0].breakindent = true
vim.bo.autocomplete = false -- <C-n> still completes

for _, key in ipairs({ 'j', 'k' }) do
  vim.keymap.set({ 'n', 'x' }, key, function()
    return vim.v.count == 0 and 'g' .. key or key
  end, { buf = 0, expr = true })
end
