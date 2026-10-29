-- Shared light/dark theme state (see hm/modules/theme.nix).
--
-- `theme-toggle` flips ~/.local/state/theme/mode and rewrites the alacritty
-- theme file. Alacritty live-reloads its imported theme, and this file makes
-- neovim watch the same state file and re-apply gruvbox instantly.

local theme_state_home = vim.env.XDG_STATE_HOME or vim.fn.expand("~/.local/state")
local theme_state_dir = theme_state_home .. "/theme"
local theme_mode_file = theme_state_dir .. "/mode"

function _ThemeReadMode()
  local file = io.open(theme_mode_file, "r")
  if not file then
    return "light"
  end
  local mode = file:read("*l")
  file:close()
  if mode == "dark" then
    return "dark"
  end
  return "light"
end

-- Alacritty's backgrounds are the reference: light 0xebdbb2, dark 0x282828.
-- gruvbox.nvim is nudged so its bg0 matches the terminal exactly:
--   light: bg0 = light1, so the rest of the light scale shifts one step down
--   dark:  bg0 = dark0 (standard gruvbox dark)
-- The light keys are reset while in dark mode because gruvbox uses them as
-- foreground colors there.
function _ThemeSetPalette(mode)
  local ok, gruvbox = pcall(require, "gruvbox")
  if not ok then
    return
  end

  if mode == "dark" then
    gruvbox.config.palette_overrides = {
      dark0 = "#282828",
      light0 = "#fbf1c7",
      light1 = "#ebdbb2",
      light2 = "#d5c4a1",
      light3 = "#bdae93",
      light4 = "#a89984",
    }
  else
    gruvbox.config.palette_overrides = {
      light0 = "#ebdbb2",
      light1 = "#d5c4a1",
      light2 = "#bdae93",
      light3 = "#a89984",
      light4 = "#7c6f64",
    }
  end
end

function _ThemeApply()
  local mode = _ThemeReadMode()
  vim.o.background = mode
  _ThemeSetPalette(mode)
  vim.cmd("colorscheme gruvbox")
end

-- Pick the right background before the colorscheme is loaded (no dark flash).
vim.o.background = _ThemeReadMode()

-- Watch the directory (not the file) so atomic replacements are picked up too.
vim.fn.mkdir(theme_state_dir, "p")
local theme_debounce = vim.uv.new_timer()
local theme_watcher = vim.uv.new_fs_event()
if theme_watcher then
  local ok = pcall(theme_watcher.start, theme_watcher, theme_state_dir, {}, function(err, filename)
    if err or (filename ~= nil and filename ~= "mode") then
      return
    end
    theme_debounce:stop()
    theme_debounce:start(50, 0, vim.schedule_wrap(_ThemeApply))
  end)
  if not ok then
    theme_watcher:close()
  end
end

vim.api.nvim_create_user_command("ThemeReload", _ThemeApply, {
  desc = "Re-apply the alacritty/nvim light-dark theme",
})

-- Safety net: also apply once everything finished loading.
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    _ThemeApply()
  end,
})

-- Manual fallback: `pkill -USR1 -x nvim`.
vim.api.nvim_create_autocmd("Signal", {
  callback = function()
    _ThemeApply()
  end,
})
