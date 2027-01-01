## Ghostty Terminal ##
{
  flake.modules.homeManager.ghostty = {
    home.persist.directories = [".config/ghostty"];
    stylix.targets.ghostty.enable = true;

    programs.ghostty = {
      enable = true;
      settings = {
        clipboard-paste-protection = true;
        clipboard-trim-trailing-spaces = true;
        copy-on-select = false;
        mouse-hide-while-typing = true;
        quit-after-last-window-closed = true;
        scrollback-limit = 4200;
        shell-integration-features = true;
        window-vsync = true;
        keybind = [
          "ctrl+h=goto_split:left"
          "ctrl+j=goto_split:bottom"
          "ctrl+k=goto_split:top"
          "ctrl+l=goto_split:right"
          "ctrl+shift+h=new_split:left"
          "ctrl+shift+j=new_split:down"
          "ctrl+shift+k=new_split:up"
          "ctrl+shift+l=new_split:right"
          "ctrl+shift+enter=new_split:auto"
          "ctrl+shift+i=inspector:toggle"
          "ctrl+shift+r=reload_config"
          "ctrl+t=new_tab"
        ];
      };
    };
  };
}
