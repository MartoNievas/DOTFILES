return {
    {
        "morhetz/gruvbox",
        priority = 1000,
        config = function()
            vim.o.termguicolors = true
            vim.cmd("colorscheme gruvbox")
            local colores = {
                Normal = { fg = "#d3d8d3", bg = "NONE" },
                NormalNC = { link = "Normal" },
                SignColumn = { bg = "NONE" },
                NormalFloat = { fg = "#d3d8d3", bg = "#141816" },
                FloatBorder = { fg = "#52705a", bg = "#141816" },
                WinSeparator = { fg = "#354339" },
                LineNr = { fg = "#69786c" },
                CursorLineNr = { fg = "#89b482", bold = true },
                CursorLine = { bg = "#1b211e" },
                Visual = { bg = "#354737" },
                StatusLine = { fg = "#b7c9b7", bg = "#1b211e" },
                Pmenu = { fg = "#d3d8d3", bg = "#1b211e" },
                PmenuSel = { fg = "#0d100e", bg = "#89b482" },
                Comment = { fg = "#839183", italic = true },
                String = { fg = "#a8c19a" }, Function = { fg = "#89b482" },
                Statement = { fg = "#95b6a6" }, Keyword = { fg = "#95b6a6" },
                Type = { fg = "#94bab0" }, Identifier = { fg = "#cad6ca" },
                Constant = { fg = "#caba8b" }, Special = { fg = "#acbfb0" },
            }
            for nombre, estilo in pairs(colores) do vim.api.nvim_set_hl(0, nombre, estilo) end
            if vim.fn.exists("+winborder") == 1 then vim.o.winborder = "single" end
        end,
    },
}
