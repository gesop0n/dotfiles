{ ... }:
{
  system.primaryUser = "gesopon";

  nix-homebrew = {
    enable = true;
    user = "gesopon";

    # apple シリコン搭載の Mac 限定の設定。
    # 古い Intel Mac でしか動かないパッケージを利用する場合、有効にする
    # ----------
    enableRosetta = false;

    # 既存の Homebrew から自動移行
    # ----------
    autoMigrate = true;
  };

  # Homebrew settings
  # https://nix-darwin.github.io/nix-darwin/manual/#opt-homebrew.enable
  # ----------
  homebrew = {
    enable = true;

    # 宣言にない formula / cask / tap は switch 時にアンインストールする。
    # 宣言したものの依存として入ったものは対象外。
    # "zap" にするとアプリの設定ファイルまで消えるので "uninstall" に留める。
    onActivation.cleanup = "uninstall";

    # CLI ツールは nix (home-manager) で管理し、Homebrew は GUI アプリ (cask) 専用にする。
    # brew の formula は依存として git なども引き込み、`brew shellenv` により
    # /opt/homebrew/bin が PATH の先頭に来るため、nix 側の同名コマンドを隠してしまう。
    casks = [
      "maccy"
      "hammerspoon"
      "karabiner-elements"
      "docker-desktop"
      "skim"
      "zed"
      "tailscale-app"
      "obsidian"
      "zotero"
      # 1Password のデスクトップアプリ。CLI (op) は home-manager/packages.nix の
      # _1password-cli で入れ、Settings > Developer > Integrate with 1Password CLI で連携する。
      # nix-darwin の programs._1password-gui は /Applications へ読み取り専用で rsync するため
      # アプリの自己更新と噛み合わない。cask はアプリ自身の自動更新に任せられる。
      "1password"
      # Herdr のデスクトップアプリ (Herdr 2)。TUI の herdr (home-manager/herdr.nix) とは別物で、
      # 端末とエージェントは herdr-core (hc) が動かす。core は app の初回起動時の
      # "Install it for me" で ~/.local/bin に入れ、以後は app が自身と互換のある版へ更新する。
      # core を nix で入れると app はそれを nix 管理と判定して更新せず、app の更新で
      # 要求される最低版 (core_min) に nixpkgs が追いつくまで動かなくなるため、nix では入れない。
      "herdr-app"
      # Google Antigravity 2.0 (エージェントを束ねる GUI アプリ)。CLI (agy) は
      # home-manager/packages.nix で nix から入れる。アプリは自身の自動更新に任せる。
      "antigravity"
    ];
  };
}
