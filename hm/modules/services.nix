{ lib, vimutti, ... }:
let
  sessionTarget = "hyprland-session.target";
in
{
  home.packages = [ vimutti ];

  systemd.user.services.vimutti = {
    Unit = {
      Description = "Vimutti Wayland break reminder";
      PartOf = [ sessionTarget ];
    };

    Service = {
      ExecStart = "${lib.getExe vimutti} daemon";
      Environment = "GDK_BACKEND=wayland";
      Restart = "on-failure";
      RestartSec = "2s";
      UMask = "0077";
    };

    Install.WantedBy = [ sessionTarget ];
  };
}
