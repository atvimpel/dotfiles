return {
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    opts = {
      cmdline = {
        view = "cmdline_popup",
        format = {
          -- Pre-padded spaces to sit beautifully over your statusline components
          cmdline = { pattern = "^:", icon = " cmd ", lang = "vim", title = "" },
          search_down = { kind = "search", pattern = "^/", icon = " scd ", lang = "regex", title = "" },
          search_up = { kind = "search", pattern = "^%?", icon = " scu ", lang = "regex", title = "" },
          filter = { pattern = "^:%s*!", icon = " flt ", lang = "bash", title = "" },
          lua = { pattern = { "^:%s*lua%s+", "^:%s*=%s*" }, icon = " lua ", lang = "lua", title = "" },
          help = { pattern = "^:%s*he?l?p?%s+", icon = " 󰋖 ", title = "" },
          input = { icon = " inp ", title = "" },
        },
      },
      messages = {
        enabled = true,
        view = "cmdline_output", -- Routes logs flatly over the bottom space
        view_error = "cmdline_output",
        view_warn = "cmdline_output",
      },
      popupmenu = {
        backend = "cmp",
      },
      views = {
        cmdline_popup = {
          position = {
            row = "40%",
            col = "50%",
          },
          size = {
            width = 60,
            height = "auto",
          },
          border = {
            style = "single", -- subtle border around the cmdline popup
            text = {
              top = " cmdline ",
              top_align = "center",
            },
          },
          win_options = {
            foldenable = false,
            cursorline = false,
            winhighlight = {
              Normal = "NoiceCoverBarNormal",
            },
          },
        },
      },
    },
    init = function()
      vim.api.nvim_create_autocmd("ColorScheme", {
        callback = function()
          -- Matches your solid Matugen background color (ctermbg = 0)
          vim.api.nvim_set_hl(0, "NoiceCoverBarNormal", { ctermbg = 0, ctermfg = 7, force = true })
        end,
      })
    end,
  },
}
