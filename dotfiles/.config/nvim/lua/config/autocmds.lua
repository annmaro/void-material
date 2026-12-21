-- Ported from localadmin/nixri (modules/home/dev/nvim/default.nix)
local function apply_matugen_highlights()
  local ok, colors = pcall(require, "matugen-colors")
  if not ok then
    return
  end

  local function hex(color)
    return color:sub(1, 1) == "#" and color or "#" .. color
  end

  local surface = hex(colors.surface)
  local on_surface = hex(colors.on_surface)
  local primary = hex(colors.primary)
  local on_primary = hex(colors.on_primary)
  local secondary = hex(colors.secondary)
  local tertiary = hex(colors.tertiary)
  local err = hex(colors.error)

  local highlights = {
    Normal = { fg = on_surface, bg = surface },
    NormalNC = { fg = on_surface, bg = surface },
    NormalFloat = { fg = on_surface, bg = surface },
    FloatBorder = { fg = secondary, bg = surface },
    LineNr = { fg = secondary },
    CursorLineNr = { fg = primary, bold = true },
    Visual = { fg = on_surface, bg = secondary },
    Search = { fg = on_surface, bg = secondary },
    IncSearch = { fg = on_primary, bg = primary },
    Pmenu = { fg = on_surface, bg = surface },
    PmenuSel = { fg = on_primary, bg = primary },
    StatusLine = { fg = on_surface, bg = surface },
    StatusLineNC = { fg = secondary, bg = surface },
    Title = { fg = primary, bold = true },
    Directory = { fg = primary },
    Statement = { fg = primary },
    Keyword = { fg = primary },
    Function = { fg = secondary },
    Type = { fg = tertiary },
    Constant = { fg = tertiary },
    String = { fg = secondary },
    Number = { fg = tertiary },
    Boolean = { fg = tertiary },
    DiagnosticError = { fg = err },
    DiagnosticWarn = { fg = tertiary },
    DiagnosticInfo = { fg = secondary },
    DiagnosticHint = { fg = primary },

    -- Dashboard
    DashboardHeader = { fg = primary, bold = true },
    DashboardFooter = { fg = tertiary, italic = true },
    DashboardDesc = { fg = on_surface },
    DashboardKey = { fg = tertiary, bold = true },
    DashboardIcon = { fg = secondary },
    DashboardShortCut = { fg = tertiary },
    DashboardProjectTitle = { fg = primary, bold = true },
    DashboardProjectTitleIcon = { fg = primary },
    DashboardProjectIcon = { fg = secondary },
    DashboardMruTitle = { fg = primary, bold = true },
    DashboardMruIcon = { fg = primary },
    DashboardFiles = { fg = on_surface },
    DashboardShortCutIcon = { fg = secondary },
  }

  for group, style in pairs(highlights) do
    vim.api.nvim_set_hl(0, group, style)
  end
end

vim.api.nvim_create_autocmd("ColorScheme", { callback = apply_matugen_highlights })
apply_matugen_highlights()

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
  end,
})
