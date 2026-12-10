{ ... }:
{
  flake.darwinModules.homebrew =
    { lib, ... }:
    {
      # Formulae the daily brew-cask-update agent also upgrades. Casks are all
      # upgraded; formulae only when listed here, because the j-x-z/tap ones
      # (cocoa-way, waypipe-darwin) build from source and are kept as installed.
      options.local.brewAutoUpgradeFormulae = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
      };

      config.homebrew = {
        enable = true;
        onActivation = {
          autoUpdate = false;
          # DANGER: `zap`, unlike `uninstall`, runs each removed cask's zap stanza,
          # which deletes *user data*, not just the app. Removing `claude-code`
          # from the list below once wiped ~/.claude, ~/.claude.json and all of
          # ~/.config/claude (project histories, history.jsonl, memory/) in a
          # single activation -- recoverable only because brew trashes instead of
          # unlinking. Before deleting any cask from `casks`, read its zap stanza
          # (`brew info --cask <name>`) and back up anything it lists.
          #
          # This also collides with the hand-installed j-x-z/tap formulae that the
          # private-vm GUI needs (cocoa-way, waypipe-darwin): every activation
          # tries to remove them and is saved only by brew's dependency check.
          cleanup = "zap";
          extraFlags = [ "--force" ];
          upgrade = false;
        };
        casks = [
          "alt-tab"
          "raycast"
          "bitwarden"
          "qmk-toolbox"
          "vial"
          "figma"
          "windows-app"
          "steam"
          "spotify"
          # Nightly on purpose: the IGORS-DEV1 server runs nightly and the client
          # must speak the same protocol. Both T3 casks zap ~/.t3/userdata, so
          # swap channels by uninstalling one without --zap first.
          "t3-code@nightly"
        ];
      };
    };

  flake.homeManagerModules.homebrew =
    {
      config,
      osConfig,
      pkgs,
      lib,
      ...
    }:
    let
      formulae = osConfig.local.brewAutoUpgradeFormulae or [ ];
      script = pkgs.writeShellScript "brew-cask-update" ''
        set -e
        /opt/homebrew/bin/brew update
        /opt/homebrew/bin/brew upgrade --cask
        ${lib.optionalString (
          formulae != [ ]
        ) "/opt/homebrew/bin/brew upgrade --formula ${lib.escapeShellArgs formulae}"}
        /opt/homebrew/bin/brew cleanup
      '';
    in
    {
      launchd.agents.brew-cask-update = {
        enable = true;
        config = {
          Label = "local.brew-cask-update";
          ProgramArguments = [ "${script}" ];
          StartCalendarInterval = [
            {
              Hour = 9;
              Minute = 20;
            }
          ];
          StandardOutPath = "${config.home.homeDirectory}/Library/Logs/brew-cask-update.log";
          StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/brew-cask-update.error.log";
        };
      };
    };
}
