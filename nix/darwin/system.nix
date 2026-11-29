{
  inputs,
  system,
  ...
}:
{
  nix.settings.experimental-features = "nix-command flakes";

  # codex-cli-nix の Cachix バイナリキャッシュ。
  # これがないと codex の native Rust バイナリをソースからビルドすることになる。
  # extra-* を使い、既定の cache.nixos.org を置き換えず追記する。
  nix.settings.extra-substituters = [ "https://codex-cli.cachix.org" ];
  nix.settings.extra-trusted-public-keys = [
    "codex-cli.cachix.org-1:1Br3H1hHoRYG22n//cGKJOk3cQXgYobUel6O8DgSing="
  ];

  # system 世代は root の持ち物なので、home-manager の nh clean user では消えない。
  # root の launchd daemon で古い世代を消して GC する（既定は日曜 3:15）。
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 30d";
  };
  # 同じ内容のファイルをハードリンクにまとめる（既定は日曜 4:15）。
  nix.optimise.automatic = true;

  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  system.stateVersion = 6;

  nixpkgs.hostPlatform = system;
  nixpkgs.config.allowUnfree = true;

  programs.zsh.enable = true;
}
