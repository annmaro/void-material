-- Ported from localadmin/nixri (modules/home/dev/nvim)
-- Set leader keys before loading plugins so lazy.nvim mappings use them.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.api.nvim_echo({ { "Cloning lazy.nvim...\n", "Normal" } }, true, {})
  vim.cmd("redraw")
  local out = vim.fn.system({
    "env",
    "GIT_TERMINAL_PROMPT=0",
    "git",
    "clone",
    "--depth=1",
    "--branch=main",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  concurrency = 4,
  git = {
    filter = false,
    timeout = 300,
  },
  checker = { enabled = false },
  change_detection = { notify = false },
})

require("config.keymaps")
require("config.autocmds")
