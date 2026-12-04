{ ... }:

{
  homebrew = {
    enable = true;

    onActivation = {
      # "none" - keep undeclared packages installed
      # "uninstall" - uninstall undeclared packages
      # "zap" - uninstall and delete data
      # "check" - throw on mismatch
      cleanup = "uninstall";
      autoUpdate = false;
      upgrade = false;
    };

    casks = [
      "affinity"
      "airtable"
      "alt-tab"
      "android-commandlinetools"
      "android-platform-tools"
      "anki"
      "codex"
      "cursor"
      "discord"
      "docker-desktop"
      "itch"
      "openscad@snapshot"
      "raycast"
      "sfm"
      "steamcmd"
      "ti-connect-ce"

      "nikitabobko/tap/aerospace"
    ];

    brews = [
      "cloudflared"
      "openjdk@21"
    ];
  };
}
