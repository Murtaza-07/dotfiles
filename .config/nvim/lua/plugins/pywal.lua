return {
    -- 1. Install Pywal
    {
        "AlphaTechnolog/pywal.nvim",
        lazy = false,
        priority = 1000,
        config = function()
        require("pywal").setup()
        end,
    },

    -- 2. Configure AstroUI to use Pywal AND fix Neo-tree
    {
        "AstroNvim/astroui",
        ---@type AstroUIOpts
        opts = {
            colorscheme = "pywal",

            -- This section forces the sidebar to match the main window
            highlights = {
                init = { -- these highlights apply to all themes
                    Normal = { bg = "NONE", ctermbg = "NONE" },
                    NormalNC = { bg = "NONE", ctermbg = "NONE" },
                    NeoTreeNormal = { link = "Normal" },
                    NeoTreeNormalNC = { link = "Normal" },
                    NeoTreeEndOfBuffer = { link = "Normal" },
                },
            },
        },
    },
}
