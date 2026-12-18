return {
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "gopls",
        "shfmt",
        "stylua",
      },
    },
  },
  {
    -- Biome is managed by mise; use that binary instead of a second Mason install.
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        biome = { mason = false },
      },
    },
  },
}
