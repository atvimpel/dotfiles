-- standalone plugin specs (no lazyvim dependency)
-- every spec file under the "plugins" directory will be loaded automatically by lazy.nvim
return {
  -- trouble.nvim
  {
    "folke/trouble.nvim",
    opts = { use_diagnostic_signs = true },
    cmd = "Trouble",
    keys = {
      { "<leader>xx", "<cmd>TroubleToggle<cr>", desc = "Toggle Trouble" },
      { "<leader>xw", "<cmd>TroubleToggle workspace_diagnostics<cr>", desc = "Workspace Diagnostics" },
      { "<leader>xd", "<cmd>TroubleToggle document_diagnostics<cr>", desc = "Document Diagnostics" },
    },
  },

  -- telescope.nvim
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find Files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live Grep" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help Tags" },
    },
    opts = {
      defaults = {
        sorting_strategy = "ascending",
        layout_config = {
          horizontal = { prompt_position = "top" },
        },
        borderchars = { "─", "│", "─", "│", "┌", "┐", "┘", "└" },
      },
    },
  },

  -- mason for tool management (opt-in; not auto-installed)
  {
    "williamboman/mason.nvim",
    opts = {
      ensure_installed = {
        "stylua",
        "shellcheck",
        "shfmt",
        "flake8",
        "pyright",
        "lua_ls",
      },
    },
  },

  -- nvim-treesitter (needed by twilight for code block detection)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      ensure_installed = { "lua", "python", "vim", "markdown" },
      highlight = { enable = true },
    },
  },

  -- nvim-web-devicons (file icons for feline, telescope, trouble, etc.)
  {
    "nvim-tree/nvim-web-devicons",
    opts = {},
  },

  -- twilight (dim inactive code, highlight current block)
  {
    "folke/twilight.nvim",
    opts = {
      dimming = {
        alpha = 0.25, -- how much to dim inactive code
        color = { "Normal", "#ffffff" },
        term_bg = "#000000",
        inactive = false, -- don't dim inactive windows
      },
      context = 5, -- lines of context around the current block
      expand = {
        "function",
        "method",
        "table",
        "if_statement",
      },
    },
    keys = {
      { "<leader>z", "<cmd>Twilight<cr>", desc = "Toggle Twilight" },
    },
  },
}
