{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-23.05";
    # nixpkgs.url = "github:NixOS/nixpkgs/nixos-22.11";
    devenv.url = "github:cachix/devenv";
  };

  outputs = { self, nixpkgs, devenv, ... }@inputs:
    let
      systems = [
        "x86_64-linux"
        "i686-linux"
        "x86_64-darwin"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f:
        builtins.listToAttrs (map
          (name: {
            inherit name;
            value = f name;
          })
          systems);
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
      devShells = forAllSystems (system:
        let pkgs = import nixpkgs { inherit system; };
        in
        {
          default = devenv.lib.mkShell {
            inherit inputs pkgs;
            modules = [{
              # https://devenv.sh/reference/options/
              # Pinned tools (opentofu, flux, helm, kustomize, ...) come from
              # .tool-versions via mise (`make install-tools`).
              packages = [
                # pkgs.terraform
                #
                # (pkgs.terraform.overrideAttrs (oldAttrs: {
                #   version = "1.5.0"; # replace with your desired version
                #   src = pkgs.fetchurl {
                #     url = "https://releases.hashicorp.com/terraform/${oldAttrs.version}/terraform_${oldAttrs.version}_linux_amd64.zip";
                #     sha256 = "f25d764edfc89d0d7e42fb99be433558ae45d7a3";
                #   };
                # }))
                #
                # https://discourse.nixos.org/t/overlay-buildgomodule-overrideattrs-version-overrides/19973
                # https://nixos.org/manual/nixpkgs/stable/#chap-overrides
                # TODO: https://discourse.nixos.org/t/use-a-specific-version-of-terraform-in-a-nix-shell/27880
                # https://nixos.org/manual/nixpkgs/stable/#sec-language-go
                # (pkgs.fluxcd.overrideAttrs (oldAttrs: rec {
                #   version = "2.1.0";
                #   src = pkgs.fetchFromGitHub {
                #     owner = "fluxcd";
                #     repo = "flux2";
                #     rev = "v2.1.0";
                #     sha256 = "sha256-tlpqPWSlr0nBVAGlzHzFkj2vhnm5/np3zBfJ+ChX6SE=";
                #     # sha256 = pkgs.lib.fakeHash;
                #   };
                #   # vendorSha256 = "sha256-RVHDiJS1MhskVorS/SNZlXWP/oc8OXjUjApeanBkIWQ=";
                #   vendorSha256 = pkgs.lib.fakeHash;
                # }))
                # (pkgs.fluxcd.override
                #   (previous: {
                #     buildGoModule = args: previous.buildGoModule (args // {
                #       version = "2.1.0";
                #       src = previous.fetchFromGitHub {
                #         owner = "fluxcd";
                #         repo = "flux2";
                #         rev = "v2.1.0";
                #         sha256 = "sha256-tlpqPWSlr0nBVAGlzHzFkj2vhnm5/np3zBfJ+ChX6SE=";
                #         # sha256 = previous.lib.fakeHash;
                #       };
                #       vendorSha256 = "sha256-RVHDiJS1MhskVorS/SNZlXWP/oc8OXjUjApeanBkIWQ=";
                #       # vendorSha256 = previous.lib.fakeHash;
                #     });
                #   }))
                # pkgs.fluxcd
                # Add package pkgs.fluxcd overriding buildGoModule
                # pkgs.fluxcd  
                # (pkgs.fluxcd.overrideAttrs (oldAttrs: {
                # #     version = "2.0.0-rc.5";
                # #     sha256 = "1akxmnbldsm7h4wf40jxsn56njdd5srkr6a3gsi223anl9c43gpx";
                # #     manifestsSha256 = "1vra1vqw38r17fdkcj5a5rmifpdzi29z5qggzy4h9bqsqhxy488f";
                # }))
                # pkgs.kubernetes-helm
                # pkgs.kustomize
                #pkgs.kubernix
                pkgs.gnumake
                pkgs.github-cli
                pkgs.babashka
                pkgs.grafana-loki
                pkgs.kubectl
                pkgs.istioctl
                pkgs.just
                #pkgs.docker
              ];

              enterShell = ''
                # The Loki host port is picked per checkout: export LOKI_ADDR=$(cd tf && ../tools/kind-ports --url loki)
                # hello
              '';
            }];
          };
        });
    };
}
