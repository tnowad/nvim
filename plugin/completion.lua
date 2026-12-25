-- Built-in completion as you type: LSP first, then buffer words.
-- <C-n>/<C-p> select, <C-y> accept (expands snippets, adds imports), <C-e> cancel.
vim.o.autocomplete = true
vim.o.complete = 'o,.^5,w^5,b^5'
vim.o.completeopt = 'menuone,noselect,popup,fuzzy'
vim.o.pumheight = 12

local group = vim.api.nvim_create_augroup('my.completion', {})

-- 'autocomplete' opens the menu; this makes accepting an item apply its edits
vim.api.nvim_create_autocmd('LspAttach', {
  group = group,
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method('textDocument/completion', ev.buf) then
      vim.lsp.completion.enable(true, client.id, ev.buf)
    end
  end,
})

-- Same for the command line and search. See :h cmdline-autocompletion
vim.o.wildmode = 'noselect:lastused,full'
vim.o.wildoptions = 'pum,fuzzy'
vim.api.nvim_create_autocmd('CmdlineChanged', {
  group = group,
  pattern = { ':', '/', '?' },
  callback = function() vim.fn.wildtrigger() end,
})

-- Keep <Up>/<Down> as history navigation while the menu is showing
for _, key in ipairs({ '<Up>', '<Down>' }) do
  vim.keymap.set('c', key, function()
    return vim.fn.wildmenumode() == 1 and '<C-e>' .. key or key
  end, { expr = true })
end
