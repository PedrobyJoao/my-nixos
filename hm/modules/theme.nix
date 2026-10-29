{ lib
, pkgs
, ...
}:

let
  # Single source of truth for the gruvbox light/dark palettes.
  #
  # light: exactly the colors that alacritty.nix used to hardcode.
  # dark:  classic gruvbox dark (medium, bg0 = 0x282828).
  palettes = {
    light = {
      bg = "0xebdbb2";
      fg = "0x3c3836";
      black = "0xf2e5bc";
      red = "0xcc241d";
      green = "0x98971a";
      yellow = "0xd79921";
      blue = "0x458588";
      magenta = "0xb16286";
      cyan = "0x689d6a";
      white = "0x7c6f64";
      brightBlack = "0x928374";
      brightRed = "0x9d0006";
      brightGreen = "0x79740e";
      brightYellow = "0xb57614";
      brightBlue = "0x076678";
      brightMagenta = "0x8f3f71";
      brightCyan = "0x427b58";
      brightWhite = "0x3c3836";
      cursorText = "0xf2e5bc";
      cursor = "0x3c3836";
    };
    dark = {
      bg = "0x282828";
      fg = "0xebdbb2";
      black = "0x282828";
      red = "0xcc241d";
      green = "0x98971a";
      yellow = "0xd79921";
      blue = "0x458588";
      magenta = "0xb16286";
      cyan = "0x689d6a";
      white = "0xa89984";
      brightBlack = "0x928374";
      brightRed = "0xfb4934";
      brightGreen = "0xb8bb26";
      brightYellow = "0xfabd2f";
      brightBlue = "0x83a598";
      brightMagenta = "0xd3869b";
      brightCyan = "0x8ec07c";
      brightWhite = "0xebdbb2";
      cursorText = "0x282828";
      cursor = "0xebdbb2";
    };
  };

  mkAlacrittyTheme = name: p:
    (pkgs.formats.toml { }).generate "alacritty-theme-${name}.toml" {
      colors = {
        primary = {
          background = p.bg;
          foreground = p.fg;
        };
        normal = {
          inherit (p) black red green yellow blue magenta cyan white;
        };
        bright = {
          black = p.brightBlack;
          red = p.brightRed;
          green = p.brightGreen;
          yellow = p.brightYellow;
          blue = p.brightBlue;
          magenta = p.brightMagenta;
          cyan = p.brightCyan;
          white = p.brightWhite;
        };
        cursor = {
          text = p.cursorText;
          cursor = p.cursor;
        };
      };
    };

  lightTheme = mkAlacrittyTheme "light" palettes.light;
  darkTheme = mkAlacrittyTheme "dark" palettes.dark;

  # Toggles the shared state file and rewrites the imported alacritty theme.
  #
  #   theme-toggle            -> flip light/dark
  #   theme-toggle apply      -> re-apply the current state (used by activation)
  #   theme-toggle current    -> print "light" or "dark"
  #
  # The state file (~/.local/state/theme/mode) is also watched by neovim,
  # which re-applies gruvbox on its own. Alacritty live-reloads the imported
  # theme file, so both applications follow without a restart.
  themeToggle = pkgs.writeShellScriptBin "theme-toggle" ''
    set -eu

    state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/theme"
    state_file="$state_dir/mode"
    theme_file="$HOME/.config/alacritty/theme.toml"

    apply_theme() {
      mkdir -p "$state_dir" "$(dirname "$theme_file")"
      [ -f "$state_file" ] || printf 'light\n' > "$state_file"

      case "$(cat "$state_file")" in
        dark) cat "${darkTheme}" > "$theme_file" ;;
        *)    cat "${lightTheme}" > "$theme_file" ;;
      esac
    }

    case "''${1:-toggle}" in
      toggle)
        mkdir -p "$state_dir"
        if [ "$(cat "$state_file" 2>/dev/null || echo light)" = dark ]; then
          new_mode=light
        else
          new_mode=dark
        fi
        printf '%s\n' "$new_mode" > "$state_file"
        apply_theme
        ${pkgs.libnotify}/bin/notify-send -a theme -t 1200 \
          "Theme: $new_mode" "Alacritty + Neovim" || true
        ;;
      apply)
        apply_theme
        ;;
      current)
        cat "$state_file" 2>/dev/null || echo light
        ;;
      *)
        echo "usage: theme-toggle [toggle|apply|current]" >&2
        exit 2
        ;;
    esac
  '';
in
{
  home.packages = [ themeToggle ];

  # Seed/refresh the mutable theme file after every switch, without losing
  # the currently selected mode.
  home.activation.applyTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD ${themeToggle}/bin/theme-toggle apply
  '';
}
