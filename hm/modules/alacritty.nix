{ config
, pkgs
, inputs
, ...
}:
{
  programs.alacritty = {
    enable = true;

    settings = {
      # Colors come from a mutable file owned by `theme-toggle` (see
      # modules/theme.nix). Alacritty live-reloads imported files, so the
      # palette follows the hyprland keybind without restarting anything.
      general.import = [ "~/.config/alacritty/theme.toml" ];

      keyboard.bindings = [
        {
          action = "ToggleViMode";
          key = "Escape";
          mods = "Alt";
        }
      ];

      env = {
        TERM = "xterm-256color";
      };

      window = {
        padding = {
          x = 3;
          y = 3;
        };
        class = {
          instance = "Alacritty";
          general = "Alacritty";
        };
        opacity = 0.85;
      };

      scrolling = {
        history = 10000;
        multiplier = 3;
      };

      # draw_bold_text_with_bright_colors = true;

      selection = {
        save_to_clipboard = false;
      };

      font = {
        normal = {
          family = "Hack Nerd Font Mono";
          style = "Regular";
        };
        bold = {
          family = "Hack Nerd Font Mono";
          style = "Bold";
        };
        italic = {
          family = "Hack Nerd Font Mono";
          style = "Italic";
        };
        size = 11.0;
      };

    };
  };
}
