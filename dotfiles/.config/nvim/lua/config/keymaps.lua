-- Ported from localadmin/nixri (modules/home/dev/nvim/_keymaps.nix & _picker.nix)
-- All other AI/agent plugins and keymaps (Avante, Copilot) are intentionally omitted.
local map = vim.keymap.set

-- Antigravity (agy) toggle terminal split
local agy_buf = nil
local agy_win = nil

local function toggle_agy()
  if agy_win and vim.api.nvim_win_is_valid(agy_win) then
    vim.api.nvim_win_close(agy_win, true)
    agy_win = nil
    return
  end

  vim.cmd("botright vsplit")
  vim.cmd("vertical resize 80")
  agy_win = vim.api.nvim_get_current_win()

  if agy_buf and vim.api.nvim_buf_is_valid(agy_buf) then
    vim.api.nvim_win_set_buf(agy_win, agy_buf)
  else
    vim.cmd("terminal agy")
    agy_buf = vim.api.nvim_get_current_buf()
  end

  vim.cmd("startinsert")
end

map({ "n", "t" }, "<leader>ag", toggle_agy, { desc = "Toggle Antigravity (agy)" })

-- Jump2d
map("n", "s", function()
  require("mini.jump2d").start(require("mini.jump2d").builtin_opts.single_character)
end, { silent = true, desc = "Jump2d" })
map("n", "<C-tab>", "<cmd>bnext<cr>", { silent = true, desc = "Next Buffer" })

-- Format
map("n", "<leader>lf", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { silent = true, desc = "Format file" })

-- Terminal & Lazygit
map("n", "<leader>tt", function()
  Snacks.terminal.toggle()
end, { silent = true, desc = "Toggle terminal" })
map("n", "<leader>tf", function()
  Snacks.terminal.toggle(nil, { style = "float" })
end, { silent = true, desc = "Toggle terminal (float)" })
map("n", "<leader>tg", function()
  Snacks.lazygit()
end, { silent = true, desc = "Lazygit" })

-- Diagnostics
map("n", "<leader>cd", vim.diagnostic.open_float, { silent = true, desc = "Line diagnostics" })
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1 })
end, { silent = true, desc = "Previous diagnostic" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1 })
end, { silent = true, desc = "Next diagnostic" })

-- UI Toggles
map("n", "<leader>uw", "<cmd>set wrap!<cr>", { silent = true, desc = "Toggle word wrapping" })
map("n", "<leader>ul", "<cmd>set linebreak!<cr>", { silent = true, desc = "Toggle linebreak" })
map("n", "<leader>us", "<cmd>set spell!<cr>", { silent = true, desc = "Toggle spell check" })
map("n", "<leader>uc", "<cmd>set cursorline!<cr>", { silent = true, desc = "Toggle cursorline" })
map("n", "<leader>un", "<cmd>set number!<cr>", { silent = true, desc = "Toggle line numbers" })
map("n", "<leader>ur", "<cmd>set relativenumber!<cr>", { silent = true, desc = "Toggle relative line numbers" })
map("n", "<leader>ut", "<cmd>set showtabline=2<cr>", { silent = true, desc = "Show tabline" })
map("n", "<leader>uT", "<cmd>set showtabline=0<cr>", { silent = true, desc = "Hide tabline" })

-- Todos (Trouble)
map("n", "<leader>xt", "<cmd>TodoTrouble<cr>", { silent = true, desc = "Todo (Trouble)" })

-- Shell command integration
map("n", "<leader>!", function()
  local cmd = vim.fn.input("Command: ")
  if cmd == "" then
    return
  end
  local lines = vim.fn.systemlist(cmd)
  while #lines > 0 and lines[#lines] == "" do
    table.remove(lines)
  end
  if #lines == 0 then
    return
  end
  vim.api.nvim_put(lines, "l", true, true)
end, { silent = true, desc = "Insert command output" })

map("v", "<leader>!", function()
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
  local input_text = table.concat(lines, "\n")

  local cmd = vim.fn.input("$ ")
  if cmd == "" then
    return
  end

  local result = vim.fn.system({ "bash", "-c", cmd }, input_text)
  local output = vim.split(result, "\n", { plain = true })
  if output[#output] == "" then
    table.remove(output)
  end
  if #output == 0 then
    return
  end

  vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, output)
end, { silent = true, desc = "Run command with selection" })

