-- Format on save, using what the project itself is set up for:
--   biome or prettier only where configured, otherwise the language's own formatter.
local group = vim.api.nvim_create_augroup('my.format', {})

local prettier_ft = {
  'astro', 'css', 'html', 'javascript', 'javascriptreact', 'json', 'jsonc', 'scss',
  'typescript', 'typescriptreact', 'yaml',
}
local lsp_ft = { go = 'gopls', json = 'jsonls', jsonc = 'jsonls', rust = 'rust_analyzer' }
local biome_config = { 'biome.json', 'biome.jsonc', '.biome.json', '.biome.jsonc' }

local function uses_prettier(name, dir)
  if name == 'package.json' then
    return vim.fn.readblob(vim.fs.joinpath(dir, name)):find('"prettier"', 1, true) ~= nil
  end
  return vim.startswith(name, '.prettierrc') or vim.startswith(name, 'prettier.config.')
end

local function prettier(buf, root)
  local bin = vim.fs.joinpath(root, 'node_modules/.bin/prettier')
  bin = vim.fn.executable(bin) == 1 and bin or 'prettier'
  if vim.fn.executable(bin) == 0 then
    return
  end
  local old = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, true), '\n') .. '\n'
  local cmd = { bin, '--stdin-filepath', vim.api.nvim_buf_get_name(buf) }
  local res = vim.system(cmd, { stdin = old, text = true, cwd = root }):wait(5000)
  if res.code ~= 0 then
    vim.notify('prettier: ' .. vim.trim(res.stderr or 'timed out'), vim.log.levels.WARN)
    return
  end
  -- Touch only the changed lines, so the cursor, marks and folds stay put
  local new = vim.split((res.stdout:gsub('\n$', '')), '\n')
  local hunks = vim.text.diff(old, res.stdout, { result_type = 'indices' }) --[[@as integer[][] ]]
  for i = #hunks, 1, -1 do
    local from, count, new_from, new_count = unpack(hunks[i])
    local first = count == 0 and from or from - 1
    local lines = vim.list_slice(new, new_from, new_from + new_count - 1)
    vim.api.nvim_buf_set_lines(buf, first, first + count, true, lines)
  end
end

vim.api.nvim_create_autocmd('BufWritePre', {
  group = group,
  callback = function(ev)
    local ft = vim.bo[ev.buf].filetype
    local function attached(name)
      return name and #vim.lsp.get_clients({ bufnr = ev.buf, name = name }) > 0
    end

    if attached('biome') then
      vim.lsp.buf.format({ bufnr = ev.buf, name = 'biome' })
      return
    end
    local root = vim.list_contains(prettier_ft, ft) and vim.fs.root(ev.buf, uses_prettier)
    if root then
      prettier(ev.buf, root)
    elseif lsp_ft[ft] == 'jsonls' and vim.fs.root(ev.buf, biome_config) then
      return -- biome project without biome installed: jsonls would ignore its style
    elseif attached(lsp_ft[ft]) then
      vim.lsp.buf.format({ bufnr = ev.buf, name = lsp_ft[ft] })
    end
  end,
})

-- csharpier rewrites the file on disk
vim.api.nvim_create_autocmd('BufWritePost', {
  group = group,
  pattern = '*.cs',
  callback = function(ev)
    if vim.fn.executable('csharpier') == 1 then
      vim.system({ 'csharpier', 'format', vim.api.nvim_buf_get_name(ev.buf) }):wait()
      vim.cmd.checktime(ev.buf)
    end
  end,
})
