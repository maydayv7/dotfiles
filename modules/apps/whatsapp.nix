## WhatsApp Client Configuration ##
{
  flake.modules.homeManager.whatsapp = {pkgs, ...}: {
    home = {
      packages = [pkgs.karere];
      persist.directories = [".local/share/karere"];
    };
  };
}
