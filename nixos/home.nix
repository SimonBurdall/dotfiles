{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  astalPkgs = inputs.astal.packages.x86_64-linux;
in {
  home.stateVersion = "26.05";
  imports = [inputs.ags.homeManagerModules.default];
  programs.home-manager.enable = true;

  home.activation.scaffoldVault = lib.hm.dag.entryAfter ["writeBoundary"] ''
    run mkdir -p $VERBOSE_ARG \
      "$HOME/1-vault/1-code/1-projects" \
      "$HOME/1-vault/1-code/2-snippets" \
      "$HOME/1-vault/1-code/3-archive" \
      "$HOME/1-vault/2-media/1-wallpapers" \
      "$HOME/1-vault/3-permanent" \
      "$HOME/1-vault/4-fleeting" \
      "$HOME/1-vault/5-archive" \
      "$HOME/2-syncthing"
  '';

  programs.bash = {
    enable = true;
    initExtra = ''
      source ~/.config/bash/wal-prompt.sh
      n() {
        export NNN_TMPFILE="''${XDG_CONFIG_HOME:-$HOME/.config}/nnn/.lastd"
        nnn -a -P p "$@"
        [ -f "$NNN_TMPFILE" ] && { . "$NNN_TMPFILE"; rm -f "$NNN_TMPFILE"; }
      }
      va() {
        local d="$PWD" a=""
        while :; do
          for v in "$d"/.venv "$d"/*env; do
            [ -f "$v/bin/activate" ] && { a="$v/bin/activate"; break 2; }
        done
          [ "$d" = / ] && break
          d=$(dirname "$d")
        done
        if [ -n "$a" ]; then
          [ -n "''${VIRTUAL_ENV:-}" ] && deactivate 2>/dev/null
          source "$a"
          echo "activated ''${a%/bin/activate}"
        else
            echo "no venv found here or above" >&2
          return 1
        fi
      }
    '';
    shellAliases = {
      "1" = "z ~/1-vault/";
      "11" = "z ~/1-vault/1-code/";
      "111" = "z ~/1-vault/1-code/1-projects/";
      "112" = "z ~/1-vault/1-code/2-snippets/";
      "113" = "z ~/1-vault/1-code/3-archive/";
      "12" = "z ~/1-vault/2-media/";
      "121" = "z ~/1-vault/2-media/1-wallpapers/";
      "13" = "z ~/1-vault/3-permanent/";
      "14" = "z ~/1-vault/4-fleeting/";
      "15" = "z ~/1-vault/5-archive/";
      "2" = "z ~/2-syncthing/";
      con = "z ~/.config";
      dot = "z ~/dotfiles";
      ang = "ssh anguirus";
      cyd = "ssh cyndaquil";
      kin = "ssh kingghidorah";
      mot = "ssh mothra";
      yel = "ssh rpi-yellow";
      gre = "ssh rpi-green";
      tan = "ssh -i ~/.ssh/si_personal_vps root@rualmid.xyz";
      l = "ls -alh";
      ll = "ls -l";
      ls = "ls --color=tty";
      v = "nvim";
      sv = "sudo -E nvim";
      alc = "v ~/dotfiles/nixos/home.nix";
      alr = "source ~/.bashrc";
      reb = "~/dotfiles/scripts/rebuild.ksh";
      sdg = "sudo nix-collect-garbage -d";
      reh = "hyprctl eval 'hl.monitor({ output = \"desc:Samsung Electric Company LC49G95T H1AK500000\", mode = \"5120x1440@239.76\", position = \"0x0\", scale = 1 })'";
      res = "hyprctl eval 'hl.monitor({ output = \"desc:Samsung Electric Company LC49G95T H1AK500000\", mode = \"2560x1440@120\", position = \"0x0\", scale = 1 })'";
      p = "python3";
    };
  };

  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
  };

  programs.nnn = {
    enable = true;
    package = pkgs.nnn.override {withNerdIcons = true;};
    plugins = {
      src = "${pkgs.nnn.src}/plugins";
      mappings = {
        p = "preview-tui";
        m = "nmount";
      };
    };

    extraPackages = with pkgs; [
      ffmpegthumbnailer
      poppler-utils
      bat
      mediainfo
      imagemagick
      librsvg
      glow
      w3m
    ];
    bookmarks = {
      d = "~/dotfiles";
      v = "~/1-vault";
      u = "/run/media/si";
    };
  };

  programs.ags = {
    enable = true;
    extraPackages = [
      astalPkgs.io
      astalPkgs.astal4
      astalPkgs.battery
      astalPkgs.wireplumber
      astalPkgs.network
      astalPkgs.bluetooth
      astalPkgs.mpris
      astalPkgs.notifd
      astalPkgs.tray
      astalPkgs.hyprland
    ];
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 16;
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "librewolf.desktop";
      "x-scheme-handler/http" = "librewolf.desktop";
      "x-scheme-handler/https" = "librewolf.desktop";
      "x-scheme-handler/about" = "librewolf.desktop";
      "x-scheme-handler/unknown" = "librewolf.desktop";
    };
  };

  xdg.configFile."bash/wal-prompt.sh".source = ../config/bash/wal-prompt.sh;

  xdg.configFile."ags".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/ags";

  xdg.configFile."kitty".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/kitty";

  xdg.configFile."hypr".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/hypr";

  xdg.configFile."rofi".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/rofi";

  home.file.".MakeMKV".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/makemkv";

  xdg.configFile."mangohud".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/mangohud";

  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/nvim";

  xdg.configFile."zed".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/zed";

  xdg.configFile."hypridle.conf".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/hypridle.conf";

  xdg.configFile."OrcaSlicer/user/default".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/OrcaSlicer/user/default";
}
