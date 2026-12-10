{ ... }:
{
  # Proton Pass (org password manager): desktop app and `pass-cli`.
  # Unpinned on purpose: the cask self-updates and the daily brew-cask-update
  # agent upgrades both (see modules/homebrew.nix).
  flake.darwinModules.proton-pass =
    { ... }:
    {
      homebrew.casks = [ "proton-pass" ];
      homebrew.brews = [ "proton-pass-cli" ];
      local.brewAutoUpgradeFormulae = [ "proton-pass-cli" ];
    };

  # /opt/homebrew/bin is not on PATH (it would shadow nix's xz, zstd, ...), so
  # expose just this one binary.
  flake.homeManagerModules.proton-pass =
    { pkgs, ... }:
    {
      home.packages = [
        (pkgs.writeShellScriptBin "pass-cli" ''exec /opt/homebrew/bin/pass-cli "$@"'')
      ];
    };
}
