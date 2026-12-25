-- Start only where biome is installed; upstream tries whenever there's a config file
local upstream = dofile(vim.api.nvim_get_runtime_file('lsp/biome.lua', false)[1])

---@type vim.lsp.Config
return {
  root_dir = function(buf, on_dir)
    upstream.root_dir(buf, function(root)
      local installed = vim.fs.joinpath(root, 'node_modules/.bin/biome')
      if vim.fn.executable(installed) == 1 or vim.fn.executable('biome') == 1 then
        on_dir(root)
      end
    end)
  end,
}
