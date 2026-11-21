-- Off by default: no cmd/keys/event triggers, so this only loads via :AIEnable
-- (see lua/config/ai.lua).
return {
  {
    "olimorris/codecompanion.nvim",
    lazy = true,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      require("codecompanion").setup(require("config.ai").opts())
    end,
  },
}
