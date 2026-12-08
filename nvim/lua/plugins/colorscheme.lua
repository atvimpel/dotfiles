return {
  -- lualine winbar (top bar, replaces statusline)
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    lazy = false,
    config = function()
      vim.opt.cmdheight = 1 -- keep the command line tight
      vim.opt.laststatus = 0 -- kill bottom statusline entirely
      vim.opt.showtabline = 0 -- no tabline either
      vim.api.nvim_set_hl(0, "WinBar", { bg = "NONE", ctermbg = "NONE" })
      vim.api.nvim_set_hl(0, "WinBarNC", { bg = "NONE", ctermbg = "NONE" })
      vim.api.nvim_set_hl(0, "StatusLine", { bg = "NONE", ctermbg = "NONE" })
      vim.api.nvim_set_hl(0, "StatusLineNC", { bg = "NONE", ctermbg = "NONE" })

      local mode_colors = {
        n = { fg = 7, bg = "NONE", gui = "bold" },
        i = { fg = 14, bg = "NONE", gui = "bold" },
        v = { fg = 15, bg = "NONE", gui = "bold" },
        ["\22"] = { fg = 15, bg = "NONE", gui = "bold" },
        V = { fg = 15, bg = "NONE", gui = "bold" },
        c = { fg = 13, bg = "NONE", gui = "bold" },
        R = { fg = 9, bg = "NONE", gui = "bold" },
        t = { fg = 11, bg = "NONE", gui = "bold" },
      }

      local m3_theme = {
        normal = { a = mode_colors.n, b = { fg = 7, bg = "NONE" }, c = { fg = 7, bg = "NONE" } },
        insert = { a = mode_colors.i },
        visual = { a = mode_colors.v },
        replace = { a = mode_colors.R },
        command = { a = mode_colors.c },
        terminal = { a = mode_colors.t },
        inactive = { c = { fg = 8, bg = "NONE" } },
      }

      require("lualine").setup({
        options = {
          theme = m3_theme,
          component_separators = "",
          section_separators = "",
          globalstatus = false,
          disabled_filetypes = {
            statusline = {},
            winbar = {},
          },
        },
        sections = {},
        inactive_sections = {},
        winbar = {
          lualine_a = {
            {
              "mode",
              fmt = function(str)
                local m = vim.api.nvim_get_mode().mode
                local map = {
                  n = "n",
                  i = "i",
                  v = "v",
                  ["\22"] = "v",
                  V = "V",
                  c = "c",
                  R = "R",
                  t = "t",
                }
                return map[m] or str:sub(1, 1)
              end,
              padding = 2,
            },
          },
          lualine_b = {},
          lualine_c = {
            {
              "filename",
              path = 1,
              padding = 0,
            },
          },
          lualine_x = {},
          lualine_y = {},
          lualine_z = {
            {
              "location",
              padding = 2,
            },
          },
        },
        inactive_winbar = {
          lualine_c = {
            {
              "filename",
              path = 1,
              padding = 0,
            },
          },
        },
      })

      -- ensure bottom stays dead
      vim.opt.laststatus = 0
    end,
  },
}
