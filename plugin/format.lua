-- Format on save, using what the project itself is set up for:
--   biome, prettier, black or csharpier only where configured, otherwise the language's own formatter.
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

local function uses_black(name, dir)
  return name == 'pyproject.toml'
    and vim.fn.readblob(vim.fs.joinpath(dir, name)):find('[tool.black', 1, true) ~= nil
end

local function uses_csharpier(name)
  return vim.startswith(name, '.csharpierrc')
end

-- Pipe the buffer through a formatter, preferring the nearest project copy in `bin_dir`
local function pipe(buf, root, name, bin_dir, args)
  local dir = bin_dir and vim.fs.root(buf, vim.fs.joinpath(bin_dir, name)) -- the bin_dir itself
  local bin = dir and vim.fs.joinpath(dir, name) or name
  if vim.fn.executable(bin) == 0 then
    return
  end
  local old = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, true), '\n') .. '\n'
  local cmd = vim.list_extend({ bin }, args)
  local res = vim.system(cmd, { stdin = old, text = true, cwd = root }):wait(5000)
  if res.code ~= 0 then
    vim.notify(name .. ': ' .. vim.trim(res.stderr or 'timed out'), vim.log.levels.WARN)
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
    local black_root = ft == 'python' and vim.fs.root(ev.buf, uses_black)
    local csharpier_root = ft == 'cs' and vim.fs.root(ev.buf, uses_csharpier)
    local file = vim.api.nvim_buf_get_name(ev.buf)
    if root then
      pipe(ev.buf, root, 'prettier', 'node_modules/.bin', { '--stdin-filepath', file })
    elseif black_root then
      pipe(ev.buf, black_root, 'black', '.venv/bin', { '--quiet', '--stdin-filename', file, '-' })
    elseif csharpier_root then
      pipe(ev.buf, csharpier_root, 'csharpier', nil, { 'format', '--stdin-path', file })
    elseif lsp_ft[ft] == 'jsonls' and vim.fs.root(ev.buf, biome_config) then
      return -- biome project without biome installed: jsonls would ignore its style
    elseif attached(lsp_ft[ft]) then
      vim.lsp.buf.format({ bufnr = ev.buf, name = lsp_ft[ft] })
    end
  end,
})
