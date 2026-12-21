-- Ported from localadmin/nixri (modules/home/dev/nvim/_snacks.nix & _picker.nix)
return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      quickfile = { enabled = true },
      statuscolumn = { enabled = true },
      zen = { enabled = true },
      bufdelete = { enabled = true },
      animate = { enabled = true },
      lazygit = {
        enabled = true,
        configure = false,
      },
      terminal = { enabled = true },
      picker = { enabled = true },
      explorer = { enabled = true },
    },
  },
}
