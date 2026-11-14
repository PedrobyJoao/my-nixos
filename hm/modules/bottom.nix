{ ... }:

{
  programs.bottom = {
    enable = true;

    settings = {
      flags.use_old_network_legend = true;

      processes = {
        default_sort = "Mem%";
        sort_order = "Descending";
      };

      row = [
        {
          ratio = 25;
          child = [
            { type = "cpu"; ratio = 1; }
            { type = "mem"; ratio = 2; }
          ];
        }
        {
          ratio = 25;
          child = [
            { type = "net"; ratio = 2; }
            { type = "disk"; ratio = 1; }
          ];
        }
        {
          ratio = 50;
          child = [
            { type = "proc"; default = true; }
          ];
        }
      ];
    };
  };
}
