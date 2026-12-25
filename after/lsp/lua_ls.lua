---@type vim.lsp.Config
return {
  on_init = function(client)
    -- Only this config gets the Nvim runtime; other Lua projects use their own .luarc
    local root = client.workspace_folders and client.workspace_folders[1].name
    if not root or vim.uv.fs_realpath(root) ~= vim.uv.fs_realpath(vim.fn.stdpath('config')) then
      return
    end
    local library = { vim.env.VIMRUNTIME }
    for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
      if plugin.active then
        library[#library + 1] = plugin.path
      end
    end
    local settings = client.config.settings --[[@as table<string, table>]]
    settings.Lua = vim.tbl_deep_extend('force', settings.Lua or {}, {
      runtime = { version = 'LuaJIT', path = { 'lua/?.lua', 'lua/?/init.lua' } },
      workspace = { checkThirdParty = false, library = library },
    })
  end,
}
