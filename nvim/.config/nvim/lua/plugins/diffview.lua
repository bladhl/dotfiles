return {
  --  Disable the Snacks default mapping
  {
    "folke/snacks.nvim",
    opts = {},
    keys = {
      -- This disables the Snacks version of git_diff so Diffview can use it
      { "<leader>gd", false },
    },
  },
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diffview (side-by-side)" },
      {
        "<leader>go",
        function()
          Snacks.picker.git_diff({ base = "origin", group = true })
        end,
        desc = "Git Diff (origin, picker)",
      },
      {
        "<leader>gD",
        function()
          Snacks.picker.git_diff()
        end,
        desc = "Git Diff (hunks, picker)",
      },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File History (diffview)" },
    },
    opts = {
      enhanced_diff_hl = true, -- richer add/change/delete groups, picks up catppuccin
      view = { merge_tool = { layout = "diff3_mixed" } },
      keymaps = {
        view = { { "n", "q", "<cmd>DiffviewClose<cr>" } },
        file_panel = { { "n", "q", "<cmd>DiffviewClose<cr>" } },
      },
    },
  },
}
