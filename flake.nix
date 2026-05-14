{
  description = "Reusable Docker Sandbox web-agent workspace template";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      apps.${system}.sync = {
        type = "app";
        program = "${self.packages.${system}.sync}/bin/web-agent-workspace-sync";
      };

      packages.${system}.sync = pkgs.writeShellApplication {
        name = "web-agent-workspace-sync";
        runtimeInputs = [ pkgs.rsync ];
        text = ''
          exec ${./scripts/sync-template.sh} "$@"
        '';
      };
    };
}
