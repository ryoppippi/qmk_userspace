{
  description = "ryoppippi's QMK keymaps (External Userspace)";

  nixConfig = {
    extra-substituters = [ "https://ryoppippi.cachix.org" ];
    extra-trusted-public-keys = [
      "ryoppippi.cachix.org-1:b2LbtWNvJeL/qb1B6TYOMK+apaCps4SCbzlPRfSQIms="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    # Keep repo-hooks on its own nixpkgs, so its hk matches the build on
    # ryoppippi.cachix.org instead of compiling locally.
    repo-hooks.url = "github:x-ryoppippi/repo-hooks.nix";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    qmk_firmware = {
      url = "git+https://github.com/qmk/qmk_firmware?ref=master&submodules=1&shallow=1";
      flake = false;
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.repo-hooks.flakeModules.default
        inputs.treefmt-nix.flakeModule
        ./nix/targets.nix
        ./nix/nu.nix
        ./nix/firmware.nix
        ./nix/keymap-drawing.nix
        ./nix/treefmt.nix
        ./nix/repo-hooks.nix
        ./nix/dev-shell.nix
      ];

      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    };
}
