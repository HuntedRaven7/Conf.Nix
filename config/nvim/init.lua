vim.g.mapleader = " "
vim.g.maplocalleader = " "

local lazypath = "@lazyNvim@"
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { dir = "@lazyVim@", import = "lazyvim.plugins" },
    { import = "plugins" },
  },
  defaults = { lazy = true, version = false },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = { enabled = true },
  performance = {
    rtp = {
      disabled = {
        "netrwPlugin",
        "tutor",
        "man",
      },
    },
  },
})
