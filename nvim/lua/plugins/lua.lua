local function install_lsp_and_dap_if_needed()
  require("installer").install_if_missing({
    "lua-language-server", -- LSP
    "stylua", -- Formatter
  })
end

local function configure()
  install_lsp_and_dap_if_needed()
  -- lua_ls is loading config before lazydev sets config but lua_ls does watch
  -- provided config for changes. By providing a config that lazydev sets up
  -- front, lua_ls will automatically load changes
  --
  -- vim.lsp.config("lua_ls", { settings = { Lua = { workspace = { library = {} } } } })
  --
  -- or
  --
  -- require("lazydev").setup()
  -- vim.lsp.enable("lua_ls")

  vim.lsp.enable("lua_ls")
  require("lazydev").setup()
end

return {
  "folke/lazydev.nvim",
  dependencies = {
    "mason-org/mason-lspconfig.nvim",
  },
  ft = "lua",
  config = configure,
}
