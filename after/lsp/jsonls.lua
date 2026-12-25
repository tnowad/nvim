---@type vim.lsp.Config
return {
  settings = {
    json = {
      validate = { enable = true },
      schemas = {
        { fileMatch = { 'package.json' }, url = 'https://json.schemastore.org/package.json' },
        { fileMatch = { 'tsconfig*.json' }, url = 'https://json.schemastore.org/tsconfig.json' },
        { fileMatch = { '.eslintrc.json' }, url = 'https://json.schemastore.org/eslintrc.json' },
        { fileMatch = { '.prettierrc', '.prettierrc.json' }, url = 'https://json.schemastore.org/prettierrc.json' },
      },
    },
  },
}
