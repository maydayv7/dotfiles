## Modrinth Server Mods
# name, id, url, hash - Attribute, Project ID/slug, Download URL, SRI hash
# require - Included only when the server option is set [Optional]
{
  fabric = {
    version = "26.3";
    mods = [
      # Dependencies
      {
        name = "FabricAPI";
        id = "P7dR8mSH";
        url = "https://cdn.modrinth.com/data/P7dR8mSH/versions/MkVuWdxf/fabric-api-0.168.0%2B26.3.jar";
        hash = "sha512-VjfcLK62scOXNA+AZrTsPbRCuhsaSAGhCo926UZrL9e64NqFb9fMONHzLQtA1TDj5bGDleTrJvn1TIYInnceIQ==";
      }
      {
        name = "FabricKotlin";
        id = "Ha28R6CL";
        url = "https://cdn.modrinth.com/data/Ha28R6CL/versions/5gm6MHc3/fabric-language-kotlin-1.14.4%2Bkotlin.2.5.0.jar";
        hash = "sha512-q7pZVXok8ajQHV00EGvqSrOvXiCjMpygnsg4JHEF6s3K34xrv4yUp4SWI99rKO+rF91vvjcppXyDr5gttumqxw==";
      }

      # Performance
      {
        name = "Lithium";
        id = "gvQqBUqZ";
        url = "https://cdn.modrinth.com/data/gvQqBUqZ/versions/Lal8mJGR/lithium-fabric-0.26.4%2Bmc26.3.jar";
        hash = "sha512-Az+FgTsLyv6EilXddBubGjBoXc33dKkiUHv2Nxaxa/0PwShW/8TKPHajb23HMxCn39xLbcnjXCGkSCYnsdMLhQ==";
      }
      {
        name = "Krypton";
        id = "fQEb0iXm";
        url = "https://cdn.modrinth.com/data/fQEb0iXm/versions/UugdIYJw/krypton-0.3.2.jar";
        hash = "sha512-0dV+vUE5W3WwHxMM2VA+uNIIISQko5n/nzZ/UL6PvBxkckQrM8aG53fDFI9qYJUg6PtzLHVRV8NYyyB/1NESOg==";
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
        url = "https://cdn.modrinth.com/data/Ps1zyz6x/versions/Rk0njkTn/ScalableLux-fabric-mc26.3-0.3.0-alpha.0.7-all.jar";
        hash = "sha512-IqF2ye+Lk5tWkvuCDnsvBR/o01vjeZqifzUv+yTjMg2xRjvPXc6XDQ6KDTzwm3zyALeEdvuBVWy2w18Ve8YWrw==";
      }
      {
        name = "C2ME";
        id = "VSNURh3q";
        url = "https://cdn.modrinth.com/data/VSNURh3q/versions/uJXIGMNg/c2me-fabric-mc26.3-0.4.2-alpha.0.126.jar";
        hash = "sha512-dmftFU8hFeqAduCiXFhQ+CJMTL4OiZ8jbxzAUop3L9ub0Mhw8GWvlz/P453csfkEZM3xrZ4shKMOfl4I5zD+xQ==";
      }

      # Server-side
      {
        name = "PlayerRoles";
        id = "Rt1mrUHm";
        url = "https://cdn.modrinth.com/data/Rt1mrUHm/versions/CMb2UHlv/player-roles-1.11.0.jar";
        hash = "sha512-l5Gr7bZW4CXcgc8oMfjz/hJfBtqtlH/WnJZputW3ldehyqYT5UPlpCsMZQXdO5UPyu87AToA98in14JWlzgLtQ==";
      }
      {
        name = "SkinRestorer";
        id = "ghrZDhGW";
        url = "https://cdn.modrinth.com/data/ghrZDhGW/versions/uPYFkQMi/skinrestorer-2.11.1%2B26.3-fabric.jar";
        hash = "sha512-VCDKmMAY1LHvYDKcmDuOc8ywNOKRdadmBELKKyTnBsZKFdCvpUo9xVsYjWdiPpga715hvjbMV9L8EdYXe5NdOw==";
      }
      {
        name = "Veinminer";
        id = "OhduvhIc";
        url = "https://cdn.modrinth.com/data/OhduvhIc/versions/drjxSKGX/veinminer-fabric-2.14.1.jar";
        hash = "sha512-Zmm2zOJq+6Z4y9lejpNk7+VzOuUkvmdzvWvBqzfNQAucUjUQ33v4WfewM84O6UqxG0eFwQHtvy5JWmbaWYZI6g==";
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
        url = "https://cdn.modrinth.com/data/uCdwusMi/versions/76CRwgQe/DistantHorizons-3.4.0-26.3-fabric-neoforge.jar";
        hash = "sha512-uFTh37dgaEAx5Ck3rJcq/vhw9phhF30z9Zh8WDneXS20dHpqzHOBWq5zi/8m6t5zSKD57vL3oct2nVBOGyqrHw==";
      }
      {
        name = "JEI";
        id = "u6dRKJwZ";
        url = "https://cdn.modrinth.com/data/u6dRKJwZ/versions/s5IfQyC6/jei-26.3-fabric-31.24.0.132.jar";
        hash = "sha512-WyPU15wp3/H3C949PHHxrc2YmcfMVANEatSvcn8XNy81IutO4kxHXZiKYgvTk7jaujKk10S8xVIrE75wUgf4Vg==";
      }
      {
        name = "Jade";
        id = "nvQzSEkH";
        url = "https://cdn.modrinth.com/data/nvQzSEkH/versions/71CTWqdE/Jade-mc26.3-Fabric-26.3.5.jar";
        hash = "sha512-LnMx5i62ZYJorpLcQt6LRp9Q3WxqnSVGpvZJuul8LN/Y1MFWCUjPRiaRddLHnGxHo2oCaF451HZ2jRj7sqKHAw==";
      }
      {
        name = "SimpleVC";
        id = "9eGKb6K1";
        url = "https://cdn.modrinth.com/data/9eGKb6K1/versions/x9jLR94Q/voicechat-fabric-2.6.27%2B26.3.jar";
        hash = "sha512-8t5mdhwPJJuw+aSzSPmLl6tOidPtP9N2OEIDZLdDG3V5M6oIwMw+e6PdhaYC1sLeMTwjCfxYfpPKvzH8X23yfg==";
        require = "vc-port";
      }
    ];
  };
}
