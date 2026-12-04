{ inputs, ... }:
{
  perSystem =
    { config, pkgs, ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        packages = [
          pkgs.qmk
          pkgs.just
          config.repo-hooks.runner
        ];
        QMK_HOME = inputs.qmk_firmware;
        inherit (config.repo-hooks) shellHook;
      };
    };
}
