## Modrinth Server Mods
# name, id, url, hash - Attribute, Project ID/slug, Download URL, SRI hash
# require - Included only when the server option is set [Optional]
{
  fabric = {
    version = "26.4";
    mods = [
      # Dependencies
      {
        name = "FabricAPI";
        id = "P7dR8mSH";
        url = "https://cdn.modrinth.com/data/P7dR8mSH/versions/KQPTsS3l/fabric-api-0.169.4%2B26.4.1.jar";
        hash = "sha512-U0lyxIJZREFY2giKb6b+pubclMZQY0ZflXNfksQgqSvV+Ki/CJ3tHL3bbxcHWxxBJ9F6RytRBPQVkSO/R/ovqw==";
      }
      {
        name = "FabricKotlin";
        id = "Ha28R6CL";
        url = "https://cdn.modrinth.com/data/Ha28R6CL/versions/5gm6MHc3/fabric-language-kotlin-1.14.4%2Bkotlin.2.5.0.jar";
        hash = "sha512-q7pZVXok8ajQHV00EGvqSrOvXiCjMpygnsg4JHEF6s3K34xrv4yUp4SWI99rKO+rF91vvjcppXyDr5gttumqxw==";
      }
      {
        name = "MezzConfig";
        id = "7tEfOcA7";
        url = "https://cdn.modrinth.com/data/7tEfOcA7/versions/rwxkWbVa/mezz_config-26.4-fabric-0.7.4.jar";
        hash = "sha512-YxvhnPA+s8DmAqn/iJytvzMnKFELbB9GyJVQVGAktgbefPXCRNukecIQthk5SAd7PPM9Ek9Pj8+1asSXVb9M3g==";
      }

      # Performance
      {
        name = "Lithium";
        id = "gvQqBUqZ";
        url = "https://cdn.modrinth.com/data/gvQqBUqZ/versions/TeGISspc/lithium-fabric-0.27.0%2Bmc26.4.jar";
        hash = "sha512-HQkTq9gdcYQQECCPgT6cZBowcu6Foo8v7cEBOKyD1KOVJwtiT3FXQx0x9zv+IgfDZ6yCqkNpY6YsDmntQO3g1g==";
      }
      {
        name = "Krypton";
        id = "fQEb0iXm";
        url = "https://cdn.modrinth.com/data/fQEb0iXm/versions/2nI9XGAq/krypton-0.3.3.jar";
        hash = "sha512-vHFsk0QZx671XV1CEzLPp3FPNx1WzL+Zkk90SOLClI1DyVni60+3bU8a3qPmg45GCQ8u8NXjKvf93OFrg1nEXw==";
      }
      {
        name = "FerriteCore";
        id = "uXXizFIs";
        url = "https://cdn.modrinth.com/data/uXXizFIs/versions/d5ddUdiB/ferritecore-9.0.0-fabric.jar";
        hash = "sha256-ITlmxy7ZZ6zHOSvrKKhm+6MB/1a5l2wueAHC233mvyI=";
      }
      {
        name = "ScalableLux";
        id = "Ps1zyz6x";
        url = "https://cdn.modrinth.com/data/Ps1zyz6x/versions/819FoL1q/ScalableLux-fabric-mc26.4-0.3.0-alpha.0.10-all.jar";
        hash = "sha512-f6uQu7mg6bemjs8jnnJ7NrnyBSh76F94hGLr0XPR58dsxMCaCYlgmwOkD+Qt2tO3ZrUq8vSsCPRWXvB14ebMAg==";
      }
      {
        name = "C2ME";
        id = "VSNURh3q";
        url = "https://cdn.modrinth.com/data/VSNURh3q/versions/2OBXCS1e/c2me-fabric-mc26.4-0.4.2-alpha.0.159.jar";
        hash = "sha512-zRXEOWsblHzil53y8Xr+5vp+QBNc64JoRRsgv9RkMqRzaGCGXaFmp6zKQfI0sf53AWov+dF3Ek5UWGeRSH3Erg==";
      }

      # Server-side
      {
        name = "PlayerRoles";
        id = "Rt1mrUHm";
        url = "https://cdn.modrinth.com/data/Rt1mrUHm/versions/BI2C3mep/player-roles-1.12.0.jar";
        hash = "sha512-Lgvxqz4UywQZzyuIxrD4kCoSBt5B3GdQm5QQG+uzfVGjLeBoMDVyiyQM3uXS2vI3utEzIv2KY26zuDp51jvYDw==";
      }
      {
        name = "SkinRestorer";
        id = "ghrZDhGW";
        url = "https://cdn.modrinth.com/data/ghrZDhGW/versions/EqgLiOFw/skinrestorer-2.11.1%2B26.4-fabric.jar";
        hash = "sha512-/SQ8hgsc0296zEFOs4xrjqG+V6vVKT4dzyNYk3+FK4aUkGpmHW1/ZUhUxuGARHkUwzFT1lOUHGmmHseWghyfWA==";
      }
      {
        name = "Veinminer";
        id = "OhduvhIc";
        url = "https://cdn.modrinth.com/data/OhduvhIc/versions/8NK9x1R9/veinminer-fabric-2.14.1.jar";
        hash = "sha512-8q/rpWyfXNFf2S2mFHCTDzLzWiP17LlWmGSHwRIkMlqvjJE2PAJjnOP1Kj59G8IWDf5Hq6QycYTOX4/dYlUq0w==";
      }
      {
        name = "VeinminerEnchant";
        id = "4sP0LXxp";
        url = "https://cdn.modrinth.com/data/4sP0LXxp/versions/8PcSaPJW/veinminer-enchant-2.14.1.jar";
        hash = "sha512-3bptUVh+jtz2qZYyGXepyKjsjLeUTMsUArl7jucHnJkVptvKc1sK4NwHhR5JExqTGHO4sSNzLj7rDjNQLmx/0Q==";
      }

      # Server and Client
      {
        name = "DistantHorizons";
        id = "uCdwusMi";
        url = "https://cdn.modrinth.com/data/uCdwusMi/versions/6z84fgxm/DistantHorizons-3.4.1-26.4-fabric-neoforge.jar";
        hash = "sha512-ggIQX2jp+JIy29jCXgkXmZdLkCB/MvEiREgA9CZ0cwYGMMVlyIFw/F6vxqIyw6cOmX11NWFRiEzlxBfwKi0FeA==";
      }
      {
        name = "JEI";
        id = "u6dRKJwZ";
        url = "https://cdn.modrinth.com/data/u6dRKJwZ/versions/ayS2rz2M/jei-26.4-fabric-32.4.0.8.jar";
        hash = "sha512-RrlHZCBgxMwut5p+ZrCWjiCHJpIFVeJi4iCPm092MQDsfgv39pBqzQ3xVfQauw58+5vAZhJH+0j1WVCBMVm7aQ==";
      }
      {
        name = "Jade";
        id = "nvQzSEkH";
        url = "https://cdn.modrinth.com/data/nvQzSEkH/versions/b5M4b86v/Jade-mc26.4-Fabric-26.4.1.jar";
        hash = "sha512-44I1TXZ3STeBJn97/MeTNxZsXfTZCtN1oQwn+EqrevnOIDoSoBLH8Yhn8bW1I5vffhanLz9cqwQLZZ0fQxkEww==";
      }
      {
        name = "SimpleVC";
        id = "9eGKb6K1";
        url = "https://cdn.modrinth.com/data/9eGKb6K1/versions/jIagR3Ed/voicechat-fabric-2.6.28%2B26.4.jar";
        hash = "sha512-rYRFtLEhWwye1yOH1iXaXzQVVaztfE9YhjqGjG3SgX6PSSiPD5kuaTSY/5aE6sG/qPzdbCa0HLH2QcGbRkkEaQ==";
        require = "vc-port";
      }
    ];
  };
}
