-- Ported from localadmin/nixri (modules/home/dev/nvim/_options.nix & _utils.nix)
local opt = vim.opt

-- Line numbers (relNumber mode)
opt.number = true
opt.relativenumber = true

-- Syntax & indentation
vim.cmd("syntax enable")
opt.smartindent = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.expandtab = true

-- UI & gutter
opt.termguicolors = true
opt.signcolumn = "yes"
opt.updatetime = 250
opt.completeopt = "menu,menuone,noselect"
opt.foldlevel = 99
opt.foldcolumn = "auto:1"
opt.mousescroll = "ver:1,hor:1"
opt.fillchars = "eob:‿,fold: ,foldopen:▼,foldsep:⸽,foldclose:⏵"

-- Wrapping
opt.wrap = false
opt.linebreak = true
opt.breakindent = true

-- Persistent undo
opt.undofile = true

-- Clipboard (Wayland / wl-copy)
opt.clipboard = "unnamedplus"
if vim.fn.executable("wl-copy") == 1 and vim.fn.executable("wl-paste") == 1 then
  vim.g.clipboard = {
    name = "wl-clipboard",
    copy = {
      ["+"] = { "wl-copy", "--type", "text/plain" },
      ["*"] = { "wl-copy", "--primary", "--type", "text/plain" },
    },
    paste = {
      ["+"] = { "wl-paste", "--no-newline" },
      ["*"] = { "wl-paste", "--no-newline", "--primary" },
    },
    cache_enabled = 1,
  }
end

-- Diagnostics (from _languages.nix)
vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.HINT] = " ",
      [vim.diagnostic.severity.INFO] = " ",
    },
  },
  underline = true,
  update_in_insert = false,
  virtual_text = true,
})
