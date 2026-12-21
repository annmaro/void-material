-- Ported from localadmin/nixri (modules/home/dev/nvim/_languages.nix)
return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    dependencies = {
      "nvim-treesitter/nvim-treesitter-textobjects",
      "windwp/nvim-ts-autotag",
    },
    config = function()
      require("nvim-ts-autotag").setup()

      local ok, ts_configs = pcall(require, "nvim-treesitter.configs")
      if ok then
        ts_configs.setup({
          ensure_installed = {
            "nix",
            "rust",
            "python",
            "qmljs",
            "markdown",
            "markdown_inline",
            "bash",
            "lua",
            "html",
            "css",
            "http",
            "tsx",
          },
          highlight = { enable = true },
          textobjects = { enable = true },
        })
      end
    end,
  },
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      local qmlls_cmd = vim.fn.executable("qmlls6") == 1 and "qmlls6"
        or (vim.fn.executable("qmlls") == 1 and "qmlls" or "/usr/lib/qt6/bin/qmlls")

      local servers = {
        nixd = {
          bin = "nixd",
          config = {
            formatting = { command = { "nixfmt" } },
          },
        },
        rust_analyzer = {
          bin = "rust-analyzer",
          config = {},
        },
        pyright = {
          bin = "pyright-langserver",
          config = {},
        },
        ruff = {
          bin = "ruff",
          config = {},
        },
        qmlls = {
          bin = qmlls_cmd,
          config = {
            cmd = { qmlls_cmd, "-E" },
            filetypes = { "qml", "qmljs" },
            root_markers = { ".qmlls.ini", "shell.qml", ".git" },
          },
        },
        lua_ls = {
          bin = "lua-language-server",
          config = {},
        },
        bashls = {
          bin = "bash-language-server",
          config = {},
        },
        html = {
          bin = "vscode-html-language-server",
          config = {},
        },
        cssls = {
          bin = "vscode-css-language-server",
          config = {},
        },
      }

      for name, entry in pairs(servers) do
        local cfg = entry.config
        cfg.capabilities = capabilities
        vim.lsp.config(name, cfg)
        if vim.fn.executable(entry.bin) == 1 then
          vim.lsp.enable(name)
        end
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if client and client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
          end
        end,
      })
    end,
  },
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
  },
  {
    "ray-x/lsp_signature.nvim",
    event = "LspAttach",
    opts = {},
  },
  {
    "jmbuhr/otter.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = {
      buffers = { set_filetype = true },
      lsp = {
        diagnostic_update_event = { "BufWritePost", "InsertLeave" },
      },
    },
  },
  {
    "onsails/lspkind.nvim",
    lazy = true,
  },
  {
    "nvimdev/lspsaga.nvim",
    event = "LspAttach",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "echasnovski/mini.icons",
    },
    opts = {
      ui = { code_action = "" },
      lightbulb = {
        sign = false,
        virtual_text = true,
      },
      symbol_in_winbar = { enable = false },
    },
  },
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = {
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback",
      },
      formatters_by_ft = {
        nix = { "nixfmt" },
        rust = { "rustfmt" },
        python = { "ruff_organize_imports", "ruff_format" },
        qml = { "qmlformat" },
      },
      formatters = {
        qmlformat = {
          command = vim.fn.executable("qmlformat") == 1 and "qmlformat" or "/usr/lib/qt6/bin/qmlformat",
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufWritePost" },
    config = function()
      vim.api.nvim_create_autocmd({ "BufWritePost" }, {
        callback = function()
          require("lint").try_lint()
        end,
      })
    end,
  },
}
