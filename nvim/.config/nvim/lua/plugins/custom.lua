return {
  {
    "folke/noice.nvim",
    enabled = false,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = {
        enabled = false,
      },
    },
  },
  {
    "folke/snacks.nvim",
    opts = {
      words = { enabled = false },
    },
    {
      "nvim-tree/nvim-web-devicons",
      opts = {},
    },
  },
}
