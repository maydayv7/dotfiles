## Modrinth Server Mods
# name, id, url, hash - Attribute, Project ID/slug, Download URL, SRI hash
# require - Included only when the server option is set [Optional]
{
  fabric = {
    version = "26.4.1";
    mods = [
      # Dependencies
      {
        name = "FabricAPI";
        id = "P7dR8mSH";
        url = "https://cdn.modrinth.com/data/P7dR8mSH/versions/PBs6hru1/fabric-api-0.170.1%2B26.4.1.jar";
        hash = "sha512-N2tW5nzR+6bQdYC1/pBeeorptiSqGepQFM7gXgd8chU/UKA7bCPcjz8oBpyGQYJgFJIBp4frIaeu1MB4UtD19A==";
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
        url = "https://cdn.modrinth.com/data/7tEfOcA7/versions/KqcEYBc0/mezz_config-26.4.1-fabric-0.7.6.jar";
        hash = "sha512-nWy1CXvdvBw+Qv/SUv3/snoOfsv6xdyoTIvpzGBu7ZN+1s6v74ryfbcCr8iwOEwLqRois0o9tZr4lYnz4odPoQ==";
      }

      # Performance
      {
        name = "Lithium";
        id = "gvQqBUqZ";
        url = "https://cdn.modrinth.com/data/gvQqBUqZ/versions/8yeb3Imo/lithium-fabric-0.27.1%2Bmc26.4.jar";
        hash = "sha512-+kj4smJvcYbrh2TdKelG9IngsVhpbmnhYmogSwA20dlZZPUPd0qxgJftS3H/6v1rnRsfuMoQ6qHuwQ0corJZmg==";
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
        url = "https://cdn.modrinth.com/data/Ps1zyz6x/versions/L9ECf5wf/ScalableLux-fabric-mc26.4.1-0.3.0-alpha.0.11-all.jar";
        hash = "sha512-cfFf4voSJymKU8DIRPzgNLNVzRAcje4O3BEbWJ4e2HajtxASdnsUrO22KUK0VFjRJLf6KuRTPEGYUADv/6Lq8w==";
      }
      {
        name = "C2ME";
        id = "VSNURh3q";
        url = "https://cdn.modrinth.com/data/VSNURh3q/versions/vzQuYLE3/c2me-fabric-mc26.4.1-0.4.2-alpha.0.175.jar";
        hash = "sha512-0isn7/A9M1ACjeS4WqjffhbpNlMzOvgjC5oeZaAcz+IrpSnG7pbc13EYc/QA15+d4q8Jgfj2kC5xl7XZ48Aq8A==";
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
        url = "https://cdn.modrinth.com/data/uCdwusMi/versions/uKIztHql/DistantHorizons-3.5.0-26.4.1-fabric-neoforge.jar";
        hash = "sha512-/hURQ9VfVHdKkTpsvXZ94MFc9SCk8iBAQcaPhWzSoUf+ZaTpFV8bVoZYEeuh7wcHtog66JqFUAdud+843oZVhg==";
      }
      {
        name = "JEI";
        id = "u6dRKJwZ";
        url = "https://cdn.modrinth.com/data/u6dRKJwZ/versions/91ezNmj9/jei-26.4.1-fabric-32.5.0.18.jar";
        hash = "sha512-GAmkObiVjBosDUekgEwuNuiUK8Wb84eAue13Cbkq6nLjVC1tKegk3V+eYvO5J/XXeNMG7nHK13zYzvwxYEzm/A==";
      }
      {
        name = "Jade";
        id = "nvQzSEkH";
        url = "https://cdn.modrinth.com/data/nvQzSEkH/versions/cyoM09gp/Jade-mc26.4-Fabric-26.4.3.jar";
        hash = "sha512-GdkmOZsDLq9IEo8KsWNhRl1Me4N02r0aO+6u0RXGhLm1WA8PMcx3d6lgOeuv3I0cGDyVYCIzF7YKP8Q5tLRNXg==";
      }
      {
        name = "SimpleVC";
        id = "9eGKb6K1";
        url = "https://cdn.modrinth.com/data/9eGKb6K1/versions/yAnufIxa/voicechat-fabric-2.6.28%2B26.4.1.jar";
        hash = "sha512-mr7Zx4dbY2stWHay3YWANzZM9VyF8e+TfiNZb1gsCqGfj4y+dpI7WU1SzkR1R9eYhoRkUaxPw+IaxFA4nTyhrA==";
        require = "vc-port";
      }
    ];
  };
}
