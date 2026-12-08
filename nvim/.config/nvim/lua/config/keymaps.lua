-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Tap <leader>h to "Peek" at types/parameters
vim.keymap.set("n", "<leader>h", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Inlay Hints" })

-- clear in terminal mode
vim.api.nvim_create_autocmd("TermOpen", {
  callback = function(ev)
    vim.schedule(function()
      vim.keymap.set("t", "<C-l>", "<C-l>", { buffer = ev.buf, desc = "Clear screen" })
    end)
  end,
})
