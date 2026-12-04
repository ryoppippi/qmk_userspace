{ targets, ... }:
{
  perSystem =
    {
      config,
      lib,
      self',
      ...
    }:
    let
      treefmt = lib.getExe config.treefmt.build.wrapper;
    in
    {
      repo-hooks = {
        # Formatting and the drawing are verified by checks.treefmt and
        # checks.keymap-drawing; running the hooks again in a sandbox would
        # only duplicate them.
        check.enable = false;
        settings.hooks.pre-commit = {
          fix = true;
          stash = "git";
          steps = {
            treefmt = {
              glob = "**/*";
              check = "${treefmt} --fail-on-change --no-cache {{files}}";
              fix = "${treefmt} --no-cache {{files}}";
            };
            # hk stages only the files a step was given. draw-keymap writes
            # the drawings it was not given, so they are staged explicitly.
            draw-keymap = {
              glob = [
                "**/keymap.c"
                "**/keymap-drawer.yaml"
                "**/users/**"
              ];
              depends = [ "treefmt" ];
              fix = lib.getExe self'.packages.draw-keymap;
              stage = map (name: "drawings/${name}.svg") (lib.attrNames targets);
            };
          };
        };
      };
    };
}
