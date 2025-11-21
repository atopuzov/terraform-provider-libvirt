{
  description = "Go development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/release-25.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        packages.default = pkgs.buildGo125Module {
          pname = "terraform-provider-libvirt";
          version = "dev";
          src = ./.;

          subPackages = [ "." ];
          ldflags = [ "-X main.version=dev" ];

          vendorHash = "sha256-e8JPC7SgMAYkfDRTzs4HnYXyoAd35iUYwvLuaat4joc=";

          doCheck = false;

          preBuild = ''
            make generate
          '';

          postInstall = ''
            plugindir="$out/libexec/terraform-providers/registry.terraform.io/dmacvicar/libvirt/9999.0.0/${pkgs.go.GOOS}_${pkgs.go.GOARCH}"
            mkdir -p "$plugindir"
            mv $out/bin/terraform-provider-libvirt "$plugindir/"
            rmdir $out/bin
          '';
        };

        devShells.default = pkgs.mkShell {
          name = "terraform-provider-libvirt-devshell";

          buildInputs = with pkgs; [
            go
            delve
            go-outline
            golangci-lint
            gomodifytags
            gopls
            gopkgs
            gotests
            impl
            go-tools
            gotools
          ];

          hardeningDisable = [ "all" ];

          shellHook = ''
            export LANG="en_US.UTF-8"
            export HISTFILE="$PWD/.bash_hist"
            export GOCACHE=$HOME/.cache/go/nix-gocache
            export GOPATH=$HOME/.cache/go/nix-gopath
            echo "Golang dev env ready!"
          '';
        };
      }
    );
}
