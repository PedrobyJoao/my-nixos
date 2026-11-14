{ config
, lib
, pkgs
, assets
, ...
}:
let
  scripts = import ./scripts.nix { inherit pkgs; };
  hyprbreathDebug = config.programs.bash.shellAliases.hyprbreath-debug;
  statusClass = "io.github.PedrobyJoao.hyprbreathe.status";
  statusPattern = lib.replaceStrings [ "." ] [ "[.]" ] statusClass;
  startupApps = pkgs.writeShellApplication {
    name = "startup-apps";
    runtimeInputs = with pkgs; [
      alacritty
      bashInteractive
      hyprland
      jq
    ];
    text = ''
      # Only the first terminal must open before the other two.
      alacritty --class ai-startup -e bash -ic ai &
      for (( attempt = 0; attempt < 100; attempt++ )); do
        if hyprctl -j clients | jq -e '
          any(.[]; .class == "ai-startup" and .workspace.id == 4)
        ' > /dev/null; then
          ${lib.escapeShellArg hyprbreathDebug} status --ui &
          exec alacritty --class btm-startup -e btm
        fi
        sleep 0.1
      done
      echo "Startup terminal did not appear on workspace 4" >&2
      exit 1
    '';
  };
in
{
  imports = [
    ./hyprland-environment.nix
    ./hypridle.nix
    ./hyprlock.nix
  ];

  home.packages = with pkgs; [
    waybar
    hyprshot
    wlr-randr
    bibata-cursors
    hyprpaper
  ];

  services.hyprpaper = {
    enable = true;
    settings = {
      splash = false;
      wallpaper = [
        {
          monitor = "";
          path = "${assets}/wallpapers-1920x1200";
          timeout = 3600;
          order = "random-shuffle";
        }
      ];
    };

  };

  #test later systemd.user.targets.hyprland-session.Unit.Wants = [ "xdg-desktop-autostart.target" ];
  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = true;
    extraConfig = ''

        # Monitors
        # monitor=eDP-1,1920x1200,0x0,1.2
        # monitor=HDMI-A-1,3840x2160,0x0,1.5
        monitor= ,preferred,0x0,1.2


        # Run the monitor switch script on startup and when triggered
        exec = pkill waybar & sleep 0.5 && waybar &
        # exec-once = ${scripts.monitorSwitch}/bin/monitorSwitch;

        # Fix slow startup
        # exec-once = systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP

        # Fix screen sharing
        exec-once = dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP 
        #env = XDG_CURRENT_DESKTOP,Hyprland


        # Autostart

        exec-once = hyprctl setcursor Bibata-Modern-Classic 16
        exec-once = dunst
        exec-once = ${startupApps}/bin/startup-apps

        source = /home/orolo/.config/hypr/colors

        # Input config
        input {
            # US first (default), Brazilian Portuguese with dead keys second.
            # Important: if you customize .XComposer, defaults might miss
            # and then dead keys won't work (probably other keyboard issues as well)
            kb_layout = us,br
            kb_variant =
            kb_model =
            kb_options =
            kb_rules =

            follow_mouse = 0

            touchpad {
                natural_scroll = false
            }

            sensitivity = 0 # -1.0 - 1.0, 0 means no modification.
        }

        general {

            gaps_in = 5
            gaps_out = 10
            border_size = 2
            col.active_border = rgba(33ccffee) rgba(00ff99ee) 45deg
            col.inactive_border = rgba(595959aa)

            layout = dwindle
        }

        animations {
            enabled = yes

            bezier = ease,0.4,0.02,0.21,1

            animation = windows, 1, 3.5, ease, slide
            animation = windowsOut, 1, 3.5, ease, slide
            animation = border, 1, 6, default
            animation = fade, 1, 3, ease
            animation = workspaces, 1, 3.5, ease
        }

        dwindle {
            preserve_split = yes
        }

        # Only workspace 4 uses master; other workspaces stay dwindle.
        workspace = 4, layout:master, layoutopt:orientation:left

        master {
            mfact = 0.5
            new_status = slave
        }


        misc {
            on_focus_under_fullscreen = 2
        }

        windowrule=center on,match:class rofi,match:title rofi
        windowrule=float on,match:class rofi,match:title rofi
        windowrule=float on,match:class blueman-manager,match:title blueman-manager

        # Let the layout handle sizing, gaps, and bar clearance.
        windowrule {
            name = hyprbreath-status
            match:class = ^${statusPattern}$
            workspace = 4 silent
            float = off
        }

        windowrule {
            name = ai-startup
            match:class = ^ai-startup$
            workspace = 4 silent
            float = off
        }

        windowrule {
            name = btm-startup
            match:class = ^btm-startup$
            workspace = 4 silent
            float = off
        }

        $mainMod = SUPER

        bind = $mainMod, M, fullscreen, 1
        bind = $mainMod, RETURN, exec, alacritty
        bind = $mainMod, A, exec, alacritty -e bash -i -c "ai"
        bind = $mainMod, R, exec, rofi -show drun -show-icons
        bind = $mainMod, F, exec, rofi -show recursivebrowser
        bind = $mainMod, Q, killactive,
        bind = $mainMod SHIFT, Q, exit,
        bind = $mainMod, F, exec, nautilus
        bind = $mainMod, V, togglefloating,
        bind = $mainMod, P, pseudo, # dwindle
        # bind = $mainMod, J, togglesplit, # dwindle

        # hyprlock
        bind = $mainMod, C, exec, hyprlock
        bindl=,switch:Lid Switch, exec, hyprlock

        # Switch US/Brazilian layouts on all connected keyboards.
        bind = $mainMod, O, exec, hyprctl switchxkblayout all next

        # Switch monitor
        bind = $mainMod CTRL SHIFT, S, exec, ${scripts.monitorSwitch}/bin/monitorSwitch

        # Toggle light/dark gruvbox theme (alacritty + neovim)
        bind = $mainMod SHIFT, T, exec, theme-toggle

        # Screenshot a region
        bind = $mainMod SHIFT, P, exec, hyprshot -m region --clipboard-only
        bind = $mainMod CTRL SHIFT, P, exec, hyprshot -m region -o /home/orolo/prints

        # Functional keybinds
        bind =,XF86AudioMicMute,exec,pamixer --default-source -t
        bind = ,XF86MonBrightnessDown, exec, brightnessctl s 10%-
        bind = ,XF86MonBrightnessUp, exec, brightnessctl s +10%
        bind =,XF86AudioMute,exec,pamixer -t
        bind =,XF86AudioLowerVolume,exec,pamixer -d 10
        bind =,XF86AudioRaiseVolume,exec,pamixer -i 10
        bind =,XF86AudioPlay,exec,playerctl play-pause
        bind =,XF86AudioPause,exec,playerctl play-pause

        # to switch between windows in a floating workspace
        bind = SUPER,Tab,cyclenext,
        bind = SUPER,Tab,bringactivetotop,

        # Move focus with mainMod + arrow keys
        binds {
            movefocus_cycles_fullscreen = true
        }
        bind = $mainMod, h, movefocus, l
        bind = $mainMod, l, movefocus, r
        bind = $mainMod, k, movefocus, u
        bind = $mainMod, j, movefocus, d

        # Switch workspaces with mainMod + [0-9]
        bind = $mainMod, 1, workspace, 1
        bind = $mainMod, 2, workspace, 2
        bind = $mainMod, 3, workspace, 3
        bind = $mainMod, 4, workspace, 4
        bind = $mainMod, 5, workspace, 5
        bind = $mainMod, 6, workspace, 6
        bind = $mainMod, 7, workspace, 7
        bind = $mainMod, 8, workspace, 8
        bind = $mainMod, 9, workspace, 9
        bind = $mainMod, 0, workspace, 10


        # Move active window to a workspace with mainMod + SHIFT + [0-9]
        bind = $mainMod SHIFT, 1, movetoworkspace, 1
        bind = $mainMod SHIFT, 2, movetoworkspace, 2
        bind = $mainMod SHIFT, 3, movetoworkspace, 3
        bind = $mainMod SHIFT, 4, movetoworkspace, 4
        bind = $mainMod SHIFT, 5, movetoworkspace, 5
        bind = $mainMod SHIFT, 6, movetoworkspace, 6
        bind = $mainMod SHIFT, 7, movetoworkspace, 7
        bind = $mainMod SHIFT, 8, movetoworkspace, 8
        bind = $mainMod SHIFT, 9, movetoworkspace, 9
        bind = $mainMod SHIFT, 0, movetoworkspace, 10

        # resize
      binde = $mainMod SHIFT CTRL, l, resizeactive, 30 0
      binde = $mainMod SHIFT CTRL, h, resizeactive, -30 0
      binde = $mainMod SHIFT CTRL, k, resizeactive, 0 -30
      binde = $mainMod SHIFT CTRL, j, resizeactive, 0 30

      bind = $mainMod SHIFT, h, exec, hyprctl dispatch movewindow l
      bind = $mainMod SHIFT, l, exec, hyprctl dispatch movewindow r
      bind = $mainMod SHIFT, j, exec, hyprctl dispatch movewindow d
      bind = $mainMod SHIFT, k, exec, hyprctl dispatch movewindow u


        # Scroll through existing workspaces with mainMod + scroll
        bind = $mainMod, mouse_down, workspace, e+1
        bind = $mainMod, mouse_up, workspace, e-1

        # Move/resize windows with mainMod + LMB/RMB and dragging
        bindm = $mainMod, mouse:272, movewindow
        bindm = $mainMod, mouse:273, resizewindow
        bindm = ALT, mouse:272, resizewindow
    '';
  };

  home.file.".config/hypr/colors".text = ''
    $background = rgba(1d192bee)
    $foreground = rgba(c3dde7ee)

    $color0 = rgba(1d192bee)
    $color1 = rgba(465EA7ee)
    $color2 = rgba(5A89B6ee)
    $color3 = rgba(6296CAee)
    $color4 = rgba(73B3D4ee)
    $color5 = rgba(7BC7DDee)
    $color6 = rgba(9CB4E3ee)
    $color7 = rgba(c3dde7ee)
    $color8 = rgba(889aa1ee)
    $color9 = rgba(465EA7ee)
    $color10 = rgba(5A89B6ee)
    $color11 = rgba(6296CAee)
    $color12 = rgba(73B3D4ee)
    $color13 = rgba(7BC7DDee)
    $color14 = rgba(9CB4E3ee)
    $color15 = rgba(c3dde7ee)
  '';
}