-- QOL Indent & Keep Selection
map("v", ">", ">gv", { silent = true, desc = "Indent and keep selection" })
map("v", "<", "<gv", { silent = true, desc = "Dedent and keep selection" })

-- Scroll and center
map({ "n", "v" }, "<C-d>", "<C-d>zz", { silent = true, desc = "Scroll down and center" })
map({ "n", "v" }, "<C-u>", "<C-u>zz", { silent = true, desc = "Scroll up and center" })

-- Window navigation
map("n", "<C-h>", "<C-w>h", { silent = true, desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { silent = true, desc = "Move to bottom window" })
map("n", "<C-k>", "<C-w>k", { silent = true, desc = "Move to top window" })
map("n", "<C-l>", "<C-w>l", { silent = true, desc = "Move to right window" })

-- Quick actions
map("n", "<leader>w", "<cmd>w<CR>", { silent = true, desc = "Save" })
map("n", "<leader>q", "<cmd>q<CR>", { silent = true, desc = "Quit" })
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr>", { silent = true, desc = "Save file" })
map("i", "<C-c>", "<Esc>", { silent = true, desc = "Leave insert mode" })

-- Visual-line navigation for soft-wrapped text
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Move down (visual line)" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Move up (visual line)" })

-- Disable Arrow Keys in Normal Mode
map("n", "<Up>", "<Nop>", { silent = true, desc = "Disable Up Arrow" })
map("n", "<Down>", "<Nop>", { silent = true, desc = "Disable Down Arrow" })
map("n", "<Left>", "<Nop>", { silent = true, desc = "Disable Left Arrow" })
map("n", "<Right>", "<Nop>", { silent = true, desc = "Disable Right Arrow" })

-- Top Pickers & Explorer (from _picker.nix)
map("n", "<leader> ", function()
  Snacks.picker.smart()
end, { silent = true, desc = "Smart Find Files" })
map("n", "<leader>e", function()
  Snacks.explorer()
end, { silent = true, desc = "File Explorer" })
map("n", "<leader>/", function()
  Snacks.picker.lines()
end, { silent = true, desc = "Buffer Lines" })

-- Find
map("n", "<leader>fb", function()
  Snacks.picker.buffers()
end, { silent = true, desc = "Buffers" })
map("n", "<leader>ff", function()
  Snacks.picker.files()
end, { silent = true, desc = "Find Files" })
map("n", "<leader>fp", function()
  Snacks.picker.projects()
end, { silent = true, desc = "Projects" })
map("n", "<leader>fr", function()
  Snacks.picker.recent()
end, { silent = true, desc = "Recent" })
map("n", "<leader>f:", function()
  Snacks.picker.command_history()
end, { silent = true, desc = "Command History" })
map("n", "<leader>fn", function()
  Snacks.picker.notifications()
end, { silent = true, desc = "Notification History" })

-- Grep / Search
map("n", "<leader>sg", function()
  Snacks.picker.grep()
end, { silent = true, desc = "Grep" })
map("n", "<leader>st", function()
  Snacks.picker.todo_comments()
end, { silent = true, desc = "Todos" })
map({ "n", "x" }, "<leader>sw", function()
  Snacks.picker.grep_word()
end, { silent = true, desc = "Visual selection or word" })
map("n", "<leader>sr", "<cmd>nohlsearch<cr>", { silent = true, desc = "Reset search" })

-- LSP pickers
map("n", "gd", function()
  Snacks.picker.lsp_definitions()
end, { silent = true, desc = "Goto Definition" })
map("n", "gD", function()
  Snacks.picker.lsp_declarations()
end, { silent = true, desc = "Goto Declaration" })
map("n", "gr", function()
  Snacks.picker.lsp_references()
end, { silent = true, nowait = true, desc = "References" })
map("n", "gI", function()
  Snacks.picker.lsp_implementations()
end, { silent = true, desc = "Goto Implementation" })
map("n", "gy", function()
  Snacks.picker.lsp_type_definitions()
end, { silent = true, desc = "Goto Type Definition" })
map("n", "<leader>ss", function()
  Snacks.picker.lsp_symbols()
end, { silent = true, desc = "LSP Symbols" })
map("n", "<leader>sS", function()
  Snacks.picker.lsp_workspace_symbols()
end, { silent = true, desc = "LSP Workspace Symbols" })
