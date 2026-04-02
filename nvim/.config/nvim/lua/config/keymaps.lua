-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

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
