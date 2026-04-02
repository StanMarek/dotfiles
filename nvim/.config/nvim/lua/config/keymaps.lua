-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Exit insert mode with jk
vim.keymap.set("i", "jk", "<Esc>", { desc = "Exit insert mode" })

-- Copy file path to clipboard
vim.keymap.set("n", "<leader>yp", function()
  local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":.")
  vim.fn.setreg("+", path)
  vim.notify("Copied: " .. path)
end, { desc = "Copy relative file path" })

vim.keymap.set("n", "<leader>yP", function()
  local path = vim.api.nvim_buf_get_name(0)
  vim.fn.setreg("+", path)
  vim.notify("Copied: " .. path)
end, { desc = "Copy absolute file path" })

vim.keymap.set("n", "<leader>yl", function()
  local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":.")
  local line = vim.api.nvim_win_get_cursor(0)[1]
  local result = path .. ":" .. line
  vim.fn.setreg("+", result)
  vim.notify("Copied: " .. result)
end, { desc = "Copy file:line" })

-- Toggle focus between explorer and buffer (never closes the explorer)
vim.keymap.set("n", "<leader>e", function()
  local pickers = Snacks.picker.get({ source = "explorer" })
  local explorer = pickers[1]
  if not explorer then
    Snacks.explorer({ cwd = LazyVim.root() })
  elseif explorer:is_focused() then
    vim.api.nvim_set_current_win(explorer.main)
  else
    explorer:focus()
  end
end, { desc = "Focus Explorer (root dir)" })
