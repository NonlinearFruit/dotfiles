-- Print the directory containing installed Tree-sitter parsers
-- :lua= vim.fn.stdpath("data") .. "/treesitter/parser"

local function start_treesitter(args)
  pcall(vim.treesitter.start, args.buf)
end

local function configure()
  require("nvim-treesitter").setup()
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "*",
    callback = start_treesitter,
  })
end

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  build = ":TSUpdate",
  lazy = false,
  opts = {
    install_dir = vim.fn.stdpath("data") .. "/treesitter",
  },
  config = configure,
}
