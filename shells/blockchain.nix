pkgs: {
  name = "Blockchain";
  packages = with pkgs; [
    custom.fabric-ca
    hyperledger-fabric
  ];

  shellHook = ''echo "## Hyperledger Fabric Development Shell ##"'';
}
