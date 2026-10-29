-- Default options:
require("gruvbox").setup({
    -- terminal_colors = true, -- add neovim terminal colors
    undercurl = true,
    underline = true,
    bold = true,
    italic = {
        strings = true,
        emphasis = true,
        comments = true,
        operators = false,
        folds = true,
    },
    strikethrough = true,
    invert_selection = false,
    invert_signs = false,
    invert_tabline = false,
    invert_intend_guides = false,
    inverse = true, -- invert background for search, diffs, statuslines and errors
    contrast = "", -- per-mode contrast handled in hm/nvim/theme.lua
    palette_overrides = {},
    overrides = {},
    dim_inactive = false,
    transparent_mode = true,
})

-- Background and per-mode palette come from the shared theme state file,
-- so `theme-toggle` (hyprland keybind) can switch light/dark live.
_ThemeApply()
