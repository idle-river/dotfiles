{
  config,
  lib,
  pkgs,
  ...
}:

let
  app = "/Applications/Spaceman.app";
  user = lib.escapeShellArg config.system.primaryUser;

  # Docs: https://github.com/anomalyco/spaceman/blob/main/docs/configuration.md
  settings = {
    version = 1;

    settings = {
      # New windows join the focused split as equal siblings, like AeroSpace's `tiles`
      layout = "columns";
      # AeroSpace moved the mouse whenever the focused monitor changed
      mouse_follows_focus = "display";
      # AeroSpace had no gestures, so leave swipes to macOS
      trackpad_swipe = false;
      gaps = {
        inner = 5;
        outer = 5;
      };
    };

    shortcuts = {
      # Only register the bindings below, not Spaceman's built-in ones
      defaults = false;
      bindings = {
        "alt+/" = "layout";
        # Closest thing to accordion: stacks every tile, alt+hjkl steps through, alt+/ exits
        "alt+," = "fullscreen";

        "alt+h" = "focus left";
        "alt+j" = "focus down";
        "alt+k" = "focus up";
        "alt+l" = "focus right";

        "alt+shift+h" = "move-direction left";
        "alt+shift+j" = "move-direction down";
        "alt+shift+k" = "move-direction up";
        "alt+shift+l" = "move-direction right";

        # Always 50 points
        "alt+-" = "resize shrink";
        "alt+=" = "resize grow";

        "alt+1" = "switch 1";
        "alt+2" = "switch 2";
        "alt+3" = "switch 3";
        "alt+4" = "switch 4";
        "alt+5" = "switch 5";

        "alt+shift+1" = "move 1";
        "alt+shift+2" = "move 2";
        "alt+shift+3" = "move 3";
        "alt+shift+4" = "move 4";
        "alt+shift+5" = "move 5";

        "alt+tab" = "back-and-forth";
        "alt+shift+tab" = "move-workspace next";
      };
    };

    rules = [
      {
        bundle_id = "com.mitchellh.ghostty";
        action = "tile";
      }
    ];
  };

  configFile = (pkgs.formats.toml { }).generate "spaceman.toml" settings;
in
{
  # NOT the `spaceman` cask, which is an unrelated menu bar app
  homebrew.casks = [ "anomaly-spaceman" ];

  # The setup tour can also enable Spaceman's own login item, hence the delay and check
  launchd.user.agents.spaceman = {
    script = ''
      [ -d ${app} ] || exit 0
      /bin/sleep 5
      /usr/bin/pgrep -x spaceman-agent > /dev/null || /usr/bin/open -g ${app}
    '';
    serviceConfig.RunAtLoad = true;
  };

  system.activationScripts.extraActivation.text = ''
    spacemanUid="$(id -u -- ${user})"

    # Migration from AeroSpace: bring back windows on hidden workspaces before stopping it,
    # since it doesn't restore them when killed. No-op once AeroSpace is gone.
    if launchctl print "gui/$spacemanUid/org.nixos.aerospace" &> /dev/null; then
      echo "stopping AeroSpace..." >&2
      launchctl asuser "$spacemanUid" sudo --user=${user} -- /run/current-system/sw/bin/aerospace enable off || true
      sleep 1
      launchctl bootout "gui/$spacemanUid/org.nixos.aerospace" || true
    fi

    # Copied instead of symlinked, because Spaceman writes to its config (e.g. alt+shift+tab
    # saves the workspace's display). Changes made there are reset on rebuild, with a backup.
    spacemanDir=~${user}/"Library/Application Support/Spaceman"
    if ! cmp -s ${configFile} "$spacemanDir/config.toml"; then
      echo "setting up Spaceman config..." >&2
      sudo --user=${user} -- mkdir -p -m 700 "$spacemanDir"
      if [ -e "$spacemanDir/config.toml" ]; then
        sudo --user=${user} -- cp -f "$spacemanDir/config.toml" "$spacemanDir/config.toml.bak"
      fi
      sudo --user=${user} -- install -m 600 ${configFile} "$spacemanDir/config.toml.new"
      sudo --user=${user} -- mv -f "$spacemanDir/config.toml.new" "$spacemanDir/config.toml"
    fi
  '';

  # Runs after Homebrew, which is what installs the app on the first rebuild
  system.activationScripts.postActivation.text = ''
    if [ -d ${app} ] && ! pgrep -x spaceman-agent > /dev/null; then
      launchctl asuser "$(id -u -- ${user})" sudo --user=${user} -- open ${app} || true
    fi
  '';
}
