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
      # Google Antigravity 2.0 (エージェントを束ねる GUI アプリ)。CLI (agy) は
      # home-manager/packages.nix で nix から入れる。アプリは自身の自動更新に任せる。
      "antigravity"
      # T3 Code (Claude Code / Codex などの CLI を動かす GUI)。アプリは自身の自動更新に任せる。
      # nixpkgs の t3code は upstream より数版遅れ、ラッパーが PATH の先頭に nixpkgs の
      # codex / git / gh を足して codex-cli-nix の codex を隠すため使わない。
      # CLI (t3) もアプリ同梱のものを使い、curl / npx では入れない。別の版が同じ ~/.t3 の DB を
      # 触ると migration の不整合で起動できなくなりうる。
      "t3-code"
      # Aqua Voice (音声入力アプリ)。nixpkgs にないため cask で入れる。アプリは自身の自動更新に任せる。
      "aqua-voice"
    ];
  };
}
